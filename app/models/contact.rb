class Contact < ApplicationRecord
  belongs_to :user

  validates :name, presence: true
  validates :cpf, presence: true, uniqueness: { scope: :user_id }
  validates :phone, presence: true
  validates :cep, presence: true
  validates :street, presence: true
  validates :neighborhood, presence: true
  validates :city, presence: true
  validates :state, presence: true

  validate :cpf_valid

  geocoded_by :full_address
  after_validation :geocode_address, if: :should_geocode?

  scope :search, ->(term) {
    if term.present?
      # Remove caracteres especiais do termo de busca para comparar CPF
      sanitized_term = term.gsub(/[^0-9a-zA-Z\s]/, "")
      where("name LIKE ? OR REPLACE(REPLACE(REPLACE(cpf, '.', ''), '-', ''), ' ', '') LIKE ?",
            "%#{term}%",
            "%#{sanitized_term}%")
    end
  }

  def full_address
    [ street, number, neighborhood, city, state, "Brasil" ].compact.join(", ")
  end

  private

  def cpf_valid
    return if cpf.blank?
    errors.add(:cpf, "inválido") unless CPF.valid?(cpf)
  end

  def address_changed?
    street_changed? || number_changed? || neighborhood_changed? || city_changed? || state_changed?
  end

  def should_geocode?
    address_changed? || latitude.blank? || longitude.blank?
  end

  def geocode_address
    return unless should_geocode?

    begin
      geocode
      Rails.logger.info "Geocodificado: #{full_address} -> (#{latitude}, #{longitude})"
    rescue StandardError => e
      Rails.logger.error "Erro ao geocodificar #{full_address}: #{e.message}"
      self.latitude = nil
      self.longitude = nil
    end
  end
end
