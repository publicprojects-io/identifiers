// Package france_numero_d_identification_au_repertoire validates the French Social Security Number
// (NIR) of France (Numéro d'Identification au Répertoire (NIR)).
//
// Thirteen-digit "meaningful" code plus a two-digit check key, managed by INSEE in the Répertoire
// National d'Identification des Personnes Physiques (RNIPP). It encodes sex (1 male, 2 female),
// year and month of birth, INSEE département and commune of birth, and a serial number; commonly
// called the French social security number.
//
// Fifteen characters: a thirteen-character body (sex, birth year and month, department, commune,
// order; Corsica's department is 2A or 2B) and a two-digit key equal to 97 minus the body modulo
// 97, with 2A read as 19 and 2B as 18.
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
// This module is the Go twin of the Rust crate france-numero-d-identification-au-repertoire: same
// rules, same error kinds, same worked examples. The contract is in spec/index.md.
package france_numero_d_identification_au_repertoire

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

// Validate validates a French Social Security Number (NIR) (France). The value is first reduced to
// its Compact form; the rules then run in order and the first one broken is returned as an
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

// Compact returns the form that is validated and stored. The identifier as the validator reads it:
// separators removed (also upper-cases nothing; Corsica's 2A and 2B must be upper case); nothing
// else is touched. It never fails: validation, not normalization, decides whether a value is
// acceptable. Applying it twice gives the same result as applying it once.
func Compact(value string) string {
	return compactUnchecked(value)
}

// FranceNumeroDIdentificationAuRepertoire is a French Social Security Number (NIR) (France) that
// has passed Validate, held in its Compact form. Make one with Parse; two spellings of one
// identifier give equal values. The zero value holds an empty string and was never validated.
type FranceNumeroDIdentificationAuRepertoire struct {
	value string
}

// Parse validates the identifier and keeps its Compact form. The error, when not nil, is the
// ErrorKind of the first rule broken.
func Parse(value string) (FranceNumeroDIdentificationAuRepertoire, error) {
	normalized := compactUnchecked(value)
	if k := validateCompact(normalized); k != none {
		return FranceNumeroDIdentificationAuRepertoire{}, k
	}
	return FranceNumeroDIdentificationAuRepertoire{value: normalized}, nil
}

// String returns the Compact form, without separators.
func (id FranceNumeroDIdentificationAuRepertoire) String() string {
	return id.value
}

// MarshalText returns the Compact form, so encoding/json writes the identifier as a string.
func (id FranceNumeroDIdentificationAuRepertoire) MarshalText() ([]byte, error) {
	return []byte(id.value), nil
}

// UnmarshalText validates the text as Parse does.
func (id *FranceNumeroDIdentificationAuRepertoire) UnmarshalText(text []byte) error {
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

// modulo returns digits (an all-digit string) modulo n, digit by digit, so a long number stays
// exact.
func modulo(digits string, n int) int {
	r := 0
	for i := 0; i < len(digits); i++ {
		r = (r*10 + int(digits[i]) - '0') % n
	}
	return r
}
