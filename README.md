<div align="center">
  <img src="basedrecon_logo.png" alt="BasedRecon Logo" width="420" />

  <h3>Modular OSINT, Attack Surface Mapping & Digital Forensics Framework</h3>

  <p>
    <img src="https://img.shields.io/badge/Ruby-3.x-CC342D?style=flat-square&logo=ruby&logoColor=white" alt="Ruby" />
    <img src="https://img.shields.io/badge/Version-1.0.0-00C853?style=flat-square" alt="Version" />
    <img src="https://img.shields.io/badge/Modules-16%20OSINT%20%2F%20Forensics-1F2937?style=flat-square" alt="Modules" />
    <img src="https://img.shields.io/badge/Interface-Visual%20HUD%20%2B%20BSRConsole-00C853?style=flat-square" alt="Interface" />
  </p>

  <p>
    <a href="README.md">🇺🇸 English</a>
    |
    <a href="README.pt-BR.md">🇧🇷 Português (BR)</a>
  </p>
</div>

---

## Overview

**BasedRecon** is a Ruby-based OSINT and attack surface reconnaissance framework built for Red Teamers, threat analysts, and security researchers. Designed around a lightweight CLI architecture, it combines **16 specialized modules** across individual intelligence, corporate reconnaissance, network/infrastructure discovery, web inspection, and file metadata forensics.

It can be operated via a structured **Visual HUD Menu** (default) or switched on the fly to **BSRConsole**, an interactive Metasploit-style shell. Rather than relying on a single reconnaissance technique, BasedRecon combines multiple intelligence sources, public databases, search engines, DNS records, and technical inspection modules to build a broader picture of its targets.

## Live HTML Reports

The Massive Complete Recon module orchestrates multiple reconnaissance operations and generates a local, interactive HTML report with PDF export (`127.0.0.1:4444`).

<p align="center">
  <img src="images/report.png" alt="BasedRecon HTML Report" width="100%">
</p>

## CLI & Module Showcase

<table align="center">
  <tr>
    <td align="center" width="50%">
      <img src="images/example01.png" alt="Individual OSINT" width="100%">
    </td>
    <td align="center" width="50%">
      <img src="images/console.png" alt="Console" width="100%">
    </td>
  </tr>
  <tr>
    <td align="center" width="50%">
      <img src="images/example02.png" alt="Corporate Recon" width="100%">
    </td>
    <td align="center" width="50%">
      <img src="images/example03.png" alt="Network Recon" width="100%">
    </td>
  </tr>
  <tr>
    <td align="center" width="50%">
      <img src="images/example04.png" alt="Recon Module" width="100%">
    </td>
    <td align="center" width="50%">
      <img src="images/example05.png" alt="Recon Module" width="100%">
    </td>
  </tr>
  <tr>
    <td align="center" width="50%">
      <img src="images/example06.png" alt="Recon Module" width="100%">
    </td>
    <td align="center" width="50%">
      <img src="images/example07.png" alt="Recon Module" width="100%">
    </td>
  </tr>
</table>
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

### 1. Individual & Identity OSINT

Tools for discovering publicly available information associated with individuals and digital identities.

| Module | Description |
| :--- | :--- |
| **Username Recon** | Searches across 70+ major social networks and online platforms to identify profiles associated with a username. |
| **Email Footprint** | Checks known data breaches, Gravatar profiles, GitHub associations, and public PGP keyservers. |
| **Phone Lookup** | Extracts carrier and regional information, evaluates VoIP/burner indicators, checks public spam databases, and generates targeted Google Dorks. |
| **GitHub Leaker** | Analyzes public GitHub push events to extract commit author identities and email addresses from commit metadata. |

### 2. Corporate & Brand Intelligence

Corporate reconnaissance focused on organizational identity, infrastructure discovery, and publicly available business information.

| Module | Description |
| :--- | :--- |
| **CNPJ Corporate (BR)** | Retrieves Brazilian company registration information, federal status, share capital, and the Quadro de Sócios e Administradores (QSA). |
| **Corporate Identity** | Retrieves official RDAP registration information and analyzes DMARC policies to assess email authentication configurations. |
| **Admin Panel Search** | Searches websites for administrative interfaces using two built-in wordlists: Quick and Complete. |
| **ORG Dorks Generator** | Interactive TTY-based Google Dorks generator with specialized queries for public documents, configuration files, authentication portals, API documentation, directory listings, and more. |
| **CMS & WAF Technology Inspector** | Identifies CMS technologies, WAF/CDN signatures, and missing OWASP-related HTTP security headers. |
| **Massive Complete Recon** | Automated reconnaissance pipeline combining multiple OSINT and infrastructure checks, with a local Puma-powered HTML report server. |

### 3. Network & Infrastructure Reconnaissance

Network discovery and infrastructure intelligence for mapping domains, identifying exposed services, and analyzing network-related information.

| Module | Description |
| :--- | :--- |
| **Domain & Subdomains** | Maps DNS records (A, MX, NS, TXT/SPF) and performs passive subdomain discovery through Certificate Transparency and external discovery sources. |
| **Shodan Host Recon** | Enumerates open ports, identifies services and CPEs, checks vulnerability references through Shodan InternetDB, and provides an optional active Nmap scanning workflow. |
| **IP Geolocation & ASN** | Retrieves IP geolocation information, ISP details, geographical coordinates, and BGP ASN information. |
| **BSSID / MAC Inspector** | Analyzes BSSID/MAC addresses to identify hardware manufacturers through OUI lookup and inspect address properties. |
| **Fast Web Vuln Scanner** | Performs fast CVE lookups and checks for potential CORS misconfigurations and exposure of critical web resources. |

