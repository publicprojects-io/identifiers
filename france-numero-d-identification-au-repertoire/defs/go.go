// ==== france-numero-d-identification-au-repertoire
func validateCompact(s string) ErrorKind {
	// The only letters ever used are A and B (Corsica's departments 2A and 2B); anything else,
	// including lower case, or an empty string, is a Characters error.
	if len(s) == 0 {
		return Characters
	}
	for i := 0; i < len(s); i++ {
		c := s[i]
		if !((c >= '0' && c <= '9') || c == 'A' || c == 'B') {
			return Characters
		}
	}
	// Thirteen-character body plus a two-digit key.
	if len(s) != 15 {
		return Length
	}
	// Layout: position 1 sex, 2-3 birth year, 4-5 birth month, 6-7 department of birth,
	// 8-10 commune, 11-13 order number, 14-15 key. The department is the only field that
	// may hold a letter.
	department := s[5:7]
	// Everything before and after the department must be digits, and the department itself
	// either two digits or 2A / 2B; a letter anywhere else is a Structure error.
	if !isDigits(s[:5]) ||
		!(isDigits(department) || department == "2A" || department == "2B") ||
		!isDigits(s[7:]) {
		return Structure
	}
	// For the key, Corsica's 2A is read as 19 and 2B as 18 (the key was defined when the
	// whole island was department 20), turning the body into a plain 13-digit number.
	// Only the department can hold a letter at this point, so only it needs replacing.
	dep := department
	if dep == "2A" {
		dep = "19"
	} else if dep == "2B" {
		dep = "18"
	}
	body := s[:5] + dep + s[7:13]
	// The key (positions 14-15) is 97 minus the body modulo 97, so 01 to 97; the modulo is
	// taken digit by digit so no 13-digit arithmetic is needed. A mismatch is Checksum.
	if 97-modulo(body, 97) == int(number(s[13:])) {
		return none
	}
	return Checksum
}
// TESTS
func TestCoversWorkedCases(t *testing.T) {
	expect(t, "A55081416802538", Structure)
	expect(t, "055081416802538", Checksum)
}
