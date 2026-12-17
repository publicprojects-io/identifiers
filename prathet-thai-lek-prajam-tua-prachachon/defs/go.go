// ==== prathet-thai-lek-prajam-tua-prachachon
func validateCompact(s string) ErrorKind {
	// A Thai national ID number is thirteen digits (the first gives the person's category).
	if e := checkDigits(s, 13); e != none {
		return e
	}
	d := digitsOf(s)
	// The first twelve digits are weighted 13 down to 2 from the left.
	sum := weightedSum(d, []int{13, 12, 11, 10, 9, 8, 7, 6, 5, 4, 3, 2})
	// The check is 11 minus the sum modulo 11, then modulo 10 so 10 becomes 0 and 11 becomes 1.
	// It must equal the thirteenth digit, else Checksum.
	if (11-sum%11)%10 == d[12] {
		return none
	}
	return Checksum
}
// TESTS
func TestCoversWorkedCases(t *testing.T) {
	expect(t, "0101700203514", Checksum)
}
