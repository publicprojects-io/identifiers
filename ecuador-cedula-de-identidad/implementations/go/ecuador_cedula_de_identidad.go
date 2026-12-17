// Package ecuador_cedula_de_identidad validates the Identity Card Number of Ecuador (Cédula de
// Identidad).
//
// Ten digits: a two-digit province code (01 to 24, or 30 for those born abroad), a third digit
// below 6 for a natural person, six more digits, and a check digit. The first nine digits are
// multiplied alternately by 2 and 1 (starting with 2), subtracting 9 from any product above 9, and
// the check digit brings the sum to the next multiple of 10.
//
// Ten digits: a province 01 to 24 or 30, a third digit under 6, and a check from weights 2 1 2 1 2
// 1 2 1 2 (a product over 9 loses 9) bringing the sum to a multiple of 10.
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
// This module is the Go twin of the Rust crate ecuador-cedula-de-identidad: same rules, same error
// kinds, same worked examples. The contract is in spec/index.md.
package ecuador_cedula_de_identidad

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

// Validate validates a Identity Card Number (Ecuador). The value is first reduced to its Compact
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

// Compact returns the form that is validated and stored. The identifier with its separators (space,
// dot, dash, slash) removed; nothing else is touched. It never fails: validation, not
// normalization, decides whether a value is acceptable. Applying it twice gives the same result as
// applying it once.
func Compact(value string) string {
	return compactUnchecked(value)
}

// EcuadorCedulaDeIdentidad is a Identity Card Number (Ecuador) that has passed Validate, held in
// its Compact form. Make one with Parse; two spellings of one identifier give equal values. The
// zero value holds an empty string and was never validated.
type EcuadorCedulaDeIdentidad struct {
	value string
}

// Parse validates the identifier and keeps its Compact form. The error, when not nil, is the
// ErrorKind of the first rule broken.
func Parse(value string) (EcuadorCedulaDeIdentidad, error) {
	normalized := compactUnchecked(value)
	if k := validateCompact(normalized); k != none {
		return EcuadorCedulaDeIdentidad{}, k
	}
	return EcuadorCedulaDeIdentidad{value: normalized}, nil
}

// String returns the Compact form, without separators.
func (id EcuadorCedulaDeIdentidad) String() string {
	return id.value
}

// MarshalText returns the Compact form, so encoding/json writes the identifier as a string.
func (id EcuadorCedulaDeIdentidad) MarshalText() ([]byte, error) {
	return []byte(id.value), nil
}

// UnmarshalText validates the text as Parse does.
func (id *EcuadorCedulaDeIdentidad) UnmarshalText(text []byte) error {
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
	// A cédula is exactly ten digits.
	if e := checkDigits(s, 10); e != none {
		return e
	}
	d := digitsOf(s)
	// Digits 1-2 are the province of registration: 01 to 24 for the provinces, 30 for
	// Ecuadorians registered abroad.
	province := field(s[0:2])
	// Digit 3 is below 6 for natural persons (6 and 9 belong to public and private entities in
	// the RUC numbering). A bad province or third digit is reported as Structure.
	if !((province >= 1 && province <= 24) || province == 30) || d[2] > 5 {
		return Structure
	}
	// Modulo 10 checksum over the first nine digits with weights 2 1 2 1 ... from the left.
	// A two-digit product has 9 subtracted, which equals adding its two digits (as in Luhn).
	sum := 0
	for i := 0; i < 9; i++ {
		// Even positions (first, third, ...) are doubled; odd positions are kept.
		product := d[i]
		if i%2 == 0 {
			product *= 2
		}
		// Reduce a product of 10 to 18 to its digit sum.
		if product > 9 {
			product -= 9
		}
		sum += product
	}
	// The tenth digit brings the sum up to the next multiple of 10 (0 when already there).
	if (10-sum%10)%10 == d[9] {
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
