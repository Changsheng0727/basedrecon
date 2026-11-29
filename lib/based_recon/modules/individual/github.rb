require "open-uri"
require "uri"
require "json"
require "digest"

class Github
  data_dir = File.expand_path("../../../../data", __dir__)
  BANNER_PATH = File.join(data_dir, "github.txt")
  GITHUB_API = "https://api.github.com"
  USER_AGENT = [
    "Mozilla/5.0 (X11; Linux x86_64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/124.0.0.0 Safari/537.36",
    "Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/154.0.0.0 Safari/537.36 Edg/154.0.0.0",
    "Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/124.0 Safari/537.36",
    "Mozilla/5.0 (Linux; Android 10; K) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/151.0.0.0 Mobile Safari/537.36",
    "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/155.0.0.0 Safari/537.36 Edg/155.0.0.0",
    "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/120.0.0.0 Safari/537.36",
    "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/26.5 Safari/605.1.15",
    "Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/129.0.0.0 Safari/537.36",
    "Mozilla/5.0 (Linux; Android 10; K) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/155.0.0.0 Safari/537.36",
    "Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/143.0.0.0 Safari/537.36",
    "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/104.0.0.0 Safari/537.36",
    "Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/144.0.0.0 Safari/537.36"
  ].freeze
  random_ua = USER_AGENT.sample
  HEADERS = {
    "User-Agent" => random_ua,
    "Accept" => "application/vnd.github+json"
  }.freeze

  def initialize(username)
    @username = username.to_s.delete_prefix("@")
  end

  def run
    Gem.win_platform? ? system("cls") : system("clear")
    if File.exist?(BANNER_PATH)
      puts "\e[92m"
      puts "#{File.read(BANNER_PATH)}\e[0m"
    else
      puts "\e[33m[!]\e[0m Banner not found at #{BANNER_PATH}"
    end
    return puts("\n\e[31m[-]\e[0m Invalid username.") if @username.empty?

    puts "\n\e[92m[*]\e[0m Gathering GitHub OSINT intelligence for: \e[1m#{@username}\e[0m\n"

    profile = fetch_json("#{GITHUB_API}/users/#{URI.encode_www_form_component(@username)}")
    return unless profile

    display_profile(profile)
    display_repositories
    display_ssh_keys
    display_leaked_emails
  end

  private

  def fetch_json(url)
    raw = URI.open(url, **HEADERS, read_timeout: 8).read
    JSON.parse(raw)
  rescue OpenURI::HTTPError => error
    status = error.io&.status&.first
    if status == "404"
      puts "\e[31m[-]\e[0m User '#{@username}' not found on GitHub."
    elsif status == "403"
      puts "\e[33m[!]\e[0m GitHub API rate limit reached. Try again later or use an authenticated token."
    else
      puts "\e[33m[!]\e[0m HTTP error (#{error.message}) while fetching #{url}"
    end
    return nil
  rescue StandardError => error
    puts "\e[31m[-]\e[0m Request failed: #{error.message}"
    return nil
  end

  def display_profile(data)
    puts "\n\e[4;37m[1/4] - PROFILE & IDENTITY\e[0m"
    puts "\e[92m[+]\e[0m Login / ID   : #{data['login']} (#{data['id']})"
    puts "\e[92m[+]\e[0m Name         : #{data['name'] || 'N/A'}"
    puts "\e[92m[+]\e[0m Bio          : #{data['bio'].to_s.gsub(/\s+/, ' ').then { |b| b.empty? ? 'N/A' : b }}"
    puts "\e[92m[+]\e[0m Company      : #{data['company'] || 'N/A'}"
    puts "\e[92m[+]\e[0m Location     : #{data['location'] || 'N/A'}"
    puts "\e[92m[+]\e[0m Public Email : #{data['email'] || 'Not public'}"
    puts "\e[92m[+]\e[0m Blog / URL   : #{data['blog'].to_s.empty? ? 'N/A' : data['blog']}"
    puts "\e[92m[+]\e[0m Followers    : #{data['followers']} | Following: #{data['following']} | Public Repos: #{data['public_repos']}"
    puts "\e[92m[+]\e[0m Created / Upd: #{data['created_at']} -> #{data['updated_at']}"
    puts "\e[96m[*]\e[0m Profile URL  : #{data['html_url']}"

    socials = fetch_json("#{GITHUB_API}/users/#{URI.encode_www_form_component(@username)}/social_accounts")
    if socials.is_a?(Array) && socials.any?
      puts "\e[92m[+]\e[0m Social Links :"
      socials.each { |s| puts "    \e[90m->\e[0m #{s['provider']}: #{s['url']}" }
    end
  end

  def display_repositories
    puts "\n\e[4;37m[2/4] - TOP PUBLIC REPOSITORIES\e[0m"
    repos = fetch_json("#{GITHUB_API}/users/#{URI.encode_www_form_component(@username)}/repos?per_page=100&sort=updated")
    return unless repos.is_a?(Array)

    if repos.empty?
      puts "\e[90m[-]\e[0m No public repositories found."
      return
    end

    langs = repos.map { |r| r["language"] }.compact.tally.sort_by { |_, v| -v }.first(5)
    puts "\e[92m[+]\e[0m Top Languages: #{langs.map { |k, v| "#{k} (#{v})" }.join(', ')}" unless langs.empty?

    repos.first(8).each do |repo|
      flag = repo["fork"] ? " [FORK]" : ""
      puts "  \e[93m• #{repo['full_name']}\e[0m#{flag} \e[90m(#{repo['language'] || 'N/A'} | ★#{repo['stargazers_count']})\e[0m"
      puts "    #{repo['html_url']}"
    end
  end

  def display_ssh_keys
    puts "\n\e[4;37m[3/4] - PUBLIC SSH KEYS\e[0m"
    keys_url = "https://github.com/#{URI.encode_www_form_component(@username)}.keys"
    raw = URI.open(keys_url, "User-Agent" => HEADERS["User-Agent"], read_timeout: 8).read.strip

    if raw.empty?
      puts "\e[90m[-]\e[0m No public SSH keys exposed."
      return
    end

    keys = raw.lines.map(&:strip).reject(&:empty?)
    puts "\e[92m[+]\e[0m Found #{keys.size} public key(s) at #{keys_url}:"
    keys.first(5).each do |k|
      parts = k.split
      type  = parts[0] || "key"
      label = parts[2] || "(no comment/host)"
      puts "  \e[90m->\e[0m #{type} \e[96m#{label}\e[0m"
    end
  rescue StandardError
    puts "\e[90m[-]\e[0m Could not fetch SSH keys."
  end

  def display_leaked_emails
    puts "\n\e[4;37m[4/4] - COMMIT & EVENT EMAILS\e[0m"
    events = fetch_json("#{GITHUB_API}/users/#{URI.encode_www_form_component(@username)}/events/public?per_page=100")
    return unless events.is_a?(Array)

    found = {}
    events.each do |ev|
      next unless ev["type"] == "PushEvent"

      Array(ev.dig("payload", "commits")).each do |c|
        email = c.dig("author", "email").to_s.strip
        name  = c.dig("author", "name").to_s.strip
        next if email.empty? || email.end_with?("users.noreply.github.com")

        found[email] ||= name
      end
    end

    if found.empty?
      puts "\e[90m[-]\e[0m No non-noreply emails found in recent public events."
    else
      puts "\e[92m[+]\e[0m Extracted #{found.size} email(s):"
      found.each { |email, name| puts "  \e[91m[!]\e[0m #{email} \e[90m(#{name})\e[0m" }
      lookup_commit_authors(found)
    end
  end

  def lookup_commit_authors(emails)
    return if emails.nil? || emails.empty?

    puts "\n\e[4;37m[5/5] - REVERSE COMMIT EMAIL LOOKUP\e[0m"
    headers = {
      "User-Agent" => HEADERS["User-Agent"],
      "Accept" => "application/vnd.github.cloak-preview+json"
    }

    emails.each_key do |email|
      encoded_email = URI.encode_www_form_component(email)
      url = "#{GITHUB_API}/search/commits?q=author-email:#{encoded_email}&per_page=1"

      puts "\n  \e[36m[~] Pivoting email:\e[0m #{email}"
      begin
        response = URI.open(url, **headers, read_timeout: 6).read
        data = JSON.parse(response)

        if data["total_count"] && data["total_count"] > 0
          item = Array(data["items"]).first || {}
          author_name  = item.dig("commit", "author", "name") || "N/A"
          github_login = item.dig("author", "login")
          repo_name    = item.dig("repository", "full_name")

          puts "    \e[32m[+]\e[0m Real Name   : #{author_name}"
          puts "    \e[32m[+]\e[0m GitHub User : #{github_login ? "https://github.com/#{github_login}" : 'Unlinked'}"
          puts "    \e[32m[+]\e[0m Sample Repo : #{repo_name ? "https://github.com/#{repo_name}" : 'N/A'}"
          puts "    \e[32m[+]\e[0m Total Hits  : #{data['total_count']} commits found"
        else
          puts "    \e[33m[!]\e[0m No public GitHub commits associated with this email."
        end
      rescue StandardError
        puts "    \e[31m[-]\e[0m Could not query GitHub API (Rate limit or connection error)."
      end
    end
  end
end