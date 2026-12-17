# iran-kod-e-melli-with-go

Validate the **National Code** of **Iran** — کد ملی (Kod-e Melli) (ایران (Īrān)) — in Go.

- No runtime dependencies.
- One function to check a value, one type to carry a checked value.
- Every error names the rule that failed.
- Rules and worked examples are written down in a [specification](spec/index.md).
- The Go twin of the Rust crate [`iran-kod-e-melli`](https://github.com/publicprojects-io/iran-kod-e-melli/tree/main/implementations/rust): same rules, same results.

## Introduction

Ten digits whose last digit is a check digit. The first nine digits are multiplied by 10,9,8,7,6,5,4,3,2 and summed; with r the sum's Modulus-11 remainder, the check digit is r when r is less than 2, otherwise 11 minus r. A number whose ten digits are all the same is never valid.

**Where to find it:** Printed on the National Card (کارت ملی) and on the birth certificate, and asked for by banks, insurers, hospitals and government services.

| | |
|---|---|
| Country | Iran (ایران (Īrān)), ISO 3166 code `IR` |
| Identifier | National Code |
| Native name | کد ملی (Kod-e Melli) |
| Check digit | yes, verified by this package |

People mistype identifiers. A check digit, where the scheme has one, catches most single-digit
mistakes and swapped neighbours; format and date rules catch much of the rest. Validating at
the point of entry turns a silent data-quality problem into an immediate, specific message.

Validation is not verification. A valid value is well formed; only the issuing authority can say
whether it was issued, and to whom.

## Installation

```sh
go get github.com/publicprojects-io/iran-kod-e-melli/implementations/go
```

The module needs Go 1.22 or later. Import it as `iran_kod_e_melli "github.com/publicprojects-io/iran-kod-e-melli/implementations/go"`.

## Quick start

```go
// A well-formed value passes.
iran_kod_e_melli.Validate("0499370899") // nil
iran_kod_e_melli.IsValid("0499370899") // true

// A malformed value fails with the rule it broke.
errors.Is(iran_kod_e_melli.Validate("§499370899"), iran_kod_e_melli.Characters) // true
```

## Tutorial

### 1. Validate what the user typed

```go
package main

import (
	"fmt"

	iran_kod_e_melli "github.com/publicprojects-io/iran-kod-e-melli/implementations/go"
)

func main() {
	typed := "0499370899"
	if err := iran_kod_e_melli.Validate(typed); err == nil {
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

	iran_kod_e_melli "github.com/publicprojects-io/iran-kod-e-melli/implementations/go"
)

func main() {
	message := func(err error) string {
		switch {
		case errors.Is(err, iran_kod_e_melli.Characters):
			return "This number contains characters that are not allowed."
		case errors.Is(err, iran_kod_e_melli.Length):
			return "This number has the wrong number of characters."
		case errors.Is(err, iran_kod_e_melli.Checksum):
			return "This number looks mistyped: its check digit does not match."
		case errors.Is(err, iran_kod_e_melli.Date):
			return "The date of birth in this number is not a real date."
		case errors.Is(err, iran_kod_e_melli.Structure):
			return "This number does not follow the issuing rules."
		}
		return "This number is not valid."
	}

	fmt.Println(message(iran_kod_e_melli.Validate("§499370899")))
	// Output:
	// This number contains characters that are not allowed.
}
```

### 3. Keep the validated value

```go
package main

import (
	"fmt"

	iran_kod_e_melli "github.com/publicprojects-io/iran-kod-e-melli/implementations/go"
)

func main() {
	id, err := iran_kod_e_melli.Parse("0499370899")
	if err != nil {
		panic(err)
	}
	fmt.Println(id)
	fmt.Printf("stored %d characters\n", len(id.String()))
	// Output:
	// 0499370899
	// stored 10 characters
}
```

### 4. Normalize before storing

```go
package main

import (
	"fmt"

	iran_kod_e_melli "github.com/publicprojects-io/iran-kod-e-melli/implementations/go"
)

func main() {
	fmt.Println(iran_kod_e_melli.Compact("0499370899"))
	// Output:
	// 0499370899
}
```

### 5. Check many values at once

```go
package main

import (
	"fmt"

	iran_kod_e_melli "github.com/publicprojects-io/iran-kod-e-melli/implementations/go"
)

func main() {
	inputs := []string{"0499370899", "§499370899", ""}
	var accepted []string
	problems := 0
	for _, value := range inputs {
		if iran_kod_e_melli.IsValid(value) {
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

	iran_kod_e_melli "github.com/publicprojects-io/iran-kod-e-melli/implementations/go"
)

func main() {
	_, err := iran_kod_e_melli.Parse("§499370899")
	var kind iran_kod_e_melli.ErrorKind
	fmt.Println(errors.As(err, &kind), kind == iran_kod_e_melli.Characters)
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
| `0499370899` | `nil` |
| `0499370898` | `iran_kod_e_melli.Checksum` |
| `1111111111` | `iran_kod_e_melli.Structure` |
| `049937089` | `iran_kod_e_melli.Length` |
| `049937089x` | `iran_kod_e_melli.Characters` |
| `0499370090` | `nil` |
| `0499370041` | `nil` |
| `0499370890` | `iran_kod_e_melli.Checksum` |
| `§499370899` | `iran_kod_e_melli.Characters` |

## Format

Ten digits whose last digit is a check digit. The first nine digits are multiplied by 10,9,8,7,6,5,4,3,2 and summed; with r the sum's Modulus-11 remainder, the check digit is r when r is less than 2, otherwise 11 minus r. A number whose ten digits are all the same is never valid.

## Validation rules

Ten digits, not one digit repeated ten times, and a check from the first nine times 10 down to 2 modulo 11 (a remainder under 2 is the check itself, else 11 minus it).

The rules run in order, and the first one broken is reported:

| Kind | Meaning for this identifier | Example input |
|---|---|---|
| `Characters` | a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol | `049937089x` |
| `Length` | too few or too many characters once separators are removed | `049937089` |
| `Structure` | a rule of the scheme is broken, such as an unassigned prefix, a reserved block, a region code that does not exist, or a serial that is never issued | `1111111111` |
| `Checksum` | the check digit or check letter does not match the rest of the number, which usually means a typing mistake | `0499370898` |

Nothing is repaired: a value is never trimmed, padded, re-cased or guessed. A value that breaks a
rule is reported, so the person who typed it can correct it.

## API

| Item | Purpose |
|---|---|
| `Validate(value string) error` | Check a value; on failure, return the `ErrorKind` of the rule it broke. |
| `IsValid(value string) bool` | Check a value when only yes or no matters. |
| `Compact(value string) string` | The normalized form that is validated and stored. |
| `IranKodEMelli` | A validated value: `Parse` (returns an error), `String`, `MarshalText`, `UnmarshalText`; comparable with `==`. |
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
- **Same as Rust.** Results match the Rust crate `iran-kod-e-melli` for every input.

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

- [Iranian identity card](https://en.wikipedia.org/wiki/Iranian_identity_card)
- [Specification](spec/index.md)
- Lily Design System `iran-kod-e-melli-input` and `iran-kod-e-melli-view` components, whose documented format
  and validator this package follows.

## License

MIT, Apache-2.0, BSD-3-Clause, GPL-2.0-only, GPL-3.0-only, OGL-UK-3.0, CC-BY-SA-4.0; see [LICENSE.md](LICENSE.md).
