# frozen_string_literal: true

module BasedRecon
  class Console
    MODULES = {
      "individual/username"  => { class_name: "UsernameFinder",     prompt: "target username",                           desc: "Searches for a username across 70+ main social networks" },
      "individual/email"     => { class_name: "EmailFootprint",     prompt: "target email",                              desc: "Checks data breaches, Gravatar, GitHub, and PGP keys" },
      "individual/phone"     => { class_name: "PhoneLookup",        prompt: "phone number (e.g. +5511999999999)",        desc: "Extracts carrier, burner risk, spam DBs, and deep dorks" },
      "individual/github"    => { class_name: "Github",             prompt: "target GitHub username",                    desc: "Extracts real author names and hidden emails from push events" },
      "corporate/cnpj"       => { class_name: "CNPJRecon",          prompt: "target CNPJ",                               desc: "Retrieves partners (QSA), share capital, and federal status" },
      "corporate/identity"   => { class_name: "CorporateIdentity",  prompt: "target company domain (e.g. company.com)",  desc: "Maps official RDAP owner and DMARC policy" },
      "corporate/adminpanel" => { class_name: "AdminFinder",        prompt: "URL Target (e.g https://example.com)",      desc: "Search for admin pages using two wordlists (quick and complete)" },
      "corporate/dork"       => { class_name: "DorksTemplates",     prompt: "target domain (e.g. company.com)",          desc: "Interactive TTY selector for organization search dorks (docs, configs, logins, subdomains)" },
      "corporate/massive"    => { class_name: "MassiveRecon",       prompt: "target domain (e.g. company.com)",          desc: "[\e[4;33mAUTO\e[0m\e[37m] Full OSINT pipeline + Live Local HTML Report Server" },
      "network/domain"       => { class_name: "DomainRecon",        prompt: "target domain (e.g. company.com)",          desc: "Maps DNS records (A, MX, NS, SPF/TXT) and subdomains" },
      "network/shodan"       => { class_name: "ShodanHost",         prompt: "target IP or host",                         desc: "Enumerates open ports, services, CVEs, and Nmap Active Scan" },
      "network/web"          => { class_name: "WebInspector",       prompt: "target domain or host",                     desc: "[\e[92mACTIVE\e[0m\e[37m] CMS & WAF/CDN detection, and OWASP headers" },
      "network/ip"           => { class_name: "IPGeolocate",        prompt: "target IP",                                 desc: "Extracts physical coordinates, ISP, and BGP ASN details" },
      "network/bssid"        => { class_name: "BssidTracker",       prompt: "target BSSID (e.g. 00:11:22:33:44:55)",     desc: "Identifies hardware vendor (OUI) and MAC address properties from a BSSID" },
      "network/vuln"         => { class_name: "VulnSpider",         prompt: "target URL (e.g. https://example.com)",     desc: "[\e[92mACTIVE\e[0m\e[37m] Fast CVE Lookup, CORS & Critical Files exposure" },
      "forensics/metadata"   => { class_name: "Metadata",           prompt: "local file path",                           desc: "Extracts hidden EXIF, author, and GPS data from files" }
    }.freeze

    EXTERNAL_TOOLS = %w[holehe nmap exiftool python3 python].freeze
    def self.start
      new.start
    end

    def initialize
      @current_name = nil
      @current_mod  = nil
      @target       = nil
    end

    def start
      boot_animation
      Core.clear_screen
      Core.display_banner("console")
      puts "\n\e[90m[*] Console mode. Type 'help' for commands or 'run menu' for the visual HUD.\e[0m\n\n"

      loop do
        begin
          print prompt_text
          line = $stdin.gets
          break if line.nil?

          cmd, arg = line.strip.split(/\s+/, 2)
          next if cmd.nil? || cmd.empty?

          case cmd.downcase
          when "banner", "template"
            Core.display_banner("console")
          when "help"
            show_help
          when "modules", "show"
            list_modules
          when "use"
            select_module(arg)
          when "set"
            set_target(arg)
          when "options"
            show_options
          when "run", "exploit"
            arg&.downcase == "menu" ? open_menu : run_module
          when "menu"
            open_menu
          when "back"
            @current_name = nil
            @current_mod  = nil
          when "clear", "cls"
            Core.clear_screen
          when "exit", "quit"
            puts "\n\e[92m[*] Exiting BasedRecon...\e[0m"
            break
          else
            puts "\e[31m[-]\e[0m Unknown command '#{cmd}'. Type 'help'."
          end
        rescue Interrupt
          puts "\n\e[90m[*] Type 'exit' to quit.\e[0m"
        end
      end
    end

    private

    def prompt_text
      return "\e[4;92mbasedrecon\e[0m > " unless @current_name

      "\e[4;92mbasedrecon\e[0m (\e[91m#{@current_name}\e[0m) > "
    end

    def list_modules
      puts "\n\e[4;37mAVAILABLE MODULES AND DESCRIPTION\e[0m"
      MODULES.each_with_index do |(name, info), i|
        puts "\e[92m#{(i + 1).to_s.ljust(3)}  \e[97m#{name.ljust(22)}\e[0m #{info[:desc]}"
      end
      puts ""
    end

    def select_module(input)
      if input.to_s.match?(/\A\d+\z/)
        idx = input.to_i - 1
        module_name = idx >= 0 ? MODULES.keys[idx] : nil
      else
        module_name = input
      end

      if module_name && MODULES[module_name]
        @current_name = module_name
        @current_mod  = MODULES[module_name]
        puts "\e[92m[*]\e[0m Loaded module:\e[97m #{@current_name}\e[0m"
      else
        puts "\e[31m[-]\e[0m Module '#{input}' not found. Type 'modules' to list."
      end
    end

    def set_target(arg)
      key, value = arg.to_s.split(/\s+/, 2)
      if key&.upcase == "TARGET" && value && !value.empty?
        @target = value.gsub(/\A["']|["']\z/, "")
        puts "\e[92mTARGET\e[0m => #{@target}"
      else
        puts "\e[33m[!]\e[0m Usage: set TARGET <value>"
      end
    end

    def show_options
      puts "\n\e[4;37mMODULE OPTIONS\e[0m"
      puts "  \e[92mModule   :\e[0m #{@current_name || 'none'}"

      if @current_mod.nil?
        puts "  \e[92mTARGET   :\e[0m #{@target || '(not set)'}\n\n"
      elsif @current_mod[:prompt].nil?
        puts "  \e[92mTARGET   :\e[0m \e[90m(not required for this module)\e[0m\n\n"
      else
        puts "  \e[92mTARGET   :\e[0m #{@target || '(not set)'}"
        puts "  \e[92mExpected :\e[0m \e[96m#{@current_mod[:prompt]}\e[0m\n\n"
      end
    end

    def run_module
      return puts("\e[31m[-]\e[0m Select a module first: use <module>") unless @current_mod

      class_ = Object.const_get(@current_mod[:class_name])

      if @current_mod[:prompt]
        return puts("\e[31m[-]\e[0m Set a target first: set TARGET <#{@current_mod[:prompt]}>") if @target.nil?

        class_.new(@target).run
      else
        class_.new.run
      end
    rescue StandardError => error
      puts "\e[31m[-]\e[0m Error: #{error.message}"
    end

    def open_menu
      Core.run_program
      Core.clear_screen
      Core.display_banner("main")
    end

    def load_tty_spinner
      require "tty-spinner" unless defined?(TTY::Spinner)
      TTY::Spinner.new("[:spinner] :title", format: :classic)
    rescue LoadError
      return nil
    end

    def tool_available?(cmd)
      ENV["PATH"].to_s.split(File::PATH_SEPARATOR).any? do |dir|
        File.executable?(File.join(dir, cmd)) || File.executable?(File.join(dir, "#{cmd}.exe"))
      end
    end

    def boot_animation
      spinner = load_tty_spinner

      if spinner
        spinner.update(title: "Validating modules...")
        spinner.auto_spin
      else
        puts "\e[94m[*]\e[0m Validating modules..."
      end

      missing_modules = []
      MODULES.each do |mod_name, info|
        unless Object.const_defined?(info[:class_name])
          missing_modules << "#{mod_name} (#{info[:class_name]})"
        end
      end

      spinner&.update(title: "Checking external tools...")
      sleep 2

      found_tools   = EXTERNAL_TOOLS.select { |bin| tool_available?(bin) }
      missing_tools = EXTERNAL_TOOLS - found_tools

      ready_count = MODULES.size - missing_modules.size
      tools_label = found_tools.empty? ? "none" : found_tools.join(", ")
      summary     = "#{ready_count}/#{MODULES.size} modules ready | PATH tools: #{tools_label}"

      if spinner
        spinner.success(summary)
      else
        puts "\e[92m[+]\e[0m #{summary}"
        sleep 2
      end

      unless missing_modules.empty?
        puts "\e[33m[!]\e[0m Missing module classes: #{missing_modules.join(', ')}"
        sleep 2
      end

      unless missing_tools.empty?
        puts "\e[90m[*] Not found in PATH: #{missing_tools.join(', ')}\e[0m"
        sleep 2
      end

      sleep 0.4
    rescue Interrupt
      spinner&.error("Boot interrupted")
      puts "\n\e[91m[-]\e[97m BSRConsole was interrupted."
      exit 130
    ensure
      print "\e[?25h"
    end

    def show_help
      puts <<~HELP

        \e[4;37mCOMMANDS\e[0m
          modules              List all modules
          use <module>         Load a module (e.g. use individual/github)
          set TARGET <value>   Set the target (kept when switching modules)
          options              Show current module, TARGET, and expected format
          run                  Execute the loaded module
          run menu             Open the visual HUD menu
          back / clear / exit  Unload module, clear screen, or quit

      HELP
    end
  end
end