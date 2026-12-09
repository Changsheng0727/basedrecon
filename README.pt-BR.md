 <div align="center">
  <img src="basedrecon_logo.png" alt="BasedRecon Logo" width="240">

  <h1>BasedRecon</h1>
  <p><strong>Framework Modular de OSINT e Reconhecimento de Superfície de Ataque</strong></p>

  <p>
    <img src="https://img.shields.io/badge/ruby-3.x%2B-CC342D?style=flat-square&logo=ruby&logoColor=white" alt="Ruby">
    <img src="https://img.shields.io/badge/versão-v1.0.0-f59e0b?style=flat-square" alt="Versão">
    <img src="https://img.shields.io/badge/license-MIT-58a6ff?style=flat-square" alt="Licença">
  </p>

  <p>
    <a href="README.md">🇺🇸 English</a> |
    <strong>🇧🇷 Português</strong>
  </p>
</div>

---

**BasedRecon** é um framework modular de OSINT e reconhecimento de superfície de ataque desenvolvido em Ruby. Construído sobre uma arquitetura CLI leve, reúne inteligência individual, reconhecimento corporativo, descoberta de redes, inspeção web e análise forense de arquivos em um único conjunto de ferramentas.

Em vez de depender de uma única técnica de reconhecimento, o BasedRecon combina diferentes fontes de inteligência, bancos de dados públicos, mecanismos de busca, registros DNS e módulos de inspeção técnica para construir uma visão mais abrangente dos seus alvos.

## Relatórios HTML em Tempo Real

O módulo Massive Complete Recon coordena múltiplas operações de reconhecimento e gera um relatório HTML local e interativo.

<p align="center">
  <img src="images/report.png" alt="Relatório HTML do BasedRecon" width="100%">
</p>

## Demonstração da CLI/Console e dos Módulos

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

## Funcionalidades

### 1. OSINT Individual e Identidade Digital

Ferramentas para descobrir informações publicamente disponíveis associadas a indivíduos e identidades digitais.

| Módulo | Descrição |
| :--- | :--- |
| **Username Recon** | Pesquisa nomes de usuário em mais de 70 das principais redes sociais e plataformas online para identificar perfis associados. |
| **Email Footprint** | Consulta vazamentos de dados conhecidos, perfis Gravatar, associações com GitHub e servidores públicos de chaves PGP. |
| **Phone Lookup** | Extrai informações de operadora e região, avalia indicadores de VoIP/burner, consulta bancos públicos de spam e gera Google Dorks direcionadas. |
| **GitHub Leaker** | Analisa eventos públicos de push do GitHub para extrair identidades de autores de commits e endereços de e-mail presentes nos metadados. |

### 2. Inteligência Corporativa e de Marcas

Reconhecimento corporativo voltado à identificação organizacional, descoberta de infraestrutura e obtenção de informações empresariais publicamente disponíveis.

| Módulo | Descrição |
| :--- | :--- |
| **CNPJ Corporate (BR)** | Obtém informações cadastrais de empresas brasileiras, situação perante os órgãos federais, capital social e Quadro de Sócios e Administradores (QSA). |
| **Corporate Identity** | Obtém informações oficiais de registro RDAP e analisa políticas DMARC para avaliar configurações de autenticação de e-mail. |
| **Admin Panel Search** | Pesquisa interfaces administrativas em websites utilizando <b>Threads</b> para maior velocidade em conjunto de duas wordlists integradas: Quick e Complete. |
| **ORG Dorks Generator** | Gerador interativo de Google Dorks baseado em TTY, com consultas especializadas para documentos públicos, arquivos de configuração, portais de autenticação, documentação de APIs, listagens de diretórios e muito mais. |
| **CMS & WAF Technology Inspector** | Identifica tecnologias CMS, assinaturas de WAF/CDN e cabeçalhos HTTP de segurança relacionados às recomendações OWASP que estejam ausentes. |
| **Massive Complete Recon** | Pipeline automatizado de reconhecimento que combina múltiplas verificações de OSINT e infraestrutura, com um servidor local de relatórios HTML baseado em Puma. |

### 3. Reconhecimento de Redes e Infraestrutura

