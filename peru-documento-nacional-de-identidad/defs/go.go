// ==== peru-documento-nacional-de-identidad
func validateCompact(s string) ErrorKind {
	// Only digits and upper-case letters may appear (the check character can be a letter).
	if !isUpperAlnum(s) {
		return Characters
	}
	// Eight digits alone, or eight digits plus the check character.
	if len(s) != 8 && len(s) != 9 {
		return Length
	}
	// The DNI number itself (positions 0-7) must be all digits; a letter there is reported as
	// Characters because the number part allows only digits.
	if !isDigits(s[:8]) {
		return Characters
	}
	// Without the optional check character there is nothing more to verify.
	if len(s) == 8 {
		return none
	}
	// r = weighted sum of the eight digits (weights 3 2 7 6 5 4 3 2) modulo 11; it indexes
	// the two equivalent check tables below.
	r := weightedSum(digitsOf(s[:8]), []int{3, 2, 7, 6, 5, 4, 3, 2}) % 11
	check := s[8]
	// The check may be printed as a digit (table 65432110987) or as a letter (table
	// KJIHGFEDCBA); both encode the same value, so either match is accepted. Else Checksum.
	if "65432110987"[r] == check || "KJIHGFEDCBA"[r] == check {
		return none
	}
	return Checksum
}
// TESTS
func TestAcceptsWithOrWithoutTheCheckCharacter(t *testing.T) {
	// The bare eight-digit number has no check to fail.
	expect(t, "10117410", none)
	// The letter form of the check character is accepted (G pairs with digit 2).
	expect(t, "10117410-G", none)
	// A wrong check digit is rejected.
	expect(t, "10117410-3", Checksum)
}

func TestCoversWorkedCases(t *testing.T) {
	expect(t, "1011741020", Length)
}
