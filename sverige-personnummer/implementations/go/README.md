# sverige-personnummer-with-go

Validate the **Personal Identity Number** of **Sweden** — Personnummer (Sverige) — in Go.

- No runtime dependencies.
- One function to check a value, one type to carry a checked value.
- Every error names the rule that failed.
- Rules and worked examples are written down in a [specification](spec/index.md).
- The Go twin of the Rust crate [`sverige-personnummer`](https://github.com/publicprojects-io/sverige-personnummer/tree/main/implementations/rust): same rules, same results.

## Introduction

National identification number issued by Skatteverket since 1947, twelve digits CCYYMMDDZZZQ in automated data (or ten digits when the century is implicit). CCYYMMDD is the date of birth, ZZZ is the individual serial number whose third digit is odd for males and even for females, and Q is a Luhn check digit.

**Where to find it:** Passports, national ID cards, driving licences, health-care cards, payslips, and tax correspondence; held by the Swedish Tax Agency (Skatteverket).

| | |
|---|---|
| Country | Sweden (Sverige), ISO 3166 code `SE` |
| Identifier | Personal Identity Number |
| Native name | Personnummer |
| Check digit | yes, verified by this package |

People mistype identifiers. A check digit, where the scheme has one, catches most single-digit
mistakes and swapped neighbours; format and date rules catch much of the rest. Validating at
the point of entry turns a silent data-quality problem into an immediate, specific message.

Validation is not verification. A valid value is well formed; only the issuing authority can say
whether it was issued, and to whom.

## Installation

```sh
go get github.com/publicprojects-io/sverige-personnummer/implementations/go
```

The module needs Go 1.22 or later. Import it as `sverige_personnummer "github.com/publicprojects-io/sverige-personnummer/implementations/go"`.

## Quick start

```go
// A well-formed value passes.
sverige_personnummer.Validate("811218-9876") // nil
sverige_personnummer.IsValid("811218-9876") // true

// A malformed value fails with the rule it broke.
errors.Is(sverige_personnummer.Validate("§11218-9876"), sverige_personnummer.Characters) // true
```

## Tutorial

### 1. Validate what the user typed

```go
package main

import (
	"fmt"

	sverige_personnummer "github.com/publicprojects-io/sverige-personnummer/implementations/go"
)

func main() {
	typed := "811218-9876"
	if err := sverige_personnummer.Validate(typed); err == nil {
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

	sverige_personnummer "github.com/publicprojects-io/sverige-personnummer/implementations/go"
)

func main() {
	message := func(err error) string {
		switch {
		case errors.Is(err, sverige_personnummer.Characters):
			return "This number contains characters that are not allowed."
		case errors.Is(err, sverige_personnummer.Length):
			return "This number has the wrong number of characters."
		case errors.Is(err, sverige_personnummer.Checksum):
			return "This number looks mistyped: its check digit does not match."
		case errors.Is(err, sverige_personnummer.Date):
			return "The date of birth in this number is not a real date."
		case errors.Is(err, sverige_personnummer.Structure):
			return "This number does not follow the issuing rules."
		}
		return "This number is not valid."
	}

	fmt.Println(message(sverige_personnummer.Validate("§11218-9876")))
	// Output:
	// This number contains characters that are not allowed.
}
```

### 3. Keep the validated value

```go
package main

import (
	"fmt"

	sverige_personnummer "github.com/publicprojects-io/sverige-personnummer/implementations/go"
)

func main() {
	id, err := sverige_personnummer.Parse("811218-9876")
	if err != nil {
		panic(err)
	}
	fmt.Println(id)
	fmt.Printf("stored %d characters\n", len(id.String()))
	// Output:
	// 8112189876
	// stored 10 characters
}
```

### 4. Normalize before storing

```go
package main

import (
	"fmt"

	sverige_personnummer "github.com/publicprojects-io/sverige-personnummer/implementations/go"
)

func main() {
	fmt.Println(sverige_personnummer.Compact("811218-9876"))
	// Output:
	// 8112189876
}
```

### 5. Check many values at once

```go
package main

import (
	"fmt"

	sverige_personnummer "github.com/publicprojects-io/sverige-personnummer/implementations/go"
)

func main() {
	inputs := []string{"811218-9876", "§11218-9876", ""}
	var accepted []string
	problems := 0
	for _, value := range inputs {
		if sverige_personnummer.IsValid(value) {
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

	sverige_personnummer "github.com/publicprojects-io/sverige-personnummer/implementations/go"
)

func main() {
	_, err := sverige_personnummer.Parse("§11218-9876")
	var kind sverige_personnummer.ErrorKind
	fmt.Println(errors.As(err, &kind), kind == sverige_personnummer.Characters)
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
| `811218-9876` | `nil` |
| `811228-9874` | `nil` |
| `19811228-9874` | `nil` |
| `198112289874` | `nil` |
| `198102909874` | `sverige_personnummer.Date` |
| `811228-9875` | `sverige_personnummer.Checksum` |
| `19810230-9874` | `sverige_personnummer.Date` |
| `811228-987` | `sverige_personnummer.Length` |
| `81122x-9874` | `sverige_personnummer.Characters` |
| `811218+9876` | `nil` |
| `811278-9873` | `nil` |
| `20000229-2399` | `nil` |
| `19000229-2399` | `sverige_personnummer.Date` |
| `19811218-9877` | `sverige_personnummer.Checksum` |
| `§11218-9876` | `sverige_personnummer.Characters` |

## Format

12 digits in the format CCYYMMDDZZZQ: CCYYMMDD is the date of birth, ZZZ a serial (odd male, even female), and Q a Luhn check digit.

## Validation rules

Ten digits as YYMMDDNNNC, or twelve as YYYYMMDDNNNC, the last a Luhn check over the ten-digit form, and a real date (a day above 60 is a samordningsnummer, the real day plus 60). The "+" that marks someone aged 100 or more is a separator here.

The rules run in order, and the first one broken is reported:

| Kind | Meaning for this identifier | Example input |
|---|---|---|
| `Characters` | a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol | `81122x-9874` |
| `Length` | too few or too many characters once separators are removed | `811228-987` |
| `Date` | the embedded date of birth is not a real calendar date | `198102909874` |
| `Checksum` | the check digit or check letter does not match the rest of the number, which usually means a typing mistake | `811228-9875` |

Nothing is repaired: a value is never trimmed, padded, re-cased or guessed. A value that breaks a
rule is reported, so the person who typed it can correct it.

## API

| Item | Purpose |
|---|---|
| `Validate(value string) error` | Check a value; on failure, return the `ErrorKind` of the rule it broke. |
| `IsValid(value string) bool` | Check a value when only yes or no matters. |
| `Compact(value string) string` | The normalized form that is validated and stored. |
| `SverigePersonnummer` | A validated value: `Parse` (returns an error), `String`, `MarshalText`, `UnmarshalText`; comparable with `==`. |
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
- **Same as Rust.** Results match the Rust crate `sverige-personnummer` for every input.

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

- [Personal identity number (Sweden)](https://en.wikipedia.org/wiki/Personal_identity_number_(Sweden))
- [Specification](spec/index.md)
- Lily Design System `sverige-personnummer-input` and `sverige-personnummer-view` components, whose documented format
  and validator this package follows.

## License

MIT, Apache-2.0, BSD-3-Clause, GPL-2.0-only, GPL-3.0-only, OGL-UK-3.0, CC-BY-SA-4.0; see [LICENSE.md](LICENSE.md).
