// Package belgique_numero_de_registre_national validates the National Register Number (NRN) of
// Belgium (Numéro de Registre National / Rijksregisternummer (NRN)).
//
// Eleven digits where the first six are the date of birth (YYMMDD), the next three are a serial
// ordering number (odd for men, even for women), and the last two are a Modulus-97 check digit.
//
// Eleven digits: YYMMDD, a three-digit serial (odd for men, even for women), and a two-digit check
// equal to 97 minus the first nine digits modulo 97, computed with a leading 2 for someone born in
// 2000 or later. The century is not written, so both are tried. A month or day of 00 is allowed for
// an unknown birth date; a month of 20 to 32 or 40 to 52 is a bis number. A serial of 000 is never
// issued.
//
// The rules are tried in order and the first one broken is reported:
//
//   - Characters: a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol.
//   - Length: too few or too many characters once separators are removed.
//   - Date: the embedded date of birth is not a real calendar date.
//   - Structure: a rule of the scheme is broken, such as an unassigned prefix, a reserved block, a region code that does not exist, or a serial that is never issued.
//   - Checksum: the check digit or check letter does not match the rest of the number, which usually means a typing mistake.
//
// Nothing is repaired: a value is never trimmed to length, padded, re-cased or guessed. A value
// that passes is well formed; it does not prove that the identifier was issued.
//
// This module is the Go twin of the Rust crate belgique-numero-de-registre-national: same rules,
// same error kinds, same worked examples. The contract is in spec/index.md.
package belgique_numero_de_registre_national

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

	// Checksum: The check digit or check letter does not match. For this identifier: the check digit
	// or check letter does not match the rest of the number, which usually means a typing mistake.
	Checksum

	// Date: An embedded date of birth that is not a real calendar date. For this identifier: the
	// embedded date of birth is not a real calendar date.
	Date

	// Structure: Another structural rule of the scheme (an unassigned prefix, a reserved block, an
	// impossible serial). For this identifier: a rule of the scheme is broken, such as an unassigned
	// prefix, a reserved block, a region code that does not exist, or a serial that is never issued.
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

// Validate validates a National Register Number (NRN) (Belgium). The value is first reduced to its
// Compact form; the rules then run in order and the first one broken is returned as an ErrorKind.
// It returns nil when every rule passes. A passing value is well formed; it is not proof that the
// identifier was issued.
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

// BelgiqueNumeroDeRegistreNational is a National Register Number (NRN) (Belgium) that has passed
// Validate, held in its Compact form. Make one with Parse; two spellings of one identifier give
// equal values. The zero value holds an empty string and was never validated.
type BelgiqueNumeroDeRegistreNational struct {
	value string
}

// Parse validates the identifier and keeps its Compact form. The error, when not nil, is the
// ErrorKind of the first rule broken.
func Parse(value string) (BelgiqueNumeroDeRegistreNational, error) {
	normalized := compactUnchecked(value)
	if k := validateCompact(normalized); k != none {
		return BelgiqueNumeroDeRegistreNational{}, k
	}
	return BelgiqueNumeroDeRegistreNational{value: normalized}, nil
}

// String returns the Compact form, without separators.
func (id BelgiqueNumeroDeRegistreNational) String() string {
	return id.value
}

// MarshalText returns the Compact form, so encoding/json writes the identifier as a string.
func (id BelgiqueNumeroDeRegistreNational) MarshalText() ([]byte, error) {
	return []byte(id.value), nil
}

// UnmarshalText validates the text as Parse does.
func (id *BelgiqueNumeroDeRegistreNational) UnmarshalText(text []byte) error {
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
	// Only digits (else Characters), exactly eleven (else Length).
	if e := checkDigits(s, 11); e != none {
		return e
	}
	// Positions 3-4 are the month and 5-6 the day; 1-2 are the two-digit year.
	month := field(s[2:4])
	day := field(s[4:6])
	// Months 00-12 are ordinary (00 when the birth month is unknown). Bis numbers, issued to
	// people not in the national register, add 20 (sex unknown) or 40 (sex known) to the
	// month, giving 20-32 or 40-52. Any other month value is a Date error.
	if month > 12 && !(month >= 20 && month <= 32) && !(month >= 40 && month <= 52) {
		return Date
	}
	// The day may be 00 (unknown) but never above 31. The month/day pair is not checked
	// against a calendar because of these placeholder values.
	if day > 31 {
		return Date
	}
	// Positions 7-9 are the daily serial (odd for men, even for women); 000 is never issued,
	// which is a Structure error rather than a date or checksum problem.
	if field(s[6:9]) == 0 {
		return Structure
	}
	// Positions 10-11 are the two-digit check; positions 1-9 are the number it protects.
	check := number(s[9:])
	base := number(s[:9])
	// The check is 97 minus the protected number modulo 97, so it runs from 01 to 97.
	expected := func(n uint64) uint64 { return 97 - n%97 }
	// For births from 2000 on, a 2 is prefixed to the nine digits before the modulo, which
	// is the same as adding 2,000,000,000. The century is not written anywhere else, so the
	// number is valid if either form matches; neither matching is a Checksum error.
	if check == expected(base) || check == expected(2_000_000_000+base) {
		return none
	}
	return Checksum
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
