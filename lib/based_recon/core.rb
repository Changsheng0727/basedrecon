# frozen_string_literal: true

require "tty-prompt"
require "socket"

Dir.glob(File.join(__dir__, "modules", "**", "*.rb")).sort.each do |file|
  require file
end

module BasedRecon
  class Core
    GREENS = [ 34, 40, 46, 46, 46, 46, 46,
               120, 157, 157, 46, 40, 34, 40, 46, 46, 46,  
               120, 157, 157, 46 ].freeze
    DATA_DIR = File.expand_path("../../data", __dir__)
    DEFAULT_BANNER = File.join(DATA_DIR, "banner.txt")
    MIN_BOX_WIDTH = 90

    OPTIONS = [
      {
        title: "Individual & Identity OSINT",
        desc: "People, social profiles, emails, phones, and leaks",
        context: "individual",
        modules: [
          {
            title: "Username Recon",
            desc: "Searches for a username across 70+ main social networks",
            class_name: "UsernameFinder",
            prompt: "target username"
          },
          {
            title: "Email Footprint",
            desc: "Checks data breaches, Gravatar, GitHub, and PGP keys",
            class_name: "EmailFootprint",
            prompt: "target email"
          },
          {
            title: "Phone Lookup",
            desc: "Extracts carrier, burner risk, spam DBs, and deep dorks",
            class_name: "PhoneLookup",
            prompt: "phone number (e.g. +5511999999999)"
          },
          {
            title: "GitHub Leaker",
            desc: "Extracts real author names and hidden emails from push events",
            class_name: "Github",
            prompt: "target GitHub username"
          }
        ]
      },
      {
        title: "Corporate & Brand Intel",
        desc: "Companies, partners (QSA), cloud tenants, and buckets",
        context: "corporate",
        modules: [
          {
            title: "CNPJ Corporate (BR)",
            desc: "Retrieves partners (QSA), share capital, and federal status",
            class_name: "CNPJRecon",
            prompt: "target CNPJ"
          },
          {
            title: "Corporate Identity",
            desc: "Maps official RDAP owner and DMARC policy",
            class_name: "CorporateIdentity",
            prompt: "target company domain (e.g. company.com)"
          },
          {
            title: "Admin Panel Search on Website",
            desc: "Search for admin pages using two wordlists (quick and complete)",
            class_name: "AdminFinder",
            prompt: "URL Target (e.g https://example.com)"
          },
          {
            title: "ORG Dorks Generator",
            desc: "Interactive TTY selector for organization search dorks (docs, configs, logins, subdomains)",
            class_name: "DorksTemplates",
            prompt: "target domain (e.g. company.com)"
          },
          {
            title: "CMS & WAF Technology Inspector",
            desc: "[\e[92mACTIVE\e[0m\e[37m] CMS & WAF/CDN detection, and OWASP headers",
            class_name: "WebInspector",
            prompt: "target URL"
          },
          {
            title: "Massive Complete Recon",
            desc: "[\e[4;33mAUTO\e[0m\e[37m] Full OSINT pipeline + Live Local HTML Report Server",
            class_name: "MassiveRecon",
            prompt: "target domain (e.g. company.com)"
          }
        ]
      },
      {
        title: "Network & Infrastructure",
        desc: "IPs, DNS, subdomains, ports, CVEs, WAF, and BSSIDs",
        context: "network",
        modules: [
          {
            title: "Domain & Subdomains",
            desc: "Maps DNS records (A, MX, NS, SPF/TXT) and subdomains",
            class_name: "DomainRecon",
            prompt: "target domain (e.g. company.com)"
          },
          {
            title: "Shodan Host Recon",
            desc: "Enumerates open ports, services, CVEs, and Nmap Active Scan",
            class_name: "ShodanHost",
            prompt: "target IP or host"
          },
          {
            title: "IP Geolocation & ASN",
            desc: "Extracts physical coordinates, ISP, and BGP ASN details",
            class_name: "IPGeolocate",
            prompt: "target IP"
          },
          {
            title: "BSSID / MAC Inspector",
            desc: "Identifies hardware vendor (OUI) and MAC address properties from a BSSID",
            class_name: "BssidTracker",
            prompt: "target BSSID (e.g. 00:11:22:33:44:55)"
          },
          {
            title: "Fast Web Vuln Scanner",
            desc: "[\e[92mACTIVE\e[0m\e[37m] Fast CVE Lookup, CORS & Critical Files exposure",
            class_name: "VulnSpider",
            prompt: "target URL (e.g. https://example.com)"
          }
        ]
      },
      {
        title: "Metadata & File Forensics",
        desc: "Extracts hidden EXIF, author, and GPS data from files",
        context: "metadata",
        direct_module: {
          class_name: "Metadata",
          prompt: "local file path"
        }
      },
      {
        title: "API Key Manager",
        desc: "Configure optional third-party API keys (Shodan)",
        context: "utils",
        direct_module: {
          class_name: "ApiKeyManager",
          prompt: nil
        }
      } ].freeze

    PROMPT = TTY::Prompt.new(
      active_color: :green,
      help_color: :bright_black,
      interrupt: :signal
    )

    def self.run_program
      loop do
        clear_screen
        display_banner("main")
        display_hud("Modular OSINT Framework v1.0.0-dev")
        puts ""
        render_menu_box("MAIN MENU // BASEDRECON", OPTIONS, exit_key: "0", exit_title: "Exit", exit_desc: "Exit from BasedRecon to your terminal")

        begin
          input = ask_option("main")
          if %w[console --c -c --console].include?(input)
            Console.start
          elsif input == "0"
            puts "\n\e[92m[*] Exiting BasedRecon...\e[0m"
            break
          end

          index = input.to_i - 1
          choice = (input.match?(/\A\d+\z/) && index >= 0) ? OPTIONS[index] : nil

          unless choice
            puts "\e[31m[-] Invalid option '#{input}'.\e[0m"
            sleep 0.8
            next
          end

          if choice[:direct_module]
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
          display_hud("Module Category: #{category[:context].upcase}")
          puts ""
          render_menu_box(
            "#{category[:title].upcase} // BASEDRECON",
            category[:modules],
            exit_key: "0",
            exit_title: "Back",
            exit_desc: "Return to main menu"
          )

          input = ask_option(category[:context])
          break if %w[0 99 back].include?(input.downcase)

          index = input.to_i - 1
          mod_choice = (input.match?(/\A\d+\z/) && index >= 0) ? category[:modules][index] : nil

          unless mod_choice
            puts "\e[31m[-] Invalid option '#{input}'.\e[0m"
            sleep 0.8
            next
          end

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
        rescue NameError
          puts "\e[31m[-] Module class '#{mod_config[:class_name]}' is not available yet.\e[0m"
        rescue StandardError => error
          puts "\e[31m[-] Module error: #{error.message}\e[0m"
        ensure
        pause_screen
      end

      def ask_option(context_name)
        label = "\n\e[4;92mbasedrecon\e[0m (\e[91m#{context_name}\e[0m)>"
        PROMPT.ask(label) { |q| q.modify(:strip) }.to_s
      end

      def display_hud(engine_label)
        machine  = Socket.gethostname
        local_ip = detect_local_ip
        now = Time.now.strftime("%d/%m/%Y %H:%M:%S")

        line1 = "\e[90mOPERATOR :\e[0m \e[97mUnknown...\e[0m " \
                "\e[90mHOST   :\e[0m \e[97m#{machine.ljust(16)}\e[0m " \
                "\e[90mLOCAL IP :\e[0m \e[97m#{local_ip}\e[0m"

        line2 = "\e[90mDATE     :\e[0m \e[97m#{now.ljust(19)}\e[0m " \
                "\e[90mENGINE :\e[0m \e[97m#{engine_label}\e[0m"

        width = [MIN_BOX_WIDTH, visible_length(line1), visible_length(line2)].max

        puts "\e[90m┌#{'─' * (width + 2)}┐\e[0m"
        puts box_row(line1, width)
        puts box_row(line2, width)
        puts "\e[90m└#{'─' * (width + 2)}┘\e[0m"
      end

      def render_menu_box(header_title, items, exit_key:, exit_title:, exit_desc:)
        title_col = [items.map { |i| i[:title].length }.max.to_i, exit_title.length, 24].max + 2

        rows = items.map.with_index(1) do |item, idx|
          "\e[92m[#{idx}]\e[0m \e[97m#{item[:title].ljust(title_col)}\e[0m \e[90m-\e[0m \e[37m#{item[:desc]}\e[0m"
        end

        rows << "\e[91m[#{exit_key}]\e[0m \e[90m#{exit_title.ljust(title_col)} - #{exit_desc}\e[0m"

        max_row = rows.map { |r| visible_length(r) }.max.to_i
        width = [MIN_BOX_WIDTH, max_row, header_title.length + 10].max

        dashes_after = [width - header_title.length - 4, 2].max
        puts "\e[90m┌──[ \e[92m#{header_title}\e[90m ]#{'─' * dashes_after}┐\e[0m"
        rows.each { |r| puts box_row(r, width) }
        puts "\e[90m└#{'─' * (width + 2)}┘\e[0m"
      end

      def box_row(content, width)
        pad = [width - visible_length(content), 0].max
        return "\e[90m│\e[0m #{content}#{' ' * pad} \e[90m│\e[0m"
      end

      def visible_length(str)
        return str.gsub(/\e\[[0-9;]*m/, "").length
      end

      def detect_local_ip
        addr = Socket.ip_address_list.find { |a| a.ipv4? && !a.ipv4_loopback? }
        return addr ? addr.ip_address : "127.0.0.1"
      rescue StandardError
        return "127.0.0.1"
      end

      def clear_screen
        Gem.win_platform? ? system("cls") : system("clear")
      end

      def display_banner(context = "main")
        custom_banner = File.join(DATA_DIR, "#{context}.txt")
        banner_file = File.exist?(custom_banner) ? custom_banner : DEFAULT_BANNER

        unless File.exist?(banner_file)
          puts "\e[33m[!] Banner file not found at: #{banner_file}\e[0m"
          return
        end

        if context == "main"
          lines = File.readlines(banner_file, chomp: true, encoding: "UTF-8").map(&:rstrip)
          art_lines = lines.reject { |l| l.include?("=[") }
          max_len = [art_lines.map(&:length).max.to_i, 1].max

          lines.each do |line|
            next puts("\e[97m#{line}\e[0m") if line.include?("=[")

            puts line.chars.map.with_index { |c, i|
              color = GREENS[[i * GREENS.size / max_len, GREENS.size - 1].min]
              "\e[38;5;#{color}m#{c}" }.join + "\e[0m"
          end
        else
          puts "\e[92m#{File.read(banner_file, encoding: 'UTF-8')}\e[0m"
        end
      end

      def pause_screen
        puts "\e[90m#{'-' * 50}\e[0m"
        PROMPT.keypress("\e[90mPress [ENTER] to return...\e[0m", keys: [:return])
      end
    end
  end
end