### 4. Metadata & File Forensics

Local file analysis for extracting information that may not be immediately visible to the user.

| Module | Description |
| :--- | :--- |
| **File Metadata** | Extracts EXIF metadata, author information, software signatures, device details, and embedded GPS coordinates from supported local files. |

### 5. Utilities & Configuration

| Module | Description |
| :--- | :--- |
| **API Key Manager** | Manages optional third-party API credentials, including Shodan API integration. |

---

## Architecture

BasedRecon follows a modular architecture in which reconnaissance capabilities are organized into independent modules and grouped by operational context.

```text
BasedRecon
│
├── Individual & Identity OSINT
│   ├── Username Recon
│   ├── Email Footprint
│   ├── Phone Lookup
│   └── GitHub Leaker
│
├── Corporate & Brand Intel
│   ├── CNPJ Corporate
│   ├── Corporate Identity
│   ├── Admin Panel Search
│   ├── ORG Dorks Generator
│   ├── CMS & WAF Inspector
│   └── Massive Complete Recon
│
├── Network & Infrastructure
│   ├── Domain & Subdomains
│   ├── Shodan Host Recon
│   ├── IP Geolocation & ASN
│   ├── BSSID / MAC Inspector
│   └── Fast Web Vuln Scanner
│
├── Metadata & File Forensics
│   └── File Metadata
│
└── Utilities
    └── API Key Manager
```

## Installation

### Requirements

- Ruby 3.x or newer
- Bundler
- Linux, macOS, or Windows environment
- Internet connection for online reconnaissance modules

### Setup

```bash
git clone [https://github.com/iblamemateus/basedrecon.git](https://github.com/iblamemateus/basedrecon.git)
cd basedrecon
ruby install.rb (for automatic install)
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
basedrecon > modules

AVAILABLE MODULES AND DESCRIPTION
1    individual/username    Searches for a username across 70+ main social networks
2    individual/email       Checks data breaches, Gravatar, GitHub, and PGP keys
3    individual/phone       Extracts carrier, burner risk, spam DBs, and deep dorks
4    individual/github      Extracts real author names and hidden emails from push events
5    corporate/cnpj         Retrieves partners (QSA), share capital, and federal status
6    corporate/identity     Maps official RDAP owner and DMARC policy
7    corporate/adminpanel   Search for admin pages using two wordlists (quick and complete)
8    corporate/dork         Interactive TTY selector for organization search dorks (docs, configs, logins, subdomains)
9    corporate/massive      [AUTO] Full OSINT pipeline + Live Local HTML Report Server
10   network/domain         Maps DNS records (A, MX, NS, SPF/TXT) and subdomains
11   network/shodan         Enumerates open ports, services, CVEs, and Nmap Active Scan
12   network/web            [ACTIVE] CMS & WAF/CDN detection, and OWASP headers
13   network/ip             Extracts physical coordinates, ISP, and BGP ASN details
14   network/bssid          Identifies hardware vendor (OUI) and MAC address properties from a BSSID
15   network/vuln           [ACTIVE] Fast CVE Lookup, CORS & Critical Files exposure
16   forensics/metadata     Extracts hidden EXIF, author, and GPS data from files

basedrecon > use 6
[*] Loaded module: corporate/identity
basedrecon (corporate/identity) > options

MODULE OPTIONS
  Module   : corporate/identity
  TARGET   : (not set)
  Expected : target company domain (e.g. company.com)

basedrecon (corporate/identity) > set target example.com
TARGET => example.com
basedrecon (corporate/identity) > run

[*] Querying Official RDAP Registry & Cloud Identity for: example.com

[1/2] - OFFICIAL RDAP REGISTRY DATA
[+] Domain Status   : client delete prohibited, client transfer prohibited, client update prohibited
[+] DNSSEC Signed?  : Yes
[+] Legal Owner/Org : RESERVED-Internet Assigned Numbers Authority
[+] Document / ID   : 376

[2/2] - DMARC POLICY & SECURITY CONTACT EXTRACTION
[+] DMARC Record    : v=DMARC1;p=reject;sp=reject;adkim=s;aspf=s
[+] Policy Status   : REJECT (Strict Anti-Spoofing Active)
basedrecon (corporate/identity) >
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
=======
# Clone the repository
git clone https://github.com/iblamemateus/basedrecon.git

# Enter the project directory
cd basedrecon

# Automatic setup Install dependencies
ruby install.rb

# Launch BasedRecon
ruby bin/basedrecon
```

## Responsible Usage

BasedRecon is intended for educational purposes, authorized security assessments, and legitimate OSINT investigations.
Only perform active reconnaissance, scanning, or security testing against systems and infrastructure you own or have explicit permission to assess.
Publicly indexed information and automated vulnerability indicators should always be manually verified before drawing security conclusions.

---

## Author

<div align="center">
  <br>
  <p>
    <code>Author <b><a href="https://github.com/iblamemateus">Matheus Vasconcelos</a></b> (@iblamemateus)</code><br>
    <code>IG: <b><a href="https://www.instagram.com/teusmann/">@teusmann</a></b></code>
  </p>
  <sub>Beyond the Surface. Into the Intelligence.</sub>
</div>
>>>>>>> 41ca8b2 (addition of new models, readme in Portuguese, and an interactive console + automatic installer)
