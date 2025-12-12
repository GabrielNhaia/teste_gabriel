Geocoder.configure(
  timeout: 10,
  lookup: :nominatim,
  use_https: true,
  units: :km,
  
  nominatim: {
    email: ENV['GEOCODER_EMAIL'] || "contato@teste.com"
  },
  
  http_headers: {
    "User-Agent" => "SistemaContatos/1.0"
  }
)
