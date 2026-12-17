# italia-codice-fiscale-with-go

Validate the **Italian Fiscal Code (CF)** of **Italy** — Codice Fiscale (CF) (Italia) — in Go.

- No runtime dependencies.
- One function to check a value, one type to carry a checked value.
- Every error names the rule that failed.
- Rules and worked examples are written down in a [specification](spec/index.md).
- The Go twin of the Rust crate [`italia-codice-fiscale`](https://github.com/publicprojects-io/italia-codice-fiscale/tree/main/implementations/rust): same rules, same results.

## Introduction

Sixteen-character alphanumeric code issued by the Agenzia delle Entrate, derived from surname (3 letters), given name (3 letters), date of birth and sex (5 alphanumeric characters with day +40 for women), place of birth (4-character Belfiore code), and a final check letter. Example: RSSMRA62B25E205I.

**Where to find it:** Codice Fiscale paper card or Tessera Sanitaria (national health-service card), which carries the fiscal code on a magnetic stripe.

| | |
|---|---|
| Country | Italy (Italia), ISO 3166 code `IT` |
| Identifier | Italian Fiscal Code (CF) |
| Native name | Codice Fiscale (CF) |
| Check digit | yes, verified by this package |

People mistype identifiers. A check digit, where the scheme has one, catches most single-digit
mistakes and swapped neighbours; format and date rules catch much of the rest. Validating at
the point of entry turns a silent data-quality problem into an immediate, specific message.

Validation is not verification. A valid value is well formed; only the issuing authority can say
whether it was issued, and to whom.

## Installation

```sh
go get github.com/publicprojects-io/italia-codice-fiscale/implementations/go
```

The module needs Go 1.22 or later. Import it as `italia_codice_fiscale "github.com/publicprojects-io/italia-codice-fiscale/implementations/go"`.

## Quick start

```go
// A well-formed value passes.
italia_codice_fiscale.Validate("RSSMRA85T10A562S") // nil
italia_codice_fiscale.IsValid("RSSMRA85T10A562S") // true

// A malformed value fails with the rule it broke.
errors.Is(italia_codice_fiscale.Validate("§SSMRA85T10A562S"), italia_codice_fiscale.Characters) // true
```

## Tutorial

### 1. Validate what the user typed

```go
package main

import (
	"fmt"

	italia_codice_fiscale "github.com/publicprojects-io/italia-codice-fiscale/implementations/go"
)

func main() {
	typed := "RSSMRA85T10A562S"
	if err := italia_codice_fiscale.Validate(typed); err == nil {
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

	italia_codice_fiscale "github.com/publicprojects-io/italia-codice-fiscale/implementations/go"
)

func main() {
	message := func(err error) string {
		switch {
		case errors.Is(err, italia_codice_fiscale.Characters):
			return "This number contains characters that are not allowed."
		case errors.Is(err, italia_codice_fiscale.Length):
			return "This number has the wrong number of characters."
		case errors.Is(err, italia_codice_fiscale.Checksum):
			return "This number looks mistyped: its check digit does not match."
		case errors.Is(err, italia_codice_fiscale.Date):
			return "The date of birth in this number is not a real date."
		case errors.Is(err, italia_codice_fiscale.Structure):
			return "This number does not follow the issuing rules."
		}
		return "This number is not valid."
	}

	fmt.Println(message(italia_codice_fiscale.Validate("§SSMRA85T10A562S")))
	// Output:
	// This number contains characters that are not allowed.
}
```

### 3. Keep the validated value

```go
package main

import (
	"fmt"

	italia_codice_fiscale "github.com/publicprojects-io/italia-codice-fiscale/implementations/go"
)

func main() {
	id, err := italia_codice_fiscale.Parse("RSSMRA85T10A562S")
	if err != nil {
		panic(err)
	}
	fmt.Println(id)
	fmt.Printf("stored %d characters\n", len(id.String()))
	// Output:
	// RSSMRA85T10A562S
	// stored 16 characters
}
```

### 4. Normalize before storing

```go
package main

import (
	"fmt"

	italia_codice_fiscale "github.com/publicprojects-io/italia-codice-fiscale/implementations/go"
)

func main() {
	fmt.Println(italia_codice_fiscale.Compact("RSSMRA85T10A562S"))
	// Output:
	// RSSMRA85T10A562S
}
```

### 5. Check many values at once

```go
package main

import (
	"fmt"

	italia_codice_fiscale "github.com/publicprojects-io/italia-codice-fiscale/implementations/go"
)

func main() {
	inputs := []string{"RSSMRA85T10A562S", "§SSMRA85T10A562S", ""}
	var accepted []string
	problems := 0
	for _, value := range inputs {
		if italia_codice_fiscale.IsValid(value) {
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

	italia_codice_fiscale "github.com/publicprojects-io/italia-codice-fiscale/implementations/go"
)

func main() {
	_, err := italia_codice_fiscale.Parse("§SSMRA85T10A562S")
	var kind italia_codice_fiscale.ErrorKind
	fmt.Println(errors.As(err, &kind), kind == italia_codice_fiscale.Characters)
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
| `RSSMRA85T10A562S` | `nil` |
| `RSSMRA85T10A562T` | `italia_codice_fiscale.Checksum` |
| `RSSMRA85F10A562S` | `italia_codice_fiscale.Date` |
| `RSSMRA85T32A562S` | `italia_codice_fiscale.Date` |
| `1SSMRA85T10A562S` | `italia_codice_fiscale.Structure` |
| `RSSMRA85T10A562` | `italia_codice_fiscale.Length` |
| `rssmra85t10a562s` | `italia_codice_fiscale.Characters` |
| `RSSMRA62B25E205I` | `nil` |
| `RSSMRA62B25E205Y` | `italia_codice_fiscale.Checksum` |
| `RSSMRA85T50A562W` | `nil` |
| `RSSMRA85T10A56NH` | `nil` |
| `RSSMRA85G10A562S` | `italia_codice_fiscale.Date` |
| `RSSMRA85B70A562S` | `italia_codice_fiscale.Date` |
| `RSSMRA85T101562S` | `italia_codice_fiscale.Structure` |
| `§SSMRA85T10A562S` | `italia_codice_fiscale.Characters` |

## Format

16 alphanumeric characters: 3 from the surname, 3 from the given name, 5 encoding date of birth and sex, 4 encoding place of birth, and 1 check character.

## Validation rules

Sixteen upper-case characters: surname and name letters, year, a month letter (ABCDEHLMPRST), the day (plus 40 for a woman), the place code, and a check letter from the odd and even position tables modulo 26. In a case of omocodia a digit is replaced by one of LMNPQRSTUV; it is read back before the date is checked.

The rules run in order, and the first one broken is reported:

| Kind | Meaning for this identifier | Example input |
|---|---|---|
| `Characters` | a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol | `rssmra85t10a562s` |
| `Length` | too few or too many characters once separators are removed | `RSSMRA85T10A562` |
| `Structure` | a rule of the scheme is broken, such as an unassigned prefix, a reserved block, a region code that does not exist, or a serial that is never issued | `1SSMRA85T10A562S` |
| `Date` | the embedded date of birth is not a real calendar date | `RSSMRA85F10A562S` |
| `Checksum` | the check digit or check letter does not match the rest of the number, which usually means a typing mistake | `RSSMRA85T10A562T` |

Nothing is repaired: a value is never trimmed, padded, re-cased or guessed. A value that breaks a
rule is reported, so the person who typed it can correct it.

## API

| Item | Purpose |
|---|---|
| `Validate(value string) error` | Check a value; on failure, return the `ErrorKind` of the rule it broke. |
| `IsValid(value string) bool` | Check a value when only yes or no matters. |
| `Compact(value string) string` | The normalized form that is validated and stored. |
| `ItaliaCodiceFiscale` | A validated value: `Parse` (returns an error), `String`, `MarshalText`, `UnmarshalText`; comparable with `==`. |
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
- **Same as Rust.** Results match the Rust crate `italia-codice-fiscale` for every input.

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

- [Italian fiscal code](https://en.wikipedia.org/wiki/Italian_fiscal_code)
- [Specification](spec/index.md)
- Lily Design System `italia-codice-fiscale-input` and `italia-codice-fiscale-view` components, whose documented format
  and validator this package follows.

## License

MIT, Apache-2.0, BSD-3-Clause, GPL-2.0-only, GPL-3.0-only, OGL-UK-3.0, CC-BY-SA-4.0; see [LICENSE.md](LICENSE.md).
