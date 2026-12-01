<div align="center">
  <img src="basedrecon_logo.png" alt="BasedRecon Logo" width="420" />

  <h3>Modular OSINT, Attack Surface Mapping & Digital Forensics Framework</h3>

  <p>
    <img src="https://img.shields.io/badge/Ruby-3.x-CC342D?style=flat-square&logo=ruby&logoColor=white" alt="Ruby" />
    <img src="https://img.shields.io/badge/Version-1.0.0-00C853?style=flat-square" alt="Version" />
    <img src="https://img.shields.io/badge/Modules-16%20OSINT%20%2F%20Forensics-1F2937?style=flat-square" alt="Modules" />
    <img src="https://img.shields.io/badge/Interface-Visual%20HUD%20%2B%20BSRConsole-00C853?style=flat-square" alt="Interface" />
  </p>
</div>

---

## Overview

**BasedRecon** is a Ruby-based OSINT and reconnaissance framework built for Red Teamers, threat analysts, and security researchers. It combines **16 specialized modules** across identity intelligence, corporate footprinting, network/infrastructure recon, and file metadata forensics.

It can be operated via a structured **Visual HUD Menu** (default) or switched on the fly to **BSRConsole**, an interactive Metasploit-style shell.

---

## Screenshots

| | | |
| :---: | :---: | :---: |
| ![Main HUD](images/example01.png) | ![Module Preview 02](images/example02.png) | ![Module Preview 03](images/example03.png) |
| ![Module Preview 04](images/example04.png) | ![Module Preview 05](images/example05.png) | ![Module Preview 06](images/example06.png) |
| ![Module Preview 07](images/example07.png) | ![Massive HTML Report](images/report.png) | ![BSRConsole](images/console.png) |
| ![NMAP complete automatic scan](images/example08.png) |

---

## Installation & Dependencies

### Core Requirements
* **Ruby** `>= 3.0`
* **Bundler** (`gem install bundler`)

### Recommended External Dependencies
BasedRecon runs out of the box for most passive OSINT checks, but installing the tools below unlocks full forensics and active reconnaissance capabilities:

| Dependency | Purpose |
| :--- | :--- |
| **`exiftool`** | Required by the **File Metadata** forensics module (`forensics/metadata`) to extract EXIF, author, device, and GPS data |
| **`nmap`** | Enables optional active port & service scanning hooks inside **Shodan Host Recon** (`network/shodan`) |

Quick install for external tools:
* **Debian / Ubuntu / Kali:** `sudo apt update && sudo apt install -y libimage-exiftool-perl nmap`
* **Arch Linux:** `sudo pacman -S perl-image-exiftool nmap`
* **macOS (Homebrew):** `brew install exiftool nmap`
* **Windows (Winget):** `winget install OliverBetz.ExifTool Insecure.Nmap`

### Setup

```bash
git clone [https://github.com/iblamemateus/basedrecon.git](https://github.com/iblamemateus/basedrecon.git)
cd basedrecon
bundle install
```

---

## Usage

### Visual HUD Mode (Default)

```bash
ruby bin/basedrecon
```

> **Tip:** Optional third-party API keys (such as Shodan) can be configured directly via the **API Key Manager** inside the Visual HUD menu.

### CLI Flags

| Flag | Description |
| :--- | :--- |
| *(none)* | Launches the interactive **Visual HUD Menu** |
| `-c`, `--console` | Launches the **Interactive Console (`BSRConsole`)** |
| `-h`, `--help` | Displays usage help and module overview |
| `-v`, `--version` | Prints the current version |

---

## Interactive Console (BSRConsole)

For faster workflows and rapid pivoting across modules, BasedRecon includes **BSRConsole** — a lightweight, Metasploit-style interactive shell. Your `TARGET` persists when switching modules, allowing you to chain multiple OSINT checks without re-entering inputs, and you can jump back into the Visual HUD at any time using `run menu`.

### Launch

```bash
ruby bin/basedrecon --console
```

### Example Workflow

