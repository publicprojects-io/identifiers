// Package schweiz_ahv_nummer validates the Swiss Social Security Number (AHV/AVS Number) of
// Switzerland (AHV-Nummer / Numéro AVS).
//
// Thirteen digits, displayed as 756.NNNN.NNNN.NN, always beginning with the country prefix 756. It
// is a valid EAN-13 barcode number: the final digit is an EAN-13 check digit computed over the
// twelve preceding digits (alternating-position weights of 1 and 3). Replaced the old 11-digit AHV
// card number on 1 July 2008. Used as the key for Switzerland's mandatory universal
// health-insurance (Krankenversicherung/assurance-maladie) enrolment as well as pensions.
//
// Thirteen digits starting 756, the last an EAN-13 check digit (weights 1 and 3 alternately).
//
// The rules are tried in order and the first one broken is reported:
//
//   - Characters: a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol.
//   - Length: too few or too many characters once separators are removed.
//   - Structure: a rule of the scheme is broken, such as an unassigned prefix, a reserved block, a region code that does not exist, or a serial that is never issued.
//   - Checksum: the check digit or check letter does not match the rest of the number, which usually means a typing mistake.
//
// Nothing is repaired: a value is never trimmed to length, padded, re-cased or guessed. A value
// that passes is well formed; it does not prove that the identifier was issued.
//
// This module is the Go twin of the Rust crate schweiz-ahv-nummer: same rules, same error kinds,
// same worked examples. The contract is in spec/index.md.
package schweiz_ahv_nummer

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

	// Date: An embedded date of birth that is not a real calendar date. Never reported by this
	// identifier; it exists so that every identifier package has the same error kinds.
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

// Validate validates a Swiss Social Security Number (AHV/AVS Number) (Switzerland). The value is
// first reduced to its Compact form; the rules then run in order and the first one broken is
// returned as an ErrorKind. It returns nil when every rule passes. A passing value is well formed;
// it is not proof that the identifier was issued.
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

// SchweizAhvNummer is a Swiss Social Security Number (AHV/AVS Number) (Switzerland) that has passed
// Validate, held in its Compact form. Make one with Parse; two spellings of one identifier give
// equal values. The zero value holds an empty string and was never validated.
type SchweizAhvNummer struct {
	value string
}

// Parse validates the identifier and keeps its Compact form. The error, when not nil, is the
// ErrorKind of the first rule broken.
func Parse(value string) (SchweizAhvNummer, error) {
	normalized := compactUnchecked(value)
	if k := validateCompact(normalized); k != none {
		return SchweizAhvNummer{}, k
	}
	return SchweizAhvNummer{value: normalized}, nil
}

// String returns the Compact form, without separators.
func (id SchweizAhvNummer) String() string {
	return id.value
}

// MarshalText returns the Compact form, so encoding/json writes the identifier as a string.
func (id SchweizAhvNummer) MarshalText() ([]byte, error) {
	return []byte(id.value), nil
}

// UnmarshalText validates the text as Parse does.
func (id *SchweizAhvNummer) UnmarshalText(text []byte) error {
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
	// Only digits (else Characters), exactly thirteen (else Length).
	if e := checkDigits(s, 13); e != none {
		return e
	}
	// The number is built as an EAN-13 code whose prefix 756 is the ISO 3166 numeric code for
	// Switzerland; any other prefix is not an AHV number (Structure).
	if s[:3] != "756" {
		return Structure
	}
	// Digit values: d[0..3] country prefix, d[3..12] the person's number, d[12] check digit.
	d := digitsOf(s)
	// EAN-13 weighting: from the left, the first twelve digits are multiplied by 1, 3, 1, 3,
	// ... (even index weight 1, odd index weight 3) and added up.
	sum := 0
	for i := 0; i < 12; i++ {
		if i%2 == 0 {
			sum += d[i]
		} else {
			sum += d[i] * 3
		}
	}
	// The check digit brings the sum up to the next multiple of 10 (0 if it already is one);
	// a mismatch with the thirteenth digit is Checksum.
	if (10-sum%10)%10 == d[12] {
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

// digitsOf returns the value of each byte of an all-digit string.
func digitsOf(s string) []int {
	digits := make([]int, len(s))
	for i := 0; i < len(s); i++ {
		digits[i] = int(s[i]) - '0'
	}
	return digits
}
