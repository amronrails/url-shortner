require "test_helper"

class ShortenServiceTest < ActiveSupport::TestCase
  test "encode" do
    assert_equal "0", ShortenService.encode(0)
    assert_equal "1", ShortenService.encode(1)
    assert_equal "10", ShortenService.encode(62)
    assert_equal "11", ShortenService.encode(63)
  end

  test "decode" do
    assert_equal 0, ShortenService.decode("0")
    assert_equal 1, ShortenService.decode("1")
    assert_equal 62, ShortenService.decode("10")
    assert_equal 63, ShortenService.decode("11")
    assert_equal 123, ShortenService.decode("1Z")
  end

  test "decode and encode" do
    short_code1 = "nuias83bvKl"
    short_code2 = "K9876y3210q"
    assert_equal short_code1, ShortenService.encode(ShortenService.decode(short_code1))
    assert_equal short_code2, ShortenService.encode(ShortenService.decode(short_code2))
  end
end
