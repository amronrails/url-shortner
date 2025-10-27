require "test_helper"

class ShortUrlTest < ActiveSupport::TestCase
  test "short code is generated correctly" do
    url = ShortUrl.create(original_url: "https://www.google.com")
    assert_not_nil url.short_code
    assert_equal url.short_code, ShortenService.encode(url.id)
  end

  test "find by short code" do
    url = ShortUrl.create(original_url: "https://www.google.com")
    assert_equal url.id, ShortUrl.find_by_short_code(url.short_code).id
  end

  test "find by short code with invalid short code" do
    assert_nil ShortUrl.find_by_short_code("inv-alid")
  end

  test "short url validations" do
    url = ShortUrl.new(original_url: "invalid-url")
    assert_not url.valid?
  end
end
