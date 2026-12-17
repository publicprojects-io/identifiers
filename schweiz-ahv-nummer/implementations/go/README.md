# schweiz-ahv-nummer-with-go

Validate the **Swiss Social Security Number (AHV/AVS Number)** of **Switzerland** — AHV-Nummer / Numéro AVS (Schweiz / Suisse / Svizzera) — in Go.

- No runtime dependencies.
- One function to check a value, one type to carry a checked value.
- Every error names the rule that failed.
- Rules and worked examples are written down in a [specification](spec/index.md).
- The Go twin of the Rust crate [`schweiz-ahv-nummer`](https://github.com/publicprojects-io/schweiz-ahv-nummer/tree/main/implementations/rust): same rules, same results.

## Introduction

Thirteen digits, displayed as 756.NNNN.NNNN.NN, always beginning with the country prefix 756. It is a valid EAN-13 barcode number: the final digit is an EAN-13 check digit computed over the twelve preceding digits (alternating-position weights of 1 and 3). Replaced the old 11-digit AHV card number on 1 July 2008. Used as the key for Switzerland's mandatory universal health-insurance (Krankenversicherung/assurance-maladie) enrolment as well as pensions.

**Where to find it:** Printed on the Swiss health-insurance card (carte d'assuré / Versichertenkarte), the AHV/AVS card, and payslips.

| | |
|---|---|
| Country | Switzerland (Schweiz / Suisse / Svizzera), ISO 3166 code `CH` |
| Identifier | Swiss Social Security Number (AHV/AVS Number) |
| Native name | AHV-Nummer / Numéro AVS |
| Check digit | yes, verified by this package |

People mistype identifiers. A check digit, where the scheme has one, catches most single-digit
mistakes and swapped neighbours; format and date rules catch much of the rest. Validating at
the point of entry turns a silent data-quality problem into an immediate, specific message.

Validation is not verification. A valid value is well formed; only the issuing authority can say
whether it was issued, and to whom.

## Installation

```sh
go get github.com/publicprojects-io/schweiz-ahv-nummer/implementations/go
```

The module needs Go 1.22 or later. Import it as `schweiz_ahv_nummer "github.com/publicprojects-io/schweiz-ahv-nummer/implementations/go"`.

## Quick start

```go
// A well-formed value passes.
schweiz_ahv_nummer.Validate("756.9217.0769.85") // nil
schweiz_ahv_nummer.IsValid("756.9217.0769.85") // true

// A malformed value fails with the rule it broke.
errors.Is(schweiz_ahv_nummer.Validate("§56.9217.0769.85"), schweiz_ahv_nummer.Characters) // true
```

## Tutorial

### 1. Validate what the user typed

```go
package main

import (
	"fmt"

	schweiz_ahv_nummer "github.com/publicprojects-io/schweiz-ahv-nummer/implementations/go"
)

func main() {
	typed := "756.9217.0769.85"
	if err := schweiz_ahv_nummer.Validate(typed); err == nil {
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

	schweiz_ahv_nummer "github.com/publicprojects-io/schweiz-ahv-nummer/implementations/go"
)

func main() {
	message := func(err error) string {
		switch {
		case errors.Is(err, schweiz_ahv_nummer.Characters):
			return "This number contains characters that are not allowed."
		case errors.Is(err, schweiz_ahv_nummer.Length):
			return "This number has the wrong number of characters."
		case errors.Is(err, schweiz_ahv_nummer.Checksum):
			return "This number looks mistyped: its check digit does not match."
		case errors.Is(err, schweiz_ahv_nummer.Date):
			return "The date of birth in this number is not a real date."
		case errors.Is(err, schweiz_ahv_nummer.Structure):
			return "This number does not follow the issuing rules."
		}
		return "This number is not valid."
	}

	fmt.Println(message(schweiz_ahv_nummer.Validate("§56.9217.0769.85")))
	// Output:
	// This number contains characters that are not allowed.
}
```

### 3. Keep the validated value

```go
package main

import (
	"fmt"

	schweiz_ahv_nummer "github.com/publicprojects-io/schweiz-ahv-nummer/implementations/go"
)

func main() {
	id, err := schweiz_ahv_nummer.Parse("756.9217.0769.85")
	if err != nil {
		panic(err)
	}
	fmt.Println(id)
	fmt.Printf("stored %d characters\n", len(id.String()))
	// Output:
	// 7569217076985
	// stored 13 characters
}
```

### 4. Normalize before storing

```go
package main

import (
	"fmt"

	schweiz_ahv_nummer "github.com/publicprojects-io/schweiz-ahv-nummer/implementations/go"
)

func main() {
	fmt.Println(schweiz_ahv_nummer.Compact("756.9217.0769.85"))
	// Output:
	// 7569217076985
}
```

### 5. Check many values at once

```go
package main

import (
	"fmt"

	schweiz_ahv_nummer "github.com/publicprojects-io/schweiz-ahv-nummer/implementations/go"
)

func main() {
	inputs := []string{"756.9217.0769.85", "§56.9217.0769.85", ""}
	var accepted []string
	problems := 0
	for _, value := range inputs {
		if schweiz_ahv_nummer.IsValid(value) {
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

	schweiz_ahv_nummer "github.com/publicprojects-io/schweiz-ahv-nummer/implementations/go"
)

func main() {
	_, err := schweiz_ahv_nummer.Parse("§56.9217.0769.85")
	var kind schweiz_ahv_nummer.ErrorKind
	fmt.Println(errors.As(err, &kind), kind == schweiz_ahv_nummer.Characters)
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
| `756.9217.0769.85` | `nil` |
| `756.9217.0769.84` | `schweiz_ahv_nummer.Checksum` |
| `757.9217.0769.85` | `schweiz_ahv_nummer.Structure` |
| `756.9217.0769.8` | `schweiz_ahv_nummer.Length` |
| `756.9217.0769.8x` | `schweiz_ahv_nummer.Characters` |
| `756.9217.0706.00` | `nil` |
| `755.9217.0769.85` | `schweiz_ahv_nummer.Structure` |
| `§56.9217.0769.85` | `schweiz_ahv_nummer.Characters` |

## Format

Thirteen digits, displayed as 756.NNNN.NNNN.NN, always beginning with the country prefix 756. It is a valid EAN-13 barcode number: the final digit is an EAN-13 check digit computed over the twelve preceding digits (alternating-position weights of 1 and 3). Replaced the old 11-digit AHV card number on 1 July 2008.

## Validation rules

Thirteen digits starting 756, the last an EAN-13 check digit (weights 1 and 3 alternately).

The rules run in order, and the first one broken is reported:

| Kind | Meaning for this identifier | Example input |
|---|---|---|
| `Characters` | a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol | `756.9217.0769.8x` |
| `Length` | too few or too many characters once separators are removed | `756.9217.0769.8` |
| `Structure` | a rule of the scheme is broken, such as an unassigned prefix, a reserved block, a region code that does not exist, or a serial that is never issued | `757.9217.0769.85` |
| `Checksum` | the check digit or check letter does not match the rest of the number, which usually means a typing mistake | `756.9217.0769.84` |

Nothing is repaired: a value is never trimmed, padded, re-cased or guessed. A value that breaks a
rule is reported, so the person who typed it can correct it.

## API

| Item | Purpose |
|---|---|
| `Validate(value string) error` | Check a value; on failure, return the `ErrorKind` of the rule it broke. |
| `IsValid(value string) bool` | Check a value when only yes or no matters. |
| `Compact(value string) string` | The normalized form that is validated and stored. |
| `SchweizAhvNummer` | A validated value: `Parse` (returns an error), `String`, `MarshalText`, `UnmarshalText`; comparable with `==`. |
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
- **Same as Rust.** Results match the Rust crate `schweiz-ahv-nummer` for every input.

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

- [Data codes for Switzerland#Social security number](https://en.wikipedia.org/wiki/Data_codes_for_Switzerland)
- [Specification](spec/index.md)
- Lily Design System `schweiz-ahv-nummer-input` and `schweiz-ahv-nummer-view` components, whose documented format
  and validator this package follows.

## License

MIT, Apache-2.0, BSD-3-Clause, GPL-2.0-only, GPL-3.0-only, OGL-UK-3.0, CC-BY-SA-4.0; see [LICENSE.md](LICENSE.md).
