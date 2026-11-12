# frozen_string_literal: true

require "open-uri"
require "json"
require "resolv"

class CorporateIdentity
  POLICIES = {
    "reject"     => "\e[92mREJECT (Strict Anti-Spoofing Active)\e[0m",
    "quarantine" => "\e[93mQUARANTINE (Spoofed emails go to Spam)\e[0m",
    "none"       => "\e[91mNONE (Monitoring only - Vulnerable to Spoofing!)\e[0m"
  }.freeze

  def initialize(target)
    @domain = target.to_s.strip.downcase.sub(%r{^https?://}, "").sub(/^www\./, "").split("/").first
  end

  def run
    puts "\n\e[92m[*] Querying Official RDAP Registry & Cloud Identity for: #{@domain}\e[0m"
    check_rdap
    check_dmarc
  end

  private
  def get_json(url)
    JSON.parse(URI.open(url, "User-Agent" => "Mozilla/5.0", read_timeout: 8).read)
  end
  def check_rdap
    puts "\n\e[4;37m[1/2] - OFFICIAL RDAP REGISTRY DATA\e[0m"
    host = @domain.end_with?(".br") ? "rdap.registro.br" : "rdap.org"
    raw_json = URI.open("https://#{host}/domain/#{@domain}", read_timeout: 8).read
    data = JSON.parse(raw_json)

    names  = raw_json.scan(/\["fn",\{\},"text","([^"]+)"\]/).flatten.uniq # i hate regex
    emails = raw_json.scan(/\["email",\{\},"text","([^"]+)"\]/).flatten.uniq
    doc_id = data.dig("entities", 0, "handle")

    puts "\e[92m[+]\e[0m Domain Status   : #{Array(data['status']).join(', ')}"
    puts "\e[92m[+]\e[0m DNSSEC Signed?  : #{data.dig('secureDNS', 'delegationSigned') ? 'Yes' : 'No'}"
    puts "\e[92m[+]\e[0m Legal Owner/Org : #{names.first || 'Redacted / Private'}"
    puts "\e[92m[+]\e[0m Document / ID   : #{doc_id}" if doc_id
    puts "\e[92m[+]\e[0m Tech Contacts   : #{names.drop(1).join(', ')}" if names.size > 1
    puts "\e[92m[+]\e[0m Registry Emails : \e[96m#{emails.join(', ')}\e[0m" if emails.any?
  rescue StandardError => error
    puts "\e[33m[!]\e[0m RDAP Lookup Notice: #{error.message}"
  end

  def check_dmarc
    puts "\n\e[4;37m[2/2] - DMARC POLICY & SECURITY CONTACT EXTRACTION\e[0m"
    dmarc = Resolv::DNS.open do |dns| 
        dns.getresources("_dmarc.#{@domain}", Resolv::DNS::Resource::IN::TXT).map { |r| 
        r.strings.join }.first
    end 

    if dmarc.nil?
      puts "\e[91m[!]\e[0m DMARC Status    : \e[91mMISSING (Vulnerable to Email Spoofing / Phishing!)\e[0m"
      return
    end

    policy = dmarc[/p=([a-zA-Z]+)/i, 1]&.downcase
    mails  = dmarc.scan(/mailto:([^\s,;]+)/i).flatten.uniq

    puts "\e[92m[+]\e[0m DMARC Record    : #{dmarc}"
    puts "\e[92m[+]\e[0m Policy Status   : #{POLICIES[policy] || "\e[90mUnknown\e[0m"}"
    puts "\e[92m[+]\e[0m SOC / Report To : \e[96m#{mails.join(', ')}\e[0m" if mails.any?
  rescue StandardError => error
    puts "\e[31m[-]\e[0m DMARC Lookup Error: #{error.message}"
  end
end