Descoberta de redes e inteligência de infraestrutura para mapear domínios, identificar serviços expostos e analisar informações relacionadas à rede.

| Módulo | Descrição |
| :--- | :--- |
| **Domain & Subdomains** | Mapeia registros DNS (A, MX, NS, TXT/SPF) e realiza descoberta passiva de subdomínios por meio de Certificate Transparency e fontes externas de descoberta. |
| **Shodan Host Recon** | Enumera portas abertas, identifica serviços e CPEs, consulta referências de vulnerabilidades através do Shodan InternetDB e oferece um fluxo opcional de varredura ativa com Nmap. |
| **IP Geolocation & ASN** | Obtém informações de geolocalização de IPs, detalhes de provedores de internet, coordenadas geográficas e informações de ASN via BGP. |
| **BSSID / MAC Inspector** | Analisa endereços BSSID/MAC para identificar fabricantes de hardware por meio de consultas OUI e inspecionar propriedades dos endereços. |
| **Fast Web Vuln Scanner** | Executa consultas rápidas de CVEs e verifica possíveis configurações incorretas de CORS e exposição de recursos web críticos. |

### 4. Metadados e Análise Forense de Arquivos

Análise de arquivos locais para extrair informações que podem não estar imediatamente visíveis ao usuário.

| Módulo | Descrição |
| :--- | :--- |
| **File Metadata** | Extrai metadados EXIF, informações de autoria, assinaturas de software, detalhes de dispositivos e coordenadas GPS incorporadas em arquivos locais compatíveis. |

### 5. Utilitários e Configurações

| Módulo | Descrição |
| :--- | :--- |
| **API Key Manager** | Gerencia credenciais opcionais de APIs de terceiros, incluindo a integração com a API do Shodan. |

---

## Arquitetura

O BasedRecon segue uma arquitetura modular na qual as funcionalidades de reconhecimento são organizadas em módulos independentes e agrupadas por contexto operacional.

```text
BasedRecon
│
├── OSINT Individual e Identidade Digital
│   ├── Username Recon
│   ├── Email Footprint
│   ├── Phone Lookup
│   └── GitHub Leaker
│
├── Inteligência Corporativa e de Marcas
│   ├── CNPJ Corporate
│   ├── Corporate Identity
│   ├── Admin Panel Search
│   ├── ORG Dorks Generator
│   ├── CMS & WAF Inspector
│   └── Massive Complete Recon
│
├── Redes e Infraestrutura
│   ├── Domain & Subdomains
│   ├── Shodan Host Recon
│   ├── IP Geolocation & ASN
│   ├── BSSID / MAC Inspector
│   └── Fast Web Vuln Scanner
│
├── Metadados e Análise Forense
│   └── File Metadata
│
└── Utilitários
    └── API Key Manager
```

## Instalação

### Requisitos

- Ruby 3.x ou superior
- Bundler
- Ambiente Linux, macOS ou Windows
- Conexão com a internet para os módulos de reconhecimento online

### Instalar como gem

```bash
gem install basedrecon
basedrecon --help
```

Para instalar a partir de um gem compilado localmente:

```bash
gem build basedrecon.gemspec
gem install ./basedrecon-1.0.0.gem
```
### Configuração

```bash
# Clone o repositório
git clone https://github.com/iblamemateus/basedrecon.git

# Entre no diretório do projeto
cd basedrecon

# Execute o instalador automático (recomendado)
ruby install.rb

# Execute o BasedRecon
ruby bin/basedrecon
```

## Uso Responsável

O BasedRecon é destinado a fins educacionais, avaliações de segurança autorizadas e investigações legítimas de OSINT.
Realize atividades de reconhecimento ativo, varredura ou testes de segurança somente em sistemas e infraestruturas que você possui ou para os quais tenha autorização explícita de avaliação.
---

## Autor

<div align="center">
  <br>
  <p>
    <code>Author <b><a href="https://github.com/iblamemateus">Matheus Vasconcelos</a></b> (@iblamemateus)</code><br>
    <code>IG: <b><a href="https://www.instagram.com/teusmann/">@teusmann</a></b></code>
  </p>
  <sub>Beyond the Surface. Into the Intelligence.</sub>
</div>
