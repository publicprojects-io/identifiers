# pilipinas-philsys-card-number-with-go

Validate the **PhilSys Card Number (PCN)** of **Philippines** — PhilSys Card Number (PCN) (Pilipinas) — in Go.

- No runtime dependencies.
- One function to check a value, one type to carry a checked value.
- Every error names the rule that failed.
- Rules and worked examples are written down in a [specification](spec/index.md).
- The Go twin of the Rust crate [`pilipinas-philsys-card-number`](https://github.com/publicprojects-io/pilipinas-philsys-card-number/tree/main/implementations/rust): same rules, same results.

## Introduction

Sixteen digits, written NNNN-NNNN-NNNN-NNNN, issued by the Philippine Statistics Authority: the public token of the confidential PhilSys Number (PSN). It encodes nothing about the holder and no check digit is published. Republic Act 11055 forbids collecting the twelve-digit PSN; use the PCN.

**Where to find it:** Printed on the front of the PhilID card and the ePhilID, and encoded in its signed QR code.

| | |
|---|---|
| Country | Philippines (Pilipinas), ISO 3166 code `PH` |
| Identifier | PhilSys Card Number (PCN) |
| Native name | PhilSys Card Number (PCN) |
| Check digit | none published; format rules only |

People mistype identifiers. A check digit, where the scheme has one, catches most single-digit
mistakes and swapped neighbours; format and date rules catch much of the rest. Validating at
the point of entry turns a silent data-quality problem into an immediate, specific message.

Validation is not verification. A valid value is well formed; only the issuing authority can say
whether it was issued, and to whom.

## Installation

```sh
go get github.com/publicprojects-io/pilipinas-philsys-card-number/implementations/go
```

The module needs Go 1.22 or later. Import it as `pilipinas_philsys_card_number "github.com/publicprojects-io/pilipinas-philsys-card-number/implementations/go"`.

## Quick start

```go
// A well-formed value passes.
pilipinas_philsys_card_number.Validate("1234-5678-9012-3456") // nil
pilipinas_philsys_card_number.IsValid("1234-5678-9012-3456") // true

// A malformed value fails with the rule it broke.
errors.Is(pilipinas_philsys_card_number.Validate("§234-5678-9012-3456"), pilipinas_philsys_card_number.Characters) // true
```

## Tutorial

### 1. Validate what the user typed

```go
package main

import (
	"fmt"

	pilipinas_philsys_card_number "github.com/publicprojects-io/pilipinas-philsys-card-number/implementations/go"
)

func main() {
	typed := "1234-5678-9012-3456"
	if err := pilipinas_philsys_card_number.Validate(typed); err == nil {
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

	pilipinas_philsys_card_number "github.com/publicprojects-io/pilipinas-philsys-card-number/implementations/go"
)

func main() {
	message := func(err error) string {
		switch {
		case errors.Is(err, pilipinas_philsys_card_number.Characters):
			return "This number contains characters that are not allowed."
		case errors.Is(err, pilipinas_philsys_card_number.Length):
			return "This number has the wrong number of characters."
		case errors.Is(err, pilipinas_philsys_card_number.Checksum):
			return "This number looks mistyped: its check digit does not match."
		case errors.Is(err, pilipinas_philsys_card_number.Date):
			return "The date of birth in this number is not a real date."
		case errors.Is(err, pilipinas_philsys_card_number.Structure):
			return "This number does not follow the issuing rules."
		}
		return "This number is not valid."
	}

	fmt.Println(message(pilipinas_philsys_card_number.Validate("§234-5678-9012-3456")))
	// Output:
	// This number contains characters that are not allowed.
}
```

### 3. Keep the validated value

```go
package main

import (
	"fmt"

	pilipinas_philsys_card_number "github.com/publicprojects-io/pilipinas-philsys-card-number/implementations/go"
)

func main() {
	id, err := pilipinas_philsys_card_number.Parse("1234-5678-9012-3456")
	if err != nil {
		panic(err)
	}
	fmt.Println(id)
	fmt.Printf("stored %d characters\n", len(id.String()))
	// Output:
	// 1234567890123456
	// stored 16 characters
}
```

### 4. Normalize before storing

```go
package main

import (
	"fmt"

	pilipinas_philsys_card_number "github.com/publicprojects-io/pilipinas-philsys-card-number/implementations/go"
)

func main() {
	fmt.Println(pilipinas_philsys_card_number.Compact("1234-5678-9012-3456"))
	// Output:
	// 1234567890123456
}
```

### 5. Check many values at once

```go
package main

import (
	"fmt"

	pilipinas_philsys_card_number "github.com/publicprojects-io/pilipinas-philsys-card-number/implementations/go"
)

func main() {
	inputs := []string{"1234-5678-9012-3456", "§234-5678-9012-3456", ""}
	var accepted []string
	problems := 0
	for _, value := range inputs {
		if pilipinas_philsys_card_number.IsValid(value) {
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

	pilipinas_philsys_card_number "github.com/publicprojects-io/pilipinas-philsys-card-number/implementations/go"
)

func main() {
	_, err := pilipinas_philsys_card_number.Parse("§234-5678-9012-3456")
	var kind pilipinas_philsys_card_number.ErrorKind
	fmt.Println(errors.As(err, &kind), kind == pilipinas_philsys_card_number.Characters)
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
| `1234-5678-9012-3456` | `nil` |
| `123456789012` | `pilipinas_philsys_card_number.Length` |
| `§234-5678-9012-3456` | `pilipinas_philsys_card_number.Characters` |

## Format

Sixteen digits, written NNNN-NNNN-NNNN-NNNN, issued by the Philippine Statistics Authority: the public token of the confidential PhilSys Number (PSN). It encodes nothing about the holder and no check digit is published. Republic Act 11055 forbids collecting the twelve-digit PSN; use the PCN.

## Validation rules

Sixteen digits, written NNNN-NNNN-NNNN-NNNN: the PhilSys Card Number (PCN) printed on the front of the PhilID, the public token of the confidential twelve-digit PhilSys Number (PSN). It encodes nothing about the holder and no check digit is published. Do not collect the PSN.

The rules run in order, and the first one broken is reported:

| Kind | Meaning for this identifier | Example input |
|---|---|---|
| `Characters` | a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol | `§234-5678-9012-3456` |
| `Length` | too few or too many characters once separators are removed | `123456789012` |

Nothing is repaired: a value is never trimmed, padded, re-cased or guessed. A value that breaks a
rule is reported, so the person who typed it can correct it.

## API

| Item | Purpose |
|---|---|
| `Validate(value string) error` | Check a value; on failure, return the `ErrorKind` of the rule it broke. |
| `IsValid(value string) bool` | Check a value when only yes or no matters. |
| `Compact(value string) string` | The normalized form that is validated and stored. |
| `PilipinasPhilsysCardNumber` | A validated value: `Parse` (returns an error), `String`, `MarshalText`, `UnmarshalText`; comparable with `==`. |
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
- **Same as Rust.** Results match the Rust crate `pilipinas-philsys-card-number` for every input.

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

- [Philippine Identification System](https://en.wikipedia.org/wiki/Philippine_Identification_System)
- [Specification](spec/index.md)
- Lily Design System `pilipinas-philsys-card-number-input` and `pilipinas-philsys-card-number-view` components, whose documented format
  and validator this package follows.

## License

MIT, Apache-2.0, BSD-3-Clause, GPL-2.0-only, GPL-3.0-only, OGL-UK-3.0, CC-BY-SA-4.0; see [LICENSE.md](LICENSE.md).
