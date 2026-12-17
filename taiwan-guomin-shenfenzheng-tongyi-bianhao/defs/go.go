// ==== taiwan-guomin-shenfenzheng-tongyi-bianhao
func validateCompact(s string) ErrorKind {
	// Only upper-case letters and digits occur; anything else is Characters.
	if !isUpperAlnum(s) {
		return Characters
	}
	// One letter and nine digits: ten characters.
	if len(s) != 10 {
		return Length
	}
	b := s
	// Position 1 is the letter of the city or county of first registration. Position 2 is the
	// sex: 1 male and 2 female for nationals, 8 and 9 for resident foreigners (new-style
	// ARC numbers). Positions 2-10 must all be digits. A wrong kind of character is Structure.
	if !(b[0] >= 'A' && b[0] <= 'Z') || !(b[1] == '1' || b[1] == '2' || b[1] == '8' || b[1] == '9') || !isDigits(s[1:]) {
		return Structure
	}
	// The letters in code order: A=10, B=11, ... H=17, J=18, ... (I, O, W and Z were added later
	// and sit out of alphabetical order, I=34 and O=35).
	letters := "ABCDEFGHJKLMNPQRSTUVXYWZIO"
	// The two-digit code for the first letter (its index in that order plus 10).
	position := 0
	for i := 0; i < len(letters); i++ {
		if letters[i] == b[0] {
			position = i
			break
		}
	}
	code := position + 10
	// The nine digits after the letter: sex digit, seven serial digits, check digit.
	d := digitsOf(s[1:])
	// Weights 1 and 9 apply to the tens and units of the letter code, 8 down to 1 to the next
	// eight digits, and 1 to the check digit d[8].
	sum := code/10 + code%10*9 + weightedSum(d, []int{8, 7, 6, 5, 4, 3, 2, 1}) + d[8]
	// The total must be a multiple of 10, else Checksum.
	if sum%10 == 0 {
		return none
	}
	return Checksum
}
// TESTS
func TestCoversWorkedCases(t *testing.T) {
	expect(t, "0123456789", Structure)
	expect(t, "B123456789", Checksum)
}
