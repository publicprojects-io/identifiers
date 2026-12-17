# cymru-rhif-y-gwasanaeth-iechyd-gwladol-with-go

Validate the **National Health Service (NHS) Number** of **Wales** — Rhif y Gwasanaeth Iechyd Gwladol (Rhif GIG) (Cymru) — in Go.

- No runtime dependencies.
- One function to check a value, one type to carry a checked value.
- Every error names the rule that failed.
- Rules and worked examples are written down in a [specification](spec/index.md).
- The Go twin of the Rust crate [`cymru-rhif-y-gwasanaeth-iechyd-gwladol`](https://github.com/publicprojects-io/cymru-rhif-y-gwasanaeth-iechyd-gwladol/tree/main/implementations/rust): same rules, same results.

## Introduction

Ten-digit identifier in 3-3-4 format with a Modulus-11 check digit, shared with England and the Isle of Man and issued at birth or on first registration with a GP.

**Where to find it:** NHS Wales medical card, GP correspondence, prescriptions, hospital appointment letters, and the NHS Wales App.

| | |
|---|---|
| Country | Wales (Cymru), ISO 3166 code `GB-CYM` |
| Identifier | National Health Service (NHS) Number |
| Native name | Rhif y Gwasanaeth Iechyd Gwladol (Rhif GIG) |
| Check digit | yes, verified by this package |

People mistype identifiers. A check digit, where the scheme has one, catches most single-digit
mistakes and swapped neighbours; format and date rules catch much of the rest. Validating at
the point of entry turns a silent data-quality problem into an immediate, specific message.

Validation is not verification. A valid value is well formed; only the issuing authority can say
whether it was issued, and to whom.

## Installation

```sh
go get github.com/publicprojects-io/cymru-rhif-y-gwasanaeth-iechyd-gwladol/implementations/go
```

The module needs Go 1.22 or later. Import it as `cymru_rhif_y_gwasanaeth_iechyd_gwladol "github.com/publicprojects-io/cymru-rhif-y-gwasanaeth-iechyd-gwladol/implementations/go"`.

## Quick start

```go
// A well-formed value passes.
cymru_rhif_y_gwasanaeth_iechyd_gwladol.Validate("943 476 5919") // nil
cymru_rhif_y_gwasanaeth_iechyd_gwladol.IsValid("943 476 5919") // true

// A malformed value fails with the rule it broke.
errors.Is(cymru_rhif_y_gwasanaeth_iechyd_gwladol.Validate("§43 476 5919"), cymru_rhif_y_gwasanaeth_iechyd_gwladol.Characters) // true
```

## Tutorial

### 1. Validate what the user typed

```go
package main

import (
	"fmt"

	cymru_rhif_y_gwasanaeth_iechyd_gwladol "github.com/publicprojects-io/cymru-rhif-y-gwasanaeth-iechyd-gwladol/implementations/go"
)

func main() {
	typed := "943 476 5919"
	if err := cymru_rhif_y_gwasanaeth_iechyd_gwladol.Validate(typed); err == nil {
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

	cymru_rhif_y_gwasanaeth_iechyd_gwladol "github.com/publicprojects-io/cymru-rhif-y-gwasanaeth-iechyd-gwladol/implementations/go"
)

func main() {
	message := func(err error) string {
		switch {
		case errors.Is(err, cymru_rhif_y_gwasanaeth_iechyd_gwladol.Characters):
			return "This number contains characters that are not allowed."
		case errors.Is(err, cymru_rhif_y_gwasanaeth_iechyd_gwladol.Length):
			return "This number has the wrong number of characters."
		case errors.Is(err, cymru_rhif_y_gwasanaeth_iechyd_gwladol.Checksum):
			return "This number looks mistyped: its check digit does not match."
		case errors.Is(err, cymru_rhif_y_gwasanaeth_iechyd_gwladol.Date):
			return "The date of birth in this number is not a real date."
		case errors.Is(err, cymru_rhif_y_gwasanaeth_iechyd_gwladol.Structure):
			return "This number does not follow the issuing rules."
		}
		return "This number is not valid."
	}

	fmt.Println(message(cymru_rhif_y_gwasanaeth_iechyd_gwladol.Validate("§43 476 5919")))
	// Output:
	// This number contains characters that are not allowed.
}
```

### 3. Keep the validated value

```go
package main

import (
	"fmt"

	cymru_rhif_y_gwasanaeth_iechyd_gwladol "github.com/publicprojects-io/cymru-rhif-y-gwasanaeth-iechyd-gwladol/implementations/go"
)

func main() {
	id, err := cymru_rhif_y_gwasanaeth_iechyd_gwladol.Parse("943 476 5919")
	if err != nil {
		panic(err)
	}
	fmt.Println(id)
	fmt.Printf("stored %d characters\n", len(id.String()))
	// Output:
	// 9434765919
	// stored 10 characters
}
```

### 4. Normalize before storing

```go
package main

import (
	"fmt"

	cymru_rhif_y_gwasanaeth_iechyd_gwladol "github.com/publicprojects-io/cymru-rhif-y-gwasanaeth-iechyd-gwladol/implementations/go"
)

func main() {
	fmt.Println(cymru_rhif_y_gwasanaeth_iechyd_gwladol.Compact("943 476 5919"))
	// Output:
	// 9434765919
}
```

### 5. Check many values at once

```go
package main

import (
	"fmt"

	cymru_rhif_y_gwasanaeth_iechyd_gwladol "github.com/publicprojects-io/cymru-rhif-y-gwasanaeth-iechyd-gwladol/implementations/go"
)

func main() {
	inputs := []string{"943 476 5919", "§43 476 5919", ""}
	var accepted []string
	problems := 0
	for _, value := range inputs {
		if cymru_rhif_y_gwasanaeth_iechyd_gwladol.IsValid(value) {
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

	cymru_rhif_y_gwasanaeth_iechyd_gwladol "github.com/publicprojects-io/cymru-rhif-y-gwasanaeth-iechyd-gwladol/implementations/go"
)

func main() {
	_, err := cymru_rhif_y_gwasanaeth_iechyd_gwladol.Parse("§43 476 5919")
	var kind cymru_rhif_y_gwasanaeth_iechyd_gwladol.ErrorKind
	fmt.Println(errors.As(err, &kind), kind == cymru_rhif_y_gwasanaeth_iechyd_gwladol.Characters)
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
| `943 476 5919` | `nil` |
| `9434765919` | `nil` |
| `943 476 5900` | `nil` |
| `999 999 9999` | `nil` |
| `943 476 5918` | `cymru_rhif_y_gwasanaeth_iechyd_gwladol.Checksum` |
| `943 476 5960` | `cymru_rhif_y_gwasanaeth_iechyd_gwladol.Checksum` |
| `943 476 591` | `cymru_rhif_y_gwasanaeth_iechyd_gwladol.Length` |
| `943 476 59190` | `cymru_rhif_y_gwasanaeth_iechyd_gwladol.Length` |
| `943 476 591X` | `cymru_rhif_y_gwasanaeth_iechyd_gwladol.Characters` |
| (empty string) | `cymru_rhif_y_gwasanaeth_iechyd_gwladol.Characters` |
| `9434765080` | `nil` |
| `9434765030` | `cymru_rhif_y_gwasanaeth_iechyd_gwladol.Checksum` |
| `9434765918` | `cymru_rhif_y_gwasanaeth_iechyd_gwladol.Checksum` |
| `§43 476 5919` | `cymru_rhif_y_gwasanaeth_iechyd_gwladol.Characters` |

## Format

10 digits in 3-3-4 format with a Modulus-11 check digit (shared with England and the Isle of Man).

## Validation rules

Ten digits, the tenth a Modulus-11 check digit over the first nine with weights 10 down to 2. A remainder that would give check digit 10 is never issued, so it is invalid.

The rules run in order, and the first one broken is reported:

| Kind | Meaning for this identifier | Example input |
|---|---|---|
| `Characters` | a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol | `943 476 591X` |
| `Length` | too few or too many characters once separators are removed | `943 476 591` |
| `Checksum` | the check digit or check letter does not match the rest of the number, which usually means a typing mistake | `943 476 5918` |

Nothing is repaired: a value is never trimmed, padded, re-cased or guessed. A value that breaks a
rule is reported, so the person who typed it can correct it.

## API

| Item | Purpose |
|---|---|
| `Validate(value string) error` | Check a value; on failure, return the `ErrorKind` of the rule it broke. |
| `IsValid(value string) bool` | Check a value when only yes or no matters. |
| `Compact(value string) string` | The normalized form that is validated and stored. |
| `CymruRhifYGwasanaethIechydGwladol` | A validated value: `Parse` (returns an error), `String`, `MarshalText`, `UnmarshalText`; comparable with `==`. |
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
- **Same as Rust.** Results match the Rust crate `cymru-rhif-y-gwasanaeth-iechyd-gwladol` for every input.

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

- [NHS number](https://en.wikipedia.org/wiki/NHS_number)
- [Specification](spec/index.md)
- Lily Design System `cymru-rhif-y-gwasanaeth-iechyd-gwladol-input` and `cymru-rhif-y-gwasanaeth-iechyd-gwladol-view` components, whose documented format
  and validator this package follows.

## License

MIT, Apache-2.0, BSD-3-Clause, GPL-2.0-only, GPL-3.0-only, OGL-UK-3.0, CC-BY-SA-4.0; see [LICENSE.md](LICENSE.md).
