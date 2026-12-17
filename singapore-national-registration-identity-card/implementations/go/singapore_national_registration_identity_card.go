// Package singapore_national_registration_identity_card validates the National Registration
// Identity Card Number (NRIC) / Foreign Identification Number (FIN) of Singapore (National
// Registration Identity Card Number (NRIC) / Foreign Identification Number (FIN)).
//
// One letter (S or T for citizens/permanent residents born before/after 2000; F or G for long-term
// foreign residents; M for newer FIN series), seven digits, and a trailing check letter. The check
// letter is computed by multiplying the seven digits by fixed weights (2,7,6,5,4,3,2), summing the
// products (adding 4 for a G/T prefix or 3 for an M prefix), taking the sum Modulus 11, and mapping
// (10 - remainder) through a lookup table to a letter.
//
// A prefix letter (S or T for citizens and permanent residents, F or G for foreigners), seven
// digits and a check letter: the weights 2 7 6 5 4 3 2 (plus 4 for T and G) modulo 11, looked up in
// JZIHGFEDCBA (S, T) or XWUTRQPNMLK (F, G).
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
// This module is the Go twin of the Rust crate singapore-national-registration-identity-card: same
// rules, same error kinds, same worked examples. The contract is in spec/index.md.
package singapore_national_registration_identity_card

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

// Validate validates a National Registration Identity Card Number (NRIC) / Foreign Identification
// Number (FIN) (Singapore). The value is first reduced to its Compact form; the rules then run in
// order and the first one broken is returned as an ErrorKind. It returns nil when every rule
// passes. A passing value is well formed; it is not proof that the identifier was issued.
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

// SingaporeNationalRegistrationIdentityCard is a National Registration Identity Card Number (NRIC)
// / Foreign Identification Number (FIN) (Singapore) that has passed Validate, held in its Compact
// form. Make one with Parse; two spellings of one identifier give equal values. The zero value
// holds an empty string and was never validated.
type SingaporeNationalRegistrationIdentityCard struct {
	value string
}

// Parse validates the identifier and keeps its Compact form. The error, when not nil, is the
// ErrorKind of the first rule broken.
func Parse(value string) (SingaporeNationalRegistrationIdentityCard, error) {
	normalized := compactUnchecked(value)
	if k := validateCompact(normalized); k != none {
		return SingaporeNationalRegistrationIdentityCard{}, k
	}
	return SingaporeNationalRegistrationIdentityCard{value: normalized}, nil
}

// String returns the Compact form, without separators.
func (id SingaporeNationalRegistrationIdentityCard) String() string {
	return id.value
}

// MarshalText returns the Compact form, so encoding/json writes the identifier as a string.
func (id SingaporeNationalRegistrationIdentityCard) MarshalText() ([]byte, error) {
	return []byte(id.value), nil
}

// UnmarshalText validates the text as Parse does.
func (id *SingaporeNationalRegistrationIdentityCard) UnmarshalText(text []byte) error {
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
	// Only upper-case letters and digits occur in an NRIC or FIN; anything else is Characters.
	if !isUpperAlnum(s) {
		return Characters
	}
	// Prefix letter, seven digits and check letter: nine characters.
	if len(s) != 9 {
		return Length
	}
	b := s
	// Position 1 is the prefix (S/T: NRIC for citizens and PRs born before / from 2000;
	// F/G: FIN for foreigners issued before / from 2000), positions 2-8 are digits and
	// position 9 is a letter. Characters in the wrong places are Structure.
	if !(b[0] == 'S' || b[0] == 'T' || b[0] == 'F' || b[0] == 'G') || !isDigits(s[1:8]) || !(b[8] >= 'A' && b[8] <= 'Z') {
		return Structure
	}
	// The 2000s series (T and G) adds 4 to the weighted sum so that the check letters differ
	// from the 1900s series (S and F) for the same seven digits.
	offset := 0
	if b[0] == 'T' || b[0] == 'G' {
		offset = 4
	}
	// The seven digits are weighted 2 7 6 5 4 3 2 from the left.
	sum := weightedSum(digitsOf(s[1:8]), []int{2, 7, 6, 5, 4, 3, 2}) + offset
	// The remainder modulo 11 (0 to 10) indexes a check-letter table: JZIHGFEDCBA for NRICs
	// (S, T) and XWUTRQPNMLK for FINs (F, G). Remainder 0 gives J or X, 10 gives A or K.
	table := "XWUTRQPNMLK"
	if b[0] == 'S' || b[0] == 'T' {
		table = "JZIHGFEDCBA"
	}
	// The looked-up letter must equal the ninth character, else Checksum.
	if table[sum%11] == b[8] {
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

// isUpperAlnum reports whether s is non-empty and every byte is an ASCII digit or upper-case
// letter.
func isUpperAlnum(s string) bool {
	if len(s) == 0 {
		return false
	}
	for i := 0; i < len(s); i++ {
		c := s[i]
		if !((c >= '0' && c <= '9') || (c >= 'A' && c <= 'Z')) {
			return false
		}
	}
	return true
}

// digitsOf returns the value of each byte of an all-digit string.
func digitsOf(s string) []int {
	digits := make([]int, len(s))
	for i := 0; i < len(s); i++ {
		digits[i] = int(s[i]) - '0'
	}
	return digits
}

// weightedSum returns the sum of each digit times its weight, over as many digits as both
// slices have.
func weightedSum(digits []int, weights []int) int {
	sum := 0
	for i := 0; i < len(digits) && i < len(weights); i++ {
		sum += digits[i] * weights[i]
	}
	return sum
}
