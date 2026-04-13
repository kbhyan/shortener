require "test_helper"

class ShortLinkTest < ActiveSupport::TestCase
  test "creates a generated slug when custom slug is blank" do
    short_link = ShortLink.new(original_url: "https://example.com/articles/rails")

    assert short_link.save, short_link.errors.full_messages.to_sentence
    assert_match(/\A[a-z0-9]{7}\z/, short_link.slug)
  end

  test "rejects invalid urls" do
    short_link = ShortLink.new(original_url: "ftp://example.com", custom_slug: "valid_slug")

    assert_not short_link.valid?
    assert_includes short_link.errors[:original_url], "must be a valid HTTP or HTTPS URL"
  end

  test "requires unique custom slugs" do
    short_link = ShortLink.new(original_url: "https://example.com/another", custom_slug: short_links(:custom).slug)

    assert_not short_link.valid?
    assert_includes short_link.errors[:slug], "has already been taken"
  end

  test "requires expiration to be in the future" do
    short_link = ShortLink.new(original_url: "https://example.com/future", custom_slug: "future_ok", expires_at: 1.minute.ago)

    assert_not short_link.valid?
    assert_includes short_link.errors[:expires_at], "must be in the future"
  end
end
