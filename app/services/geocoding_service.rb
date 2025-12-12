class GeocodingService
  def self.get_coordinates(address)
    return { error: "Endereço inválido" } if address.blank?

    results = Geocoder.search(address)
    if results.any?
      result = results.first
      {
        latitude: result.latitude,
        longitude: result.longitude,
        formatted_address: result.formatted_address
      }
    else
      { error: "Coordenadas não encontradas para este endereço" }
    end
  rescue => e
    { error: "Erro na geocodificação: #{e.message}" }
  end

  def self.reverse_geocode(latitude, longitude)
    return { error: "Coordenadas inválidas" } if latitude.blank? || longitude.blank?

    results = Geocoder.search([ latitude, longitude ])

    if results.any?
      result = results.first
      {
        formatted_address: result.formatted_address,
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
end
