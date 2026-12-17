// Package costa_rica_cedula_de_identidad validates the Identity Card Number of Costa Rica (Cédula
// de Identidad (Cédula de Persona Física)).
//
// A province digit, a volume (tomo) of up to four digits and an entry (asiento) of up to four
// digits, written P-TTTT-AAAA (1-0613-0584) and often stored as nine or ten digits with the leading
// zeroes padded. It has no check digit, so only the parts and their lengths can be checked.
//
// A province digit (1 to 9), a volume (tomo) and an entry (asiento) of up to four digits each.
// Written with dashes, each part is checked; written as one number, nine digits (or ten with a
// leading zero) are required. There is no check digit.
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
// This module is the Go twin of the Rust crate costa-rica-cedula-de-identidad: same rules, same
// error kinds, same worked examples. The contract is in spec/index.md.
package costa_rica_cedula_de_identidad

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

// Validate validates a Identity Card Number (Costa Rica). The value is first reduced to its Compact
// form; the rules then run in order and the first one broken is returned as an ErrorKind. It
// returns nil when every rule passes. A passing value is well formed; it is not proof that the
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

// Compact returns the form that is validated and stored. The identifier as the validator reads it:
// separators removed (keeps nothing but digits; the written form P-TTTT-AAAA is checked part by
// part); nothing else is touched. It never fails: validation, not normalization, decides whether a
// value is acceptable. Applying it twice gives the same result as applying it once.
func Compact(value string) string {
	return compactUnchecked(value)
}

// CostaRicaCedulaDeIdentidad is a Identity Card Number (Costa Rica) that has passed Validate, held
// in its Compact form. Make one with Parse; two spellings of one identifier give equal values. The
// zero value holds an empty string and was never validated.
type CostaRicaCedulaDeIdentidad struct {
	value string
}

// Parse validates the identifier and keeps its Compact form. The error, when not nil, is the
// ErrorKind of the first rule broken.
func Parse(value string) (CostaRicaCedulaDeIdentidad, error) {
	normalized := compactUnchecked(value)
	if k := validateCompact(normalized); k != none {
		return CostaRicaCedulaDeIdentidad{}, k
	}
	return CostaRicaCedulaDeIdentidad{value: normalized}, nil
}

// String returns the Compact form, without separators.
func (id CostaRicaCedulaDeIdentidad) String() string {
	return id.value
}

// MarshalText returns the Compact form, so encoding/json writes the identifier as a string.
func (id CostaRicaCedulaDeIdentidad) MarshalText() ([]byte, error) {
	return []byte(id.value), nil
}

// UnmarshalText validates the text as Parse does.
func (id *CostaRicaCedulaDeIdentidad) UnmarshalText(text []byte) error {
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
	// Digits only (else Characters); nine digits P TTTT AAAA, or ten with a leading zero
	// (else Length).
	if e := checkDigits(s, 9, 10); e != none {
		return e
	}
	// Drop the optional leading zero of the ten-digit form; a ten-digit number not starting
	// with 0 has no place for its extra digit, so it is a Structure error.
	if len(s) == 10 {
		if s[0] != '0' {
			return Structure
		}
		s = s[1:]
	}
	// The province digit (position 0) runs 1 to 9; 0 is not a province, so Structure. There
	// is no check digit to apply.
	if s[0] == '0' {
		return Structure
	}
	return none
}

// isRustWhiteSpace reports whether r is in the Unicode White_Space set, which is what Rust's
// str trim removes.
func isRustWhiteSpace(r rune) bool {
	switch {
	case r >= 0x09 && r <= 0x0D, r == ' ', r == 0x85, r == 0xA0, r == 0x1680:
		return true
	case r >= 0x2000 && r <= 0x200A, r == 0x2028, r == 0x2029, r == 0x202F, r == 0x205F, r == 0x3000:
		return true
	}
	return false
}

// compactUnchecked reads the dashed form P-TTTT-AAAA part by part, zero-padding the volume and
// entry; any other form only loses its separators.
func compactUnchecked(value string) string {
	// Trim white space as Rust's str trim does (the Unicode White_Space set).
	// start is the first byte of the first non-space character; end is just past the last
	// one (the start of the character that follows it, or the end of the string).
	start, end := len(value), len(value)
	seen, lastKept := false, false
	for i, r := range value {
		if lastKept {
			end = i
		}
		lastKept = !isRustWhiteSpace(r)
		if lastKept && !seen {
			start = i
			seen = true
		}
	}
	if lastKept {
		end = len(value)
	}
	if !seen {
		start, end = 0, 0
	}
	trimmed := value[start:end]
	// Split the written form P-TTTT-AAAA on dashes to see whether it is the dashed layout.
	var parts []string
	from := 0
	for i := 0; i < len(trimmed); i++ {
		if trimmed[i] == '-' {
			parts = append(parts, trimmed[from:i])
			from = i + 1
		}
	}
	parts = append(parts, trimmed[from:])
	// Dashed layout: three all-digit parts, a one-digit province, and a volume and entry of
	// at most four digits each (the leading zeros are often omitted when written).
	if len(parts) == 3 && isDigits(parts[0]) && isDigits(parts[1]) && isDigits(parts[2]) &&
		len(parts[0]) == 1 && len(parts[1]) <= 4 && len(parts[2]) <= 4 {
		// Zero-pad the volume and entry to four digits so 1-613-584 becomes 106130584.
		pad := func(p string) string {
			for len(p) < 4 {
				p = "0" + p
			}
			return p
		}
		return parts[0] + pad(parts[1]) + pad(parts[2])
	}
	// Any other written form: just remove separators and let validateCompact judge it.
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
