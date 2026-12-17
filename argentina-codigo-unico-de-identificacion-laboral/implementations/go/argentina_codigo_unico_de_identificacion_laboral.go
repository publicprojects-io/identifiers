// Package argentina_codigo_unico_de_identificacion_laboral validates the Unique Labour
// Identification Code (CUIL) of Argentina (Código Único de Identificación Laboral (CUIL)).
//
// Displayed as XX-NNNNNNNN-X: a two-digit prefix denoting registration type/sex (historically 20
// male, 27 female, though this classification was discontinued in 2012), the eight-digit DNI
// (national identity document) number, and a Modulus-11 check digit computed over the ten preceding
// digits.
//
// Eleven digits: a type prefix (20, 23, 24, 27, 30, 33, 34), the eight-digit DNI, and a check from
// weights 5 4 3 2 7 6 5 4 3 2, 11 minus the sum modulo 11 (11 is 0; 10 is never issued).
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
// This module is the Go twin of the Rust crate argentina-codigo-unico-de-identificacion-laboral:
// same rules, same error kinds, same worked examples. The contract is in spec/index.md.
package argentina_codigo_unico_de_identificacion_laboral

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

// Validate validates a Unique Labour Identification Code (CUIL) (Argentina). The value is first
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

// ArgentinaCodigoUnicoDeIdentificacionLaboral is a Unique Labour Identification Code (CUIL)
// (Argentina) that has passed Validate, held in its Compact form. Make one with Parse; two
// spellings of one identifier give equal values. The zero value holds an empty string and was never
// validated.
type ArgentinaCodigoUnicoDeIdentificacionLaboral struct {
	value string
}

// Parse validates the identifier and keeps its Compact form. The error, when not nil, is the
// ErrorKind of the first rule broken.
func Parse(value string) (ArgentinaCodigoUnicoDeIdentificacionLaboral, error) {
	normalized := compactUnchecked(value)
	if k := validateCompact(normalized); k != none {
		return ArgentinaCodigoUnicoDeIdentificacionLaboral{}, k
	}
	return ArgentinaCodigoUnicoDeIdentificacionLaboral{value: normalized}, nil
}

// String returns the Compact form, without separators.
func (id ArgentinaCodigoUnicoDeIdentificacionLaboral) String() string {
	return id.value
}

// MarshalText returns the Compact form, so encoding/json writes the identifier as a string.
func (id ArgentinaCodigoUnicoDeIdentificacionLaboral) MarshalText() ([]byte, error) {
	return []byte(id.value), nil
}

// UnmarshalText validates the text as Parse does.
func (id *ArgentinaCodigoUnicoDeIdentificacionLaboral) UnmarshalText(text []byte) error {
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
	// A CUIL/CUIT is eleven digits: prefix (2), DNI (8), check (1).
	if e := checkDigits(s, 11); e != none {
		return e
	}
	// Digits 1-2 give the type: 20 male, 27 female, 23 and 24 used when the usual prefix would
	// yield a check of 10, and 30, 33, 34 for legal entities. Anything else is Structure.
	switch s[:2] {
	case "20", "23", "24", "27", "30", "33", "34":
	default:
		return Structure
	}
	d := digitsOf(s)
	// Modulo 11 checksum: the first ten digits times 5 4 3 2 7 6 5 4 3 2 (the ten weights stop
	// before the check digit). The check is 11 minus the remainder, with 11 written as 0.
	check := 11 - weightedSum(d, []int{5, 4, 3, 2, 7, 6, 5, 4, 3, 2})%11
	if check == 11 {
		check = 0
	}
	// A check of 10 cannot be written in one digit; AFIP changes the prefix to 23 instead, so a
	// 10 here means no valid number exists. Otherwise digit 11 must equal the check.
	if check != 10 && check == d[10] {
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

// weightedSum returns the sum of each digit times its weight, over as many digits as both
// slices have.
func weightedSum(digits []int, weights []int) int {
	sum := 0
	for i := 0; i < len(digits) && i < len(weights); i++ {
		sum += digits[i] * weights[i]
	}
	return sum
}
