class GeocodingService
  def self.get_coordinates(address)
    return { error: "Endereço inválido" } if address.blank?

    queries = build_query_variations(address)

    queries.each_with_index do |query, idx|
      results = Geocoder.search(query)

      if results.any?
        result = results.first
        formatted = result.respond_to?(:display_name) ? result.display_name : result.formatted_address

        return {
          latitude: result.latitude,
          longitude: result.longitude,
          formatted_address: formatted || query
        }
      end
    end

    { error: "Coordenadas não encontradas para este endereço" }
  rescue => e
    { error: "Erro ao buscar coordenadas: #{e.message}" }
  end

  def self.reverse_geocode(latitude, longitude)
    return { error: "Coordenadas inválidas" } if latitude.blank? || longitude.blank?

    results = Geocoder.search([ latitude, longitude ])

    if results.any?
      result = results.first
      formatted = result.respond_to?(:display_name) ? result.display_name : result.formatted_address

      {
        formatted_address: formatted,
        street: result.street,
        city: result.city,
        state: result.state,
        country: result.country
      }
    else
      { error: "Endereço não encontrado para estas coordenadas" }
    end
  rescue => e
    { error: "Erro na geocodificação reversa: #{e.message}" }
  end

  private
  # Uma função que cria variações da consulta de endereço para melhorar as chances de encontrar coordenadas.
  def self.build_query_variations(address)
    clean = address.to_s.strip

    parts = clean.split(",").map(&:strip)

    variations = []

    variations << clean

    without_number = clean.gsub(/\b\d+\b/, "").gsub(/\s+/, " ").strip
    variations << without_number if without_number != clean

    if parts.size >= 3
      variations << "#{parts[0]}, #{parts[-2]}, #{parts[-1]}, Brasil"
      variations << "#{parts[0]}, #{parts[-2]}, #{parts[-1]}"
    end

    unless clean.downcase.include?("brasil")
      variations << "#{clean}, Brasil"
      variations << "#{without_number}, Brasil" if without_number != clean
    end

    variations.compact.uniq.reject(&:blank?)
  end
end
