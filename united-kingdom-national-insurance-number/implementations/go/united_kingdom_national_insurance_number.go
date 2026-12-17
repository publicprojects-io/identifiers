// Package united_kingdom_national_insurance_number validates the National Insurance Number (NINO)
// of United Kingdom (National Insurance Number (NINO)).
//
// Two prefix letters, six digits, and one suffix letter (always A, B, C, or D). Example: AB123456A.
// The letters D, F, I, Q, U, and V are not used as either of the first two letters of the prefix; O
// is not used as the second letter. Administrative prefixes used internally by HMRC and DWP (OO,
// CR, FY, MW, NC, PP, PZ, TN) are not valid NINOs.
//
// Two letters, six digits and a suffix letter A to D, in upper case. It has no check digit; the
// rules are the prefix letters (neither D, F, I, Q, U or V; the second also not O) and the prefixes
// BG, GB, KN, NK, NT, TN and ZZ, which are never issued.
//
// The rules are tried in order and the first one broken is reported:
//
//   - Characters: a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol.
//   - Length: too few or too many characters once separators are removed.
//   - Structure: a rule of the scheme is broken, such as an unassigned prefix, a reserved block, a region code that does not exist, or a serial that is never issued.
//
// Nothing is repaired: a value is never trimmed to length, padded, re-cased or guessed. A value
// that passes is well formed; it does not prove that the identifier was issued.
//
// This module is the Go twin of the Rust crate united-kingdom-national-insurance-number: same
// rules, same error kinds, same worked examples. The contract is in spec/index.md.
package united_kingdom_national_insurance_number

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

// Validate validates a National Insurance Number (NINO) (United Kingdom). The value is first
// reduced to its Compact form; the rules then run in order and the first one broken is returned as
// an ErrorKind. It returns nil when every rule passes. A passing value is well formed; it is not
// proof that the identifier was issued.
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

// UnitedKingdomNationalInsuranceNumber is a National Insurance Number (NINO) (United Kingdom) that
// has passed Validate, held in its Compact form. Make one with Parse; two spellings of one
// identifier give equal values. The zero value holds an empty string and was never validated.
type UnitedKingdomNationalInsuranceNumber struct {
	value string
}

// Parse validates the identifier and keeps its Compact form. The error, when not nil, is the
// ErrorKind of the first rule broken.
func Parse(value string) (UnitedKingdomNationalInsuranceNumber, error) {
	normalized := compactUnchecked(value)
	if k := validateCompact(normalized); k != none {
		return UnitedKingdomNationalInsuranceNumber{}, k
	}
	return UnitedKingdomNationalInsuranceNumber{value: normalized}, nil
}

// String returns the Compact form, without separators.
func (id UnitedKingdomNationalInsuranceNumber) String() string {
	return id.value
}

// MarshalText returns the Compact form, so encoding/json writes the identifier as a string.
func (id UnitedKingdomNationalInsuranceNumber) MarshalText() ([]byte, error) {
	return []byte(id.value), nil
}

// UnmarshalText validates the text as Parse does.
func (id *UnitedKingdomNationalInsuranceNumber) UnmarshalText(text []byte) error {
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
	// Only digits and upper-case letters may appear (else Characters).
	if !isUpperAlnum(s) {
		return Characters
	}
	// Two prefix letters, six digits and one suffix letter: nine characters (else Length).
	if len(s) != 9 {
		return Length
	}
	// A prefix letter may be any upper-case letter except D, F, I, Q, U and V, which are
	// never used because they are easily misread.
	firstOK := func(c byte) bool {
		return c >= 'A' && c <= 'Z' && c != 'D' && c != 'F' && c != 'I' && c != 'Q' && c != 'U' && c != 'V'
	}
	// Positions 1-2: allowed prefix letters, the second additionally not O. Positions 3-8:
	// digits. Position 9: the suffix A, B, C or D.
	shape := firstOK(s[0]) &&
		firstOK(s[1]) &&
		s[1] != 'O' &&
		isDigits(s[2:8]) &&
		s[8] >= 'A' && s[8] <= 'D'
	// Some otherwise valid prefixes are never allocated: BG, GB, NK, KN, TN, NT and ZZ
	// (the last is used for temporary numbers). A bad shape or one of these is Structure.
	if !shape {
		return Structure
	}
	switch s[:2] {
	case "BG", "GB", "KN", "NK", "NT", "TN", "ZZ":
		return Structure
	}
	// There is no check digit, so the shape is all that can be verified.
	return none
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
