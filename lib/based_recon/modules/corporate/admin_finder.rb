require "uri"
require "net/http"
require "resolv"
require "tty-prompt"

class AdminFinder
  WORDLIST_DIR      = File.expand_path("../../../../data/wordlists", __dir__)
  COMPLETE_WORDLIST = File.join(WORDLIST_DIR, "complete_wordlist.txt")
  RAPID_WORDLIST    = File.join(WORDLIST_DIR, "rapid_wordlist.txt")
  DEFAULT_THREADS   = 6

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

  def initialize(url, verbose: false, threads: DEFAULT_THREADS)
    raw = url.to_s.strip
    raw = "https://#{raw}" unless raw.match?(%r{\Ahttps?://}i)
    @uri = URI.parse(raw)
    @origin = "#{@uri.scheme}://#{@uri.host}#{@uri.port == @uri.default_port ? '' : ":#{@uri.port}"}"
    @verbose = verbose
    @threads = [[threads.to_i, 1].max, 25].min
    @print_mutex = Mutex.new
  end

  def run
    unless @uri.host
      log("\e[31m[-] Invalid target URL.\e[0m")
      return nil
    end

    begin
      Resolv.getaddress(@uri.host)
    rescue Resolv::ResolvError, StandardError
      log("\e[31m[-] Could not resolve host: #{@uri.host}\e[0m")
      return nil
    end

    wordlist_path = set_wordlist
    unless File.exist?(wordlist_path)
      log("\e[31m[-] Wordlist not found: #{wordlist_path}\e[0m")
      return nil
    end

    paths = File.readlines(wordlist_path, chomp: true)
                .map(&:strip)
                .reject { |l| l.empty? || l.start_with?("#") }

    if paths.empty?
      log("\e[33m[!] Selected wordlist is empty.\e[0m")
      return nil
    end

    queue = Queue.new
    paths.each { |p| queue << p }

    set_verbose
    baseline_size = fetch_baseline_size
    stats_mutex = Mutex.new
    stats = { found: 0, redirects: 0, restricted: 0, soft404: 0, ratelimit: 0, errors: 0 }

    log("\e[94m[*] Start ADMIN Panel Search on #{@origin} (#{paths.size} paths | #{@threads} threads | verbose=#{@verbose})...\e[0m\n")

    workers = Array.new(@threads) do
      Thread.new do
        begin
          Net::HTTP.start(@uri.host, @uri.port, use_ssl: @uri.scheme == "https", open_timeout: 6, read_timeout: 6) do |http|
            until queue.empty?
              raw_path = begin
                queue.pop(true)
              rescue ThreadError
                break
              end
              break unless raw_path

              process_path(http, raw_path, baseline_size, stats, stats_mutex)
              sleep(rand(0.1..0.35))
            end
          end
        rescue StandardError => e
          log("\e[31m[-] Connection error on #{@uri.host}: #{e.message}\e[0m") if @verbose
        end
      end
    end

    workers.each(&:join)
    log("\n\e[32m[+]\e[0m Search completed: #{stats[:found]} found | #{stats[:redirects]} redirects | #{stats[:restricted]} restricted")
  rescue StandardError => error
    log("\e[31m[-] Scan error: #{error.message}\e[0m")
  end

  private

  def set_verbose
    prompt = TTY::Prompt.new
    @verbose = prompt.yes?("Do you want to run the module in verbose mode?")
  end

  def log(msg)
    @print_mutex.synchronize { puts msg }
  end

  def set_wordlist
    prompt = TTY::Prompt.new
    prompt.select("Choice the wordlist") do |m|
      m.choice "Complete Wordlist (111 KB)", COMPLETE_WORDLIST
      m.choice "Rapid and Basic Wordlist (2.6 KB)", RAPID_WORDLIST
    end
  end

  def request_headers(ua = USER_AGENT.sample)
    {
      "User-Agent"                => ua,
      "Accept"                    => "text/html,application/xhtml+xml,application/xml;q=0.9,image/avif,image/webp,*/*;q=0.8",
      "Accept-Language"           => "pt-BR,pt;q=0.9,en-US;q=0.8,en;q=0.7",
      "Accept-Encoding"           => "identity",
      "Referer"                   => "#{@origin}/",
      "Connection"                => "keep-alive",
      "Upgrade-Insecure-Requests" => "1"
    }
  end

  def short_ua(ua)
    return "Edg" if ua.include?("Edg/")
    return "Safari" if ua.include?("Version/") && !ua.include?("Chrome/")
    return "Chrome" if ua.include?("Chrome/")

    ua.split("/").first
  end

  def record_stat(stats, mutex, key)
    mutex.synchronize { stats[key] += 1 }
  end

  def process_path(http, raw_path, baseline_size, stats, stats_mutex)
    path = raw_path.start_with?("/") ? raw_path : "/#{raw_path}"
    full_url = "#{@origin}#{path}"
    ua = USER_AGENT.sample
    req = Net::HTTP::Get.new(path, request_headers(ua))

    res = http.request(req)
    code = res.code.to_i
    size = res.body.to_s.bytesize

    case code
    when 200
      if baseline_size && (size - baseline_size).abs < 40
        record_stat(stats, stats_mutex, :soft404)
        log("\e[90m[~] Soft-404  : #{path} (200 | #{size}B)\e[0m") if @verbose
      else
        record_stat(stats, stats_mutex, :found)
        log("\e[32m[+] Found     : #{full_url} (200 | #{size}B)\e[0m")
      end
    when 301, 302, 307, 308
      record_stat(stats, stats_mutex, :redirects)
      log("\e[36m[*] Redirect  : #{path} (#{code}) -> #{res['Location']}\e[0m")
    when 401, 403
      record_stat(stats, stats_mutex, :restricted)
      log("\e[33m[!] Restricted: #{path} (#{code} | #{size}B)\e[0m")
    when 429
      record_stat(stats, stats_mutex, :ratelimit)
      log("\e[31m[-] Rate Limit: #{path} (429) — backing off...\e[0m")
      sleep(2.0)
    else
      log("\e[90m[~] #{code.to_s.rjust(3)}       : #{path} (#{size}B | #{short_ua(ua)})\e[0m") if @verbose
    end
  rescue StandardError => error
    record_stat(stats, stats_mutex, :errors)
    log("\e[90m[!] Error     : #{path} (#{error.message})\e[0m") if @verbose
  end

  def fetch_baseline_size
    Net::HTTP.start(@uri.host, @uri.port, use_ssl: @uri.scheme == "https", open_timeout: 6, read_timeout: 6) do |http|
      res = http.request(Net::HTTP::Get.new("/basedrecon-check-#{rand(10_000..99_999)}", request_headers))
      res.code.to_i == 200 ? res.body.to_s.bytesize : nil
    end
  rescue StandardError
    return nil
  end
end