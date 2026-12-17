// Package hanguk_jumin_deungnok_beonho validates the Resident Registration Number (RRN) of South
// Korea (주민등록번호 (Jumin Deungnok Beonho)).
//
// Thirteen digits, displayed as NNNNNN-NNNNNNN. The first six digits encode date of birth (YYMMDD);
// the seventh digit encodes sex and birth century; digits eight through eleven encode place of
// registration; the twelfth is a sequence number; the thirteenth is a Modulus-11 check digit over
// the preceding twelve. Every resident is enrolled in National Health Insurance (NHIS) against this
// number.
//
// Thirteen digits: YYMMDD, a sex-and-century digit (9 and 0 the 1800s; 1, 2, 5 and 6 the 1900s; 3,
// 4, 7 and 8 the 2000s), and six more. Numbers issued since October 2020 carry no valid check
// digit, so the old check is not applied: only the date.
//
// The rules are tried in order and the first one broken is reported:
//
//   - Characters: a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol.
//   - Length: too few or too many characters once separators are removed.
//   - Date: the embedded date of birth is not a real calendar date.
//
// Nothing is repaired: a value is never trimmed to length, padded, re-cased or guessed. A value
// that passes is well formed; it does not prove that the identifier was issued.
//
// This module is the Go twin of the Rust crate hanguk-jumin-deungnok-beonho: same rules, same error
// kinds, same worked examples. The contract is in spec/index.md.
package hanguk_jumin_deungnok_beonho

// ErrorKind is why an identifier failed validation: which rule it broke. It implements error,
// and its message never contains any part of the input, so it is safe to log. The kinds are the
// same in every identifier module of this family, and match the Rust crates' Error variants.
type ErrorKind int

// none is the internal "no rule broken" result of the validator; Validate turns it into nil.
const none ErrorKind = -1

const (
	// Characters: Characters that cannot appear in this identifier. For this identifier: a character
	// outside the identifier's alphabet, such as a letter where only digits belong, a lower-case
	// letter, or a symbol.
	Characters ErrorKind = iota

	// Length: The wrong number of characters. For this identifier: too few or too many characters once
	// separators are removed.
	Length

	// Checksum: The check digit or check letter does not match. Never reported by this identifier; it
	// exists so that every identifier package has the same error kinds.
	Checksum

	// Date: An embedded date of birth that is not a real calendar date. For this identifier: the
	// embedded date of birth is not a real calendar date.
	Date

	// Structure: Another structural rule of the scheme (an unassigned prefix, a reserved block, an
	// impossible serial). Never reported by this identifier; it exists so that every identifier
	// package has the same error kinds.
	Structure
)

// Error returns a short lower-case description of the rule, the same text as the Rust crate's
// Display. It never contains any part of the input.
func (k ErrorKind) Error() string {
	switch k {
	case Characters:
		return "characters that cannot appear in this identifier"
	case Length:
		return "the wrong number of characters"
	case Checksum:
		return "the check digit or check letter does not match"
	case Date:
		return "an embedded date that is not a real calendar date"
	case Structure:
		return "a structural rule of the scheme is broken"
	}
	return "unknown error kind"
}

// String returns the kind's name, such as "Checksum".
func (k ErrorKind) String() string {
	switch k {
	case Characters:
		return "Characters"
	case Length:
		return "Length"
	case Checksum:
		return "Checksum"
	case Date:
		return "Date"
	case Structure:
		return "Structure"
	}
	return "ErrorKind(?)"
}

// Validate validates a Resident Registration Number (RRN) (South Korea). The value is first reduced
// to its Compact form; the rules then run in order and the first one broken is returned as an
// ErrorKind. It returns nil when every rule passes. A passing value is well formed; it is not proof
// that the identifier was issued.
func Validate(value string) error {
	// Separators are removed first, then the identifier's own rules run on what remains.
	if k := validateCompact(compactUnchecked(value)); k != none {
		return k
	}
	return nil
}

// IsValid reports whether Validate accepts the identifier.
func IsValid(value string) bool {
	return Validate(value) == nil
}

// Compact returns the form that is validated and stored. The identifier with its separators (space,
// dot, dash, slash) removed; nothing else is touched. It never fails: validation, not
// normalization, decides whether a value is acceptable. Applying it twice gives the same result as
// applying it once.
func Compact(value string) string {
	return compactUnchecked(value)
}

// HangukJuminDeungnokBeonho is a Resident Registration Number (RRN) (South Korea) that has passed
// Validate, held in its Compact form. Make one with Parse; two spellings of one identifier give
// equal values. The zero value holds an empty string and was never validated.
type HangukJuminDeungnokBeonho struct {
	value string
}

