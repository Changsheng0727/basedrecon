require "exiftool"

class Metadata
  def initialize(file_path); @file_path = file_path.to_s.strip.gsub(/\A['"]|['"]\z/, ""); end
  def run
    unless File.exist?(@file_path)
      puts "\n\e[31m[!]\e[0m Error! File path '#{@file_path}' doesn't exist."
      return
    end
    puts "\n\e[92m[+] Extracting metadata from: #{File.basename(@file_path)}...\e[0m\n\n"
    begin
      exif = Exiftool.new(@file_path)
      data = exif.to_hash

      data.each do |key, value|
        label = key.to_s.tr("_", " ").capitalize.ljust(28)
        puts "\e[92m[+]\e[0m #{label}: #{value}"
      end

      check_gps(data)
    rescue Exiftool::ExiftoolNotInstalled
      handle_missing_exiftool
    rescue StandardError => error
      puts "\e[31m[-]\e[0m Failed to read metadata: #{error.message}"
    end
  end

  private
  def handle_missing_exiftool
    puts "\n\e[31m[-]\e[0m Error: ExifTool binary is not installed on your system."
    puts "\e[33m[!]\e[0m Install via \e[4;97m'winget install OliverBetz.ExifTool' (Windows)\e[0m, \e[4;97m'brew install exiftool' (macOS)\e[0m, or \e[4;97m'sudo apt install libimage-exiftool-perl' (Debian Linux)\e[0m."
    print "\n\e[97m[?] Do you want to install it now? (Y/N):\e[0m "

    answer = gets&.chomp&.downcase
    if %w[y yes yeah].include?(answer)
      install_exiftool
    else
      puts "\e[33m[!]\e[0m Skipping installation. ExifTool is required to run the Metadata module."
      return
    end
  end
  def install_exiftool
    puts "\e[94m[*]\e[0m Installing ExifTool..."

    success = if Gem.win_platform?
                system("winget install OliverBetz.ExifTool")
              elsif RbConfig::CONFIG["host_os"] =~ /darwin/
                system("brew install exiftool")
              else
                system("sudo apt install -y libimage-exiftool-perl")
              end
    if success
      puts "\e[92m[+]\e[0m ExifTool installed! Restart your terminal if the command isn't detected yet."
    else
      puts "\e[31m[-]\e[0m Automatic installation failed. Please install ExifTool manually."
    end
  end
  def check_gps(data)
    lat = data[:gps_latitude]
    lon = data[:gps_longitude]
    return unless lat && lon

    puts "\n\e[4;37m- GEOLOCATION DETECTED\e[0m"
    puts "\e[31m[!]\e[0m Google Maps : https://www.google.com/maps?q=#{lat},#{lon}"
  end
end