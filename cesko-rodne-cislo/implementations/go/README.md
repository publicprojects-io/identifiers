# cesko-rodne-cislo-with-go

Validate the **Birth Number / National Identification Number** of **Czech Republic** — Rodné číslo (RČ) (Česko) — in Go.

- No runtime dependencies.
- One function to check a value, one type to carry a checked value.
- Every error names the rule that failed.
- Rules and worked examples are written down in a [specification](spec/index.md).
- The Go twin of the Rust crate [`cesko-rodne-cislo`](https://github.com/publicprojects-io/cesko-rodne-cislo/tree/main/implementations/rust): same rules, same results.

## Introduction

Nine- or ten-digit number in the form YYXXDD/SSSC: YY is the last two digits of the year of birth; XX is the month of birth (01–12 for men, 51–62 for women, with +70 used when serial numbers run out); DD is the day; SSS is a serial number; and C is a check digit (omitted for people born before 1 January 1954). A ten-digit number must be divisible by 11.

**Where to find it:** Birth certificate, national ID card (občanský průkaz), driving licence, and health-insurance card.

| | |
|---|---|
| Country | Czech Republic (Česko), ISO 3166 code `CZ` |
| Identifier | Birth Number / National Identification Number |
| Native name | Rodné číslo (RČ) |
| Check digit | yes, verified by this package |

People mistype identifiers. A check digit, where the scheme has one, catches most single-digit
mistakes and swapped neighbours; format and date rules catch much of the rest. Validating at
the point of entry turns a silent data-quality problem into an immediate, specific message.

Validation is not verification. A valid value is well formed; only the issuing authority can say
whether it was issued, and to whom.

## Installation

```sh
go get github.com/publicprojects-io/cesko-rodne-cislo/implementations/go
```

The module needs Go 1.22 or later. Import it as `cesko_rodne_cislo "github.com/publicprojects-io/cesko-rodne-cislo/implementations/go"`.

## Quick start

```go
// A well-formed value passes.
cesko_rodne_cislo.Validate("736028/5163") // nil
cesko_rodne_cislo.IsValid("736028/5163") // true

// A malformed value fails with the rule it broke.
errors.Is(cesko_rodne_cislo.Validate("§36028/5163"), cesko_rodne_cislo.Characters) // true
```

## Tutorial

### 1. Validate what the user typed

```go
package main

import (
	"fmt"

	cesko_rodne_cislo "github.com/publicprojects-io/cesko-rodne-cislo/implementations/go"
)

func main() {
	typed := "736028/5163"
	if err := cesko_rodne_cislo.Validate(typed); err == nil {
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

	cesko_rodne_cislo "github.com/publicprojects-io/cesko-rodne-cislo/implementations/go"
)

func main() {
	message := func(err error) string {
		switch {
		case errors.Is(err, cesko_rodne_cislo.Characters):
			return "This number contains characters that are not allowed."
		case errors.Is(err, cesko_rodne_cislo.Length):
			return "This number has the wrong number of characters."
		case errors.Is(err, cesko_rodne_cislo.Checksum):
			return "This number looks mistyped: its check digit does not match."
		case errors.Is(err, cesko_rodne_cislo.Date):
			return "The date of birth in this number is not a real date."
		case errors.Is(err, cesko_rodne_cislo.Structure):
			return "This number does not follow the issuing rules."
		}
		return "This number is not valid."
	}

	fmt.Println(message(cesko_rodne_cislo.Validate("§36028/5163")))
	// Output:
	// This number contains characters that are not allowed.
}
```

### 3. Keep the validated value

```go
package main

import (
	"fmt"

	cesko_rodne_cislo "github.com/publicprojects-io/cesko-rodne-cislo/implementations/go"
)

func main() {
	id, err := cesko_rodne_cislo.Parse("736028/5163")
	if err != nil {
		panic(err)
	}
	fmt.Println(id)
	fmt.Printf("stored %d characters\n", len(id.String()))
	// Output:
	// 7360285163
	// stored 10 characters
}
```

### 4. Normalize before storing

```go
package main

import (
	"fmt"

	cesko_rodne_cislo "github.com/publicprojects-io/cesko-rodne-cislo/implementations/go"
)

func main() {
	fmt.Println(cesko_rodne_cislo.Compact("736028/5163"))
	// Output:
	// 7360285163
}
```

### 5. Check many values at once

```go
package main

import (
	"fmt"

	cesko_rodne_cislo "github.com/publicprojects-io/cesko-rodne-cislo/implementations/go"
)

func main() {
	inputs := []string{"736028/5163", "§36028/5163", ""}
	var accepted []string
	problems := 0
	for _, value := range inputs {
		if cesko_rodne_cislo.IsValid(value) {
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

	cesko_rodne_cislo "github.com/publicprojects-io/cesko-rodne-cislo/implementations/go"
)

func main() {
	_, err := cesko_rodne_cislo.Parse("§36028/5163")
	var kind cesko_rodne_cislo.ErrorKind
	fmt.Println(errors.As(err, &kind), kind == cesko_rodne_cislo.Characters)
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
| `736028/5163` | `nil` |
| `710319/2745` | `nil` |
| `535319/123` | `nil` |
| `710319/2746` | `cesko_rodne_cislo.Checksum` |
| `711319/2745` | `cesko_rodne_cislo.Date` |
| `710319/123` | `cesko_rodne_cislo.Structure` |
| `71031927` | `cesko_rodne_cislo.Length` |
| `530101/123` | `nil` |
| `540101/123` | `cesko_rodne_cislo.Structure` |
| `047101/0012` | `nil` |
| `800101/0040` | `nil` |
| `010229/0016` | `cesko_rodne_cislo.Date` |
| `736028/5164` | `cesko_rodne_cislo.Checksum` |
| `§36028/5163` | `cesko_rodne_cislo.Characters` |

## Format

nine or ten digits in the format YYXXDD/SSSC where XX=MM for males and MM+50 for females; the ten-digit form ends in a check digit and is usually divisible by 11.

## Validation rules

YYMMDD/SSSC: nine digits for someone born before 1954 (no check), or ten with the whole number divisible by 11 (a check of 0 stands for a remainder of 10 in the first nine, used up to 1985). The month carries the sex (+50 for women) and, from 2004, +20 when the serials of a day ran out.

The rules run in order, and the first one broken is reported:

| Kind | Meaning for this identifier | Example input |
|---|---|---|
| `Characters` | a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol | `§36028/5163` |
| `Length` | too few or too many characters once separators are removed | `71031927` |
| `Structure` | a rule of the scheme is broken, such as an unassigned prefix, a reserved block, a region code that does not exist, or a serial that is never issued | `710319/123` |
| `Date` | the embedded date of birth is not a real calendar date | `711319/2745` |
| `Checksum` | the check digit or check letter does not match the rest of the number, which usually means a typing mistake | `710319/2746` |

Nothing is repaired: a value is never trimmed, padded, re-cased or guessed. A value that breaks a
rule is reported, so the person who typed it can correct it.

## API

| Item | Purpose |
|---|---|
| `Validate(value string) error` | Check a value; on failure, return the `ErrorKind` of the rule it broke. |
| `IsValid(value string) bool` | Check a value when only yes or no matters. |
| `Compact(value string) string` | The normalized form that is validated and stored. |
| `CeskoRodneCislo` | A validated value: `Parse` (returns an error), `String`, `MarshalText`, `UnmarshalText`; comparable with `==`. |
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
- **Same as Rust.** Results match the Rust crate `cesko-rodne-cislo` for every input.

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

- [National identification number — Czech Republic](https://en.wikipedia.org/wiki/National_identification_number#Czech_Republic)
- [Specification](spec/index.md)
- Lily Design System `cesko-rodne-cislo-input` and `cesko-rodne-cislo-view` components, whose documented format
  and validator this package follows.

## License

MIT, Apache-2.0, BSD-3-Clause, GPL-2.0-only, GPL-3.0-only, OGL-UK-3.0, CC-BY-SA-4.0; see [LICENSE.md](LICENSE.md).
