require "tty-prompt"
require "json"
require "open-uri"

class ApiKeyManager
  CONFIG_PATH = File.expand_path("../../../.api_keys.json", __dir__)

  def initialize
    @prompt = TTY::Prompt.new(active_color: :green, interrupt: :signal)
  end

  def run
    loop do
      puts "\n\e[92m-- API KEY MANAGER \e[0m"
      keys = self.class.load_keys

      shodan_status = keys["shodan"] ? "\e[92mConfigured (****#{keys['shodan'][-4..]})\e[0m" : "\e[31mNot Set\e[0m"

      choice = @prompt.select("\nSelect a service to configure:") do |menu|
        menu.choice("1. Shodan API Key   [Status: #{shodan_status}]", :shodan)
        menu.choice("2. Clear All Saved Keys", :clear)
        menu.choice("99. Return", :back)
      end

      case choice
      when :shodan
        configure_shodan(keys)
      when :clear
        clear_keys
      when :back
        break
      end
    end
  end
  def self.get_key(service)
    load_keys[service.to_s]
  end
  def self.load_keys
    return {} unless File.exist?(CONFIG_PATH)

    JSON.parse(File.read(CONFIG_PATH))
  rescue JSON::ParserError
    return {}
  end
  private

  def configure_shodan(keys)
    api_key = @prompt.mask("\n\e[92m[+]\e[0m Enter your Shodan API Key:") do |q|
      q.required(true, "\e[31m[!] API Key cannot be empty!\e[0m")
      q.modify(:strip)
    end

    puts "\n\e[33m[*] Validating key with Shodan servers...\e[0m"

    if valid_shodan_key?(api_key)
      keys["shodan"] = api_key
      save_keys(keys)
      puts "\e[92m[+] Shodan API Key successfully validated and saved!\e[0m"
    else
      puts "\e[31m[-] Invalid Shodan API Key! Changes were not saved.\e[0m"
    end
  end
  def valid_shodan_key?(key)
    url = "https://api.shodan.io/api-info?key=#{key}"
    response = URI.open(url, read_timeout: 5).read
    data = JSON.parse(response)
    true
  rescue OpenURI::HTTPError => error
    puts "\e[31m[-]\e[0m HTTP Error: #{error.message} (Check if your key is correct...)"
    false
  rescue StandardError => error
    puts "\e[31m[-]\e[0m Oops... Connection error: #{error.message}"
    false
  end
  def save_keys(keys)
    File.write(CONFIG_PATH, JSON.pretty_generate(keys))
    File.chmod(0o600, CONFIG_PATH) unless Gem.win_platform?
  end
  def clear_keys
    if File.exist?(CONFIG_PATH) && @prompt.yes?("\e[31m[?]\e[0m Delete all saved API keys?...", default: false)
      File.delete(CONFIG_PATH)
      puts "\e[92m[+] All API keys removed.\e[0m"
    end
  end
end