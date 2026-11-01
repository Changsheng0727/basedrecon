# frozen_string_literal: true

require "open-uri"
require "json"
require "digest"
require "resolv"

class EmailFootprint
  def initialize(email)
    @email = email.strip.downcase
  end

  def scan
    unless valid_email?
      puts "\e[31m[-] Invalid email format!\e[0m"
    end
    puts "\e[32m\n[*] Starting Email Footprint for: #{@email}...\e[0m\n"

    check_dns_mx
    check_github_commits
    check_breaches
  end

  private
  def valid_email?
    @email.match?(/\A[\w+\-.]+@[a-z\d\-]+(\.[a-z\d\-]+)*\.[a-z]+\z/i) # holy....
  end
  def check_dns_mx
    puts "\n\e[4;37m - [1/4] DOMAIN & MAIL SERVERS (MX)\e[0m"
    domain = @email.split("@").last

    Resolv::DNS.open do |dns|
      mx_records = dns.getresources(domain, Resolv::DNS::Resource::IN::MX)
      if mx_records.any?
        mx_records.each { |mx|
          puts "\e[32m[+]\e[0m Mail Server : #{mx.exchange} (Priority: #{mx.preference})" } 
      else
        puts "\e[31m[-]\e[0m No MX records found. Domain might not accept emails."
      end
    end
  rescue StandardError => error
    puts "\e[31m[-]\e[0m DNS lookup failed: #{error.message}"
  end

  def check_github_commits
    puts "\n\e[4;37m- [3/4] GITHUB COMMIT LEAKS\e[0m"
    url = "https://api.github.com/search/commits?q=author-email:#{@email}&per_page=1"

    begin
      headers = {
        "User-Agent" => "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/104.0.0.0 Safari/537.36",
        "Accept" => "application/vnd.github.cloak-preview+json"
      }
      response = URI.open(url, headers.merge(read_timeout: 5)).read
      data = JSON.parse(response)

      if data["total_count"] && data["total_count"] > 0
        item = data["items"].first
        author_name = item.dig("commit", "author", "name")
        github_login = item.dig("author", "login")
        repo_name = item.dig("repository", "full_name")

        puts "\e[32m[+]\e[0m Real Name   : #{author_name}"
        puts "\e[32m[+]\e[0m GitHub User : #{github_login ? "https://github.com/#{github_login}" : 'Unlinked'}"
        puts "\e[32m[+]\e[0m Sample Repo : https://github.com/#{repo_name}"
        puts "\e[32m[+]\e[0m Total Hits  : #{data['total_count']} commits found"
      else
        puts "\e[33m[!]\e[0m No public GitHub commits associated with this email."
      end
    rescue StandardError
      puts "\e[31m[-]\e[0m Could not query GitHub API (Rate limit or connection error)."
    end
  end


  def check_breaches
    puts "\n\e[4;37m - [4/4] DATA BREACHES (XposedOrNot)\e[0m"
    url = "https://api.xposedornot.com/v1/check-email/#{@email}"

    begin
      response = URI.open(
      url, 
      "User-Agent" => "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/104.0.0.0 Safari/537.36", 
      read_timeout: 8).read
      data = JSON.parse(response)
      breaches = data.dig("breaches", 0)

      if breaches && breaches.any?
        puts "\e[31m[!] ALERT: Email found in #{breaches.size} data breaches!\e[0m"
        puts "\e[33m ->\e[0m Sources: #{breaches.join(', ')}"
      else
        puts "\e[32m[+]\e[0m Clean! No public breaches found for this email."
      end
    rescue OpenURI::HTTPError => error
      if e.message.include?("404")
        puts "\e[32m[+]\e[0m Clean! No public breaches found for this email."
      else
        puts "\e[31m[-]\e[0m Breach API returned: #{error.message}"
      end
    rescue StandardError => error
      puts "\e[31m[-]\e[0m Breach check error: #{error.message}"
    end
  end
end