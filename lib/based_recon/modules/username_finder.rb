require "open-uri"

class UsernameFinder
       SITES = [
  { name: "Instagram",      url: "https://www.instagram.com/%s",                  error_msg: nil },
  { name: "Facebook",       url: "https://www.facebook.com/%s",                   error_msg: "not found" },
  { name: "Twitter",        url: "https://www.twitter.com/%s",                    error_msg: "page doesn’t exist" },
  { name: "YouTube",        url: "https://www.youtube.com/%s",                    error_msg: "Not Found" },
  { name: "Blogger",        url: "https://%s.blogspot.com",                       error_msg: nil },
  { name: "Reddit",         url: "https://www.reddit.com/user/%s",                error_msg: nil },
  { name: "Wordpress",      url: "https://%s.wordpress.com",                      error_msg: "Do you want to register" },
  { name: "Pinterest",      url: "https://www.pinterest.com/%s",                  error_msg: "?show_error" },
  { name: "GitHub",         url: "https://www.github.com/%s",                     error_msg: nil },
  { name: "Tumblr",         url: "https://%s.tumblr.com",                         error_msg: nil },
  { name: "Flickr",         url: "https://www.flickr.com/people/%s",              error_msg: "Not Found" },
  { name: "Steam",          url: "https://steamcommunity.com/id/%s",              error_msg: "The specified profile could not be found" },
  { name: "Vimeo",          url: "https://vimeo.com/%s",                          error_msg: nil },
  { name: "SoundCloud",     url: "https://soundcloud.com/%s",                     error_msg: nil },
  { name: "Disqus",         url: "https://disqus.com/%s",                         error_msg: nil },
  { name: "Medium",         url: "https://medium.com/@%s",                        error_msg: nil },
  { name: "DeviantART",     url: "https://%s.deviantart.com",                     error_msg: nil },
  { name: "VK",             url: "https://vk.com/%s",                             error_msg: nil },
  { name: "About.me",       url: "https://about.me/%s",                           error_msg: nil },
  { name: "Imgur",          url: "https://imgur.com/user/%s",                     error_msg: nil },
  { name: "Flipboard",      url: "https://flipboard.com/@%s",                     error_msg: nil },
  { name: "SlideShare",     url: "https://slideshare.net/%s",                     error_msg: nil },
  { name: "Fotolog",        url: "https://fotolog.com/%s",                        error_msg: nil },
  { name: "Spotify",        url: "https://open.spotify.com/user/%s",              error_msg: nil },
  { name: "Scribd",         url: "https://www.scribd.com/%s",                     error_msg: "show_404" },
  { name: "Badoo",          url: "https://www.badoo.com/en/%s",                   error_msg: nil },
  { name: "Patreon",        url: "https://www.patreon.com/%s",                    error_msg: nil },
  { name: "BitBucket",      url: "https://bitbucket.org/%s",                      error_msg: nil },
  { name: "DailyMotion",    url: "https://www.dailymotion.com/%s",                error_msg: nil },
  { name: "Etsy",           url: "https://www.etsy.com/shop/%s",                  error_msg: nil },
  { name: "CashMe",         url: "https://cash.me/%s",                            error_msg: nil },
  { name: "Behance",        url: "https://www.behance.net/%s",                    error_msg: nil },
  { name: "GoodReads",      url: "https://www.goodreads.com/%s",                  error_msg: nil },
  { name: "Instructables",  url: "https://www.instructables.com/member/%s",       error_msg: nil },
  { name: "Keybase",        url: "https://keybase.io/%s",                         error_msg: nil },
  { name: "Kongregate",     url: "https://kongregate.com/accounts/%s",            error_msg: nil },
  { name: "LiveJournal",    url: "https://%s.livejournal.com",                    error_msg: nil },
  { name: "AngelList",      url: "https://angel.co/%s",                           error_msg: nil },
  { name: "last.fm",        url: "https://last.fm/user/%s",                       error_msg: nil },
  { name: "Dribbble",       url: "https://dribbble.com/%s",                       error_msg: nil },
  { name: "Codecademy",     url: "https://www.codecademy.com/%s",                 error_msg: nil },
  { name: "Gravatar",       url: "https://en.gravatar.com/%s",                    error_msg: nil },
  { name: "Pastebin",       url: "https://pastebin.com/u/%s",                     error_msg: "location: /index" },
  { name: "Foursquare",     url: "https://foursquare.com/%s",                     error_msg: nil },
  { name: "Roblox",         url: "https://www.roblox.com/user.aspx?username=%s",  error_msg: nil },
  { name: "Gumroad",        url: "https://www.gumroad.com/%s",                    error_msg: nil },
  { name: "Newgrounds",     url: "https://%s.newgrounds.com",                     error_msg: nil },
  { name: "Wattpad",        url: "https://www.wattpad.com/user/%s",               error_msg: nil },
  { name: "Canva",          url: "https://www.canva.com/%s",                      error_msg: nil },
  { name: "CreativeMarket", url: "https://creativemarket.com/%s",                 error_msg: "404eef72" },
  { name: "Trakt",          url: "https://www.trakt.tv/users/%s",                 error_msg: nil },
  { name: "500px",          url: "https://500px.com/%s",                          error_msg: nil },
  { name: "Buzzfeed",       url: "https://buzzfeed.com/%s",                       error_msg: nil },
  { name: "TripAdvisor",    url: "https://tripadvisor.com/members/%s",            error_msg: nil },
  { name: "HubPages",       url: "https://%s.hubpages.com",                       error_msg: nil },
  { name: "Contently",      url: "https://%s.contently.com",                      error_msg: nil },
  { name: "Houzz",          url: "https://houzz.com/user/%s",                     error_msg: "an error has occurred" },
  { name: "blip.fm",        url: "https://blip.fm/%s",                            error_msg: nil },
  { name: "Wikipedia",      url: "https://www.wikipedia.org/wiki/User:%s",        error_msg: nil },
  { name: "HackerNews",     url: "https://news.ycombinator.com/user?id=%s",       error_msg: "No such user" },
  { name: "CodeMentor",     url: "https://www.codementor.io/%s",                  error_msg: nil },
  { name: "ReverbNation",   url: "https://www.reverbnation.com/%s",               error_msg: nil },
  { name: "Designspiration",url: "https://www.designspiration.net/%s",            error_msg: nil },
  { name: "Bandcamp",       url: "https://www.bandcamp.com/%s",                   error_msg: nil },
  { name: "ColourLovers",   url: "https://www.colourlovers.com/love/%s",          error_msg: nil },
  { name: "IFTTT",          url: "https://www.ifttt.com/p/%s",                    error_msg: nil },
  { name: "Ebay",           url: "https://www.ebay.com/usr/%s",                   error_msg: "eBay Profile - error" },
  { name: "Slack",          url: "https://%s.slack.com",                          error_msg: nil },
  { name: "OkCupid",        url: "https://www.okcupid.com/profile/%s",            error_msg: nil },
  { name: "Trip",           url: "https://www.trip.skyscanner.com/user/%s",       error_msg: nil },
  { name: "Ello",           url: "https://ello.co/%s",                            error_msg: nil },
  { name: "Tracky",         url: "https://tracky.com/user/%s",                    error_msg: nil },
  { name: "Tripit",         url: "https://www.tripit.com/people/%s#/profile/basic-info", error_msg: "location: https://www.tripit.com/home" },
  { name: "Basecamp",       url: "https://%s.basecamphq.com/login",               error_msg: nil } ].freeze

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
        "Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/144.0.0.0 Safari/537.36",
    ]
  def initialize(username)
    @username = username
  end 

  def run
    puts "\e[32m\n[*] Searching for '#{@username}' in #{SITES.size} sites...\e[0m\n\n"
    found = []
    threads = SITES.map do |site|
      Thread.new do
        target_url = format(site[:url], @username)
        random_ua = USER_AGENT.sample
        begin
          html = URI.open(target_url, "User-Agent" => random_ua, read_timeout: 5, open_timeout: 5).read
          verify = site[:error_msg] && html.include?(site[:error_msg])
          unless verify
            puts "\e[32m[+]\e[0m #{site[:name].ljust(15)}: #{target_url}"
            found << target_url
          end
        rescue OpenURI::HTTPError
          return nil 
        rescue StandardError
          return nil
        end
      end
    end
    threads.each(&:join)
    puts "\n\e[32m[*] Search completed! Found #{found.size} profiles.\e[0m"
    return found
  end
end