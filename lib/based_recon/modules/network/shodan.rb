# frozen_string_literal: true

require "open-uri"
require "open3"
require "json"
require "resolv"
require "ipaddr"
require "tty-prompt"
require "tty-spinner"
require "tempfile"
require "rexml/document"

class ShodanHost
  CRITICAL_PORTS = {
    21 => "FTP", 22 => "SSH", 23 => "Telnet", 25 => "SMTP",
    445 => "SMB", 1433 => "MSSQL", 3306 => "MySQL", 3389 => "RDP",
    5432 => "PostgreSQL", 5900 => "VNC", 6379 => "Redis", 27017 => "MongoDB"
  }.freeze

  USER_AGENTS = [
    "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/155.0.0.0 Safari/537.36 Edg/155.0.0.0",
    "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/120.0.0.0 Safari/537.36",
    "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/26.5 Safari/605.1.15",
    "Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/129.0.0.0 Safari/537.36",
    "Mozilla/5.0 (Linux; Android 10; K) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/155.0.0.0 Safari/537.36"
  ].freeze

  SPINNER_FORMAT = :dots
  MAX_CVES_SHOWN = 12
  MAX_BANNER_LENGTH = 90

  def initialize(target)
    @target = target.to_s.strip.sub(%r{\Ahttps?://}, "").split("/").first.to_s.sub(/:\d+\z/, "")
    @prompt = TTY::Prompt.new(active_color: :green, interrupt: :signal)
  end

  def run
    if @target.empty?
      puts "\e[31m[-]\e[0m Empty target."
      return
    end
    ip = resolve_target(@target)
    return unless ip
    internetdb_data = fetch_json("https://internetdb.shodan.io/#{ip}")
    display_internetdb(ip, internetdb_data) if internetdb_data
    api_key = defined?(ApiKeyManager) ? ApiKeyManager.get_key("shodan") : nil
    if api_key
      full_data = fetch_json("https://api.shodan.io/shodan/host/#{ip}?key=#{api_key}")
      display_full_shodan(full_data) if full_data
    else
      puts "\n\e[90m[!] Tip: Set a Shodan API Key in 'API KEY MANAGER' to unlock ISP, Geo-IP & Service Banners.\e[0m"
    end
    puts "\n"
    if @prompt.yes?("\e[93m[?]\e[0m Run active service probe on target host?", default: false)
      detected_ports = internetdb_data ? internetdb_data["ports"] : nil
      run_active_scan(ip, detected_ports)
    end
  end

  private
  def ipv4?(value)
    IPAddr.new(value).ipv4?
  rescue IPAddr::Error
    return false
  end

  def resolve_target(host)
    return host if ipv4?(host)
    puts "\n\e[33m[*] Resolving DNS for '#{host}'...\e[0m"
    ips = Resolv.getaddresses(host).select { |addr| ipv4?(addr) }

    if ips.empty?
      puts "\e[31m[-]\e[0m Could not resolve '#{host}' to an IPv4 address."
      return nil
    elsif ips.size == 1
      puts "\e[92m[+]\e[0m Resolved to: #{ips.first}"
      ips.first
    else
      @prompt.select("\e[93m[?]\e[0m Multiple IPs detected for #{host}. Select target IP:", ips)
    end
  rescue StandardError => error
    puts "\e[31m[-]\e[0m DNS Error: #{error.message}"
    return nil
  end

  def fetch_json(url)
    response = URI.open(
      url, "User-Agent" => USER_AGENTS.sample, open_timeout: 10,
      read_timeout: 10).read
    JSON.parse(response)
  rescue OpenURI::HTTPError => error
    puts "\e[33m[!]\e[0m Notice: #{mask_key(error.message)} (No Shodan records for this IP or invalid API limits)"
    return nil
  rescue StandardError => error
    puts "\e[31m[-]\e[0m Connection error: #{mask_key(error.message)}"
    return nil
  end

  def mask_key(message)
    message.to_s.gsub(/key=[^&\s]+/, "key=***")
  end

  def display_internetdb(ip, data)
    puts "\n\e[4;37m[1/3] - SHODAN BASIC RECON (#{ip})\e[0m"
    puts "\e[92m[+]\e[0m Hostnames    : #{data['hostnames']&.any? ? data['hostnames'].join(', ') : 'None'}"
    puts "\e[92m[+]\e[0m Tags         : #{data['tags']&.any? ? data['tags'].join(', ') : 'None'}"

    if Array(data["tags"]).intersect?(%w[cdn cloud])
      puts "\e[33m[!] WAF/Cloud Tag Detected: Target might be behind a Reverse Proxy/WAF.\e[0m"
    end
    if data["ports"]&.any?
      puts "\n\e[36m--- Open Ports (#{data['ports'].size}) ---\e[0m"
      formatted_ports = data["ports"].map do |port|
        if CRITICAL_PORTS.key?(port)
          "\e[91m#{port} (#{CRITICAL_PORTS[port]})\e[0m"
        else
          "\e[92m#{port}\e[0m"
        end
      end
      puts "  #{formatted_ports.join('  |  ')}"
    end
    if data["cpes"]&.any?
      puts "\n\e[36m--- Detected Technologies (CPEs) ---\e[0m"
      data["cpes"].each { |cpe| puts "  \e[90m->\e[0m #{cpe}" }
    end
    vulns = Array(data["vulns"])
    if vulns.any?
      puts "\n\e[31m[!] FLAGGED VULNERABILITIES (#{vulns.size} CVEs):\e[0m"
      vulns.first(MAX_CVES_SHOWN).each do |cve|
        puts "  \e[31m[CVE]\e[0m #{cve} \e[90m-> https://nvd.nist.gov/vuln/detail/#{cve}\e[0m"
      end
      if vulns.size > MAX_CVES_SHOWN
        puts "  \e[33m... and #{vulns.size - MAX_CVES_SHOWN} more CVEs.\e[0m"
      end
    else
      puts "\n\e[92m[+]\e[0m Vulnerabilities: 0 CVEs flagged in InternetDB."
    end
  end

  def display_full_shodan(data)
    puts "\n\e[4;37m[2/3] - SHODAN DEEP SERVICE BANNERS\e[0m"
    puts "\e[92m[+]\e[0m Organization : #{data['org'] || 'N/A'}"
    puts "\e[92m[+]\e[0m ISP / ASN    : #{data['isp'] || 'N/A'} (#{data['asn'] || 'N/A'})"
    puts "\e[92m[+]\e[0m Location     : #{data['city'] || 'Unknown'}, #{data['country_name'] || 'Unknown'}"
    puts "\e[92m[+]\e[0m OS Detected  : #{data['os'] || 'Unknown'}"
    puts "\e[92m[+]\e[0m Last Scanned : #{data['last_update'] || 'N/A'}"
    return unless data["data"]&.any?

    puts "\n\e[36m--- Active Service Fingerprints ---\e[0m"
    data["data"].each do |service|
      port = service["port"]
      proto = service["transport"]
      product = [service["product"], service["version"]].compact.join(" ")
      banner_line = service["data"].to_s.lines.first&.strip

      puts "\e[93m[Port #{port}/#{proto}]\e[0m #{product.empty? ? 'Generic Service' : product}"
      next if banner_line.nil? || banner_line.empty?

      banner = banner_line[0, MAX_BANNER_LENGTH]
      banner += "..." if banner_line.length > MAX_BANNER_LENGTH
      puts "  \e[90mBanner:\e[0m #{banner}"
    end
  end

  def root?
    Process.respond_to?(:euid) && Process.euid.zero?
  end

  def run_active_scan(ip, shodan_ports)
    known_ports = Array(shodan_ports).compact.uniq.sort
    privileged = root?
    unless system("nmap", "--version", out: File::NULL, err: File::NULL)
      puts "\n\e[31m[-]\e[0m Scan engine not found on your system! Install Nmap to use this feature."
      return
    end
    unless privileged
      puts "\n\e[33m[!]\e[0m Limited privileges: OS detection disabled and using a slower connect probe."
      puts "\e[90m    Run with sudo to unlock stealth probing and OS fingerprinting.\e[0m"
    end
    message = if known_ports.any?
                "Probing #{known_ports.size} known port(s) on #{ip}..."
              else
                "Probing common ports on #{ip}..."
              end
    result = nil
    error_message = nil
    Tempfile.create(["basedrecon_scan", ".xml"]) do |xml_file|
      with_spinner(message) do
        command = build_scan_command(ip, known_ports, xml_file.path, privileged)
        _stdout, stderr, status = Open3.capture3(*command)

        if status.success?
          result = parse_scan_xml(xml_file.path)
        else
          error_message = stderr.to_s.lines.first&.strip
        end
      end
    end
    if error_message
      puts "\e[31m[-]\e[0m Active probe failed#{error_message.empty? ? '.' : ": #{error_message}"}"
    elsif result.nil?
      puts "\e[33m[!]\e[0m Active probe finished but returned no readable data (host may be down or blocking probes)."
    else
      display_scan_results(ip, result, known_ports)
    end
  rescue StandardError => error
    puts "\e[31m[-]\e[0m Active probe error: #{error.message}"
  end

  def build_scan_command(ip, ports, xml_path, privileged)
    command = ["nmap", "-n", "--open", "-sV"]
    command += privileged ? ["-sS", "-O"] : ["-sT"]
    command += ports.any? ? ["-p", ports.join(",")] : ["-F"]
    command += ["-oX", xml_path, ip]
    return command
  end

  def with_spinner(message)
    spinner = TTY::Spinner.new(
      "\e[36m:spinner\e[0m #{message}",
      format: SPINNER_FORMAT,
      clear: true,
      hide_cursor: true
    )
    spinner.auto_spin
    yield
  ensure
    spinner&.stop
  end

  def parse_scan_xml(path)
    return nil unless File.exist?(path) && !File.zero?(path)
    doc = REXML::Document.new(File.read(path))
    host = doc.elements["nmaprun/host"]
    return nil unless host
    ports = []
    host.elements.each("ports/port") do |port_el|
      next unless port_el.elements["state"]&.attributes&.[]("state") == "open"
      service = port_el.elements["service"]&.attributes
      extra = service&.[]("extrainfo")
      version = [service&.[]("product"), service&.[]("version"), extra ? "(#{extra})" : nil].compact.join(" ")

      ports << {
        port: port_el.attributes["portid"].to_i,
        proto: port_el.attributes["protocol"],
        service: service&.[]("name") || "unknown",
        version: version
      }
    end
    srtt = host.elements["times"]&.attributes&.[]("srtt")
    os_match = host.elements["os/osmatch"]&.attributes

    {
      status: host.elements["status"]&.attributes&.[]("state"),
      latency: srtt ? (srtt.to_f / 1_000_000).round(3) : nil,
      elapsed: doc.elements["nmaprun/runstats/finished"]&.attributes&.[]("elapsed"),
      os: os_match ? "#{os_match['name']} (#{os_match['accuracy']}%)" : nil,
      ports: ports.sort_by { |entry| entry[:port] }
    }
  rescue StandardError => error
    puts "\e[33m[!]\e[0m Could not parse probe output: #{error.message}"
    return nil
  end

  def display_scan_results(ip, result, known_ports)
    ports = result[:ports]
    puts "\n\e[4;37m[3/3] - ACTIVE SERVICE PROBE (#{ip})\e[0m"
    latency = result[:latency] ? " (#{result[:latency]}s latency)" : ""
    puts "\e[92m[+]\e[0m Host Status  : #{result[:status] || 'unknown'}#{latency}"
    puts "\e[92m[+]\e[0m OS Guess     : #{result[:os]}" if result[:os]
    puts "\e[92m[+]\e[0m Probe Time   : #{result[:elapsed]}s" if result[:elapsed]

    if ports.empty?
      puts "\n\e[90m[-]\e[0m No open ports confirmed by the active probe."
    else
      print_services_table(ports, known_ports)
    end
    print_scan_summary(ports, known_ports)
  end
  def print_services_table(ports, known_ports)
    labels = ports.map { |entry| "#{entry[:port]}/#{entry[:proto]}" }
    port_width = [labels.map(&:length).max, 4].max
    service_width = [ports.map { |entry| entry[:service].length }.max, 7].max

    puts "\n\e[36m--- Confirmed Open Services (#{ports.size}) ---\e[0m"
    puts "  \e[90m#{'PORT'.ljust(port_width)}  #{'SERVICE'.ljust(service_width)}  VERSION\e[0m"
    ports.each_with_index do |entry, index|
      critical = CRITICAL_PORTS.key?(entry[:port])
      color = critical ? "\e[91m" : "\e[92m"
      version = entry[:version].empty? ? "-" : entry[:version]
      flags = []
      flags << "\e[91m[CRITICAL: #{CRITICAL_PORTS[entry[:port]]}]\e[0m" if critical
      flags << "\e[93m[NEW]\e[0m" if known_ports.any? && !known_ports.include?(entry[:port])

      line = "  #{color}#{labels[index].ljust(port_width)}\e[0m  " \
             "#{entry[:service].ljust(service_width)}  #{version}"
      line += " #{flags.join(' ')}" if flags.any?
      puts line
    end
  end

  def print_scan_summary(ports, known_ports)
    open_ports = ports.map { |entry| entry[:port] }
    critical_count = open_ports.count { |port| CRITICAL_PORTS.key?(port) }
    if known_ports.any?
      new_ports = open_ports - known_ports
      stale_ports = known_ports - open_ports
      if stale_ports.any?
        puts "\n\e[90m[i]\e[0m Listed by Shodan but not confirmed now: #{stale_ports.join(', ')} " \
             "\e[90m(closed, filtered or changed)\e[0m"
      end
      puts "\n\e[36m--- Summary ---\e[0m"
      puts "  \e[92m#{open_ports.size}\e[0m open  |  \e[93m#{new_ports.size}\e[0m new vs Shodan  |  \e[91m#{critical_count}\e[0m critical"
    else
      puts "\n\e[36m--- Summary ---\e[0m"
      puts "  \e[92m#{open_ports.size}\e[0m open  |  \e[91m#{critical_count}\e[0m critical"
    end
  end
end