```text
basedrecon (network/web) > back
basedrecon > modules

AVAILABLE MODULES AND DESCRIPTION
1    individual/username    Searches for a username across 70+ main social networks
2    individual/email       Checks data breaches, Gravatar, GitHub, and PGP keys
3    individual/phone       Extracts carrier, burner risk, spam DBs, and deep dorks
4    individual/github      Extracts real author names and hidden emails from push events
5    corporate/cnpj         Retrieves partners (QSA), share capital, and federal status
6    corporate/identity     Maps official RDAP owner and DMARC policy
7    corporate/buckets      Enumerates public & protected AWS S3 and Google Cloud buckets
8    corporate/wayback      Hunts deleted PDFs, spreadsheets, and configs in Archive.org
9    corporate/massive      [AUTO] Full OSINT pipeline + Live Local HTML Report Server
10   network/domain         Maps DNS records (A, MX, NS, SPF/TXT) and subdomains
11   network/shodan         Enumerates open ports, services, CVEs, and Nmap Active Scan
12   network/web            [ACTIVE] Live TLS SANs, WAF/CDN detection, and OWASP headers
13   network/ip             Extracts physical coordinates, ISP, and BGP ASN details
14   network/bssid          Geolocates physical wireless routers via MAC address (BSSID)
15   network/vuln           [ACTIVE] Fast CVE Lookup, CORS & Critical Files exposure
16   forensics/metadata     Extracts hidden EXIF, author, and GPS data from files

basedrecon > use 13
[*] Loaded module: network/ip
basedrecon (network/ip) > set target 8.8.8.8
TARGET => 8.8.8.8
basedrecon (network/ip) > run

- IP GEOLOCATION & ASN RECON

[+] Ip                : 8.8.8.8
[+] Type              : IPv4
[+] Continent         : North America
[+] Country           : United States
[+] Country code      : US
[+] Region            : California
[+] City              : San Jose
[+] Latitude          : 37.3393939
[+] Longitude         : -121.8949553
[+] Readme            : https://ipwhois.io/docs
[+] Asn               : 15169
[+] Org               : Google LLC
[+] Isp               : Google LLC
[+] Domain            : google.com
-------------------------------------------------------
[*] Google Maps URL   : https://www.google.com/maps?q=37.3393939,-121.8949553

[?] Open location in browser now? (y/N)
```

### Console Commands

| Command | Description |
| :--- | :--- |
| `modules` | Lists all 16 OSINT & forensics modules with index numbers |
| `use <path \| #>` | Loads a module by path (e.g., `individual/github`) or index (e.g., `use 4`) |
| `set TARGET <value>` | Sets the target value (kept across module switches) |
| `options` | Displays the loaded module, current `TARGET`, and expected input format |
| `run` / `exploit` | Executes the active module |
| `run menu` / `menu` | Opens the Visual HUD Menu |
| `back` | Unloads the active module |
| `clear` | Clears the terminal screen |
| `exit` / `quit` | Exits BasedRecon |

---

## Modules

### Individual & Identity OSINT
| Console Path | Module | Description |
| :--- | :--- | :--- |
| `individual/username` | **Username Recon** | Searches for a username across 70+ social networks |
| `individual/email` | **Email Footprint** | Checks data breaches, Gravatar, GitHub, and PGP keys |
| `individual/phone` | **Phone Lookup** | Extracts carrier, burner risk, spam DBs, and deep dorks |
| `individual/github` | **GitHub Leaker** | Extracts real author names and hidden emails from push events |

### Corporate & Brand Intelligence
| Console Path | Module | Description |
| :--- | :--- | :--- |
| `corporate/cnpj` | **CNPJ Corporate (BR)** | Retrieves partners (QSA), share capital, and federal status |
| `corporate/identity` | **Corporate Identity** | Maps official RDAP owner and DMARC policy |
| `corporate/buckets` | **Cloud Bucket Hunter** | Enumerates public & protected AWS S3 and Google Cloud buckets |
| `corporate/wayback` | **Wayback Shadow Archive** | Hunts deleted PDFs, spreadsheets, and configs in Archive.org |
| `corporate/massive` | **Massive Complete Recon** | `[AUTO]` Full OSINT pipeline + Live Local HTML Report Server |

### Network & Infrastructure
| Console Path | Module | Description |
| :--- | :--- | :--- |
| `network/domain` | **Domain & Subdomains** | Maps DNS records (A, MX, NS, SPF/TXT) and subdomains |
| `network/shodan` | **Shodan Host Recon** | Enumerates open ports, services, CVEs, and Nmap Active Scan |
| `network/web` | **Web & SSL Inspector** | `[ACTIVE]` Live TLS SANs, WAF/CDN detection, and OWASP headers |
| `network/ip` | **IP Geolocation & ASN** | Extracts physical coordinates, ISP, and BGP ASN details |
| `network/bssid` | **Wi-Fi / BSSID Tracker** | Geolocates physical wireless routers via MAC address (BSSID) |
| `network/vuln` | **Fast Web Vuln Scanner** | `[ACTIVE]` Fast CVE Lookup, CORS & Critical Files exposure |

### Metadata & File Forensics
| Console Path | Module | Description |
| :--- | :--- | :--- |
| `forensics/metadata` | **File Metadata** | Extracts hidden EXIF, author, and GPS data from local files |

---

## Legal Disclaimer

BasedRecon is built strictly for **educational purposes, authorized security assessments, and defensive research**. The developer assumes no responsibility for any misuse, damages, or privacy violations resulting from the use of this tool. You are solely responsible for your own actions and agree to operate within applicable legal boundaries.
