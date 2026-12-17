# belgique-numero-de-registre-national-with-go

Validate the **National Register Number (NRN)** of **Belgium** — Numéro de Registre National / Rijksregisternummer (NRN) (Belgique / België / Belgien) — in Go.

- No runtime dependencies.
- One function to check a value, one type to carry a checked value.
- Every error names the rule that failed.
- Rules and worked examples are written down in a [specification](spec/index.md).
- The Go twin of the Rust crate [`belgique-numero-de-registre-national`](https://github.com/publicprojects-io/belgique-numero-de-registre-national/tree/main/implementations/rust): same rules, same results.

## Introduction

Eleven digits where the first six are the date of birth (YYMMDD), the next three are a serial ordering number (odd for men, even for women), and the last two are a Modulus-97 check digit.

**Where to find it:** Belgian electronic identity card (eID), SIS social-security card, passport, residence permit, and tax/health correspondence.

| | |
|---|---|
| Country | Belgium (Belgique / België / Belgien), ISO 3166 code `BE` |
| Identifier | National Register Number (NRN) |
| Native name | Numéro de Registre National / Rijksregisternummer (NRN) |
| Check digit | yes, verified by this package |

People mistype identifiers. A check digit, where the scheme has one, catches most single-digit
mistakes and swapped neighbours; format and date rules catch much of the rest. Validating at
the point of entry turns a silent data-quality problem into an immediate, specific message.

Validation is not verification. A valid value is well formed; only the issuing authority can say
whether it was issued, and to whom.

## Installation

```sh
go get github.com/publicprojects-io/belgique-numero-de-registre-national/implementations/go
```

The module needs Go 1.22 or later. Import it as `belgique_numero_de_registre_national "github.com/publicprojects-io/belgique-numero-de-registre-national/implementations/go"`.

## Quick start

```go
// A well-formed value passes.
belgique_numero_de_registre_national.Validate("85.07.30-033.28") // nil
belgique_numero_de_registre_national.IsValid("85.07.30-033.28") // true

// A malformed value fails with the rule it broke.
errors.Is(belgique_numero_de_registre_national.Validate("§5.07.30-033.28"), belgique_numero_de_registre_national.Characters) // true
```

## Tutorial

### 1. Validate what the user typed

```go
package main

import (
	"fmt"

	belgique_numero_de_registre_national "github.com/publicprojects-io/belgique-numero-de-registre-national/implementations/go"
)

func main() {
	typed := "85.07.30-033.28"
	if err := belgique_numero_de_registre_national.Validate(typed); err == nil {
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

	belgique_numero_de_registre_national "github.com/publicprojects-io/belgique-numero-de-registre-national/implementations/go"
)

func main() {
	message := func(err error) string {
		switch {
		case errors.Is(err, belgique_numero_de_registre_national.Characters):
			return "This number contains characters that are not allowed."
		case errors.Is(err, belgique_numero_de_registre_national.Length):
			return "This number has the wrong number of characters."
		case errors.Is(err, belgique_numero_de_registre_national.Checksum):
			return "This number looks mistyped: its check digit does not match."
		case errors.Is(err, belgique_numero_de_registre_national.Date):
			return "The date of birth in this number is not a real date."
		case errors.Is(err, belgique_numero_de_registre_national.Structure):
			return "This number does not follow the issuing rules."
		}
		return "This number is not valid."
	}

	fmt.Println(message(belgique_numero_de_registre_national.Validate("§5.07.30-033.28")))
	// Output:
	// This number contains characters that are not allowed.
}
```

### 3. Keep the validated value

```go
package main

import (
	"fmt"

	belgique_numero_de_registre_national "github.com/publicprojects-io/belgique-numero-de-registre-national/implementations/go"
)

func main() {
	id, err := belgique_numero_de_registre_national.Parse("85.07.30-033.28")
	if err != nil {
		panic(err)
	}
	fmt.Println(id)
	fmt.Printf("stored %d characters\n", len(id.String()))
	// Output:
	// 85073003328
	// stored 11 characters
}
```

### 4. Normalize before storing

```go
package main

import (
	"fmt"

	belgique_numero_de_registre_national "github.com/publicprojects-io/belgique-numero-de-registre-national/implementations/go"
)

func main() {
	fmt.Println(belgique_numero_de_registre_national.Compact("85.07.30-033.28"))
	// Output:
	// 85073003328
}
```

### 5. Check many values at once

```go
package main

import (
	"fmt"

	belgique_numero_de_registre_national "github.com/publicprojects-io/belgique-numero-de-registre-national/implementations/go"
)

func main() {
	inputs := []string{"85.07.30-033.28", "§5.07.30-033.28", ""}
	var accepted []string
	problems := 0
	for _, value := range inputs {
		if belgique_numero_de_registre_national.IsValid(value) {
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

	belgique_numero_de_registre_national "github.com/publicprojects-io/belgique-numero-de-registre-national/implementations/go"
)

func main() {
	_, err := belgique_numero_de_registre_national.Parse("§5.07.30-033.28")
	var kind belgique_numero_de_registre_national.ErrorKind
	fmt.Println(errors.As(err, &kind), kind == belgique_numero_de_registre_national.Characters)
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
| `85.07.30-033.28` | `nil` |
| `85.07.30-033.29` | `belgique_numero_de_registre_national.Checksum` |
| `85.19.30-033.28` | `belgique_numero_de_registre_national.Date` |
| `85.07.32-033.28` | `belgique_numero_de_registre_national.Date` |
| `85.07.30-000.28` | `belgique_numero_de_registre_national.Structure` |
| `85.07.30-033.2` | `belgique_numero_de_registre_national.Length` |
| `85.07.30-033.2x` | `belgique_numero_de_registre_national.Characters` |
| `20.01.01-001.37` | `nil` |
| `00.01.01-001.05` | `nil` |
| `85.27.30-033.71` | `nil` |
| `85.47.30-033.17` | `nil` |
| `85.00.00-001.38` | `nil` |
| `85.13.01-001.00` | `belgique_numero_de_registre_national.Date` |
| `85.07.30-000.61` | `belgique_numero_de_registre_national.Structure` |
| `§5.07.30-033.28` | `belgique_numero_de_registre_national.Characters` |

## Format

11 digits where the first 6 are the date of birth (YYMMDD), the next 3 are an ordering number (uneven for men, even for women) and the last 2 a check digit.

## Validation rules

Eleven digits: YYMMDD, a three-digit serial (odd for men, even for women), and a two-digit check equal to 97 minus the first nine digits modulo 97, computed with a leading 2 for someone born in 2000 or later. The century is not written, so both are tried. A month or day of 00 is allowed for an unknown birth date; a month of 20 to 32 or 40 to 52 is a bis number. A serial of 000 is never issued.

The rules run in order, and the first one broken is reported:

| Kind | Meaning for this identifier | Example input |
|---|---|---|
| `Characters` | a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol | `85.07.30-033.2x` |
| `Length` | too few or too many characters once separators are removed | `85.07.30-033.2` |
| `Date` | the embedded date of birth is not a real calendar date | `85.19.30-033.28` |
| `Structure` | a rule of the scheme is broken, such as an unassigned prefix, a reserved block, a region code that does not exist, or a serial that is never issued | `85.07.30-000.28` |
| `Checksum` | the check digit or check letter does not match the rest of the number, which usually means a typing mistake | `85.07.30-033.29` |

Nothing is repaired: a value is never trimmed, padded, re-cased or guessed. A value that breaks a
rule is reported, so the person who typed it can correct it.

## API

| Item | Purpose |
|---|---|
| `Validate(value string) error` | Check a value; on failure, return the `ErrorKind` of the rule it broke. |
| `IsValid(value string) bool` | Check a value when only yes or no matters. |
| `Compact(value string) string` | The normalized form that is validated and stored. |
| `BelgiqueNumeroDeRegistreNational` | A validated value: `Parse` (returns an error), `String`, `MarshalText`, `UnmarshalText`; comparable with `==`. |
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
- **Same as Rust.** Results match the Rust crate `belgique-numero-de-registre-national` for every input.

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

- [National identification number — Belgium](https://en.wikipedia.org/wiki/National_identification_number#Belgium)
- [Specification](spec/index.md)
- Lily Design System `belgique-numero-de-registre-national-input` and `belgique-numero-de-registre-national-view` components, whose documented format
  and validator this package follows.

## License

MIT, Apache-2.0, BSD-3-Clause, GPL-2.0-only, GPL-3.0-only, OGL-UK-3.0, CC-BY-SA-4.0; see [LICENSE.md](LICENSE.md).
