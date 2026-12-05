#!/usr/bin/env ruby
# frozen_string_literal: true

require "rbconfig"

host_os = RbConfig::CONFIG["host_os"].downcase
os = case host_os
     when /linux/ then "Linux"
     when /mswin|mingw|cygwin/ then "Windows"
     when /darwin/ then "macOS"
     else "Unknown"
     end

width = 72
puts "\e[93m#{'+' * width}\e[0m"
[
  "",
  "BasedRecon Install Dependencies",
  "Operational System: #{os}",
  "Checking and installing missing dependencies.",
  "Recommended Linux distributions:",
  "    - Kali Linux",
  "    - Parrot Security OS",
  "    - BlackArch Linux",
  "    - Ubuntu",
  ""
].each do |line|
  pad = [width - line.length - 4, 0].max
  puts "\e[93m+\e[0m  \e[92m#{line}\e[0m#{' ' * pad}\e[93m+\e[0m"
end
puts "\e[93m#{'+' * width}\e[0m"

def installed?(*commands)
  commands.any? do |cmd|
    ENV.fetch("PATH", "").split(File::PATH_SEPARATOR).any? do |dir|
      File.executable?(File.join(dir, cmd)) ||
        File.executable?(File.join(dir, "#{cmd}.exe"))
    end
  end
end

def with_sudo(*cmd)
  if Process.uid != 0 && installed?("sudo")
    ["sudo", *cmd]
  else
    cmd
  end
end

def run_cmd(*cmd)
  puts "\e[96m[*]\e[0m #{cmd.join(' ')}"
  system(*cmd)
end

begin
  puts "\n\e[92m[*] Checking Ruby dependencies...\e[0m"
  gemfile_path = File.exist?(File.join(__dir__, "Gemfile")) ?
                 File.join(__dir__, "Gemfile") :
                 File.expand_path("../Gemfile", __dir__)

  if File.exist?(gemfile_path)
    run_cmd("gem", "install", "bundler") unless installed?("bundle")

    if installed?("bundle")
      run_cmd("bundle", "install", "--gemfile", gemfile_path)
    else
      puts "\e[91m[-] Bundler not found.\e[0m"
    end
  else
    puts "\e[90m[*] No Gemfile found. Skipping.\e[0m"
  end
  puts "\n\e[92m[*] Detecting package manager...\e[0m"
  manager = case os
            when "Linux"
              %w[apt-get dnf pacman].find { |cmd| installed?(cmd) }
            when "macOS"
              "brew" if installed?("brew")
            when "Windows"
              "winget" if installed?("winget")
            end

  puts manager ? "\e[92m[+] Package manager: #{manager}\e[0m" :
                 "\e[93m[!] No supported package manager found.\e[0m"

  puts "\n\e[92m[*] Checking external dependencies...\e[0m"
  python = os == "Windows" ? %w[python py python3] : %w[python3 python]
  dependencies = {
    "Python" => installed?(*python),
    "pipx" => installed?("pipx"),
    "ExifTool" => installed?("exiftool"),
    "Nmap" => installed?("nmap")
  }
  dependencies.each do |name, found|
    puts "#{found ? "\e[92m[+]" : "\e[91m[-]"}\e[0m #{name}: #{found ? 'FOUND' : 'MISSING'}"
  end
  unless dependencies.values.all?
    puts "\n\e[92m[*] Installing missing dependencies...\e[0m"
    case manager
    when "apt-get"
      run_cmd(*with_sudo("apt-get", "update"))
      packages = {
        "Python" => %w[python3 python3-pip],
        "pipx" => ["pipx"],
        "ExifTool" => ["libimage-exiftool-perl"],
        "Nmap" => ["nmap"]
      }
      dependencies.each do |name, found|
        next if found

        packages.fetch(name, []).each do |package|
          run_cmd(*with_sudo("apt-get", "install", "-y", package))
        end
      end
    when "dnf"
      packages = {
        "Python" => %w[python3 python3-pip],
        "pipx" => ["pipx"],
        "ExifTool" => ["perl-Image-ExifTool"],
        "Nmap" => ["nmap"]
      }
      dependencies.each do |name, found|
        next if found

        packages.fetch(name, []).each do |package|
          run_cmd(*with_sudo("dnf", "install", "-y", package))
        end
      end
    when "pacman"
      packages = {
        "Python" => %w[python python-pip],
        "pipx" => ["python-pipx"],
        "ExifTool" => ["perl-image-exiftool"],
        "Nmap" => ["nmap"]
      }
      dependencies.each do |name, found|
        next if found

        packages.fetch(name, []).each do |package|
          run_cmd(*with_sudo("pacman", "-S", "--needed", "--noconfirm", package))
        end
      end
    when "brew"
      packages = {
        "Python" => "python",
        "pipx" => "pipx",
        "ExifTool" => "exiftool",
        "Nmap" => "nmap"
      }
      dependencies.each do |name, found|
        next if found || !packages[name]

        run_cmd("brew", "install", packages[name])
      end
    when "winget"
      packages = {
        "Python" => "Python.Python.3.12",
        "ExifTool" => "OliverBetz.ExifTool",
        "Nmap" => "Insecure.Nmap"
      }
      dependencies.each do |name, found|
        next if found || !packages[name]

        run_cmd(
          "winget", "install", "-e", "--id", packages[name],
          "--accept-package-agreements",
          "--accept-source-agreements"
        )
      end
    else
      puts "\e[93m[!] Install missing dependencies manually.\e[0m"
    end
  end
  puts "\n\e[92m[*] Checking Holehe...\e[0m"
  unless installed?("holehe")
    if installed?("pipx")
      run_cmd("pipx", "install", "holehe")
    else
      puts "\e[93m[!] pipx not found. Install it and run: pipx install holehe\e[0m"
    end
  end
  puts "\n\e[92m[*] Final dependency verification...\e[0m"
  final_checks = {
    "Python" => installed?(*python),
    "pipx" => installed?("pipx"),
    "ExifTool" => installed?("exiftool"),
    "Nmap" => installed?("nmap"),
    "Holehe" => installed?("holehe")
  }

  final_checks.each do |name, found|
    puts "#{found ? "\e[92m[+]" : "\e[91m[-]"}\e[0m #{name}: #{found ? 'OK' : 'MISSING'}"
  end

  missing = final_checks.values.count(false)
  puts "\n\e[93m#{'+' * width}\e[0m"
  if missing.zero?
    puts "\e[92m[+] Installation completed successfully!\e[0m"
    puts "\e[92m[+] Run: ruby bin/basedrecon\e[0m"
  else
    puts "\e[93m[!] Installation completed with #{missing} missing dependencies.\e[0m"
    puts "\e[93m[!] Check the messages above and install them manually.\e[0m"
    puts "\e[90m[*] Restart the terminal if necessary.\e[0m"
  end
  puts "\e[93m#{'+' * width}\e[0m"
  exit(missing.zero? ? 0 : 1)
rescue Interrupt
  puts "\n\e[91m[-] Installation interrupted by user.\e[0m"
  exit 130
rescue StandardError => error
  puts "\n\e[91m[-] Installer error: #{error.message}\e[0m"
  exit 1
end