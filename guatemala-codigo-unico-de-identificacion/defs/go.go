// ==== guatemala-codigo-unico-de-identificacion
func validateCompact(s string) ErrorKind {
	// Number of municipalities in each of the 22 departments, indexed by department code
	// minus one (01 Guatemala has 17, 02 El Progreso 8, ..., 22 Jutiapa 17).
	municipalities := [22]int{17, 8, 16, 16, 13, 14, 19, 8, 24, 21, 9, 30, 32, 21, 8, 17, 14, 5, 11, 11, 7, 17}
	// Digits only (else Characters), thirteen of them (else Length).
	if e := checkDigits(s, 13); e != none {
		return e
	}
	// Positions 9-10 are the department and 11-12 the municipality within it. Positions 0-7
	// (sequence) are free and position 8 (check digit) is not verified: RENAP keeps it secret.
	department := field(s[9:11])
	municipality := field(s[11:13])
	// Look up the municipality count for the department; department 00 underflows and codes
	// above 22 fall off the table, both reported as Structure.
	if department < 1 || department > len(municipalities) {
		return Structure
	}
	count := municipalities[department-1]
	// The municipality must be 01 up to that department's count, else Structure.
	if municipality >= 1 && municipality <= count {
		return none
	}
	return Structure
}
// TESTS
func TestChecksDepartmentAndMunicipality(t *testing.T) {
	// Department 23 does not exist.
	expect(t, "2643138602301", Structure)
	// Department 01 has only 17 municipalities, so 18 is out of range.
	expect(t, "2643138600118", Structure)
	// Municipality 17, the last one in department 01, is accepted.
	expect(t, "2643138600117", none)
}

func TestCoversWorkedCases(t *testing.T) {
	expect(t, "264313860010", Length)
}
