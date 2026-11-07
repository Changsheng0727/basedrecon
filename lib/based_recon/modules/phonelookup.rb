require "open-uri"
require "json"
require "uri"
require "phonelib"

class PhoneLookup
  USER_AGENTS = [
    "Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/129.0.0.0 Safari/537.36",
    "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/128.0.0.0 Safari/537.36",
    "Mozilla/5.0 (X11; Linux x86_64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/129.0.0.0 Safari/537.36"
  ].freeze

  REPUTATION_PLATFORMS = {
    "Tellows (Global Reputation)" => "https://www.tellows.com/num/%<raw>s",
    "SpamCalls.net (Caller ID)"   => "https://spamcalls.net/en/number/%<raw>s",
    "ShouldIAnswer (Spam DB)"     => "https://www.shouldianswer.net/phone-number/%<raw>s"
  }.freeze

  def initialize(phone)
    cleaned = phone.to_s.gsub(/[\s\-\(\)\.]/, "")
    @phone = cleaned.start_with?("+") ? cleaned : "+#{cleaned}"
    @parsed = Phonelib.parse(@phone)
  end

  def run
    unless valid_phone?
      puts "\n\e[31m[-]\e[0m Invalid format for '#{@phone}'. Use E.164 format (e.g., +14155552671)."
      return
    end

    check_telecom_and_risk
    scan_reputation_databases
    generate_dorks
  end

  private
  def valid_phone?
    @phone.match?(/\A\+[1-9]\d{6,14}\z/) && @parsed.valid?
  end

  def check_telecom_and_risk
    puts "\n\e[4;37m[1/4] - TELECOM INFRASTRUCTURE\e[0m"

    puts "\e[92m[+]\e[0m International  : #{@parsed.international}"
    puts "\e[92m[+]\e[0m National       : #{@parsed.national}"
    puts "\e[92m[+]\e[0m E.164 Format   : #{@parsed.e164}"
    puts "\e[92m[+]\e[0m Country ISO    : #{@parsed.country} (+#{@parsed.country_code})"
    puts "\e[92m[+]\e[0m Original ISP   : #{@parsed.carrier.to_s.empty? ? 'Unknown / Landline' : @parsed.carrier}"
    puts "\e[92m[+]\e[0m Geo Location   : #{@parsed.geo_name.to_s.empty? ? 'Country-wide / Mobile' : @parsed.geo_name}"
    puts "\e[92m[+]\e[0m Timezone(s)    : #{Array(@parsed.timezone).join(', ')}"

    types = @parsed.types
    if types.include?(:voip) || types.include?(:personal_number) || types.include?(:uan)
      puts "\e[91m[!]\e[0m Line Type      : \e[91m#{@parsed.human_type.upcase} (HIGH BURNER / VIRTUAL NUMBER RISK!)\e[0m"
    elsif types.include?(:mobile) || types.include?(:fixed_or_mobile)
      puts "\e[92m[+]\e[0m Line Type      : \e[92m#{@parsed.human_type} (Standard SIM / Physical Line)\e[0m"
    else
      puts "\e[93m[+]\e[0m Line Type      : \e[93m#{@parsed.human_type}\e[0m"
    end
  end

  def scan_reputation_databases
    puts "\n\e[4;37m[2/4] - REPUTATION SCANNER\e[0m"
    raw_digits = @phone.delete("+")
    threads = []
    mutex = Mutex.new

    REPUTATION_PLATFORMS.each do |name, url_template|
      url = format(url_template, raw: raw_digits)

      threads << Thread.new do
        html = URI.open(url, "User-Agent" => USER_AGENTS.sample, read_timeout: 6).read
        title = html[/<title>(.*?)<\/title>/im, 1].to_s.gsub(/\s+/, " ").strip

        mutex.synchronize do
          if !title.empty? && !title.downcase.include?("not found") && !title.downcase.include?("error")
            puts "\e[92m[+]\e[0m #{name} : \e[96mIndexed\e[0m -> #{url}"
            puts "    \e[90mPage Title: #{title[0..75]}...\e[0m"
          else
            puts "\e[90m[-]\e[0m #{name} : No public reports"
          end
        end
      rescue StandardError
        mutex.synchronize { puts "\e[90m[-]\e[0m #{name} : Unreachable / Clean" } 
      end
    end

    threads.each(&:join)
  end

  def generate_dorks
    puts "\n\e[4;37m[3/4] - MESSENGERS, CALLER-ID & DEEP DORKS\e[0m"

    raw_digits = @phone.delete("+")
    national_clean = @parsed.national_number.to_s
    iso_lower = @parsed.country.to_s.downcase

    puts "\e[92m[+]\e[0m WhatsApp Direct : https://api.whatsapp.com/send?phone=#{raw_digits}"
    puts "\e[92m[+]\e[0m Telegram Resolve: https://t.me/+#{raw_digits}"
    puts "\e[92m[+]\e[0m Viber URI       : viber://chat?number=%2B#{raw_digits}"

    puts "\e[92m[+]\e[0m Truecaller DB   : https://www.truecaller.com/search/#{iso_lower}/#{national_clean}"
    puts "\e[92m[+]\e[0m Sync.me Global  : https://sync.me/search/?number=#{raw_digits}"
    puts "\e[92m[+]\e[0m Whoscall / Num  : https://numlookup.com/phone-lookup/#{raw_digits}"
    dork_formats = [ "\"#{@phone}\"", "\"#{raw_digits}\"",
                     "\"#{@parsed.international}\"", "\"#{@parsed.national}\"", "\"#{national_clean}\""
    ].uniq.join(" OR ")

    google_web   = "https://www.google.com/search?q=#{URI.encode_www_form_component(dork_formats)}"
    google_docs  = "https://www.google.com/search?q=#{URI.encode_www_form_component("(#{dork_formats}) (ext:pdf OR ext:xlsx OR ext:xls OR ext:docx OR ext:csv OR ext:txt OR ext:sql)")}"
    google_soc   = "https://www.google.com/search?q=#{URI.encode_www_form_component("(#{dork_formats}) (site:linkedin.com OR site:facebook.com OR site:instagram.com OR site:twitter.com OR site:vk.com)")}"
    google_paste = "https://www.google.com/search?q=#{URI.encode_www_form_component("(#{dork_formats}) (site:pastebin.com OR site:github.com OR site:ghostbin.com OR site:trello.com)")}"
    google_gov   = "https://www.google.com/search?q=#{URI.encode_www_form_component("(#{dork_formats}) (site:.gov OR site:.gov.br OR site:.edu OR site:.mil OR site:jusbrasil.com.br)")}"
    puts "\n\e[4;37m[4/4] - GOOGLE DORKING PHONE \e[0m"
    puts "\e[4;93m[DORK]\e[0m General Web     : #{google_web}"
    puts "\e[4;93m[DORK]\e[0m Leaked Files    : #{google_docs}"
    puts "\e[4;93m[DORK]\e[0m Social Profiles : #{google_soc}"
    puts "\e[4;93m[DORK]\e[0m Pastes & Code   : #{google_paste}"
    puts "\e[4;93m[DORK]\e[0m Gov & Legal DBs : #{google_gov}"
  end
end