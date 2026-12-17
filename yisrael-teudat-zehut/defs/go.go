// ==== yisrael-teudat-zehut
func validateCompact(s string) ErrorKind {
	// The full nine-digit form, including leading zeros, is required.
	if e := checkDigits(s, 9); e != none {
		return e
	}
	// A Luhn-style sum from the left: odd positions weighted 1, even positions weighted 2.
	total := 0
	for i, n := range digitsOf(s) {
		// Weight 1 for the first, third, ... digit and 2 for the second, fourth, ...
		product := n
		if i%2 == 1 {
			product *= 2
		}
		// A two-digit product (10 to 18) is replaced by the sum of its digits (minus 9).
		if product > 9 {
			product -= 9
		}
		total += product
	}
	// The ninth digit is chosen so that the total is a multiple of 10; otherwise Checksum.
	if total%10 == 0 {
		return none
	}
	return Checksum
}
// TESTS
func TestChecksNineDigitsAndLuhn(t *testing.T) {
	expect(t, "000000018", none)
	expect(t, "18", Length)
	expect(t, "000000019", Checksum)
}