// Parse validates the identifier and keeps its Compact form. The error, when not nil, is the
// ErrorKind of the first rule broken.
func Parse(value string) (HangukJuminDeungnokBeonho, error) {
	normalized := compactUnchecked(value)
	if k := validateCompact(normalized); k != none {
		return HangukJuminDeungnokBeonho{}, k
	}
	return HangukJuminDeungnokBeonho{value: normalized}, nil
}

// String returns the Compact form, without separators.
func (id HangukJuminDeungnokBeonho) String() string {
	return id.value
}

// MarshalText returns the Compact form, so encoding/json writes the identifier as a string.
func (id HangukJuminDeungnokBeonho) MarshalText() ([]byte, error) {
	return []byte(id.value), nil
}

// UnmarshalText validates the text as Parse does.
func (id *HangukJuminDeungnokBeonho) UnmarshalText(text []byte) error {
	parsed, err := Parse(string(text))
	if err != nil {
		return err
	}
	*id = parsed
	return nil
}

// ---------------------------------------------------------------------------------------------
// The validator. It receives the compact form and applies the scheme's rules in order,
// returning the first rule broken, or none when every rule passes. It returns exactly what the
// Rust crate's validator returns for the same input.

func validateCompact(s string) ErrorKind {
	// Digits only (else Characters), thirteen of them (else Length).
	if e := checkDigits(s, 13); e != none {
		return e
	}
	// Position 6 (the first digit after the dash) encodes sex and century: 9/0 for 1800s,
	// 1/2 (citizens) and 5/6 (foreigners) for 1900s, 3/4 and 7/8 for 2000s.
	century := 2000
	switch s[6] {
	case '9', '0':
		century = 1800
	case '1', '2', '5', '6':
		century = 1900
	}
	// Positions 0-5 are YYMMDD; with the century known, the full date (leap years included)
	// must exist, else a Date error. The legacy check digit is not applied because numbers
	// issued since October 2020 no longer satisfy it.
	if isCalendarDate(century+field(s[0:2]), field(s[2:4]), field(s[4:6])) {
		return none
	}
	return Date
}

// compactUnchecked removes separators; see Compact.
func compactUnchecked(value string) string {
	return stripSeparators(value)
}

// ---------------------------------------------------------------------------------------------
// Private helpers. Each identifier module carries its own copy of the helpers it uses, so the
// modules share no code and have no dependencies.

// stripSeparators returns the identifier with its separators (space, dot, dash, slash)
// removed; nothing else is touched.
func stripSeparators(value string) string {
	out := make([]byte, 0, len(value))
	for i := 0; i < len(value); i++ {
		switch value[i] {
		case ' ', '.', '-', '/':
		default:
			out = append(out, value[i])
		}
	}
	return string(out)
}

// isDigits reports whether s is non-empty and every byte is an ASCII digit.
func isDigits(s string) bool {
	if len(s) == 0 {
		return false
	}
	for i := 0; i < len(s); i++ {
		if s[i] < '0' || s[i] > '9' {
			return false
		}
	}
	return true
}

// checkDigits requires every byte to be a digit (else Characters) and the length to be one of
// the allowed lengths (else Length); it returns none when both hold.
func checkDigits(s string, lengths ...int) ErrorKind {
	if !isDigits(s) {
		return Characters
	}
	for _, length := range lengths {
		if len(s) == length {
			return none
		}
	}
	return Length
}

// number returns the decimal value of an all-digit string; a value too large saturates at MaxUint64.
func number(s string) uint64 {
	const maxUint64 = ^uint64(0)
	var n uint64
	for i := 0; i < len(s); i++ {
		d := uint64(s[i] - '0')
		if n > (maxUint64-d)/10 {
			n = maxUint64
		} else {
			n = n*10 + d
		}
	}
	return n
}

// field returns the decimal value of a short all-digit field (a day, a month, a year); saturates at MaxInt32.
func field(s string) int {
	const maxInt32 = 1<<31 - 1
	n := number(s)
	if n > maxInt32 {
		return maxInt32
	}
	return int(n)
}

// isCalendarDate reports whether year, month (1 to 12) and day name a real calendar day; the
// year is a full year.
func isCalendarDate(year, month, day int) bool {
	leap := (year%4 == 0 && year%100 != 0) || year%400 == 0
	last := 0
	switch month {
	case 1, 3, 5, 7, 8, 10, 12:
		last = 31
	case 4, 6, 9, 11:
		last = 30
	case 2:
		if leap {
			last = 29
		} else {
			last = 28
		}
	}
	return day >= 1 && day <= last
}
