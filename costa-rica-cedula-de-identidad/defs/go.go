// ==== costa-rica-cedula-de-identidad
func validateCompact(s string) ErrorKind {
	// Digits only (else Characters); nine digits P TTTT AAAA, or ten with a leading zero
	// (else Length).
	if e := checkDigits(s, 9, 10); e != none {
		return e
	}
	// Drop the optional leading zero of the ten-digit form; a ten-digit number not starting
	// with 0 has no place for its extra digit, so it is a Structure error.
	if len(s) == 10 {
		if s[0] != '0' {
			return Structure
		}
		s = s[1:]
	}
	// The province digit (position 0) runs 1 to 9; 0 is not a province, so Structure. There
	// is no check digit to apply.
	if s[0] == '0' {
		return Structure
	}
	return none
}

// isRustWhiteSpace reports whether r is in the Unicode White_Space set, which is what Rust's
// str trim removes.
func isRustWhiteSpace(r rune) bool {
	switch {
	case r >= 0x09 && r <= 0x0D, r == ' ', r == 0x85, r == 0xA0, r == 0x1680:
		return true
	case r >= 0x2000 && r <= 0x200A, r == 0x2028, r == 0x2029, r == 0x202F, r == 0x205F, r == 0x3000:
		return true
	}
	return false
}

// compactUnchecked reads the dashed form P-TTTT-AAAA part by part, zero-padding the volume and
// entry; any other form only loses its separators.
func compactUnchecked(value string) string {
	// Trim white space as Rust's str trim does (the Unicode White_Space set).
	// start is the first byte of the first non-space character; end is just past the last
	// one (the start of the character that follows it, or the end of the string).
	start, end := len(value), len(value)
	seen, lastKept := false, false
	for i, r := range value {
		if lastKept {
			end = i
		}
		lastKept = !isRustWhiteSpace(r)
		if lastKept && !seen {
			start = i
			seen = true
		}
	}
	if lastKept {
		end = len(value)
	}
	if !seen {
		start, end = 0, 0
	}
	trimmed := value[start:end]
	// Split the written form P-TTTT-AAAA on dashes to see whether it is the dashed layout.
	var parts []string
	from := 0
	for i := 0; i < len(trimmed); i++ {
		if trimmed[i] == '-' {
			parts = append(parts, trimmed[from:i])
			from = i + 1
		}
	}
	parts = append(parts, trimmed[from:])
	// Dashed layout: three all-digit parts, a one-digit province, and a volume and entry of
	// at most four digits each (the leading zeros are often omitted when written).
	if len(parts) == 3 && isDigits(parts[0]) && isDigits(parts[1]) && isDigits(parts[2]) &&
		len(parts[0]) == 1 && len(parts[1]) <= 4 && len(parts[2]) <= 4 {
		// Zero-pad the volume and entry to four digits so 1-613-584 becomes 106130584.
		pad := func(p string) string {
			for len(p) < 4 {
				p = "0" + p
			}
			return p
		}
		return parts[0] + pad(parts[1]) + pad(parts[2])
	}
	// Any other written form: just remove separators and let validateCompact judge it.
	return stripSeparators(value)
}
// TESTS
func TestReadsTheDashedForm(t *testing.T) {
	// The dashed form with short parts is zero-padded to nine digits.
	if got := Compact("1-613-584"); got != "106130584" {
		t.Errorf("Compact(1-613-584) = %q, want 106130584", got)
	}
	// That padded form is then accepted.
	expect(t, "1-613-584", none)
	// Unicode White_Space is trimmed; U+001C and overlong UTF-8 are not.
	if got := Compact("\u00a01-613-584\u3000"); got != "106130584" {
		t.Errorf("Compact(nbsp) = %q, want 106130584", got)
	}
	expect(t, "\u00a01-613-584\u3000", none)
	expect(t, "\u001c1-613-584", Characters)
	expect(t, "\xc0\xa01-613-584", Characters)
	// The ten-digit form with a leading zero is accepted.
	expect(t, "0106130584", none)
	// After the leading zero is dropped, province 0 remains, which does not exist.
	expect(t, "0006130584", Structure)
}

func TestCoversWorkedCases(t *testing.T) {
	expect(t, "10613058", Length)
}
