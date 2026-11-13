<div align="center">
  <img src="basedrecon_logo.png" alt="BasedRecon Logo" width="240">

  <h1>BasedRecon</h1>
  <p><strong>Modular OSINT & Attack Surface Reconnaissance Framework</strong></p>

  <p>
    <img src="https://img.shields.io/badge/ruby-3.x%2B-CC342D?style=flat-square&logo=ruby&logoColor=white" alt="Ruby">
    <img src="https://img.shields.io/badge/status-dev--v1.0-f59e0b?style=flat-square" alt="Version">
    <img src="https://img.shields.io/badge/license-MIT-58a6ff?style=flat-square" alt="License">
  </p>
</div>

---

**BasedRecon** is a fast, low-bloat reconnaissance framework built in pure Ruby. Instead of locking basic intelligence behind paid third-party subscriptions, it extracts actionable data from individuals, companies, and network infrastructure directly through official protocols 

## Live HTML (`Massive OSINT`)

<p align="center">
  <img src="images/report.png" alt="BasedRecon HTML Report" width="100%">
</p>

## CLI & Module Showcase

<table align="center">
  <tr>
    <td align="center" width="50%">
      <img src="images/example.png" alt="Main CLI" width="100%">
    </td>
    <td align="center" width="50%">
      <img src="images/example01.png" alt="Recon Module 1" width="100%">
    </td>
  </tr>
  <tr>
    <td align="center" width="50%">
      <img src="images/example02.png" alt="Recon Module 2" width="100%">
    </td>
    <td align="center" width="50%">
      <img src="images/example03.png" alt="Recon Module 3" width="100%">
    </td>
  </tr>
  <tr>
    <td align="center" width="50%">
      <img src="images/example04.png" alt="Recon Module 4" width="100%">
    </td>
    <td align="center" width="50%">
      <img src="images/example05.png" alt="Recon Module 5" width="100%">
    </td>
  </tr>
  <tr>
    <td align="center" width="50%">
      <img src="images/example06.png" alt="Recon Module 6" width="100%">
    </td>
    <td align="center" width="50%">
      <img src="images/example08.png" alt="Recon Module 8" width="100%">
    </td>
  </tr>
</table>

---

## Capabilities

<details open>
<summary><b>1. Individual & Identity OSINT</b></summary>
<br>

| Module | What it does |
| :--- | :--- |
| **Username Recon** | Multi-threaded profile enumeration across 75+ social networks and developer platforms. |
| **Email Footprint** | Checks known data breaches, Gravatar hashes, linked GitHub accounts, and public PGP keyservers. |
| **Phone Lookup** | Offline ITU-T carrier/region parsing, VoIP/burner detection, live spam DB scraping (`ShouldIAnswer`, `Tellows`), and automated Google Dorks. |
| **GitHub Commit Leaker** | Scans public push events to extract real author names and personal/corporate email addresses hardcoded in commit headers. |

</details>

<details open>
<summary><b>2. Corporate & Brand Intelligence</b></summary>
<br>

| Module | What it does |
| :--- | :--- |
| **Massive Osint module** | **Auto-Chaining Orchestrator:** Runs all corporate/network checks on a domain, pivots from RDAP to Federal Revenue records, and boots a local **Puma** web server (`127.0.0.1:4444`) with a filterable HTML report. |
| **Corporate Identity** | Queries official **RDAP** JSON records (bypassing port 43 blocks), audits `_dmarc` policies for spoofing risks (extracting SOC emails), and resolves **Microsoft 365 / Azure AD Tenant IDs**. |
| **CNPJ Corporate (BR)** | Pulls official company status, share capital, registered contacts, and the full Board of Partners (QSA). |
| **Cloud Bucket Hunter** | Multi-threaded permutation scanner for open (`200 OK`) or protected (`403`) AWS S3 and Google Cloud Storage buckets. |
| **Wayback Archive** | Hunts forgotten or deleted files (`.pdf`, `.xlsx`, `.env`, `.sql`, `.bak`) indexed by Archive.org's CDX API. |

</details>

<details open>
<summary><b>3. Network, Web & Attack Surface</b></summary>
<br>

| Module | What it does |
| :--- | :--- |
| **Domain & Subdomains** | Maps `A`, `MX`, `NS`, and `TXT/SPF` records alongside passive subdomain discovery via Certificate Transparency (`crt.sh`) and HackerTarget. |
| **Vuln & Exposure Sniper** | Multi-threaded checks for critical exposed files (`.env`, `.git/HEAD`, backups, Swagger, WP API), CORS misconfigurations, and banner-to-CVE lookup. |
| **Web & SSL Inspector** | Direct TLS handshake on port `443` to extract live X.509 SANs, WAF/CDN signatures, CMS fingerprints, and missing OWASP headers. |
| **Shodan + Nmap** | Enumerates open ports, CPEs, and CVEs via Shodan InternetDB (keyless), with an optional active scan hook via `ruby-nmap`. |
| **IP & BSSID Geolocation** | Maps physical coordinates (with direct Google Maps links), BGP ASN details, and physical Wi-Fi router locations via MAC address (BSSID). |

</details>

<details>
<summary><b>4. Forensics & Utilities</b></summary>
<br>

| Module | What it does |
| :--- | :--- |
| **File Metadata** | Extracts hidden EXIF data, device/software signatures, author names, and GPS coordinates from local files. |
</details>

---

## Install Framework

```bash
# 1. Clone the repository
git clone https://github.com/iblamemateus/basedrecon.git
cd basedrecon

# 2. Install dependencies
bundle install

# 3. Launch BasedRecon
ruby bin/basedrecon
````
<div align="center">
  <br>
  <p>
    <code>Author <b><a href="https://github.com/iblamemateus">Matheus Vasconcelos</a></b> (@iblamemateus)</code>
  </p>
  <sub>Beyond the Surface. Into the Intelligence.</sub>
</div>
