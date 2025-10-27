class ShortenService
  BASE_62_CHARS = (("0".."9").to_a + ("a".."z").to_a + ("A".."Z").to_a).join.freeze
  BASE_62_LENGTH = BASE_62_CHARS.length

  def self.encode(integer_id)
    return "0" if integer_id.zero?
    short_code = ""
    while integer_id > 0
      short_code << BASE_62_CHARS[integer_id % BASE_62_LENGTH]
      integer_id /= BASE_62_LENGTH
    end
    short_code.reverse
  end

  def self.decode(short_code)
    raise ArgumentError, "Short code is invalid" if short_code.blank?
    integer_id = 0
    short_code.each_char do |char|
      char_idx = BASE_62_CHARS.index(char)
      raise ArgumentError, "Short code is invalid" if char_idx.blank?
      integer_id = integer_id * BASE_62_LENGTH + char_idx
    end
    integer_id
  end
end
