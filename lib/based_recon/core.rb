# frozen_string_literal: true
require "tty-prompt"

module BasedRecon
  class Core
    BANNER_PATH = File.expand_path("../../data/banner.txt", __dir__)
    OPTIONS = [
      {
        label: "1.  INDIVIDUAL & IDENTITY RECON   OSINT focused on people, emails, usernames, and phones",
        context: "individual",
        modules: [
          {
            label: "1.  USERNAME RECON           Searches for a username across 75+ social networks",
            class_name: "UsernameFinder",
            prompt: "target username"
          },
          {
            label: "2.  EMAIL FOOTPRINT          Checks data breaches, Gravatar, GitHub, and PGP keys",
            class_name: "EmailFootprint",
            prompt: "target email"
          },
          {
            label: "3.  PHONE LOOKUP             Extracts carrier, geolocation, and line type",
            class_name: "PhoneLookup",
            prompt: "phone number (e.g. +5511999999999)"
          },
          {
            label: "4.  WI-FI / BSSID TRACKER    Geolocates physical routers via MAC address (BSSID)",
            class_name: "BssidTracker",
            prompt: "target BSSID (e.g. 00:11:22:33:44:55)"
          }
        ]
      },
      {
        label: "2.  CORPORATE & INFRASTRUCTURE    OSINT focused on companies, domains, servers, and leaks",
        context: "corporate",
        modules: [
          {
            label: "1.  CNPJ CORPORATE (BR)      Retrieves partners (QSA), capital, and federal status",
            class_name: "CNPJRecon",
            prompt: "target CNPJ"
          },
          {
            label: "2.  DOMAIN & SUBDOMAINS      Maps WHOIS records, DNS entries, and subdomains",
            class_name: "DomainRecon",
            prompt: "target domain (e.g. company.com)"
          },
          {
            label: "3.  SHODAN HOST RECON        Enumerates open ports, services, CVEs and Nmap Fast-Full Scan",
            class_name: "ShodanHost",
            prompt: "target IP or host"
          },
          {
            label: "4.  IPGEOLOCATE              Get the exact geolocation of an IP address via the WHOIS API",
            class_name: "IPGeolocate",
            prompt: "target IP"
          },
          {
            label: "5.  WAYBACK SHADOW ARCHIVE   Hunts deleted files (.env, .pdf, .bak) in Archive.org",
            class_name: "WaybackRecon",
            prompt: "target domain"
          }
        ]
      },
      {
        label: "3.  METADATA & FILE FORENSICS     Extracts hidden EXIF and GPS data from local files",
        direct_module: {
          class_name: "Metadata",
          prompt: "file path"
        }
      },
      {
        label: "4.  API KEY MANAGER               Configure third-party API keys (Shodan, etc.)",
        direct_module: {
          class_name: "ApiKeyManager",
          prompt: nil
        }
      }
    ].freeze
    PROMPT = TTY::Prompt.new(
      active_color: :green,
      help_color: :bright_black,
      interrupt: :signal
    )
    def self.run_program
      loop do
        clear_screen
        display_banner

        begin
          choice = PROMPT.select("\e[0m Select a option:", cycle: true, per_page: 10) do |menu|
            OPTIONS.each { |options| menu.choice(options[:label], options) }
            menu.choice("0.  EXIT                          Exit from BasedRecon to your terminal", :exit)
          end
          if choice == :exit
            puts "\n\e[92m[*] Exiting BasedRecon...\e[0m"
            break
          elsif choice[:direct_module]
            execute_module(choice[:direct_module], "forensics")
          else
            open_submenu(choice)
          end
        rescue Interrupt
          puts ""
          break if PROMPT.yes?("\e[31m[-]\e[0m Keyboard Interrupt! Are you sure you want to exit?", default: false)
        end
      end
    end

    private 
    class << self 
      def open_submenu(category)
        loop do
          clear_screen
          display_banner
          prompt_title = "\n\e[4;92mbasedrecon\e[0m (\e[91m#{category[:context]}\e[0m)>"

          mod_choice = PROMPT.select(prompt_title, cycle: true, per_page: 10) do |menu|
            category[:modules].each { |mod| menu.choice(mod[:label], mod) }
            menu.choice("99. RETURN TO MAIN MENU", :back)
          end
          break if mod_choice == :back
          execute_module(mod_choice, category[:context])
        end
      end

      def execute_module(mod_config, context_name)
        class_ = Object.const_get(mod_config[:class_name])
        if mod_config[:prompt]
          ask_label = "\n\e[4;92mbasedrecon\e[0m (\e[91m#{context_name}\e[0m) [\e[96m#{mod_config[:prompt]}\e[0m]>"
          target = PROMPT.ask(ask_label) do |q|
            q.required(true, "\e[31m[!] Target cannot be empty!\e[0m")
            q.modify(:strip)
          end
          class_.new(target).run
        else
          class_.new.run
        end

        pause_screen
      end
      def clear_screen
        Gem.win_platform? ? system("cls") : system("clear")
      end
      def display_banner
        if File.exist?(BANNER_PATH)
          puts "\e[92m#{File.read(BANNER_PATH)}\e[0m"
        else
          puts "\e[31m[!] Banner file not found at: #{BANNER_PATH}\e[0m"
        end
      end
      def pause_screen
        puts "\033[90m-" * 50
        PROMPT.keypress("\e[90mPress [ENTER] to return...\e[0m", keys: [:return])
      end
    end 
  end
end