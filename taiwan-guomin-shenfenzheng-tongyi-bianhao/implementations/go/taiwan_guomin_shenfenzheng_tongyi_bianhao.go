// Package taiwan_guomin_shenfenzheng_tongyi_bianhao validates the National Identification Card
// Number of Taiwan (國民身分證統一編號 (Guómín Shēnfènzhèng Tǒngyī Biānhào)).
//
// One uppercase letter for the household-registration office, then nine digits. The first digit is
// 1 for a male and 2 for a female citizen (8 or 9 for a foreign resident), and the last digit is a
// check digit. The letter is converted to a two-digit number (A=10, B=11 and so on in the official
// order A-H, J-N, P-V, X, Y, W, Z, I, O), the eleven resulting digits are multiplied by the weights
// 1,9,8,7,6,5,4,3,2,1,1, and the sum must be a multiple of 10.
//
// A letter for the issuing office, a digit 1, 2, 8 or 9, seven digits, and a check digit. The
// letter becomes a two-digit number (A=10 ... in the order ABCDEFGHJKLMNPQRSTUVXYWZIO) and the
// eleven digits times 1 9 8 7 6 5 4 3 2 1 1 must sum to a multiple of 10.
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
// This module is the Go twin of the Rust crate taiwan-guomin-shenfenzheng-tongyi-bianhao: same
// rules, same error kinds, same worked examples. The contract is in spec/index.md.
package taiwan_guomin_shenfenzheng_tongyi_bianhao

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

// Validate validates a National Identification Card Number (Taiwan). The value is first reduced to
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

// Compact returns the form that is validated and stored. The identifier with its separators (space,
// dot, dash, slash) removed; nothing else is touched. It never fails: validation, not
// normalization, decides whether a value is acceptable. Applying it twice gives the same result as
// applying it once.
func Compact(value string) string {
	return compactUnchecked(value)
}

// TaiwanGuominShenfenzhengTongyiBianhao is a National Identification Card Number (Taiwan) that has
// passed Validate, held in its Compact form. Make one with Parse; two spellings of one identifier
// give equal values. The zero value holds an empty string and was never validated.
type TaiwanGuominShenfenzhengTongyiBianhao struct {
	value string
}

// Parse validates the identifier and keeps its Compact form. The error, when not nil, is the
// ErrorKind of the first rule broken.
func Parse(value string) (TaiwanGuominShenfenzhengTongyiBianhao, error) {
	normalized := compactUnchecked(value)
	if k := validateCompact(normalized); k != none {
		return TaiwanGuominShenfenzhengTongyiBianhao{}, k
	}
	return TaiwanGuominShenfenzhengTongyiBianhao{value: normalized}, nil
}

// String returns the Compact form, without separators.
func (id TaiwanGuominShenfenzhengTongyiBianhao) String() string {
	return id.value
}

// MarshalText returns the Compact form, so encoding/json writes the identifier as a string.
func (id TaiwanGuominShenfenzhengTongyiBianhao) MarshalText() ([]byte, error) {
	return []byte(id.value), nil
}

// UnmarshalText validates the text as Parse does.
func (id *TaiwanGuominShenfenzhengTongyiBianhao) UnmarshalText(text []byte) error {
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
	// Only upper-case letters and digits occur; anything else is Characters.
	if !isUpperAlnum(s) {
		return Characters
	}
	// One letter and nine digits: ten characters.
	if len(s) != 10 {
		return Length
	}
	b := s
	// Position 1 is the letter of the city or county of first registration. Position 2 is the
	// sex: 1 male and 2 female for nationals, 8 and 9 for resident foreigners (new-style
	// ARC numbers). Positions 2-10 must all be digits. A wrong kind of character is Structure.
	if !(b[0] >= 'A' && b[0] <= 'Z') || !(b[1] == '1' || b[1] == '2' || b[1] == '8' || b[1] == '9') || !isDigits(s[1:]) {
		return Structure
	}
	// The letters in code order: A=10, B=11, ... H=17, J=18, ... (I, O, W and Z were added later
	// and sit out of alphabetical order, I=34 and O=35).
	letters := "ABCDEFGHJKLMNPQRSTUVXYWZIO"
	// The two-digit code for the first letter (its index in that order plus 10).
	position := 0
	for i := 0; i < len(letters); i++ {
		if letters[i] == b[0] {
			position = i
			break
		}
	}
	code := position + 10
	// The nine digits after the letter: sex digit, seven serial digits, check digit.
	d := digitsOf(s[1:])
	// Weights 1 and 9 apply to the tens and units of the letter code, 8 down to 1 to the next
	// eight digits, and 1 to the check digit d[8].
	sum := code/10 + code%10*9 + weightedSum(d, []int{8, 7, 6, 5, 4, 3, 2, 1}) + d[8]
	// The total must be a multiple of 10, else Checksum.
	if sum%10 == 0 {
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
