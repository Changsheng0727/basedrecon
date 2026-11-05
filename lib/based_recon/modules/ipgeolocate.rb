# frozen_string_literal: true

require "open-uri"
require "json"
require "resolv"

class IPGeolocate
  USER_AGENTS = [
    "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/155.0.0.0 Safari/537.36 Edg/155.0.0.0",
    "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/120.0.0.0 Safari/537.36",
    "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/26.5 Safari/605.1.15",
    "Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/129.0.0.0 Safari/537.36",
    "Mozilla/5.0 (Linux; Android 10; K) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/155.0.0.0 Safari/537.36"
  ].freeze

  def initialize(target)
    @target = target.to_s.strip.gsub(%r{^https?://}, "").split("/").first
  end

  def run
    ip = resolve_ip(@target)
    return unless ip
    req = fetch_json("https://ipwho.is/#{ip}")
    return unless req
    puts "\n\e[4;37m- IP GEOLOCATION & ASN RECON\e[0m\n\n"
    if req["success"]
      req.each do |key, value|
        next if value.is_a?(Hash) || value.to_s.empty?

        sleep(0.03)
        puts "\e[92m[+]\e[0m \e[37m#{key.gsub("_", " ").capitalize.ljust(18)}:\e[0m #{value}"
      end
      if req["connection"].is_a?(Hash)
        req["connection"].each do |key, value|
          next if value.to_s.empty?
          sleep(0.03)
          puts "\e[92m[+]\e[0m \e[37m#{key.capitalize.ljust(18)}:\e[0m #{v}"
        end
      end
      puts "\e[90m#{'-' * 55}\e[0m"
      puts "\e[31m[!]\e[0m Google Maps : https://www.google.com/maps?q=#{req['latitude']},#{req['longitude']}"
    else
      puts "\e[31m[-]\e[0m IP '#{@target}' is invalid or private! (#{req['message']})"
    end
  end

  private
  def resolve_ip(host)
    return host if host.match?(/\A(\d{1,3}\.){3}\d{1,3}\z/)
    Resolv.getaddress(host)
  rescue Resolv::ResolvError
    puts "\n\e[31m[-]\e[0m Could not resolve domain '#{host}' to an IP."
    nil
  end
  def fetch_json(url)
    response = URI.open(url, "User-Agent" => USER_AGENTS.sample, read_timeout: 5).read
    JSON.parse(response)
  rescue StandardError => e
    puts "\n\e[31m[-]\e[0m Connection error: #{e.message}"
    nil
  end
end