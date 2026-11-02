# frozen_string_literal: true

module BasedRecon
  class Core
    BANNER_PATH = File.expand_path("../../data/banner.txt", __dir__)
    MENU_PATH = File.expand_path("../../data/menu.txt", __dir__)
    MODULES = {
      "1" => { class_name: UsernameFinder, prompt: "target username" },
      "3" => { class_name: CNPJRecon,      prompt: "target CNPJ" },
      "4" => { class_name: EmailFootprint, prompt: "target email" },
      "5" => { class_name: Metadata,       prompt: "file path" }
    }.freeze

    def self.run_program
      loop do
        clear_screen; display_banner; display_menu

        begin
          user_choice = ask_input("basedrecon")

          if ["0", "exit", "quit"].include?(user_choice.downcase)
            puts "\n\e[92m[*] Exiting BasedRecon...\e[0m"
            break
          elsif MODULES.key?(user_choice)
            execute_module(MODULES[user_choice])
          else
            puts "\n\e[31m[-] Invalid option!\e[0m"
            sleep(0.5)
          end

        rescue Interrupt
          confirm = ask_input("\n\e[31m[-]\e[0m Keyboard Interrupt! Exit? (y/N)").downcase
          break if ["y", "yes", "yeah"].include?(confirm)
        end
      end
    end

    def self.execute_module(mod_config)
      target = ask_input(mod_config[:prompt])

      if target.empty?
        puts "\n\e[33m[!] Target cannot be empty.\e[0m"
        sleep(1)
        return
      end

      mod_config[:class_name].new(target).run
      pause_screen
    end

    def self.ask_input(label)
      print "\n\e[4;92m#{label}>\e[0m "
      input = gets
      exit(0) if input.nil? 
      input.chomp.strip
    end

    def self.clear_screen
      Gem.win_platform? ? system("cls") : system("clear")
    end

    def self.display_banner
      if File.exist?(BANNER_PATH)
        puts "\e[92m#{File.read(BANNER_PATH)}\e[0m"
      else
        puts "\e[31m[!] Banner file not found at: #{BANNER_PATH}\e[0m"
      end
    end

    def self.display_menu
        puts "\033[1;37m#{File.read(MENU_PATH)}\e[0m"
    end 

    def self.pause_screen
      print "\n\e[90mPress [ENTER] to return to the menu...\e[0m"
      gets
    end

    private_class_method :execute_module, :ask_input, :clear_screen, :display_banner, :display_menu, :pause_screen
  end
end