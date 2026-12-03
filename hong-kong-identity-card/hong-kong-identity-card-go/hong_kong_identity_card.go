// Package hong_kong_identity_card validates the Hong Kong Identity Card Number of Hong Kong
// (香港身份證號碼).
//
// One or two letters, six digits and a check digit in parentheses, such as A123456(3). The check
// digit is 0 to 9 or A. Each letter counts as A=10 to Z=35, and a single letter is preceded by a
// space counted as 36; the eight values are multiplied by 9,8,7,6,5,4,3,2 and summed, and the check
// digit is 11 minus the sum's Modulus-11 remainder (0 when the remainder is 0, and A when the
// result is 10).
//
// One or two letters, six digits and a check digit or A. Each letter is 10 (A) to 35 (Z), a single
// letter is preceded by a 36, and the weights run 9 down to 2; the check is 11 minus the sum modulo
// 11 (10 is A, 11 is 0).
//
// The rules are tried in order and the first one broken is reported:
//
//   - Characters: a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol.
//   - Structure: a rule of the scheme is broken, such as an unassigned prefix, a reserved block, a region code that does not exist, or a serial that is never issued.
//   - Length: too few or too many characters once separators are removed.
//   - Checksum: the check digit or check letter does not match the rest of the number, which usually means a typing mistake.
//
// Nothing is repaired: a value is never trimmed to length, padded, re-cased or guessed. A value
// that passes is well formed; it does not prove that the identifier was issued.
//
// This module is the Go twin of the Rust crate hong-kong-identity-card: same rules, same error
// kinds, same worked examples. The contract is in spec/index.md.
package hong_kong_identity_card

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

// Validate validates a Hong Kong Identity Card Number (Hong Kong). The value is first reduced to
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
// separators removed (also removes the brackets around the check digit); nothing else is touched.
// It never fails: validation, not normalization, decides whether a value is acceptable. Applying it
// twice gives the same result as applying it once.
func Compact(value string) string {
	return compactUnchecked(value)
}

// HongKongIdentityCard is a Hong Kong Identity Card Number (Hong Kong) that has passed Validate,
// held in its Compact form. Make one with Parse; two spellings of one identifier give equal values.
// The zero value holds an empty string and was never validated.
type HongKongIdentityCard struct {
	value string
}

// Parse validates the identifier and keeps its Compact form. The error, when not nil, is the
// ErrorKind of the first rule broken.
func Parse(value string) (HongKongIdentityCard, error) {
	normalized := compactUnchecked(value)
	if k := validateCompact(normalized); k != none {
		return HongKongIdentityCard{}, k
	}
	return HongKongIdentityCard{value: normalized}, nil
}

// String returns the Compact form, without separators.
func (id HongKongIdentityCard) String() string {
	return id.value
}

// MarshalText returns the Compact form, so encoding/json writes the identifier as a string.
func (id HongKongIdentityCard) MarshalText() ([]byte, error) {
	return []byte(id.value), nil
}

// UnmarshalText validates the text as Parse does.
func (id *HongKongIdentityCard) UnmarshalText(text []byte) error {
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
	// Only upper-case letters and digits remain once separators and brackets are removed.
	if !isUpperAlnum(s) {
		return Characters
	}
	// The number of leading letters: one for most cards, two for some later series.
	letters := 0
	for letters < len(s) && s[letters] >= 'A' && s[letters] <= 'Z' {
		letters++
	}
	b := s
	// The layout: one or two letters, then six digits, then the check character (a digit or
	// A for the value 10), so the total length is the letter count plus seven.
	shape := letters >= 1 && letters <= 2 &&
		len(b) == letters+7 &&
		isDigits(s[letters:letters+6]) &&
		((b[len(b)-1] >= '0' && b[len(b)-1] <= '9') || b[len(b)-1] == 'A')
	// At a valid length (8 or 9) a bad layout is Structure; at any other length it is Length.
	if !shape {
		if len(b) >= 8 && len(b) <= 9 {
			return Structure
		}
		return Length
	}
	// Letter values: A is 10 through Z at 35.
	letter := func(c byte) int { return int(c-'A') + 10 }
	// The checksum always uses two letter slots. With one letter the empty first slot counts
	// as a space, value 36; with two letters both are converted. b[letters - 1] is the last
	// letter.
	first := 36
	if letters != 1 {
		first = letter(b[0])
	}
	values := []int{first, letter(b[letters-1])}
	// Then the six digits, giving eight values in all.
	values = append(values, digitsOf(s[letters:letters+6])...)
	// The eight values are weighted 9 down to 2 from the left.
	sum := weightedSum(values, []int{9, 8, 7, 6, 5, 4, 3, 2})
	// The check is 11 minus the remainder: 11 (remainder 0) is written 0, 10 is written A, and
	// 1 to 9 are written as that digit.
	var expected byte
	switch n := 11 - sum%11; n {
	case 11:
		expected = '0'
	case 10:
		expected = 'A'
	default:
		expected = byte('0' + n)
	}
	// The computed character must equal the last character, else Checksum.
	if expected == b[len(b)-1] {
		return none
	}
	return Checksum
}

func compactUnchecked(value string) string {
	// Remove the usual separators, then the brackets printed around the check digit, so
	// "A123456(3)" becomes "A1234563".
	stripped := stripSeparators(value)
	out := make([]byte, 0, len(stripped))
	for i := 0; i < len(stripped); i++ {
		if stripped[i] != '(' && stripped[i] != ')' {
			out = append(out, stripped[i])
		}
	}
	return string(out)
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
