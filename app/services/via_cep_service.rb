# frozen_string_literal: true

class ViaCepService
  BASE_URL = "https://viacep.com.br/ws"
  TIMEOUT = 5 # segundos

  class ViaCepError < StandardError; end
  class InvalidCepError < ViaCepError; end
  class CepNotFoundError < ViaCepError; end
  class RequestError < ViaCepError; end

  def self.search_by_cep(cep)
    new.search_by_cep(cep)
  end

  def self.search_address(state, city, street)
    new.search_address(state, city, street)
  end

  def search_by_cep(cep)
    validate_cep!(cep)
    sanitized_cep = sanitize_cep(cep)

    data = fetch_json("#{BASE_URL}/#{sanitized_cep}/json/")
    raise CepNotFoundError, "CEP não encontrado" if data["erro"]

    format_address(data)
  rescue InvalidCepError, CepNotFoundError => e
    { error: e.message }
  rescue StandardError => e
    Rails.logger.error("Erro ao buscar CEP #{cep}: #{e.message}")
    { error: "Erro ao consultar CEP" }
  end

  def search_address(state, city, street)
    validate_address_params!(state, city, street)

    sanitized_state = sanitize_state(state)
    sanitized_city = url_encode(city)
    sanitized_street = url_encode(street)

    url = "#{BASE_URL}/#{sanitized_state}/#{sanitized_city}/#{sanitized_street}/json/"
    data = fetch_json(url)

    return { error: "Nenhum endereço encontrado" } if address_not_found?(data)

    data.map { |address| format_address(address) }
  rescue ArgumentError => e
    { error: e.message }
  rescue StandardError => e
    Rails.logger.error("Erro ao buscar endereço: #{e.message}")
    { error: "Erro ao consultar endereço" }
  end

  private

  def validate_cep!(cep)
    raise InvalidCepError, "CEP não pode estar vazio" if cep.blank?

    sanitized = sanitize_cep(cep)
    raise InvalidCepError, "CEP deve conter 8 dígitos" unless sanitized.length == 8
  end

  def validate_address_params!(state, city, street)
    raise ArgumentError, "Estado não pode estar vazio" if state.blank?
    raise ArgumentError, "Cidade não pode estar vazia" if city.blank?
    raise ArgumentError, "Rua não pode estar vazia" if street.blank?
    raise ArgumentError, "Estado deve ter 2 caracteres" unless state.gsub(/\s+/, "").length == 2
  end

  def sanitize_cep(cep)
    cep.to_s.gsub(/\D/, "")
  end

  def sanitize_state(state)
    state.to_s.strip.upcase.gsub(/\s+/, "")
  end

  def url_encode(string)
    ERB::Util.url_encode(string.to_s.strip)
  end

  def fetch_json(url)
    uri = URI(url)
    http = Net::HTTP.new(uri.host, uri.port)
    http.use_ssl = true
    http.open_timeout = TIMEOUT
    http.read_timeout = TIMEOUT

    request = Net::HTTP::Get.new(uri)
    request["Accept"] = "application/json"
    request["User-Agent"] = "ViaCepService/1.0"

    response = http.request(request)

    raise RequestError, "HTTP #{response.code}" unless response.is_a?(Net::HTTPSuccess)

    JSON.parse(response.body)
  end

  def address_not_found?(data)
    (data.is_a?(Hash) && data["erro"]) || data.empty?
  end

  def format_address(data)
    {
      cep: data["cep"],
      street: data["logradouro"],
      complement: data["complemento"],
      neighborhood: data["bairro"],
      city: data["localidade"],
      state: data["uf"],
      ibge: data["ibge"],
      gia: data["gia"],
      ddd: data["ddd"],
      siafi: data["siafi"]
    }.compact
  end
end
