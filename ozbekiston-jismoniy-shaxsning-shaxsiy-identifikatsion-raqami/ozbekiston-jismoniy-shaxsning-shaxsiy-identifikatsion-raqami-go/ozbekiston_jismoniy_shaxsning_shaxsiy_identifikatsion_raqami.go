// Package ozbekiston_jismoniy_shaxsning_shaxsiy_identifikatsion_raqami validates the Personal
// Identification Number of an Individual (PINFL) of Uzbekistan (Jismoniy shaxsning shaxsiy
// identifikatsion raqami (JShShIR)).
//
// Fourteen digits in five groups (Cabinet of Ministers Resolution No. 177 of 2022): a first digit
// from 1 to 6 for sex and century of birth, then groups for the date of birth and the issuing
// district, a three-digit sequence and a final check digit. The check-digit formula is not
// published, so check the length, the digits and the first digit's range.
//
// Fourteen digits: a first digit from 1 to 6 for sex and century of birth, then the date of birth,
// the issuing district, a sequence and a check digit. The check-digit formula is not published, so
// the length, the digits and the first digit's range are checked.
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
// This module is the Go twin of the Rust crate
// ozbekiston-jismoniy-shaxsning-shaxsiy-identifikatsion-raqami: same rules, same error kinds, same
// worked examples. The contract is in spec/index.md.
package ozbekiston_jismoniy_shaxsning_shaxsiy_identifikatsion_raqami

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

// Validate validates a Personal Identification Number of an Individual (PINFL) (Uzbekistan). The
// value is first reduced to its Compact form; the rules then run in order and the first one broken
// is returned as an ErrorKind. It returns nil when every rule passes. A passing value is well
// formed; it is not proof that the identifier was issued.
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

// OzbekistonJismoniyShaxsningShaxsiyIdentifikatsionRaqami is a Personal Identification Number of an
// Individual (PINFL) (Uzbekistan) that has passed Validate, held in its Compact form. Make one with
// Parse; two spellings of one identifier give equal values. The zero value holds an empty string
// and was never validated.
type OzbekistonJismoniyShaxsningShaxsiyIdentifikatsionRaqami struct {
	value string
}

// Parse validates the identifier and keeps its Compact form. The error, when not nil, is the
// ErrorKind of the first rule broken.
func Parse(value string) (OzbekistonJismoniyShaxsningShaxsiyIdentifikatsionRaqami, error) {
	normalized := compactUnchecked(value)
	if k := validateCompact(normalized); k != none {
		return OzbekistonJismoniyShaxsningShaxsiyIdentifikatsionRaqami{}, k
	}
	return OzbekistonJismoniyShaxsningShaxsiyIdentifikatsionRaqami{value: normalized}, nil
}

// String returns the Compact form, without separators.
func (id OzbekistonJismoniyShaxsningShaxsiyIdentifikatsionRaqami) String() string {
	return id.value
}

// MarshalText returns the Compact form, so encoding/json writes the identifier as a string.
func (id OzbekistonJismoniyShaxsningShaxsiyIdentifikatsionRaqami) MarshalText() ([]byte, error) {
	return []byte(id.value), nil
}

// UnmarshalText validates the text as Parse does.
func (id *OzbekistonJismoniyShaxsningShaxsiyIdentifikatsionRaqami) UnmarshalText(text []byte) error {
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
	// Digits only (else Characters), fourteen of them (else Length).
	if e := checkDigits(s, 14); e != none {
		return e
	}
	// Position 0 encodes sex and century (1-2 for the 1800s, 3-4 the 1900s, 5-6 the 2000s);
	// other values are a Structure error. No check digit is applied because none is published.
	if s[0] >= '1' && s[0] <= '6' {
		return none
	}
	return Structure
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
