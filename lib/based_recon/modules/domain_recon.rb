require "resolv"
require "open-uri"
require "json"

class DomainRecon
  def initialize(target)
    @domain = target.to_s.strip.downcase.sub(%r{^https?://}, "").split("/").first
  end
  def run
    puts "\n\e[92m[*] Starting Domain Recon for: #{@domain}\e[0m"
    check_dns
    check_subdomains
  end

  private
  def check_dns
    puts "\n\e[4;37m[1/2] - DNS RECORDS\e[0m"

    Resolv::DNS.open(nameserver: ["1.1.1.1", "8.8.8.8"]) do |dns|
      dns.timeouts = 5
      ips = dns.getresources(@domain, Resolv::DNS::Resource::IN::A).map { |r| r.address.to_s }
      puts "\e[92m[+]\e[0m IPv4 (A)     : #{ips.join(', ')}" if ips.any?
      ns = dns.getresources(@domain, Resolv::DNS::Resource::IN::NS).map { |r| r.name.to_s }
      puts "\e[92m[+]\e[0m Name Servers : #{ns.join(', ')}" if ns.any?
      mx = dns.getresources(@domain, Resolv::DNS::Resource::IN::MX).map { |r| r.exchange.to_s }
      puts "\e[92m[+]\e[0m Mail (MX)    : #{mx.join(', ')}" if mx.any?
      begin
        txt = dns.getresources(@domain, Resolv::DNS::Resource::IN::TXT).map { |r| r.strings.join }
        txt.each { |t| puts "\e[92m[+]\e[0m TXT Record   : #{t}" }
      rescue StandardError
        puts "\e[33m[!]\e[0m TXT Record   : Query timed out (packet too large)"
      end
    end
  rescue StandardError => error
    puts "\e[31m[-]\e[0m DNS Error: #{error.message}"
  end

  def check_subdomains
    puts "\n\e[4;37m[2/2] - SUBDOMAINS\e[0m"
    subdomains = []
    begin
      url = "https://api.hackertarget.com/hostsearch/?q=#{@domain}"
      res = URI.open(url, "User-Agent" =>  "Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/129.0.0.0 Safari/537.36", read_timeout: 10).read
      
      unless res.include?("error") || res.include?("API count exceeded")
        ht_res.each_line do |line|
          host = line.split(",").first.to_s.strip.downcase
          subdomains << host if host.end_with?(@domain) && host != @domain
        end
      end
    rescue StandardError
    end

    begin
      crt_url = "https://crt.sh/?q=#{@domain}&output=json"
      crt_res = URI.open(crt_url, "User-Agent" => "Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/129.0.0.0 Safari/537.36", read_timeout: 15).read
      data = JSON.parse(crt_res)

      data.each do |entry|
        entry["name_value"].to_s.split("\n").each do |sub|
          clean_sub = sub.gsub("*.", "").strip.downcase
          subdomains << clean_sub if clean_sub.end_with?(@domain) && clean_sub != @domain
        end
      end
    rescue StandardError
    end

    subdomains.uniq!
    subdomains.sort!

    if subdomains.empty?
      puts "\e[33m[!]\e[0m No subdomains found."
    else
      subdomains.each { |subdomain| puts "\e[92m[+]\e[0m #{subdomain}" }
    end
  end
end