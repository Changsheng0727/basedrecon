#!/usr/bin/env ruby
# frozen_string_literal: true

require_relative "modules/username_finder"
require_relative "modules/cnpj_recon"
require_relative "modules/email_footprint.rb"

module BasedRecon
  class CLI
    BANNER_PATH = File.join(__dir__, "files", "banner.text")

    def self.run_program
      loop do
        clear_screen
        display_banner
        begin
          print "\n\e[4;92mbasedrecon>\e[0m "
          user_choice = gets.chomp

          case user_choice
          when "1"
            print "\n\e[4;92mtype username>\e[0m "
            username = gets.chomp

            UsernameFinder.new(username).finder
            pause_screen
          when "3"
            print "\n\e[4;92mCNPJ>\e[0m "
            cnpj_target = gets.chomp

            CNPJRecon.new(cnpj_target).cnpj_search
            pause_screen
          when "4" 
            print "\n\e[4;92mEmail>\e[0m "
            email = gets.chomp 

            EmailFootprint.new(email).scan
            pause_screen
          when "0", "exit"
            puts "\n\e[92m[*] Exiting BasedRecon...\e[0m"
            break
          else
            puts "\n\e[31m[-] Invalid option!\e[0m"
            sleep(1)
          end

        rescue Interrupt
          print "\n\n\e[31m[-]\e[0m Keyboard Interrupt! Are you sure you want to exit? (y/N): "
          confirm = gets.chomp.downcase

          break if ["y", "yes", "yeah"].include?(confirm)
        end
      end
    end

    def self.clear_screen
      Gem.win_platform? ? system("cls") : system("clear")
    end
    def self.display_banner
      if File.exist?(BANNER_PATH)
        puts "\e[96m#{File.read(BANNER_PATH)}\e[0m"
      else
        puts "\e[31m[!] Banner file not found at: #{BANNER_PATH}\e[0m"
      end
    end
    def self.pause_screen
      print "\n\e[90mPress [ENTER] to return to the menu...\e[0m"
      gets
    end

    private_class_method :clear_screen, :display_banner, :pause_screen
  end
end