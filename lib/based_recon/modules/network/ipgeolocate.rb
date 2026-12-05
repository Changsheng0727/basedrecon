require "open-uri"
require "json"
require "resolv"
require "tty-prompt"

class IPGeolocate
  USER_AGENTS = [
    "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/155.0.0.0 Safari/537.36 Edg/155.0.0.0",
    "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/120.0.0.0 Safari/537.36",
    "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/26.5 Safari/605.1.15",
    "Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/129.0.0.0 Safari/537.36",
    "Mozilla/5.0 (Linux; Android 10; K) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/155.0.0.0 Safari/537.36"
  ].freeze

  IGNORED_KEYS = %w[success is_eu continent_code region_code borders calling_code capital postal readme].freeze

  def initialize(target)
    @target = target.to_s.strip.gsub(%r{^https?://}, "").split("/").first
    @prompt = TTY::Prompt.new(active_color: :green, interrupt: :signal)
  end

  def run
    ip = resolve_ip(@target)
    return unless ip

    req = fetch_json("https://ipwho.is/#{ip}")
    return unless req
    puts "\n\e[4;37m- IP GEOLOCATION & ASN RECON\e[0m\n\n"
    if req["success"]
      req.each do |key, value|
        next if value.is_a?(Hash) || value.to_s.empty? || IGNORED_KEYS.include?(key)
        sleep(0.02)
        puts "\e[92m[+]\e[0m \e[37m#{key.tr('_', ' ').capitalize.ljust(18)}:\e[0m #{value}"
      end
      if req["connection"].is_a?(Hash)
        req["connection"].each do |key, value|
          next if value.to_s.empty?
          sleep(0.02)
          puts "\e[92m[+]\e[0m \e[37m#{key.capitalize.ljust(18)}:\e[0m #{value}"
        end
      end

      puts "\e[90m#{'-' * 55}\e[0m"
      url = "https://www.google.com/maps?q=#{req['latitude']},#{req['longitude']}"
      
      puts "\e[34m[*]\e[0m \e[37mGoogle Maps URL   :\e[0m \e[4;96m#{url}\e[0m"
      if $stdout == STDOUT && @prompt.yes?("\n\e[93m[?]\e[0m Open location in browser now?", default: false)
        open_in_browser(url)
      end
    else
      puts "\e[31m[-]\e[0m IP '#{@target}' is invalid or private! (#{req['message']})"
    end
  end

  private
  def open_in_browser(url)
    if Gem.win_platform?
      system("cmd", "/c", "start", "", url)
    elsif RbConfig::CONFIG["host_os"] =~ /darwin/
      system("open", url)
    else
      system("xdg-open", url)
    end
  end

  def resolve_ip(host)
    return host if host.match?(/\A(\d{1,3}\.){3}\d{1,3}\z/)
    Resolv.getaddress(host)
  rescue Resolv::ResolvError
    puts "\n\e[31m[-]\e[0m Could not resolve domain '#{host}' to an IP."
    return nil
  end

  def fetch_json(url)
    response = URI.open(url, "User-Agent" => USER_AGENTS.sample, read_timeout: 5).read
    JSON.parse(response)
  rescue StandardError => e
    puts "\n\e[31m[-]\e[0m Connection error: #{e.message}"
    return nil
  end
end