// ==== ukrayina-reyestratsiyniy-nomer-oblikovoyi-kartky-platnyka-podatkiv
func validateCompact(s string) ErrorKind {
	// The individual taxpayer number (RNOKPP) is ten digits; the first five count days since
	// 31 December 1899 (the birth date), but that is not checked here.
	if e := checkDigits(s, 10); e != none {
		return e
	}
	// Signed integers, because the first weight is negative (Go's int is already signed).
	d := digitsOf(s)
	// The first nine digits weighted -1 5 7 9 4 6 10 5 7 (only nine weights are given).
	sum := weightedSum(d, []int{-1, 5, 7, 9, 4, 6, 10, 5, 7})
	// The Euclidean remainder keeps the result in 0 to 10 even for a negative sum; then modulo 10
	// turns 10 into 0. The result must equal the tenth digit, else Checksum.
	if ((sum%11)+11)%11%10 == d[9] {
		return none
	}
	return Checksum
}
// TESTS
func TestCoversWorkedCases(t *testing.T) {
	expect(t, "300632185", Length)
	expect(t, "0006321856", Checksum)
}
