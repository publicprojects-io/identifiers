# ==== costa-rica-cedula-de-identidad
def validate_compact(s)
  # Digits only (else Characters); nine digits P TTTT AAAA, or ten with a leading zero
  # (else Length).
  shape = check_digits(s, 9, 10)
  return shape if shape

  # Drop the optional leading zero of the ten-digit form; a ten-digit number not starting
  # with 0 has no place for its extra digit, so it is a Structure error.
  if s.length == 10
    return :structure unless s.start_with?("0")

    s = s[1..]
  end
  # The province digit (position 0) runs 1 to 9; 0 is not a province, so Structure. There
  # is no check digit to apply.
  s.start_with?("0") ? :structure : nil
end

# The written form P-TTTT-AAAA zero-padded to nine digits, or any other form with its
# separators removed.
#
# @param value [String]
# @return [String]
def compact_unchecked(value)
  # Trim white space as Rust's str::trim does (the Unicode White_Space set); Ruby's strip
  # removes ASCII white space and NUL only, so the exact set is spelled out.
  white = /[\t\n\v\f\r \u0085\u00a0\u1680\u2000-\u200a\u2028\u2029\u202f\u205f\u3000]/
  trimmed = value.sub(/\A#{white}+/, "").sub(/#{white}+\z/, "")
  # Split the written form P-TTTT-AAAA on dashes to see whether it is the dashed layout
  # (the -1 keeps trailing empty parts, as Rust's split does).
  parts = trimmed.split("-", -1)
  # Dashed layout: three all-digit parts, a one-digit province, and a volume and entry of
  # at most four digits each (the leading zeros are often omitted when written).
  if parts.length == 3 && parts.all? { |p| is_digits(p) } && parts[0].length == 1 &&
     parts[1].length <= 4 && parts[2].length <= 4
    # Zero-pad the volume and entry to four digits so 1-613-584 becomes 106130584.
    return parts[0] + parts[1].rjust(4, "0") + parts[2].rjust(4, "0")
  end

  # Any other written form: just remove separators and let validate_compact judge it.
  strip_separators(value)
end
# TESTS
def test_reads_the_dashed_form
  # The dashed form with short parts is zero-padded to nine digits.
  assert_equal "106130584", ID.compact("1-613-584")
  # That padded form is then accepted.
  assert_kind "1-613-584", nil
  # Unicode White_Space around the dashed form is trimmed; U+001C is not White_Space.
  assert_equal "106130584", ID.compact("\u00a01-613-584\u3000")
  assert_kind "\u00a01-613-584\u3000", nil
  assert_kind "\u001c1-613-584", :characters
  # The ten-digit form with a leading zero is accepted.
  assert_kind "0106130584", nil
  # After the leading zero is dropped, province 0 remains, which does not exist.
  assert_kind "0006130584", :structure
end

def test_covers_worked_cases
  assert_kind "10613058", :length
end
