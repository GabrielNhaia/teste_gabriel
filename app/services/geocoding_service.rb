# frozen_string_literal: true

class GeocodingService
  def self.get_coordinates(address)
    return { error: "Endereço inválido" } if address.blank?

    expected_state = extract_state_from_address(address)
    queries = build_query_variations(address)

    process_queries(queries, expected_state)
  rescue StandardError => e
    { error: "Erro ao buscar coordenadas: #{e.message}" }
  end

  def self.reverse_geocode(latitude, longitude)
    return { error: "Coordenadas inválidas" } if latitude.blank? || longitude.blank?

    results = Geocoder.search([latitude, longitude])

    if results.any?
      format_reverse_result(results.first)
    else
      { error: "Endereço não encontrado para estas coordenadas" }
    end
  rescue StandardError => e
    { error: "Erro na geocodificação reversa: #{e.message}" }
  end

  class << self
    private

    def process_queries(queries, expected_state)
      queries.each do |query|
        results = Geocoder.search(query)
        next unless results.any?

        result = select_best_result(results, expected_state)
        return format_coordinates_result(result, query)
      end

      { error: "Coordenadas não encontradas para este endereço" }
    end

    def select_best_result(results, expected_state)
      return results.first if expected_state.blank?

      results.find { |r| state_matches?(r, expected_state) } || results.first
    end

    def format_coordinates_result(result, query)
      formatted = result.respond_to?(:display_name) ? result.display_name : result.formatted_address

      {
        latitude: result.latitude,
        longitude: result.longitude,
        formatted_address: formatted || query
      }
    end

    def format_reverse_result(result)
      formatted = result.respond_to?(:display_name) ? result.display_name : result.formatted_address

      {
        formatted_address: formatted,
        street: result.street,
        city: result.city,
        state: result.state,
        country: result.country
      }
    end

    def extract_state_from_address(address)
      parts = address.to_s.strip.split(",").map(&:strip)
      return nil if parts.size < 2

      state_part = parts[-1].downcase == "brasil" ? parts[-2] : parts[-1]
      state_part&.upcase&.strip
    end

    # Verifica se o estado do resultado corresponde ao estado esperado
    def state_matches?(result, expected_state)
      return true if expected_state.blank?

      result_state = extract_result_state(result)
      return false if result_state.blank?

      states_match?(result_state, expected_state)
    end

    def extract_result_state(result)
      result.state || result.state_code || result.address_components&.dig("state")
    end

    def states_match?(result_state, expected_state)
      result_normalized = result_state.to_s.upcase.strip
      expected_normalized = expected_state.to_s.upcase.strip

      result_normalized == expected_normalized ||
        result_normalized.start_with?(expected_normalized) ||
        expected_normalized.start_with?(result_normalized)
    end

    # Cria variações da consulta para melhorar a chance de encontrar coordenadas
    def build_query_variations(address)
      clean = address.to_s.strip
      parts = parse_address_parts(clean)

      build_variations_from_parts(clean, parts).compact.uniq.reject(&:blank?)
                                               .sort_by { |v| -v.split(",").size }
    end

    def parse_address_parts(address)
      parts = address.split(",").map(&:strip)

      {
        street: parts[0],
        city: extract_city(parts),
        state: extract_state(parts)
      }
    end

    def extract_city(parts)
      return nil if parts.size < 2

      parts.size >= 3 && parts[-1]&.downcase == "brasil" ? parts[-3] : parts[-2]
    end

    def extract_state(parts)
      return nil if parts.size < 2

      parts.size >= 3 && parts[-1]&.downcase == "brasil" ? parts[-2] : parts[-1]
    end

    def build_variations_from_parts(clean, parts)
      variations = [clean]
      variations << remove_numbers_from_address(clean)
      variations.concat(build_location_variations(parts))
      variations << "#{clean}, Brasil" unless clean.downcase.include?("brasil")

      variations
    end

    def remove_numbers_from_address(address)
      without_number = address.gsub(/\b\d+\b/, "").gsub(/\s+/, " ").strip
      without_number if without_number != address
    end

    def build_location_variations(parts)
      street = parts[:street]
      city = parts[:city]
      state = parts[:state]
      variations = []

      if street.present? && city.present? && state.present?
        variations << "#{street}, #{city}, #{state}, Brasil"
        variations << "#{street}, #{city}, #{state}"
        variations << "#{street}, #{city}-#{state}, Brasil"
      end

      variations << "#{city}, #{state}, Brasil" if city.present? && state.present?

      variations
    end
  end
end