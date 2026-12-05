# frozen_string_literal: true

require "net/http"
require "uri"

class BssidTracker
  OUI_VENDORS = {
    "00:0C:29" => "VMware",
    "00:50:56" => "VMware",
    "DC:A6:32" => "Raspberry Pi Trading",
    "B8:27:EB" => "Raspberry Pi Foundation",
    "F4:F2:6D" => "TP-Link",
    "50:C7:BF" => "TP-Link",
    "E8:94:F6" => "TP-Link",
    "24:A4:3C" => "Ubiquiti Networks",
    "78:8A:20" => "Ubiquiti Networks",
    "4C:5E:0C" => "Routerboard / MikroTik",
    "D4:CA:6D" => "Routerboard / MikroTik"
  }.freeze

  def initialize(target); @target = target.to_s.strip; end

  def run
    bssid = normalize_mac(@target)
    unless bssid
      puts "\e[31m[-]\e[0m Invalid BSSID/MAC format. Expected e.g. 00:11:22:33:44:55"
      return
    end

    oui    = bssid[0, 8]
    vendor = OUI_VENDORS[oui] || lookup_vendor_online(oui) || "Unknown Vendor"
    flags  = analyze_mac_flags(bssid)

    puts "\n\e[92m[*]\e[0m BSSID Target : #{bssid}"
    puts "    OUI Prefix   : #{oui}"
    puts "    Vendor       : #{vendor}"
    puts "    Address Type : #{flags[:scope]} / #{flags[:transmission]}"
  end

  private

  def normalize_mac(raw)
    cleaned = raw.upcase.gsub(/[^0-9A-F]/, "")
    return nil unless cleaned.length == 12

    cleaned.scan(/../).join(":")
  end

  def analyze_mac_flags(bssid)
    first_octet = bssid.split(":").first.to_i(16)
    multicast   = (first_octet & 0x01) != 0
    local_admin = (first_octet & 0x02) != 0

    {
      transmission: multicast ? "Multicast / Group" : "Unicast",
      scope: local_admin ? "Locally Administered (Private/Randomized)" : "Universally Administered (OUI)"
    }
  end

  def lookup_vendor_online(oui)
    uri = URI("https://api.macvendors.com/#{URI.encode_www_form_component(oui)}")
    http = Net::HTTP.new(uri.host, uri.port)
    http.use_ssl = true
    http.open_timeout = 3
    http.read_timeout = 4

    res = http.get(uri.request_uri)
    return nil unless res.is_a?(Net::HTTPSuccess)

    body = res.body.to_s.strip
    return nil if body.empty? || body.match?(/not found|error/i)

    body
  rescue StandardError
    return nil
  end
end