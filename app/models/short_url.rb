class ShortUrl < ApplicationRecord
  ## callbacks
  after_create :set_short_code

  ## validations
  validates :original_url, presence: true, uniqueness: true, length: { maximum: 2048 }, format: { with: URI.regexp }
  validate :original_url_format

  def self.find_by_short_code(short_code)
    id = ShortenService.decode(short_code)
    find_by(id: id)
  rescue ArgumentError
    nil
  end

  private
  def set_short_code
    short_code = ShortenService.encode(self.id)
    update_column(:short_code, short_code)
  end

  def original_url_format
    uri = URI.parse(original_url)
    unless (uri.is_a?(URI::HTTP) || uri.is_a?(URI::HTTPS)) && !uri.host.blank?
      errors.add(:original_url, "is not a valid URL")
    end
  rescue URI::InvalidURIError
    errors.add(:original_url, "is not a valid URL")
  end
end
