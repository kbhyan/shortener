class ShortLink < ApplicationRecord
  SLUG_FORMAT = /\A[a-zA-Z0-9_-]+\z/
  CACHE_TTL = 12.hours
  GENERATED_SLUG_LENGTH = 7

  attr_writer :custom_slug

  before_validation :normalize_input
  before_validation :assign_slug, on: :create

  validates :original_url, presence: true
  validates :slug,
    presence: true,
    uniqueness: true,
    format: {
      with: SLUG_FORMAT,
      message: "can only contain letters, numbers, hyphens, and underscores"
    }

  validate :original_url_must_be_http_or_https
  validate :expires_at_must_be_in_the_future

  after_commit :refresh_lookup_cache, on: %i[create update]
  after_commit :remove_lookup_cache, on: :destroy
  after_commit :remove_previous_lookup_cache, on: :update, if: :saved_change_to_slug?

  scope :recent_first, -> { order(created_at: :desc) }

  def self.fetch_redirect_target(slug)
    Rails.cache.fetch(cache_key_for(slug), expires_in: CACHE_TTL, skip_nil: true) do
      link = select(:id, :slug, :original_url, :expires_at).find_by(slug: slug)
      link&.redirect_payload
    end
  end

  def self.cache_key_for(slug)
    "short_links/slug/#{slug}"
  end

  def custom_slug
    @custom_slug.presence || slug
  end

  def expired?
    expires_at.present? && expires_at <= Time.current
  end

  def active?
    !expired?
  end

  def short_url(host)
    parsed_host = URI.parse(host.to_s.match?(%r{\Ahttps?://}) ? host : "http://#{host}")

    Rails.application.routes.url_helpers.short_url(
      slug: slug,
      protocol: parsed_host.scheme,
      host: parsed_host.host,
      port: parsed_host.port
    )
  end

  def redirect_payload
    {
      id: id,
      slug: slug,
      original_url: original_url,
      expires_at: expires_at
    }
  end

  private

  def normalize_input
    self.original_url = original_url.to_s.strip.presence
    cleaned_slug = @custom_slug.to_s.strip.presence || slug.to_s.strip.presence
    @custom_slug = cleaned_slug
    self.slug = cleaned_slug
  end

  def assign_slug
    self.slug = generate_unique_slug if slug.blank?
  end

  def generate_unique_slug
    loop do
      candidate = SecureRandom.alphanumeric(GENERATED_SLUG_LENGTH).downcase
      return candidate unless self.class.exists?(slug: candidate)
    end
  end

  def original_url_must_be_http_or_https
    return if original_url.blank?

    uri = URI.parse(original_url)
    return if uri.is_a?(URI::HTTP) && uri.host.present?

    errors.add(:original_url, "must be a valid HTTP or HTTPS URL")
  rescue URI::InvalidURIError
    errors.add(:original_url, "must be a valid HTTP or HTTPS URL")
  end

  def expires_at_must_be_in_the_future
    return if expires_at.blank? || expires_at > Time.current

    errors.add(:expires_at, "must be in the future")
  end

  def refresh_lookup_cache
    Rails.cache.write(self.class.cache_key_for(slug), redirect_payload, expires_in: CACHE_TTL)
  end

  def remove_lookup_cache
    Rails.cache.delete(self.class.cache_key_for(slug))
  end

  def remove_previous_lookup_cache
    return if slug_before_last_save.blank?

    Rails.cache.delete(self.class.cache_key_for(slug_before_last_save))
  end
end
