# IP Geolocation & ASN (`network/ip`)

Retrieves IP geolocation information, ISP details, geographical
coordinates, and BGP ASN information for an IP address or domain.

- **Source:** `lib/based_recon/modules/network/ipgeolocate.rb`
  (`IPGeolocate`)

## Purpose

Locate an IP address on the map and identify who operates it. The module
resolves the target to an IP, queries the ipwho.is service, and prints the
returned geolocation and network fields plus a Google Maps link for the
coordinates.

## Inputs

| Input | Format |
| --- | --- |
| `TARGET` | An IPv4 address (for example `8.8.8.8`), a domain (for example `example.com`), or a URL — the scheme and path are stripped before lookup |

In the console the expected input is shown as `target IP`. A domain is
resolved to an IP with DNS; if it cannot be resolved the module prints
`[-] Could not resolve domain '<domain>' to an IP.` and stops.

## How to run

- **Visual HUD menu:** launch `ruby bin/basedrecon` and pick
  **IP Geolocation & ASN**.
- **Console:** launch `ruby bin/basedrecon --console`, then:

```text
basedrecon > use network/ip
basedrecon (network/ip) > set target 8.8.8.8
basedrecon (network/ip) > run
```

## Example output

The output format is fixed by the module; the values below are
illustrative. The exact fields printed depend on the ipwho.is response:
every returned field is printed on its own `[+] Field : value` line,
followed by the `connection` block.

```text
- IP GEOLOCATION & ASN RECON

[+] Ip                : 8.8.8.8
[+] Type              : IPv4
[+] Country           : United States
[+] Region            : California
[+] City              : Mountain View
[+] Latitude          : 37.4056
[+] Longitude         : -122.0775
[+] Timezone          : America/Los_Angeles
[+] Isp               : Google LLC
[+] Org               : Google LLC
[+] Asn               : AS15169
-------------------------------------------------------
[*] Google Maps URL   : https://www.google.com/maps?q=37.4056,-122.0775
[?] Open location in browser now?
```

If the target is invalid or private, the module reports it instead:

```text
[-] IP '10.0.0.1' is invalid or private! (Reserved IP address)
```

## API keys

None. ipwho.is is queried without a key.

## Notes

- After the results the module asks whether to open the Google Maps link
  in a browser (default No).
- The module makes a live request to ipwho.is, so it needs internet
  access.
