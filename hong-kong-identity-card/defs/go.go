// ==== hong-kong-identity-card
func validateCompact(s string) ErrorKind {
	// Only upper-case letters and digits remain once separators and brackets are removed.
	if !isUpperAlnum(s) {
		return Characters
	}
	// The number of leading letters: one for most cards, two for some later series.
	letters := 0
	for letters < len(s) && s[letters] >= 'A' && s[letters] <= 'Z' {
		letters++
	}
	b := s
	// The layout: one or two letters, then six digits, then the check character (a digit or
	// A for the value 10), so the total length is the letter count plus seven.
	shape := letters >= 1 && letters <= 2 &&
		len(b) == letters+7 &&
		isDigits(s[letters:letters+6]) &&
		((b[len(b)-1] >= '0' && b[len(b)-1] <= '9') || b[len(b)-1] == 'A')
	// At a valid length (8 or 9) a bad layout is Structure; at any other length it is Length.
	if !shape {
		if len(b) >= 8 && len(b) <= 9 {
			return Structure
		}
		return Length
	}
	// Letter values: A is 10 through Z at 35.
	letter := func(c byte) int { return int(c-'A') + 10 }
	// The checksum always uses two letter slots. With one letter the empty first slot counts
	// as a space, value 36; with two letters both are converted. b[letters - 1] is the last
	// letter.
	first := 36
	if letters != 1 {
		first = letter(b[0])
	}
	values := []int{first, letter(b[letters-1])}
	// Then the six digits, giving eight values in all.
	values = append(values, digitsOf(s[letters:letters+6])...)
	// The eight values are weighted 9 down to 2 from the left.
	sum := weightedSum(values, []int{9, 8, 7, 6, 5, 4, 3, 2})
	// The check is 11 minus the remainder: 11 (remainder 0) is written 0, 10 is written A, and
	// 1 to 9 are written as that digit.
	var expected byte
	switch n := 11 - sum%11; n {
	case 11:
		expected = '0'
	case 10:
		expected = 'A'
	default:
		expected = byte('0' + n)
	}
	// The computed character must equal the last character, else Checksum.
	if expected == b[len(b)-1] {
		return none
	}
	return Checksum
}

func compactUnchecked(value string) string {
	// Remove the usual separators, then the brackets printed around the check digit, so
	// "A123456(3)" becomes "A1234563".
	stripped := stripSeparators(value)
	out := make([]byte, 0, len(stripped))
	for i := 0; i < len(stripped); i++ {
		if stripped[i] != '(' && stripped[i] != ')' {
			out = append(out, stripped[i])
		}
	}
	return string(out)
}
// TESTS
func TestChecksOneAndTwoLetterPrefixes(t *testing.T) {
	expect(t, "A123456(3)", none)
	expect(t, "AB123402(A)", none)
	expect(t, "A123404(0)", none)
	expect(t, "ABC12345(6)", Structure)
	expect(t, "A123456(B)", Structure)
	expect(t, "A123456(4)", Checksum)
}
