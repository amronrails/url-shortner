require "test_helper"

class Api::V1::ShortUrlsControllerTest < ActionDispatch::IntegrationTest
  setup do
    @url = "https://www.example.com"
  end
  test "encode endpoint should create a new short url" do
    post "/api/v1/short_urls/encode", params: { short_url: { original_url: @url } }
    assert_response :created
    assert_equal @url, ShortUrl.last.original_url
  end

  test "decode endpoint should return the original url" do
    short_url = ShortUrl.create(original_url: @url)
    get "/api/v1/short_urls/decode", params: { short_url: { short_code: short_url.short_code } }
    assert_response :success
    assert_equal @url, JSON.parse(response.body)["data"]["original_url"]
  end

  test "decode endpoint should return the original url from cache" do
    short_url = ShortUrl.create(original_url: @url)
    get "/api/v1/short_urls/decode", params: { short_url: { short_code: short_url.short_code } }
    assert_response :success
    assert_equal @url, Rails.cache.read("short_code:#{short_url.short_code}")
    get "/api/v1/short_urls/decode", params: { short_url: { short_code: short_url.short_code } }
    assert_response :success
    assert_equal "hit", JSON.parse(response.body)["data"]["cache"]
  end
end
