# frozen_string_literal: true

require "net/http"
require "open-uri"
require "uri"

class WebInspector
  WAF_SIGNATURES = {
    "Cloudflare"  => { headers: ["cf-ray", "cf-cache-status"], server: /cloudflare/i, cookies: ["__cf_bm", "cf_clearance"] },
    "AWS WAF"     => { headers: ["x-amzn-requestid", "x-amz-cf-id"], server: /awselb|cloudfront/i, cookies: ["aws-waf-token"] },
    "Akamai"      => { headers: ["x-akamai-transformed", "akamai-grn"], server: /akamaighost/i, cookies: ["ak_bmsc"] },
    "Imperva"     => { headers: ["x-iinfo", "x-cdn"], server: /incapsula/i, cookies: ["incap_ses", "visid_incap"] },
    "Sucuri"      => { headers: ["x-sucuri-id", "x-sucuri-cache"], server: /sucuri/i, cookies: [] },
    "ModSecurity" => { headers: [], server: /mod_security|noyb/i, cookies: [] }
  }.freeze

  USER_AGENTS = [
    "Mozilla/5.0 (X11; Linux x86_64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/124.0.0.0 Safari/537.36",
    "Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/154.0.0.0 Safari/537.36 Edg/154.0.0.0",
    "Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/124.0 Safari/537.36",
    "Mozilla/5.0 (Linux; Android 10; K) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/151.0.0.0 Mobile Safari/537.36",
    "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/155.0.0.0 Safari/537.36 Edg/155.0.0.0",
    "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/120.0.0.0 Safari/537.36",
    "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/26.5 Safari/605.1.15",
    "Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/129.0.0.0 Safari/537.36"
  ].freeze

  def initialize(target)
    clean = target.to_s.strip.downcase.sub(%r{\Ahttps?://}, "").split("/").first
    @host = clean
    @base_url = "https://#{clean}"
  end

  def run
    return puts("\e[31m[-]\e[0m Invalid target host.") if @host.nil? || @host.empty?

    puts "\n\e[94m[*]\e[0m Inspecting #{@base_url}...\n\n"
    puts "\e[4;37m[1/3] WAF Detection\e[0m"
    puts waf_detect 
    puts ""
    puts "\e[4;37m[2/3] CMS Detection\e[0m"
    cms_detection 
    puts ""
    puts "\e[4;37m[3/3] OWASP Headers\e[0m"
    owasp_headers
  end

  private

  def fetch_req(uri = URI.parse(@base_url))
    http = Net::HTTP.new(uri.host, uri.port)
    http.use_ssl = (uri.scheme == "https")
    http.open_timeout = 5
    http.read_timeout = 5

    request = Net::HTTP::Get.new(uri.request_uri)
    request["User-Agent"] = USER_AGENTS.sample
    http.request(request)
  end

  def cms_detection
    puts "\e[94m[*]\e[0m Detecting CMS for #{@base_url}:"
    body = URI.open(@base_url, "User-Agent" => USER_AGENTS.sample, open_timeout: 5, read_timeout: 5).read

    if body =~ /generator["']\s+content=["']WordPress|\/wp-content\/|\/wp-includes\//i
      puts "\e[92m[+]\e[0m #{@base_url} : \e[41;97mWordPress\e[0m"
    elsif body =~ /generator["']\s+content=["']Joomla|\/media\/jui\/|\/components\/com_/i
      puts "\e[92m[+]\e[0m #{@base_url} : \e[41;97mJoomla\e[0m"
    elsif body =~ /generator["']\s+content=["']Drupal|\/sites\/default\/files\/|Drupal\.settings/i
      puts "\e[92m[+]\e[0m #{@base_url} : \e[41;97mDrupal\e[0m"
    elsif body =~ /generator["']\s+content=["']vBulletin|vbulletin_css/i
      puts "\e[92m[+]\e[0m #{@base_url} : \e[41;97mvBulletin\e[0m"
    elsif body =~ /generator["']\s+content=["']TYPO3|\/typo3conf\/|\/typo3temp\//i
      puts "\e[92m[+]\e[0m #{@base_url} : \e[41;97mTYPO3\e[0m"
    else
      puts "\e[91m[-]\e[0m Unknown CMS."
    end
  rescue StandardError => error
    puts "\e[91m[-]\e[0m Error detecting CMS: #{error.message}"
  end

  def owasp_headers
    res = URI.open(@base_url, "User-Agent" => USER_AGENTS.sample, open_timeout: 5, read_timeout: 5)
    headers = res.meta

    security_headers = {
      "Strict-Transport-Security" => "strict-transport-security",
      "Content-Security-Policy"   => "content-security-policy",
      "X-Frame-Options"           => "x-frame-options",
      "X-Content-Type-Options"    => "x-content-type-options",
      "Referrer-Policy"           => "referrer-policy",
      "Permissions-Policy"        => "permissions-policy"
    }

    puts "\e[94m[*]\e[0m Checking OWASP Security Headers for #{@base_url}:"

    security_headers.each do |display_name, header_key|
      if headers.key?(header_key)
        puts "\e[92m[+]\e[0m #{display_name} : \e[92m#{headers[header_key]}\e[0m"
      else
        puts "\e[91m[-]\e[0m #{display_name} : \e[41;97mMissing\e[0m"
      end
    end

    %w[server x-powered-by x-aspnet-version].each do |leak_key|
      if headers.key?(leak_key)
        puts "\e[93m[!]\e[0m Info Leak (#{leak_key}) : \e[43;30m#{headers[leak_key]}\e[0m"
      end
    end
  rescue StandardError => error
    puts "\e[91m[-]\e[0m Error checking headers: #{error.message}"
  end

  def waf_detect
    base_uri = URI.parse(@base_url)
    normal_res = fetch_req(base_uri)

    headers = normal_res.each_header.to_h
    cookies = Array(normal_res.get_fields("set-cookie")).join("; ")
    server  = headers["server"].to_s

    WAF_SIGNATURES.each do |waf_name, sig|
      header_match = sig[:headers].any? { |h| headers.key?(h) }
      server_match = sig[:server] && server.match?(sig[:server])
      cookie_match = sig[:cookies].any? { |c| cookies.include?(c) }

      return "\e[92m[+]\e[0m WAF detected (passive): #{waf_name}" if header_match || server_match || cookie_match
    end

    probe_uri = base_uri.dup
    probe_uri.query = [probe_uri.query, "test=<script>alert(1)</script>&id=1' OR 1=1--"].compact.join("&")
    probe_res = fetch_req(probe_uri)

    if normal_res.code != probe_res.code && %w[403 406 429 501].include?(probe_res.code)
      return "\e[94m[*]\e[0m Generic WAF detected by behavior (HTTP #{normal_res.code} -> #{probe_res.code})"
    end

    "\e[91m[-]\e[0m No known WAF detected."
  rescue StandardError => error
    "Detection error: #{error.message}"
  end
end