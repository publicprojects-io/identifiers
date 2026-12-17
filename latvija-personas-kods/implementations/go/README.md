# latvija-personas-kods-with-go

Validate the **Personal Code** of **Latvia** — Personas kods (Latvija) — in Go.

- No runtime dependencies.
- One function to check a value, one type to carry a checked value.
- Every error names the rule that failed.
- Rules and worked examples are written down in a [specification](spec/index.md).
- The Go twin of the Rust crate [`latvija-personas-kods`](https://github.com/publicprojects-io/latvija-personas-kods/tree/main/implementations/rust): same rules, same results.

## Introduction

Eleven digits in the form DDMMYY-CZZZZ: the first six are the date of birth, C is the century sign (0 for 19th century, 1 for 20th, 2 for 21st), ZZZZ is a serial number, and the last digit is a check digit.

**Where to find it:** Latvian eID card, passport, driving licence, and the official Latvija.lv portal.

| | |
|---|---|
| Country | Latvia (Latvija), ISO 3166 code `LV` |
| Identifier | Personal Code |
| Native name | Personas kods |
| Check digit | yes, verified by this package |

People mistype identifiers. A check digit, where the scheme has one, catches most single-digit
mistakes and swapped neighbours; format and date rules catch much of the rest. Validating at
the point of entry turns a silent data-quality problem into an immediate, specific message.

Validation is not verification. A valid value is well formed; only the issuing authority can say
whether it was issued, and to whom.

## Installation

```sh
go get github.com/publicprojects-io/latvija-personas-kods/implementations/go
```

The module needs Go 1.22 or later. Import it as `latvija_personas_kods "github.com/publicprojects-io/latvija-personas-kods/implementations/go"`.

## Quick start

```go
// A well-formed value passes.
latvija_personas_kods.Validate("161175-19997") // nil
latvija_personas_kods.IsValid("161175-19997") // true

// A malformed value fails with the rule it broke.
errors.Is(latvija_personas_kods.Validate("§61175-19997"), latvija_personas_kods.Characters) // true
```

## Tutorial

### 1. Validate what the user typed

```go
package main

import (
	"fmt"

	latvija_personas_kods "github.com/publicprojects-io/latvija-personas-kods/implementations/go"
)

func main() {
	typed := "161175-19997"
	if err := latvija_personas_kods.Validate(typed); err == nil {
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

	latvija_personas_kods "github.com/publicprojects-io/latvija-personas-kods/implementations/go"
)

func main() {
	message := func(err error) string {
		switch {
		case errors.Is(err, latvija_personas_kods.Characters):
			return "This number contains characters that are not allowed."
		case errors.Is(err, latvija_personas_kods.Length):
			return "This number has the wrong number of characters."
		case errors.Is(err, latvija_personas_kods.Checksum):
			return "This number looks mistyped: its check digit does not match."
		case errors.Is(err, latvija_personas_kods.Date):
			return "The date of birth in this number is not a real date."
		case errors.Is(err, latvija_personas_kods.Structure):
			return "This number does not follow the issuing rules."
		}
		return "This number is not valid."
	}

	fmt.Println(message(latvija_personas_kods.Validate("§61175-19997")))
	// Output:
	// This number contains characters that are not allowed.
}
```

### 3. Keep the validated value

```go
package main

import (
	"fmt"

	latvija_personas_kods "github.com/publicprojects-io/latvija-personas-kods/implementations/go"
)

func main() {
	id, err := latvija_personas_kods.Parse("161175-19997")
	if err != nil {
		panic(err)
	}
	fmt.Println(id)
	fmt.Printf("stored %d characters\n", len(id.String()))
	// Output:
	// 16117519997
	// stored 11 characters
}
```

### 4. Normalize before storing

```go
package main

import (
	"fmt"

	latvija_personas_kods "github.com/publicprojects-io/latvija-personas-kods/implementations/go"
)

func main() {
	fmt.Println(latvija_personas_kods.Compact("161175-19997"))
	// Output:
	// 16117519997
}
```

### 5. Check many values at once

```go
package main

import (
	"fmt"

	latvija_personas_kods "github.com/publicprojects-io/latvija-personas-kods/implementations/go"
)

func main() {
	inputs := []string{"161175-19997", "§61175-19997", ""}
	var accepted []string
	problems := 0
	for _, value := range inputs {
		if latvija_personas_kods.IsValid(value) {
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

	latvija_personas_kods "github.com/publicprojects-io/latvija-personas-kods/implementations/go"
)

func main() {
	_, err := latvija_personas_kods.Parse("§61175-19997")
	var kind latvija_personas_kods.ErrorKind
	fmt.Println(errors.As(err, &kind), kind == latvija_personas_kods.Characters)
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
| `161175-19997` | `nil` |
| `32123456789` | `nil` |
| `161175-19998` | `latvija_personas_kods.Checksum` |
| `311175-19997` | `latvija_personas_kods.Date` |
| `161175-39997` | `latvija_personas_kods.Structure` |
| `161175-1999` | `latvija_personas_kods.Length` |
| `161175-1999x` | `latvija_personas_kods.Characters` |
| `32009999999` | `nil` |
| `290200-20017` | `nil` |
| `290200-00017` | `latvija_personas_kods.Date` |
| `§61175-19997` | `latvija_personas_kods.Characters` |

## Format

11 digits in the form DDMMYY-CZZZZ where the first 6 are the date of birth (DDMMYY) and C encodes the century (0 = 19th, 1 = 20th, 2 = 21st).

## Validation rules

Eleven digits. A code beginning 32 (issued since July 2017) carries no date or check. An older code is DDMMYY, a century digit (0 for the 1800s, 1 for the 1900s, 2 for the 2000s), a serial, and a check digit equal to (1101 minus the weighted sum 1 6 3 7 9 10 5 8 4 2 over the first ten digits) modulo 11 modulo 10.

The rules run in order, and the first one broken is reported:

| Kind | Meaning for this identifier | Example input |
|---|---|---|
| `Characters` | a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol | `161175-1999x` |
| `Length` | too few or too many characters once separators are removed | `161175-1999` |
| `Structure` | a rule of the scheme is broken, such as an unassigned prefix, a reserved block, a region code that does not exist, or a serial that is never issued | `161175-39997` |
| `Date` | the embedded date of birth is not a real calendar date | `311175-19997` |
| `Checksum` | the check digit or check letter does not match the rest of the number, which usually means a typing mistake | `161175-19998` |

Nothing is repaired: a value is never trimmed, padded, re-cased or guessed. A value that breaks a
rule is reported, so the person who typed it can correct it.

## API

| Item | Purpose |
|---|---|
| `Validate(value string) error` | Check a value; on failure, return the `ErrorKind` of the rule it broke. |
| `IsValid(value string) bool` | Check a value when only yes or no matters. |
| `Compact(value string) string` | The normalized form that is validated and stored. |
| `LatvijaPersonasKods` | A validated value: `Parse` (returns an error), `String`, `MarshalText`, `UnmarshalText`; comparable with `==`. |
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
- **Same as Rust.** Results match the Rust crate `latvija-personas-kods` for every input.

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

- [National identification number — Latvia](https://en.wikipedia.org/wiki/National_identification_number#Latvia)
- [Specification](spec/index.md)
- Lily Design System `latvija-personas-kods-input` and `latvija-personas-kods-view` components, whose documented format
  and validator this package follows.

## License

MIT, Apache-2.0, BSD-3-Clause, GPL-2.0-only, GPL-3.0-only, OGL-UK-3.0, CC-BY-SA-4.0; see [LICENSE.md](LICENSE.md).
