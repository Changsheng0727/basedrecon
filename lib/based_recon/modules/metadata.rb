require "exiftool"

class Metadata
  def initialize(file_path)
    @file_path = file_path.strip.gsub(/\A['"]|['"]\z/, "")
  end
  def run
    unless File.exist?(@file_path)
      puts "\n\e[31m[!]\e[0m Error! File path '#{@file_path}' doesn't exist."
      return
    end
    puts "\n\e[92m[*] Extracting metadata from: #{File.basename(@file_path)}...\e[0m\n\n"
    begin
      exif = Exiftool.new(@file_path)
      data = exif.to_hash

      data.each do |key, value|
        puts "\e[92m[+]\e[0m #{key.to_s.gsub("_", " ").capitalize.ljust(28)}: #{value}"
        sleep 0.01
      end
      check_gps(data)
    rescue Exiftool::ExiftoolNotInstalled
      puts "\e[31m[-]\e[0m Error: ExifTool binary is not installed on your system."
      puts "\e[33m[!]\e[0m Install it via 'winget install OliverBetz.ExifTool' (Windows) or 'sudo apt install libimage-exiftool-perl' (Linux)."
    rescue StandardError => error
      puts "\e[31m[-]\e[0m Failed to read metadata: #{error.message}"
    end
  end

  private
  def check_gps(data)
    lat = data[:gps_latitude]
    lon = data[:gps_longitude]
    if lat && lon
      puts "\n \e[4;37m- GEOLOCATION DETECTED\e[0m"
      puts "\e[31m[!]\e[0m Google Maps : https://www.google.com/maps?q=#{lat},#{lon}"
    end
  end
end