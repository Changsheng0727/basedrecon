require "open-uri"
require "json"
require "resolv"
require "tty-prompt"
require "nmap/command"
require "nmap/xml"
require "tempfile"

class ShodanHost
  CRITICAL_PORTS = {
    21 => "FTP", 22 => "SSH", 23 => "Telnet", 25 => "SMTP",
    445 => "SMB", 1433 => "MSSQL", 3306 => "MySQL", 3389 => "RDP",
    5432 => "PostgreSQL", 5900 => "VNC", 6379 => "Redis", 27017 => "MongoDB"
  }.freeze
  def initialize(target)
    @target = target.strip.gsub(%r{^https?://}, "").split("/").first
    @prompt = TTY::Prompt.new(active_color: :green, interrupt: :signal)
  end

  def run
    ip = resolve_target(@target)
    return if !ip

    internetdb_data = fetch_json("https://internetdb.shodan.io/#{ip}")
    display_internetdb(ip, internetdb_data) if internetdb_data

    api_key = ApiKeyManager.get_key("shodan")
    if api_key
      full_data = fetch_json("https://api.shodan.io/shodan/host/#{ip}?key=#{api_key}")
      display_full_shodan(full_data) if full_data
    else
      puts "\n\e[90m[!] Tip: Set a Shodan API Key in 'API KEY MANAGER' to unlock ISP, Geo-IP & Service Banners.\e[0m"
    end
    puts "\n"
    if @prompt.yes?("\e[93m[?]\e[0m Do you want Nmap scan in target host?", default: false)
      detected_ports = internetdb_data ? internetdb_data["ports"] : nil
      run_nmap_scan(ip, detected_ports)
    end
  end

  private
  def resolve_target(host)
    return host if host.match?(/\A(\d{1,3}\.){3}\d{1,3}\z/)
    puts "\n\e[33m[*] Resolving DNS for '#{host}'...\e[0m"
    ips = Resolv.getaddresses(host).select { |addr| addr.match?(/\A(\d{1,3}\.){3}\d{1,3}\z/) }
    
    if ips.empty?
      puts "\e[31m[-]\e[0m Could not resolve '#{host}' to an IPv4 address."
      return nil
    elsif ips.size == 1
      puts "\e[92m[+]\e[0m Resolved to: #{ips.first}"
      return ips.first
    else
      @prompt.select("\e[93m[?]\e[0m Multiple IPs detected for #{host}. Select target IP:", ips)
    end
  rescue StandardError => error
    puts "\e[31m[-]\e[0m DNS Error: #{error.message}"
    return nil
  end
  def fetch_json(url)
    users_agent = [
      "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/155.0.0.0 Safari/537.36 Edg/155.0.0.0",
      "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/120.0.0.0 Safari/537.36",
      "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/26.5 Safari/605.1.15",
      "Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/129.0.0.0 Safari/537.36",
      "Mozilla/5.0 (Linux; Android 10; K) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/155.0.0.0 Safari/537.36"
    ]
    random_ua = users_agent.sample
    response = URI.open(url, "User-Agent" => random_ua, read_timeout: 10).read
    return JSON.parse(response)
  rescue OpenURI::HTTPError => error
    puts "\e[33m[!]\e[0m Notice: #{error.message} (No Shodan records for this IP or invalid API limits)"
    return nil
  rescue StandardError => e
    puts "\e[31m[-]\e[0m Connection error: #{error.message}"
    return nil
  end
  def display_internetdb(ip, data)
    puts "\n\e[4;37- [1/2] SHODAN BASIC RECON (#{ip})\e[0m"
    puts "\e[92m[+]\e[0m Hostnames    : #{data['hostnames']&.any? ? data['hostnames'].join(', ') : 'None'}"
    puts "\e[92m[+]\e[0m Tags         : #{data['tags']&.any? ? data['tags'].join(', ') : 'None'}"
    if data["tags"]&.include?("cdn") || data["tags"]&.include?("cloud")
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
    if data["vulns"]&.any?
      puts "\n\e[31m[!] FLAGGED VULNERABILITIES (#{data['vulns'].size} CVEs):\e[0m"
      data["vulns"].first(12).each { |cve| puts "  \e[31m[CVE]\e[0m #{cve} \e[90m-> https://nvd.nist.gov/vuln/detail/#{cve}\e[0m"
    }
      puts "  \e[33m... and #{data['vulns'].size - 12} more CVEs.\e[0m" if data["vulns"].size > 12
    else
      puts "\n\e[92m[+]\e[0m Vulnerabilities: 0 CVEs flagged in InternetDB."
    end
  end
  def display_full_shodan(data)
    puts "\n\e[4;37m[2/2] - SHODAN DEEP SERVICE BANNERS\e[0m"
    puts "\e[92m[+]\e[0m Organization : #{data['org'] || 'N/A'}"
    puts "\e[92m[+]\e[0m ISP / ASN    : #{data['isp']} (#{data['asn']})"
    puts "\e[92m[+]\e[0m Location     : #{data['city'] || 'Unknown'}, #{data['country_name'] || 'Unknown'}"
    puts "\e[92m[+]\e[0m OS Detected  : #{data['os'] || 'Unknown'}"
    puts "\e[92m[+]\e[0m Last Scanned : #{data['last_update']}"
    return nil unless data["data"]&.any?
    
    puts "\n\e[36m--- Active Service Fingerprints ---\e[0m"
    data["data"].each do |service|
      port = service["port"]
      proto = service["transport"]
      product = [service["product"], service["version"]].compact.join(" ")
      banner_snippet = service["data"].to_s.lines.first&.strip

      puts "\e[93m[Port #{port}/#{proto}]\e[0m #{product.empty? ? 'Generic Service' : product}"
      puts "  \e[90mBanner:\e[0m #{banner_snippet[0..90]}..." if banner_snippet && !banner_snippet.empty?
    end
  end
  def run_nmap_scan(ip, ports)
    unless system("nmap --version", out: File::NULL, err: File::NULL)
      puts "\n\e[31m[-]\e[0m Nmap binary not found on your system! Install Nmap to use this feature."
      return
    end
    if ports && ports.any?
      puts "\n\e[33m[*] Starting targeted Nmap Service Scan (-sV) on #{ip} for ports: #{ports.join(', ')}...\e[0m"
    else
      puts "\n\e[33m[*] No Shodan ports cached. Starting Fast Nmap Scan (-F -sV) on #{ip}...\e[0m"
    end
    Tempfile.create(["basedrecon_nmap", ".xml"]) do |xml_file|
      Nmap::Command.scan do |nmap|
        nmap.service_scan = true
        nmap.ports = ports
        nmap.fast = true 
        nmap.targets = ip
        nmap.xml = xml_file.path
      end
      parse_nmap_xml(xml_file.path)
    end
  rescue StandardError => error
    puts "\e[31m[-]\e[0m Nmap execution error: #{error.message}"
  end
  def parse_nmap_xml(xml_path)
    puts "\n\e[92m- [3/3] REAL-TIME NMAP SCAN RESULTS\e[0m"
    Nmap::XML.open(xml_path) do |xml|
      xml.each_host do |host|
        puts "\e[92m[+]\e[0m Host Status : #{host.status.state.upcase}"
        if host.ports.empty?
          puts "\e[33m[!]\e[0m No open ports responded during active scan."
          next
        end
        puts "\n\e[36mPORT\t\tSTATE\t\tSERVICE\t\tVERSION\e[0m"
        puts "\e[90m#{'-' * 65}\e[0m"
        host.each_port do |port|
          color = port.state == :open ? "\e[92m" : "\e[31m"
          srv_name = port.service&.name || "unknown"
          srv_ver = [port.service&.product, port.service&.version, port.service&.extra_info].compact.join(" ")
          puts "#{port.number}/#{port.protocol}\t\t#{color}#{port.state}\e[0m\t\t#{srv_name.ljust(10)}\t#{srv_ver}"
        end
      end
    end
  end
end