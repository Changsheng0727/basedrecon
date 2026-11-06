require "uri"
require "json"

class CNPJRecon
    def initialize(cnpj)
        @cnpj = cnpj.gsub(/[^\d]/, "")
    end 
    
    def run 
    if @cnpj.length != 14
      puts "\e[31m[-] Invalid CNPJ format. Must contain 14 digits.\e[0m"
      return
    end

    puts "\e[32m\n[*] Querying corporate records for CNPJ: #{@cnpj}...\e[0m\n\n"
    url = "https://brasilapi.com.br/api/cnpj/v1/#{@cnpj}"

    begin
      response = URI.open(url, 
      "User-Agent" => "Mozilla/5.0 (Linux; Android 10; K) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/155.0.0.0 Safari/537.36", 
      read_timeout: 10).read
     
      json_data = JSON.parse(response)

      relatory(json_data)
      json_data
      gets
    rescue OpenURI::HTTPError => error
      if e.message.include?("404")
        puts "\e[31m[-] CNPJ not found in federal database.\e[0m"
      else
        puts "\e[31m[-] HTTP Error: #{error.message}\e[0m"
      end
    rescue StandardError => e
      puts "\e[31m[-] Connection error: #{error.message}\e[0m"
    end
  end

  private
  def relatory(d)
    puts "\e[4;37m[1/3] - CORPORATE OVERVIEW\e[0m"
    puts "\e[32m[+]\e[0m Legal Name     : #{d['razao_social']}"
    puts "\e[32m[+]\e[0m Trade Name     : #{d['nome_fantasia'].to_s.empty? ? 'N/A' : d['nome_fantasia']}"
    puts "\e[32m[+]\e[0m Status         : #{d['descricao_situacao_cadastral']} (Since #{d['data_situacao_cadastral']})"
    puts "\e[32m[+]\e[0m Opening Date   : #{d['data_inicio_atividade']}"
    puts "\e[32m[+]\e[0m Share Capital  : R$ #{d['capital_social']}"
    puts "\e[32m[+]\e[0m Main Activity  : #{d['cnae_fiscal_descricao']}"

    puts "\n\e[4;37m[2/3] - CONTACT & LOCATION\e[0m"
    puts "\e[32m[+]\e[0m Phone          : #{d['ddd_telefone_1']}"
    puts "\e[32m[+]\e[0m Email          : #{d['email'].to_s.empty? ? 'N/A' : d['email']}"
    puts "\e[32m[+]\e[0m Address        : #{d['logradouro']}, #{d['numero']} - #{d['bairro']}"
    puts "\e[32m[+]\e[0m City / State   : #{d['municipio']} - #{d['uf']} (CEP: #{d['cep']})"

    if d['qsa'] && d['qsa'].any?
      puts "\n\e[4;37m[3/3] - PARTNERS & DIRECTORS (QSA)\e[0m"
      d['qsa'].each { |name|
        puts "\e[34m ->\e[0m #{name['nome_socio']} (#{name['qualificacao_socio']})" }
    end
  end
end 