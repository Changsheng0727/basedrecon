# frozen_string_literal: true

require "resolv"
require "open-uri"
require "json"
require "cgi"

class DomainRecon
  HOST_RE = /\A(?:[a-z0-9](?:[a-z0-9-]{0,61}[a-z0-9])?\.)+[a-z]{2,63}\z/
  USER_AGENT = "Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 " \
               "(KHTML, like Gecko) Chrome/129.0.0.0 Safari/537.36"

  SOURCES = {
    "crt.sh"       => :fetch_crtsh,
    "hackertarget" => :fetch_hackertarget
  }.freeze

  def initialize(target)
    @domain = normalize(target)
  end

  def run
    unless @domain
      puts "\n\e[31m[-]\e[0m Invalid domain. Use a hostname like company.com"
      return
    end

    puts "\n\e[92m[*] Starting Domain Recon for: #{@domain}\e[0m"
    check_dns
    check_subdomains
  end

  private
  def normalize(target)
    raw  = target.to_s.strip.downcase.sub(%r{\A[a-z][a-z0-9+.\-]*://}, "")
    host = raw.split(%r{[/?#\\]}).first.to_s.sub(/\A.*@/, "").sub(/:\d+\z/, "").chomp(".")
    host.match?(HOST_RE) ? host : nil
  end

  def term_safe(text)
    text.to_s.gsub(/[[:cntrl:]&&[^\t]]/, "").strip
  end

  def check_dns
    puts "\n\e[4;37m[1/2] - DNS RECORDS\e[0m"

    Resolv::DNS.open(nameserver: %w[1.1.1.1 8.8.8.8]) do |dns|
      dns.timeouts = 5

      ips = dns.getresources(@domain, Resolv::DNS::Resource::IN::A).map { |r| r.address.to_s }
      puts "\e[92m[+]\e[0m IPv4 (A)     : #{ips.join(', ')}" if ips.any?

      ns = dns.getresources(@domain, Resolv::DNS::Resource::IN::NS).map { |r| r.name.to_s }
      puts "\e[92m[+]\e[0m Name Servers : #{ns.join(', ')}" if ns.any?

      mx = dns.getresources(@domain, Resolv::DNS::Resource::IN::MX).sort_by(&:preference)
      if mx.any?
        if mx.all? { |r| r.exchange.to_s.empty? }
          puts "\e[92m[+]\e[0m Mail (MX)    : Null MX (domain declares it does not accept mail)"
        else
          list = mx.map { |r| "#{r.exchange} (#{r.preference})" }
          puts "\e[92m[+]\e[0m Mail (MX)    : #{list.join(', ')}"
        end
      end

      begin
        dns.getresources(@domain, Resolv::DNS::Resource::IN::TXT).each do |record|
          puts "\e[92m[+]\e[0m TXT Record   : #{term_safe(record.strings.join)}"
        end
      rescue StandardError => error
        puts "\e[33m[!]\e[0m TXT Record   : Query failed (#{error.class})"
      end
    end
  rescue StandardError => error
    puts "\e[31m[-]\e[0m DNS Error: #{error.message}"
  end

  def check_subdomains
    puts "\n\e[4;37m[2/2] - SUBDOMAINS\e[0m"
    raw_hosts = []
    errors    = []

    SOURCES.each do |name, fetcher|
      begin
        raw_hosts.concat(send(fetcher))
      rescue StandardError => error
        errors << "#{name}: #{error.class}"
      end
    end

    subdomains = clean_hosts(raw_hosts)

    if subdomains.empty?
      if errors.size == SOURCES.size
        puts "\e[31m[-]\e[0m All sources failed (#{errors.join('; ')}). This is NOT proof of zero subdomains."
      elsif errors.any?
        puts "\e[33m[!]\e[0m No subdomains found, but some sources failed (#{errors.join('; ')})."
      else
        puts "\e[33m[!]\e[0m No subdomains found (all sources responded)."
      end
    else
      subdomains.each { |subdomain| puts "\e[92m[+]\e[0m #{subdomain}" }
      puts "\e[90m[*] Partial result, failed sources: #{errors.join('; ')}\e[0m" if errors.any?
    end
  end

  def clean_hosts(hosts)
    hosts.map { |host| host.to_s.strip.downcase.delete_prefix("*.") }
         .select { |host| host.end_with?(".#{@domain}") && host.match?(HOST_RE) }
         .uniq
         .sort
  end

  def fetch_crtsh
    url  = "https://crt.sh/?q=%25.#{CGI.escape(@domain)}&output=json"
    body = URI.open(url, "User-Agent" => USER_AGENT, open_timeout: 10, read_timeout: 25).read
    JSON.parse(body).flat_map { |entry| entry["name_value"].to_s.split("\n") }
  end

  def fetch_hackertarget
    url  = "https://api.hackertarget.com/hostsearch/?q=#{CGI.escape(@domain)}"
    body = URI.open(url, "User-Agent" => USER_AGENT, open_timeout: 10, read_timeout: 10).read
    raise "rate limit or API error" if body.start_with?("error", "API count")

    body.each_line.map { |line| line.split(",").first.to_s }
  end
end