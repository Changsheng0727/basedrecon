# frozen_string_literal: true

require "uri"
require "rbconfig"

class DorksTemplates
  DORK_TEMPLATES = [
    {
      name: "Public Documents",
      desc: "Discovers publicly indexed organizational documents",
      builder: ->(org) {
        "site:#{org} (filetype:pdf OR filetype:doc OR filetype:docx)"
      }
    },
    {
      name: "Spreadsheets & Data Exports",
      desc: "Finds indexed spreadsheets and structured data exports",
      builder: ->(org) {
        "site:#{org} (filetype:xls OR filetype:xlsx OR filetype:csv OR filetype:ods)"
      }
    },
    {
      name: "Presentations",
      desc: "Discovers publicly indexed presentations",
      builder: ->(org) {
        "site:#{org} (filetype:ppt OR filetype:pptx OR filetype:odp)"
      }
    },
    {
      name: "Configuration Files",
      desc: "Identifies potentially exposed configuration files",
      builder: ->(org) {
        "site:#{org} (filetype:ini OR filetype:conf OR filetype:cfg OR filetype:yaml OR filetype:yml OR filetype:toml)"
      }
    },
    {
      name: "Database & Backup Files",
      desc: "Searches for indexed database dumps and backup artifacts",
      builder: ->(org) {
        "site:#{org} (filetype:sql OR filetype:bak OR filetype:old OR filetype:backup OR filetype:bkp)"
      }
    },
    {
      name: "Log & Diagnostic Files",
      desc: "Finds publicly indexed diagnostic and log artifacts",
      builder: ->(org) {
        "site:#{org} (filetype:log OR filetype:trace OR filetype:dump)"
      }
    },
    {
      name: "Environment File References",
      desc: "Identifies indexed environment and configuration file paths",
      builder: ->(org) {
        "site:#{org} (inurl:.env OR inurl:environment OR inurl:config)"
      }
    },
    {
      name: "Authentication Portals",
      desc: "Discovers indexed authentication and identity endpoints",
      builder: ->(org) {
        "site:#{org} (inurl:login OR inurl:signin OR inurl:auth OR inurl:authenticate)"
      }
    },
    {
      name: "SSO & Identity Providers",
      desc: "Finds indexed SSO and identity management interfaces",
      builder: ->(org) {
        "site:#{org} (inurl:sso OR inurl:oauth OR inurl:authorize OR inurl:saml)"
      }
    },
    {
      name: "Administrative Interfaces",
      desc: "Identifies indexed administrative panels and management consoles",
      builder: ->(org) {
        "site:#{org} (inurl:admin OR inurl:administrator OR inurl:console OR inurl:manage)"
      }
    },
    {
      name: "Webmail & Collaboration",
      desc: "Discovers organizational webmail and collaboration interfaces",
      builder: ->(org) {
        "site:#{org} (inurl:webmail OR inurl:owa OR inurl:mail OR inurl:roundcube)"
      }
    },
    {
      name: "Development & Staging",
      desc: "Finds indexed development, testing and staging environments",
      builder: ->(org) {
        "site:#{org} (inurl:dev OR inurl:staging OR inurl:test OR inurl:qa OR inurl:uat)"
      }
    },
    {
      name: "API Documentation",
      desc: "Discovers indexed API specifications and documentation",
      builder: ->(org) {
        "site:#{org} (inurl:swagger OR inurl:api-docs OR inurl:openapi OR inurl:redoc)"
      }
    },
    {
      name: "GraphQL & API Interfaces",
      desc: "Identifies publicly indexed API interface references",
      builder: ->(org) {
        "site:#{org} (inurl:graphql OR inurl:graphiql OR inurl:playground)"
      }
    },
    {
      name: "Source Code References",
      desc: "Finds indexed source code and repository references",
      builder: ->(org) {
        "site:github.com \"#{org}\""
      }
    },
    {
      name: "Open Directory Listings",
      desc: "Discovers indexed directory listing pages",
      builder: ->(org) {
        "site:#{org} intitle:\"index of /\""
      }
    },
    {
      name: "File Sharing Interfaces",
      desc: "Finds indexed public file-sharing and download interfaces",
      builder: ->(org) {
        "site:#{org} (inurl:download OR inurl:uploads OR inurl:files OR inurl:shared)"
      }
    },
    {
      name: "Status & Monitoring Pages",
      desc: "Discovers indexed service status and monitoring interfaces",
      builder: ->(org) {
        "site:#{org} (inurl:status OR inurl:health OR inurl:metrics OR inurl:monitoring)"
      }
    },
    {
      name: "Debug & Error Pages",
      desc: "Identifies indexed debugging and diagnostic endpoints",
      builder: ->(org) {
        "site:#{org} (inurl:debug OR inurl:trace OR inurl:exception OR inurl:error)"
      }
    },
    {
      name: "Cloud Storage References",
      desc: "Finds indexed references to organizational cloud storage",
      builder: ->(org) {
        "\"#{org}\" (site:s3.amazonaws.com OR site:storage.googleapis.com OR site:blob.core.windows.net)"
      }
    }
  ].freeze
  DOMAIN_RE = /\A(?:[a-z0-9](?:[a-z0-9-]*[a-z0-9])?\.)+[a-z0-9-]{2,}\z/

  def initialize(target); @target = target; end

  def run
    org = normalize_target(@target)
    return puts("\e[31m[-] Invalid target.\e[0m") unless org

    choices = DORK_TEMPLATES.map do |tpl|
      query = tpl[:builder].call(org)
      {
        name: "#{tpl[:name]} — #{tpl[:desc]}",
        value: { name: tpl[:name], desc: tpl[:desc], query: query, url: build_search_url(query) }
      }
    end
    selected = select_dork(choices)
    puts "\n\e[94m[*]\e[0m Option : \e[4;97m#{selected[:name]}\e[0m"
    puts "    Info   : #{selected[:desc]}"
    puts "    Dork   : #{selected[:query]}"
    puts "    URL    : #{selected[:url]}"

    if confirm?("Open this dork URL in your browser?")
      puts "\e[94m[*]\e[0m Opening..."
      open_url(selected[:url])
    else
      puts "\e[94m[*]\e[0m Skipped."
    end
  rescue Interrupt
    puts "\n\e[94m[*]\e[0m Cancelled."
  end

  private

  def normalize_target(raw)
    host = raw.to_s.strip.downcase
    host = host.sub(%r{\A[a-z][a-z0-9+.\-]*://}, "")
    host = host.sub(%r{[/?#].*\z}m, "")
    host = host.sub(/\A.*@/, "")
    host = host.sub(/:\d+\z/, "")
    host.match?(DOMAIN_RE) ? host : nil
  end

  def build_search_url(query)
    return "https://www.google.com/search?q=#{URI.encode_www_form_component(query)}"
  end

  def load_tty_prompt
    return @prompt if @prompt_loaded

    @prompt_loaded = true
    begin
      require "tty-prompt"
      @prompt = TTY::Prompt.new
    rescue LoadError
      @prompt = nil
    end
  end

  def select_dork(choices)
    prompt = load_tty_prompt
    if prompt
      prompt.select("Select an ORG dork to inspect/generate:", choices, per_page: 8)
    else
      choices.each_with_index { |c, idx| puts "  [#{idx + 1}] #{c[:name]}" }
      print "Choose option: "
      idx = ($stdin.gets&.to_i || 1) - 1
      choices[idx.clamp(0, choices.length - 1)][:value]
    end
  end

  def confirm?(question)
    prompt = load_tty_prompt
    return prompt.yes?(question) if prompt

    print "#{question} [y/N] "
    $stdin.gets.to_s.strip.downcase.start_with?("y")
  end

  def open_url(url)
    case RbConfig::CONFIG["host_os"]
    when /mswin|mingw|cygwin/ then system("rundll32", "url.dll,FileProtocolHandler", url)
    when /darwin/             then system("open", url)
    else                           system("xdg-open", url)
    end
  end
end