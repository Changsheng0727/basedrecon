<div align="center">
  <img src="basedrecon_logo.png" alt="BasedRecon Logo" width="260">

  <h1>BasedRecon</h1>
  <p><strong>Modular OSINT & Attack Surface Reconnaissance Framework in Ruby</strong></p>

  <p>
    <img src="https://img.shields.io/badge/ruby-3.x%2B-CC342D?style=flat-square&logo=ruby&logoColor=white" alt="Ruby">
    <img src="https://img.shields.io/badge/version-1.0.0-2ea043?style=flat-square" alt="Version">
    <img src="https://img.shields.io/badge/license-MIT-58a6ff?style=flat-square" alt="License">
  </p>
</div>

---

**BasedRecon** is a terminal-based reconnaissance framework built in pure Ruby. It focuses on extracting actionable intelligence from individuals, corporate entities, and network infrastructure using official public protocols.
## Preview

<table align="center">
  <tr>
    <td align="center" width="50%">
      <img src="images/example.png" alt="Main CLI" width="100%">
      <br>
    </td>
    <td align="center" width="50%">
      <img src="images/example_2.png" alt="Individual OSINT" width="100%">
      <br>
    </td>
  </tr>
  <tr>
    <td align="center" width="50%">
      <img src="images/example_3.png" alt="Corporate Intel" width="100%">
      <br>
    </td>
    <td align="center" width="50%">
      <img src="images/example_4.png" alt="Network Recon" width="100%">
      <br
    </td>
  </tr>
  <tr>
    <td colspan="2" align="center">
      <img src="images/example_5.png" alt="Massive Scanner" width="90%">
      <br>
    </td>
  </tr>
</table>

---

## Capabilities & Modules

Click on each category below to view the technical breakdown of its modules:

<details open>
<summary><b>1. Individual & Identity OSINT</b> <code>modules/individual/</code></summary>
<br>

| Module | Class | Technical Workflow |
| :--- | :--- | :--- |
| **Username Recon** | `UsernameFinder` | Multi-threaded enumeration across 75+ social networks and developer platforms. |
| **Email Footprint** | `EmailFootprint` | Checks known data breaches, Gravatar hashes, GitHub accounts, and public PGP keyservers. |
| **Phone Lookup** | `PhoneLookup` | Offline ITU-T carrier/region parsing, VoIP/burner detection, live spam DB scraping (`ShouldIAnswer`, `Tellows`), and automated Google Dorks. |
| **GitHub Commit Leaker** | `GitCommitRecon` | Parses public git push events to extract real author names and raw email addresses hardcoded in commit headers. |

</details>

<details open>
<summary><b>2. Corporate & Brand Intelligence</b> <code>modules/corporate/</code></summary>
<br>

| Module | Class | Technical Workflow |
| :--- | :--- | :--- |
| **CNPJ Corporate (BR)** | `CNPJRecon` | Queries Federal Revenue records for legal status, share capital, registered contacts, and the Board of Partners (QSA). |
| **Corporate Identity** | `CorporateIdentity` | Queries official **RDAP** JSON endpoints (bypassing port 43 blocks), audits `_dmarc` records for spoofing risks (extracting SOC emails)
| **Wayback Archive** | `WaybackRecon` | Queries Archive.org's CDX API for deleted or forgotten files (`.pdf`, `.xlsx`, `.env`, `.sql`, `.bak`) under the target domain. |
| **Massive Scanner** | `MassiveScanner` | **Auto-Chaining Orchestrator:** Runs DNS, WAF, CMS, and Shodan checks, extracts the company's CNPJ via RDAP to pull partner names, and starts a local HTTP server (`127.0.0.1:8080`) with an HTML dossier. |

</details>

<details open>
<summary><b>3. Network & Infrastructure</b> <code>modules/network/</code></summary>
<br>

| Module | Class | Technical Workflow |
| :--- | :--- | :--- |
| **Domain & Subdomains** | `DomainRecon` | Extracts `A`, `MX`, `NS`, and `TXT/SPF` records and enumerates subdomains via Certificate Transparency (`crt.sh`) and HackerTarget. |
| **Shodan Host Recon** | `ShodanHost` | Enumerates open ports, CPEs, and CVEs via Shodan InternetDB (keyless), with an optional active scan hook using `ruby-nmap`. |
| **Web & SSL Inspector** | `ActiveWebInspector` | Direct TLS socket handshake on port `443` to extract live X.509 SANs, WAF/CDN signatures, CMS fingerprints, and OWASP headers. |
| **IP Geolocation & ASN** | `IPGeolocate` | Maps physical coordinates (with direct Google Maps links), ISP, and BGP Autonomous System numbers. |
| **Wi-Fi / BSSID Tracker** | `BssidTracker` | Geolocates physical wireless routers worldwide via MAC address (BSSID). |

</details>

<details>
<summary><b>4. Forensics & Utilities</b> <code>modules/utils/</code></summary>
<br>

| Module | Class | Technical Workflow |
| :--- | :--- | :--- |
| **File Metadata** | `Metadata` | Extracts hidden EXIF data, camera/software signatures, author names, and GPS coordinates from local files. |
| **API Key Manager** | `ApiKeyManager` | Local credential storage (`0600` file permissions) for optional integrations like the full Shodan API. |

</details>

---

## Project Structure

```text
basedrecon/
├── bin/
│   └── basedrecon                 # CLI executable entrypoint
├── data/
│   └── *.txt                      # Context-aware ASCII banners
├── lib/
│   └── based_recon/
│       ├── core.rb                # Dynamic module auto-loader & interactive router
│       └── modules/
│           ├── individual/        # People, emails, phones, and usernames
│           ├── corporate/         # Companies, RDAP, cloud buckets, and auto-orchestrator
│           ├── network/           # DNS, SSL/WAF, Shodan/Nmap, and BSSIDs
│           └── utils/             # File forensics and local configuration
└── reports/                       # Generated HTML dossiers
