# Shodan Host Recon (`network/shodan`)

Enumerates open ports, identifies services and CPEs, checks vulnerability
references through Shodan InternetDB, and optionally runs an active Nmap
probe.

- **Source:** `lib/based_recon/modules/network/shodan.rb`
  (`ShodanHost`)

## Purpose

Map what a host exposes to the internet: which ports are open, what
services answer on them, and whether any known CVEs are attached to it.
The work runs in three phases — a free InternetDB lookup, a deeper Shodan
API lookup (needs a key), and an optional active Nmap probe.

## Inputs

| Input | Format |
| --- | --- |
| `TARGET` | An IPv4 address or a hostname/domain (for example `93.184.216.34` or `example.com`). A URL scheme, path, or trailing port is stripped before lookup |

In the console the expected input is shown as `target IP or host`. A
domain is resolved to IPv4 with DNS; if it resolves to several addresses
the module asks which one to use.

## How to run

- **Visual HUD menu:** launch `ruby bin/basedrecon` and pick
  **Shodan Host Recon**.
- **Console:** launch `ruby bin/basedrecon --console`, then:

```text
basedrecon > use network/shodan
basedrecon (network/shodan) > set target example.com
basedrecon (network/shodan) > run
```

## What it reports

### 1/3 — Shodan InternetDB (no API key needed)

- Hostnames and tags. A `cdn` or `cloud` tag prints a warning that the
  target may sit behind a reverse proxy or WAF.
- Open ports. Critical ports are highlighted: FTP 21, SSH 22, Telnet 23,
  SMTP 25, SMB 445, MSSQL 1433, MySQL 3306, RDP 3389, PostgreSQL 5432,
  VNC 5900, Redis 6379, MongoDB 27017.
- Detected technologies (CPEs).
- Flagged CVEs: up to 12 are listed, each linked to its NVD page; any
  further CVEs are counted.

### 2/3 — Shodan API (API key required)

- Organisation, ISP/ASN, location, OS, and last scan date.
- One line per service with product/version and the first line of its
  banner (truncated to 90 characters).

### 3/3 — Active service probe (optional)

- The module asks `Run active service probe on target host?`
  (default No).
- Needs `nmap` installed. As root it runs a stealth SYN scan with OS
  detection; otherwise a slower connect scan without OS detection.
- Probes the ports found by InternetDB (or common ports if none were
  found) and prints a table of confirmed open services plus a summary
  (open / new vs Shodan / critical).

## Example output

The output format is fixed by the module; the values below are
illustrative. This is the no-API-key path:

```text
[*] Resolving DNS for 'example.com'...
[+] Resolved to: 93.184.216.34

[1/3] - SHODAN BASIC RECON (93.184.216.34)
[+] Hostnames    : example.com
[+] Tags         : None

--- Open Ports (2) ---
  80  |  443

--- Detected Technologies (CPEs) ---
  -> <CPE identifier, for example cpe:2.3:a:vendor:product:1.0:*:*:*:*:*:*:*>

[+] Vulnerabilities: 0 CVEs flagged in InternetDB.

[!] Tip: Set a Shodan API Key in 'API KEY MANAGER' to unlock ISP, Geo-IP & Service Banners.
```

With a Shodan API key configured, a `[2/3] - SHODAN DEEP SERVICE
BANNERS` section follows:

```text
[2/3] - SHODAN DEEP SERVICE BANNERS
[+] Organization : Example Org
[+] ISP / ASN    : Example ISP (AS12345)
[+] Location     : Example City, Example Country
[+] OS Detected  : Unknown
[+] Last Scanned : 2026-12-01

--- Active Service Fingerprints ---
[Port 443/tcp] Example Server 1.0
  Banner: HTTP/1.1 200 OK
```

## API keys

- **Shodan API key — optional.** Without it only phase 1/3 (InternetDB)
  runs. With it, phase 2/3 unlocks.
- Set it in the **API Key Manager** (Visual HUD menu, Utilities). The
  key is validated against Shodan (`api-info`) before it is saved, stored
  in `.api_keys.json` with `0600` permissions, and masked as `key=***`
  in error messages.

## Notes

- InternetDB lookups need no key; the full Shodan API does.
- The active probe needs `nmap`; without root it uses a connect scan and
  skips OS detection.
- Service banners are truncated to 90 characters; at most 12 CVEs are
  listed (further ones are counted).
