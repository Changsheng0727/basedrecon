require "net/http"
require "uri"
require "openssl"
require "json"

class VulnSpider
  SNIPER_PROBES = [
    { path: "/.env",                    name: "Environment File (.env)",       match: /DB_|APP_|SECRET|KEY|PASSWORD/i, severity: "CRITICAL" },
    { path: "/.git/HEAD",               name: "Exposed Git Repository",        match: /ref:\s+refs\/heads\//i,         severity: "CRITICAL" },
    { path: "/wp-config.php.bak",       name: "WordPress Config Backup",       match: /DB_NAME|DB_PASSWORD/i,          severity: "CRITICAL" },
    { path: "/docker-compose.yml",      name: "Docker Compose Config",         match: /version:|services:/i,           severity: "HIGH" },
    { path: "/phpinfo.php",             name: "PHP Info Disclosure",           match: /phpinfo\(\)|PHP Version/i,      severity: "HIGH" },
    { path: "/actuator/env",            name: "Spring Boot Actuator Env",      match: /propertySources|systemProperties/i, severity: "HIGH" },
    { path: "/wp-json/wp/v2/users",     name: "WP User Enumeration API",       match: /\["id":|"slug":/i,              severity: "MEDIUM" },
    { path: "/swagger.json",            name: "Swagger API Documentation",     match: /"swagger":|"openapi":/i,        severity: "MEDIUM" },
    { path: "/.well-known/security.txt",name: "Security Policy Disclosure",    match: /Contact:/i,                     severity: "INFO" },
    { path: "/server-status",           name: "Apache Server Status",          match: /Apache Server Status/i,         severity: "MEDIUM" },
    { path: "/backup.sql",              name: "Database Dump (backup.sql)",    match: /CREATE TABLE|INSERT INTO/i,     severity: "CRITICAL" }
  ].freeze

  def initialize(target)
    clean = target.to_s.strip.downcase.sub(%r{^https?://}, "").split("/").first
    @host = clean
    @base_url = "https://#{clean}"
  end

  def run
    puts "\n\e[4;34m[RAPID VULN MODE]\033[0m Launching targeted exposure & CVE checks on #{@host}...\e[0m"

    check_server_cves
    run_exposure_probes
    check_cors_misconfig
  end

  private
  def check_server_cves
    puts "\n\e[4;37m[1/3] - SOFTWARE FINGERPRINT & CVE LOOKUP\e[0m"
    res = http_get("/")
    return puts "\e[31m[-]\e[0m Host unreachable over HTTPS." unless res

    server = res["server"].to_s.strip
    powered = res["x-powered-by"].to_s.strip

    puts "\e[92m[+]\e[0m Server Header   : #{server.empty? ? 'Hidden' : server}"
    puts "\e[92m[+]\e[0m X-Powered-By    : #{powered.empty? ? 'Hidden' : powered}"

    [server, powered].each do |banner|
      next unless banner =~ %r{([a-zA-Z\-]+)/(\d+\.\d+(?:\.\d+)?)}

      product = Regexp.last_match(1).downcase
      version = Regexp.last_match(2)
      puts "\e[93m[*]\e[0m Detected Version: \e[96m#{product} #{version}\e[0m -> Querying CVE database..."
      query_cves(product, version)
    end
  end

  def query_cves(product, version)
    uri = URI.parse("https://cve.circl.lu/api/search/#{product}/#{version}")
    res = Net::HTTP.get_response(uri)
    return unless res.code == "200"

    data = JSON.parse(res.body)
    results = data.is_a?(Hash) ? Array(data["results"]) : Array(data)

    if results.empty?
      puts "    \e[92m-> No direct CVEs listed in CIRCL feed for #{product} #{version}.\e[0m"
    else
      results.first(5).each do |cve|
        id = cve["id"] || cve["cveMetadata"]&.dig("cveId")
        puts "    \e[91m[!] #{id}\e[0m" if id
      end
    end
  rescue StandardError
    puts "    \e[90m-> Passive CVE lookup skipped (timeout).\e[0m"
  end

  def run_exposure_probes
    puts "\n\e[4;37m[2/3] - CRITICAL FILE & ENDPOINT EXPOSURE\e[0m"
    i = 0
    mutex = Mutex.new
    threads = SNIPER_PROBES.map do |probe|
      Thread.new do
        res = http_get(probe[:path])
        next unless res && res.code == "200" && res.body.to_s.match?(probe[:match])

        mutex.synchronize do
          i = i + 1
          color = probe[:severity] == "CRITICAL" ? "\e[91m" : "\e[93m"
          puts "#{color}[!] [#{probe[:severity]}] #{probe[:name].ljust(28)}:\e[0m #{@base_url}#{probe[:path]}"
        end
      end
    end

    threads.each(&:join)
    puts "\e[92m[+]\e[0m Clean surface: No exposed .env, .git, or backup files found." if i.zero?
  end

  def check_cors_misconfig
    puts "\n\e[4;37m[3/3] - CORS MISCONFIGURATION CHECK\e[0m"
    evil_origin = "https://evil-attacker.com"
    res = http_get("/", { "Origin" => evil_origin })
    return unless res

    action = res["access-control-allow-origin"]
    acac = res["access-control-allow-credentials"]

    if action == evil_origin && acac == "true"
      puts "\e[91m[!] CRITICAL CORS VULN :\e[0m Server reflects arbitrary Origin with Credentials=true!"
    elsif action == "*"
      puts "\e[93m[!] PERMISSIVE CORS    :\e[0m Access-Control-Allow-Origin is set to wildcard (*)"
    else
      puts "\e[92m[+]\e[0m CORS Policy     : Secure (No arbitrary origin reflection)"
    end
  end

  def http_get(path, extra_headers = {})
    uri = URI.parse("#{@base_url}#{path}")
    Net::HTTP.start(uri.host, uri.port, use_ssl: true, verify_mode: OpenSSL::SSL::VERIFY_NONE, open_timeout: 5, read_timeout: 5) do |http|
      headers = { "User-Agent" => "Mozilla/5.0 (Windows NT 10.0; Win64; x64) Chrome/129.0.0.0 Safari/537.36" }.merge(extra_headers)
      http.request(Net::HTTP::Get.new(uri.request_uri, headers))
    end
  rescue StandardError
   return nil
  end
end