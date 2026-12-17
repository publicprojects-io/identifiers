# ==== mongol-registriin-dugaar
def validate_compact(s)
  # The Mongolian Cyrillic upper-case alphabet: the Russian letters plus Ө and Ү
  # (АБВГДЕЁЖЗИЙКЛМНОӨПРСТУҮФХЦЧШЩЪЫЬЭЮЯ).
  letters = "\u0410\u0411\u0412\u0413\u0414\u0415\u0401\u0416\u0417\u0418\u0419\u041A" \
            "\u041B\u041C\u041D\u041E\u04E8\u041F\u0420\u0421\u0422\u0423\u04AE\u0424" \
            "\u0425\u0426\u0427\u0428\u0429\u042A\u042B\u042C\u042D\u042E\u042F"
  letter = ->(c) { letters.include?(c) }
  digit = ->(c) { c >= "0" && c <= "9" }
  # A Ruby String indexes characters (code points), as the Rust Vec of chars does.
  chars = s.chars
  # Only ASCII digits and Mongolian Cyrillic upper-case letters may appear (an empty value
  # fails too); anything else is Characters.
  return :characters if chars.empty? || !chars.all? { |c| digit.call(c) || letter.call(c) }
  # Two letters and eight digits: ten characters (not bytes), else Length.
  return :length if chars.length != 10
  # Characters 0-1 are letters and 2-9 digits; anything else is Structure.
  unless letter.call(chars[0]) && letter.call(chars[1]) && chars[2..].all? { |c| digit.call(c) }
    return :structure
  end

  # The eight digits, now ASCII, so positions are those of the Rust bytes.
  d = chars[2..].join
  # A month above 20 marks a birth in 2000 or later; otherwise the 1900s.
  month = field(d[2...4])
  year = month > 20 ? 2000 + field(d[0...2]) : 1900 + field(d[0...2])
  month -= 20 if month > 20
  # The birth date must be a real day, else Date. The control digit is not checked.
  is_calendar_date(year, month, field(d[4...6])) ? nil : :date
end
# TESTS
def test_covers_worked_cases
  assert_kind "\u0423\u04119001011", :length
  assert_kind "\u0423190010112", :structure
  assert_kind "\u0423\u041190130112", :date
  assert_kind "\u04E8\u04AE02270934", nil
  assert_kind "\u0443\u043190010112", :characters
  assert_kind "UB90010112", :characters
end
