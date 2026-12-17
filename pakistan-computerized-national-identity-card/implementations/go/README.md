# pakistan-computerized-national-identity-card-with-go

Validate the **Computerized National Identity Card Number (CNIC)** of **Pakistan** — قومی شناختی کارڈ نمبر (Qaumī Shanākhtī Card Number) (پاکستان (Pākistān)) — in Go.

- No runtime dependencies.
- One function to check a value, one type to carry a checked value.
- Every error names the rule that failed.
- Rules and worked examples are written down in a [specification](spec/index.md).
- The Go twin of the Rust crate [`pakistan-computerized-national-identity-card`](https://github.com/publicprojects-io/pakistan-computerized-national-identity-card/tree/main/implementations/rust): same rules, same results.

## Introduction

Thirteen digits, written 12345-1234567-1: a five-digit locality code (province, division, district and tehsil), a seven-digit family number, and a final digit that is odd for a male and even for a female. There is no check digit.

**Where to find it:** Printed on the Computerized National Identity Card (CNIC) issued by NADRA, and asked for by hospitals, banks, schools and government services.

| | |
|---|---|
| Country | Pakistan (پاکستان (Pākistān)), ISO 3166 code `PK` |
| Identifier | Computerized National Identity Card Number (CNIC) |
| Native name | قومی شناختی کارڈ نمبر (Qaumī Shanākhtī Card Number) |
| Check digit | none published; format rules only |

People mistype identifiers. A check digit, where the scheme has one, catches most single-digit
mistakes and swapped neighbours; format and date rules catch much of the rest. Validating at
the point of entry turns a silent data-quality problem into an immediate, specific message.

Validation is not verification. A valid value is well formed; only the issuing authority can say
whether it was issued, and to whom.

## Installation

```sh
go get github.com/publicprojects-io/pakistan-computerized-national-identity-card/implementations/go
```

The module needs Go 1.22 or later. Import it as `pakistan_computerized_national_identity_card "github.com/publicprojects-io/pakistan-computerized-national-identity-card/implementations/go"`.

## Quick start

```go
// A well-formed value passes.
pakistan_computerized_national_identity_card.Validate("35202-1234567-1") // nil
pakistan_computerized_national_identity_card.IsValid("35202-1234567-1") // true

// A malformed value fails with the rule it broke.
errors.Is(pakistan_computerized_national_identity_card.Validate("§5202-1234567-1"), pakistan_computerized_national_identity_card.Characters) // true
```

## Tutorial

### 1. Validate what the user typed

```go
package main

import (
	"fmt"

	pakistan_computerized_national_identity_card "github.com/publicprojects-io/pakistan-computerized-national-identity-card/implementations/go"
)

func main() {
	typed := "35202-1234567-1"
	if err := pakistan_computerized_national_identity_card.Validate(typed); err == nil {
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

	pakistan_computerized_national_identity_card "github.com/publicprojects-io/pakistan-computerized-national-identity-card/implementations/go"
)

func main() {
	message := func(err error) string {
		switch {
		case errors.Is(err, pakistan_computerized_national_identity_card.Characters):
			return "This number contains characters that are not allowed."
		case errors.Is(err, pakistan_computerized_national_identity_card.Length):
			return "This number has the wrong number of characters."
		case errors.Is(err, pakistan_computerized_national_identity_card.Checksum):
			return "This number looks mistyped: its check digit does not match."
		case errors.Is(err, pakistan_computerized_national_identity_card.Date):
			return "The date of birth in this number is not a real date."
		case errors.Is(err, pakistan_computerized_national_identity_card.Structure):
			return "This number does not follow the issuing rules."
		}
		return "This number is not valid."
	}

	fmt.Println(message(pakistan_computerized_national_identity_card.Validate("§5202-1234567-1")))
	// Output:
	// This number contains characters that are not allowed.
}
```

### 3. Keep the validated value

```go
package main

import (
	"fmt"

	pakistan_computerized_national_identity_card "github.com/publicprojects-io/pakistan-computerized-national-identity-card/implementations/go"
)

func main() {
	id, err := pakistan_computerized_national_identity_card.Parse("35202-1234567-1")
	if err != nil {
		panic(err)
	}
	fmt.Println(id)
	fmt.Printf("stored %d characters\n", len(id.String()))
	// Output:
	// 3520212345671
	// stored 13 characters
}
```

### 4. Normalize before storing

```go
package main

import (
	"fmt"

	pakistan_computerized_national_identity_card "github.com/publicprojects-io/pakistan-computerized-national-identity-card/implementations/go"
)

func main() {
	fmt.Println(pakistan_computerized_national_identity_card.Compact("35202-1234567-1"))
	// Output:
	// 3520212345671
}
```

### 5. Check many values at once

```go
package main

import (
	"fmt"

	pakistan_computerized_national_identity_card "github.com/publicprojects-io/pakistan-computerized-national-identity-card/implementations/go"
)

func main() {
	inputs := []string{"35202-1234567-1", "§5202-1234567-1", ""}
	var accepted []string
	problems := 0
	for _, value := range inputs {
		if pakistan_computerized_national_identity_card.IsValid(value) {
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

	pakistan_computerized_national_identity_card "github.com/publicprojects-io/pakistan-computerized-national-identity-card/implementations/go"
)

func main() {
	_, err := pakistan_computerized_national_identity_card.Parse("§5202-1234567-1")
	var kind pakistan_computerized_national_identity_card.ErrorKind
	fmt.Println(errors.As(err, &kind), kind == pakistan_computerized_national_identity_card.Characters)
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
| `35202-1234567-1` | `nil` |
| `352021234567` | `pakistan_computerized_national_identity_card.Length` |
| `0520212345671` | `pakistan_computerized_national_identity_card.Structure` |
| `§5202-1234567-1` | `pakistan_computerized_national_identity_card.Characters` |

## Format

Thirteen digits, written 12345-1234567-1: a five-digit locality code (province, division, district and tehsil), a seven-digit family number, and a final digit that is odd for a male and even for a female. There is no check digit.

## Validation rules

Thirteen digits: a five-digit locality code (its first digit, the province, is 1 to 7), a seven-digit family number, and a final digit that is odd for a male and even for a female. There is no check digit.

The rules run in order, and the first one broken is reported:

| Kind | Meaning for this identifier | Example input |
|---|---|---|
| `Characters` | a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol | `§5202-1234567-1` |
| `Length` | too few or too many characters once separators are removed | `352021234567` |
| `Structure` | a rule of the scheme is broken, such as an unassigned prefix, a reserved block, a region code that does not exist, or a serial that is never issued | `0520212345671` |

Nothing is repaired: a value is never trimmed, padded, re-cased or guessed. A value that breaks a
rule is reported, so the person who typed it can correct it.

## API

| Item | Purpose |
|---|---|
| `Validate(value string) error` | Check a value; on failure, return the `ErrorKind` of the rule it broke. |
| `IsValid(value string) bool` | Check a value when only yes or no matters. |
| `Compact(value string) string` | The normalized form that is validated and stored. |
| `PakistanComputerizedNationalIdentityCard` | A validated value: `Parse` (returns an error), `String`, `MarshalText`, `UnmarshalText`; comparable with `==`. |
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
- **Same as Rust.** Results match the Rust crate `pakistan-computerized-national-identity-card` for every input.

## Privacy and security

A national identifier is personal data, and in many countries a sensitive one. Validate it where
it is entered; store it only where it is needed; keep it out of logs, URLs, analytics and error
messages. This package never logs, stores or transmits anything, and its errors carry no part
of the input.

## Limitations

- A valid value is well formed, not necessarily issued, current or belonging to the person who
  presents it. Only the issuing authority can confirm that.
- Only published rules are applied. This scheme publishes no check-digit algorithm, so format rules are all that can be checked.
- Rules follow the scheme as documented in the references below; issuing practice can change.

## Development

```sh
go test ./...   # unit tests, worked examples and the README examples
go vet ./...
```

## References

- [Computerized National Identity Card](https://en.wikipedia.org/wiki/Computerized_National_Identity_Card)
- [Specification](spec/index.md)
- Lily Design System `pakistan-computerized-national-identity-card-input` and `pakistan-computerized-national-identity-card-view` components, whose documented format
  and validator this package follows.

## License

MIT, Apache-2.0, BSD-3-Clause, GPL-2.0-only, GPL-3.0-only, OGL-UK-3.0, CC-BY-SA-4.0; see [LICENSE.md](LICENSE.md).
