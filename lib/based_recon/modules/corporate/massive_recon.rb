require "resolv"
require "open-uri"
require "json"
require "tty-prompt"
require "cgi"
require "erb"
require "base64"
require "stringio"
require "socket"
require "puma"
require "puma/configuration"
require "puma/launcher"

class MassiveRecon
  LOGO_PATH     = File.expand_path("../../../../basedrecon_logo.png", __dir__)

  def initialize(target)
    @domain = target.to_s.strip.downcase.sub(%r{^https?://}, "").sub(/^www\./, "").split("/").first
    @prompt = TTY::Prompt.new(active_color: :green, interrupt: :signal)
    @sections = {}
  end

  def run
    puts "\n\e[92m[*] Starting Massive Scan for: #{@domain}\e[0m"

    ip   = Resolv.getaddress(@domain) rescue nil
    cnpj = extract_cnpj

    capture("Domain & Subdomains") { DomainRecon.new(@domain).run }        if defined?(DomainRecon)
    capture("Corporate Identity")  { CorporateIdentity.new(@domain).run }  if defined?(CorporateIdentity)
    capture("CNPJ Corporate")      { CNPJRecon.new(cnpj).run }             if cnpj && defined?(CNPJRecon)
    capture("IP Geolocation")      { IPGeolocate.new(ip).run }             if ip && defined?(IPGeolocate)
    capture("Web & SSL Inspector") { ActiveWebInspector.new(@domain).run } if defined?(ActiveWebInspector)
    capture("Vuln & Exposure")     { VulnSpider.new(@domain).run }         if defined?(VulnSpider)
    capture("Shodan Host Recon")   { ShodanHost.new(ip).run }              if ip && defined?(ShodanHost)

    puts "\n\e[92m[+] Scan complete!\e[0m"
    start_puma if @prompt.yes?("\n\e[4;93m[LOCAL SERVER]\e[0m Start local BasedRecon server with HTML report?", default: true)
  end

  private
  # to capture inputs from modules already written
  def capture(title)
    buffer = StringIO.new
    def buffer.write(str) = (STDOUT.write(str); super(str.to_s.b))
    $stdout = buffer
    yield
  ensure
    $stdout = STDOUT
    clean = buffer.string.force_encoding("UTF-8").scrub.gsub(/\e\[[0-9;]*m/, "").strip
    @sections[title] = clean unless clean.empty?
  end

  def extract_cnpj
    return nil unless @domain.end_with?(".br")

    res = URI.open("https://rdap.registro.br/domain/#{@domain}", read_timeout: 5).read
    doc = JSON.parse(res).dig("entities", 0, "handle").to_s.gsub(/\D/, "")
    doc.size == 14 ? doc : nil
  rescue StandardError
    return nil
  end

  def build_html
    logo_b64 = File.exist?(LOGO_PATH) ? Base64.strict_encode64(File.binread(LOGO_PATH)) : nil
    ERB.new(File.read(File.expand_path("../../../../data/report.html.erb", __dir__), encoding: "UTF-8")).result(binding)
  end

  def format_terminal_output(text)
    CGI.escapeHTML(text.to_s.dup.force_encoding("UTF-8").scrub)
       .gsub("[+]", "<span class='t-ok'>[+]</span>")
       .gsub("[!]", "<span class='t-warn'>[!]</span>")
       .gsub("[-]", "<span class='t-err'>[-]</span>")
       .gsub("[*]", "<span class='t-info'>[*]</span>")
       .gsub("-&gt;", "<span class='t-arrow'>-&gt;</span>")
       .gsub("→", "<span class='t-arrow'>→</span>")
  end

  def start_puma
    html = build_html
    Dir.mkdir("reports") unless Dir.exist?("reports")
    File.write("reports/#{@domain}.html", html)
    url  = "http://127.0.0.1:4444" # holy MSF reference XDDDDDDDD
    app  = ->(_env) { [200, { "content-type" => "text/html; charset=utf-8" }, [html]] }

    config = Puma::Configuration.new do |c|
      c.bind "tcp://127.0.0.1:4444"
      c.app app
      c.quiet true
    end

    puts "[\033[4;34mBASEDRECON SERVER\033[0m] Report live at #{url} (Press CTRL+C to stop)\e[0m"
    Gem.win_platform? ? system("cmd", "/c", "start", "", url) : system("xdg-open #{url}")

    launcher = Puma::Launcher.new(config)
    launcher.run
  rescue Interrupt
    launcher&.stop
    puts "\n\033[31m[!]\033[0m Server stopped and port #{port} released.\e[0m"
  end
end