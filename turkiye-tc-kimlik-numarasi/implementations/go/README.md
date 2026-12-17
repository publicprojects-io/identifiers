# turkiye-tc-kimlik-numarasi-with-go

Validate the **Turkish Republic Identity Number** of **Turkey** — T.C. Kimlik Numarası (Türkiye) — in Go.

- No runtime dependencies.
- One function to check a value, one type to carry a checked value.
- Every error names the rule that failed.
- Rules and worked examples are written down in a [specification](spec/index.md).
- The Go twin of the Rust crate [`turkiye-tc-kimlik-numarasi`](https://github.com/publicprojects-io/turkiye-tc-kimlik-numarasi/tree/main/implementations/rust): same rules, same results.

## Introduction

Eleven digits, the first never zero. The tenth digit is the units digit of ((sum of digits 1,3,5,7,9) × 7) plus ((sum of digits 2,4,6,8) × 9); the eleventh digit is the units digit of the sum of the first ten digits. The eleventh digit is always even.

**Where to find it:** Printed on the Turkish national identity card (T.C. Kimlik Kartı) and required to register with SGK (Sosyal Güvenlik Kurumu), Turkey's Social Security Institution, for health coverage.

| | |
|---|---|
| Country | Turkey (Türkiye), ISO 3166 code `TR` |
| Identifier | Turkish Republic Identity Number |
| Native name | T.C. Kimlik Numarası |
| Check digit | yes, verified by this package |

People mistype identifiers. A check digit, where the scheme has one, catches most single-digit
mistakes and swapped neighbours; format and date rules catch much of the rest. Validating at
the point of entry turns a silent data-quality problem into an immediate, specific message.

Validation is not verification. A valid value is well formed; only the issuing authority can say
whether it was issued, and to whom.

## Installation

```sh
go get github.com/publicprojects-io/turkiye-tc-kimlik-numarasi/implementations/go
```

The module needs Go 1.22 or later. Import it as `turkiye_tc_kimlik_numarasi "github.com/publicprojects-io/turkiye-tc-kimlik-numarasi/implementations/go"`.

## Quick start

```go
// A well-formed value passes.
turkiye_tc_kimlik_numarasi.Validate("10000000146") // nil
turkiye_tc_kimlik_numarasi.IsValid("10000000146") // true

// A malformed value fails with the rule it broke.
errors.Is(turkiye_tc_kimlik_numarasi.Validate("§0000000146"), turkiye_tc_kimlik_numarasi.Characters) // true
```

## Tutorial

### 1. Validate what the user typed

```go
package main

import (
	"fmt"

	turkiye_tc_kimlik_numarasi "github.com/publicprojects-io/turkiye-tc-kimlik-numarasi/implementations/go"
)

func main() {
	typed := "10000000146"
	if err := turkiye_tc_kimlik_numarasi.Validate(typed); err == nil {
		// Accept the value.
		fmt.Println("accepted")
	}
	// Output:
	// accepted
}
```

### 2. Tell the user what is wrong

```go
package main

import (
	"errors"
	"fmt"

	turkiye_tc_kimlik_numarasi "github.com/publicprojects-io/turkiye-tc-kimlik-numarasi/implementations/go"
)

func main() {
	message := func(err error) string {
		switch {
		case errors.Is(err, turkiye_tc_kimlik_numarasi.Characters):
			return "This number contains characters that are not allowed."
		case errors.Is(err, turkiye_tc_kimlik_numarasi.Length):
			return "This number has the wrong number of characters."
		case errors.Is(err, turkiye_tc_kimlik_numarasi.Checksum):
			return "This number looks mistyped: its check digit does not match."
		case errors.Is(err, turkiye_tc_kimlik_numarasi.Date):
			return "The date of birth in this number is not a real date."
		case errors.Is(err, turkiye_tc_kimlik_numarasi.Structure):
			return "This number does not follow the issuing rules."
		}
		return "This number is not valid."
	}

	fmt.Println(message(turkiye_tc_kimlik_numarasi.Validate("§0000000146")))
	// Output:
	// This number contains characters that are not allowed.
}
```

### 3. Keep the validated value

```go
package main

import (
	"fmt"

	turkiye_tc_kimlik_numarasi "github.com/publicprojects-io/turkiye-tc-kimlik-numarasi/implementations/go"
)

func main() {
	id, err := turkiye_tc_kimlik_numarasi.Parse("10000000146")
	if err != nil {
		panic(err)
	}
	fmt.Println(id)
	fmt.Printf("stored %d characters\n", len(id.String()))
	// Output:
	// 10000000146
	// stored 11 characters
}
```

### 4. Normalize before storing

```go
package main

import (
	"fmt"

	turkiye_tc_kimlik_numarasi "github.com/publicprojects-io/turkiye-tc-kimlik-numarasi/implementations/go"
)

func main() {
	fmt.Println(turkiye_tc_kimlik_numarasi.Compact("10000000146"))
	// Output:
	// 10000000146
}
```

### 5. Check many values at once

```go
package main

import (
	"fmt"

	turkiye_tc_kimlik_numarasi "github.com/publicprojects-io/turkiye-tc-kimlik-numarasi/implementations/go"
)

func main() {
	inputs := []string{"10000000146", "§0000000146", ""}
	var accepted []string
	problems := 0
	for _, value := range inputs {
		if turkiye_tc_kimlik_numarasi.IsValid(value) {
			accepted = append(accepted, value)
		} else {
			problems++
		}
	}
	fmt.Println(len(accepted), problems)
	// Output:
	// 1 2
}
```

### 6. Catch an invalid value

```go
package main

import (
	"errors"
	"fmt"

	turkiye_tc_kimlik_numarasi "github.com/publicprojects-io/turkiye-tc-kimlik-numarasi/implementations/go"
)

func main() {
	_, err := turkiye_tc_kimlik_numarasi.Parse("§0000000146")
	var kind turkiye_tc_kimlik_numarasi.ErrorKind
	fmt.Println(errors.As(err, &kind), kind == turkiye_tc_kimlik_numarasi.Characters)
	fmt.Println(err)
	// Output:
	// true true
	// characters that cannot appear in this identifier
}
```

## Examples

Every row below is a test in this package.

| Input | Result |
|---|---|
| `10000000146` | `nil` |
| `1234567890` | `turkiye_tc_kimlik_numarasi.Length` |
| `1234567890x` | `turkiye_tc_kimlik_numarasi.Characters` |
| `00000000146` | `turkiye_tc_kimlik_numarasi.Structure` |
| `20000000146` | `turkiye_tc_kimlik_numarasi.Checksum` |
| `§0000000146` | `turkiye_tc_kimlik_numarasi.Characters` |

## Format

Eleven digits, the first never zero. The tenth digit is the units digit of ((sum of digits 1,3,5,7,9) × 7) plus ((sum of digits 2,4,6,8) × 9); the eleventh digit is the units digit of the sum of the first ten digits. The eleventh digit is always even.

## Validation rules

Eleven digits, the first not 0. The tenth digit is ((sum of digits 1, 3, 5, 7, 9) times 7 minus (sum of digits 2, 4, 6, 8)) modulo 10; the eleventh is the sum of the first ten modulo 10.

The rules run in order, and the first one broken is reported:

| Kind | Meaning for this identifier | Example input |
|---|---|---|
| `Characters` | a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol | `1234567890x` |
| `Length` | too few or too many characters once separators are removed | `1234567890` |
| `Structure` | a rule of the scheme is broken, such as an unassigned prefix, a reserved block, a region code that does not exist, or a serial that is never issued | `00000000146` |
| `Checksum` | the check digit or check letter does not match the rest of the number, which usually means a typing mistake | `20000000146` |

Nothing is repaired: a value is never trimmed, padded, re-cased or guessed. A value that breaks a
rule is reported, so the person who typed it can correct it.

## API

| Item | Purpose |
|---|---|
| `Validate(value string) error` | Check a value; on failure, return the `ErrorKind` of the rule it broke. |
| `IsValid(value string) bool` | Check a value when only yes or no matters. |
| `Compact(value string) string` | The normalized form that is validated and stored. |
| `TurkiyeTcKimlikNumarasi` | A validated value: `Parse` (returns an error), `String`, `MarshalText`, `UnmarshalText`; comparable with `==`. |
| `ErrorKind` | `Characters`, `Length`, `Checksum`, `Date`, `Structure`; implements `error`, so `errors.Is` and `errors.As` work. |

Every exported function is total over strings: none panics. Full documentation is in the Go doc comments (`go doc`).

## Design

- **Specification first.** [spec/index.md](spec/index.md) is the contract. A change to a rule
  changes the spec, the code, the Go doc comments and the tests together.
- **Report, never repair.** Invalid input is reported, not corrected.
- **Total.** Validation returns for every string, including empty strings and any Unicode. A
  test feeds it multi-byte characters at every position.
- **Standalone.** No runtime dependencies, and no code shared with the other identifier
  packages in its family: it carries its own copy of every helper it uses.
- **Strict.** `go vet` clean; byte-level ASCII tests, as the Rust crate's.
- **Same as Rust.** Results match the Rust crate `turkiye-tc-kimlik-numarasi` for every input.

## Privacy and security

A national identifier is personal data, and in many countries a sensitive one. Validate it where
it is entered; store it only where it is needed; keep it out of logs, URLs, analytics and error
messages. This package never logs, stores or transmits anything, and its errors carry no part
of the input.

## Limitations

- A valid value is well formed, not necessarily issued, current or belonging to the person who
  presents it. Only the issuing authority can confirm that.
- Only published rules are applied. The check digit is verified.
- Rules follow the scheme as documented in the references below; issuing practice can change.

## Development

```sh
go test ./...   # unit tests, worked examples and the README examples
go vet ./...
```

## References

- [Turkish Identification Number](https://en.wikipedia.org/wiki/Turkish_Identification_Number)
- [Specification](spec/index.md)
- Lily Design System `turkiye-tc-kimlik-numarasi-input` and `turkiye-tc-kimlik-numarasi-view` components, whose documented format
  and validator this package follows.

## License

MIT, Apache-2.0, BSD-3-Clause, GPL-2.0-only, GPL-3.0-only, OGL-UK-3.0, CC-BY-SA-4.0; see [LICENSE.md](LICENSE.md).
