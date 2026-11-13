# frozen_string_literal: true

require "tty-prompt"

Dir.glob(File.join(__dir__, "modules", "**", "*.rb")).sort.each do |file|
  require file
end

module BasedRecon
  class Core
    DATA_DIR = File.expand_path("../../data", __dir__)
    DEFAULT_BANNER = File.join(DATA_DIR, "banner.txt")

    OPTIONS = [
      {
        label: "1.  INDIVIDUAL & IDENTITY OSINT    People, social profiles, emails, phones, and leaks",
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
            label: "3.  PHONE LOOKUP             Extracts carrier, burner risk, spam DBs, and deep dorks",
            class_name: "PhoneLookup",
            prompt: "phone number (e.g. +5511999999999)"
          },
          {
            label: "4.  GITHUB COMMIT LEAKER     Extracts real author names and hidden emails from push events",
            class_name: "GitCommitRecon",
            prompt: "target GitHub username"
          }
        ]
      },
      {
        label: "2.  CORPORATE & BRAND INTEL        Companies, partners (QSA), cloud tenants, and buckets",
        context: "corporate",
        modules: [
          {
            label: "1.  CNPJ CORPORATE (BR)      Retrieves partners (QSA), share capital, and federal status",
            class_name: "CNPJRecon",
            prompt: "target CNPJ"
          },
          {
            label: "2.  CORPORATE IDENTITY       Maps official RDAP owner and DMARC policy",
            class_name: "CorporateIdentity",
            prompt: "target company domain (e.g. company.com)"
          },
          {
            label: "3.  CLOUD BUCKET HUNTER      Enumerates public & protected AWS S3 and Google Cloud buckets",
            class_name: "CloudBucketRecon",
            prompt: "company keyword or domain (e.g. nubank)"
          },
          {
            label: "4.  WAYBACK SHADOW ARCHIVE   Hunts deleted PDFs, spreadsheets, and configs in Archive.org",
            class_name: "WaybackRecon",
            prompt: "target domain (e.g. company.com)"
          },
          {
            label: "5.  MASSIVE COMPLETE RECON   [\033[4;33mAUTO\033[0m] Full OSINT pipeline + Live Local HTML Report Server",
            class_name: "MassiveRecon",
            prompt: "target domain (e.g. company.com)"
          }
        ]
      },
      {
        label: "3.  NETWORK & INFRASTRUCTURE       IPs, DNS, subdomains, ports, CVEs, WAF, and BSSIDs",
        context: "network",
        modules: [
          {
            label: "1.  DOMAIN & SUBDOMAINS      Maps DNS records (A, MX, NS, SPF/TXT) and subdomains",
            class_name: "DomainRecon",
            prompt: "target domain (e.g. company.com)"
          },
          {
            label: "2.  SHODAN HOST RECON        Enumerates open ports, services, CVEs, and Nmap Active Scan",
            class_name: "ShodanHost",
            prompt: "target IP or host"
          },
          {
            label: "3.  WEB & SSL INSPECTOR      [\033[92mACTIVE\033[0m] Live TLS SANs, WAF/CDN detection, and OWASP headers",
            class_name: "ActiveWebInspector",
            prompt: "target domain or host"
          },
          {
            label: "4.  IP GEOLOCATION & ASN     Extracts physical coordinates, ISP, and BGP ASN details",
            class_name: "IPGeolocate",
            prompt: "target IP"
          },
          {
            label: "5.  WI-FI / BSSID TRACKER    Geolocates physical wireless routers via MAC address (BSSID)",
            class_name: "BssidTracker",
            prompt: "target BSSID (e.g. 00:11:22:33:44:55)"
          },
          {
            label: "6.  FAST WEB VULN SCANNER    [\033[92mACTIVE\033[0m] Fast and Basic CVE Lookup, CORS & Critical Files exposure  ",
            class_name: "VulnSpider",
            prompt: "target URL (e.g. https://example.com)"
          }
        ]
      },
      {
        label: "4.  METADATA & FILE FORENSICS      Extracts hidden EXIF, author, and GPS data from files",
        context: "metadata",
        direct_module: {
          class_name: "Metadata",
          prompt: "local file path"
        }
      },
      {
        label: "5.  API KEY MANAGER                Configure optional third-party API keys (Shodan)",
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
        display_banner("main")

        begin
          choice = PROMPT.select("\e[0m Select an option:", cycle: true, per_page: 10) do |menu|
            OPTIONS.each { |options| menu.choice(options[:label], options) }
            menu.choice("0.  EXIT                           Exit from BasedRecon to your terminal", :exit)
          end

          if choice == :exit
            puts "\n\e[92m[*] Exiting BasedRecon...\e[0m"
            break
          elsif choice[:direct_module]
            ctx = choice[:context] || "utils"
            clear_screen
            display_banner(ctx)
            execute_module(choice[:direct_module], ctx)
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
          display_banner(category[:context])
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

      def display_banner(context = "main")
        custom_banner = File.join(DATA_DIR, "#{context}.txt")
        banner_file = File.exist?(custom_banner) ? custom_banner : DEFAULT_BANNER
        color = "\e[92m"

        if File.exist?(banner_file)
          puts "#{color}#{File.read(banner_file)}\e[0m"
        else
          puts "\e[31m[!] Banner file not found at: #{banner_file}\e[0m"
        end
      end

      def pause_screen
        puts "\e[90m#{'-' * 50}\e[0m"
        PROMPT.keypress("\e[90mPress [ENTER] to return...\e[0m", keys: [:return])
      end
    end
  end
end