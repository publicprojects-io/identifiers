# ecuador-cedula-de-identidad-with-go

Validate the **Identity Card Number** of **Ecuador** — Cédula de Identidad (Ecuador) — in Go.

- No runtime dependencies.
- One function to check a value, one type to carry a checked value.
- Every error names the rule that failed.
- Rules and worked examples are written down in a [specification](spec/index.md).
- The Go twin of the Rust crate [`ecuador-cedula-de-identidad`](https://github.com/publicprojects-io/ecuador-cedula-de-identidad/tree/main/implementations/rust): same rules, same results.

## Introduction

Ten digits: a two-digit province code (01 to 24, or 30 for those born abroad), a third digit below 6 for a natural person, six more digits, and a check digit. The first nine digits are multiplied alternately by 2 and 1 (starting with 2), subtracting 9 from any product above 9, and the check digit brings the sum to the next multiple of 10.

**Where to find it:** Printed on the Cédula de Identidad issued by the Registro Civil, and asked for by the IESS social-security institute, banks and government services.

| | |
|---|---|
| Country | Ecuador, ISO 3166 code `EC` |
| Identifier | Identity Card Number |
| Native name | Cédula de Identidad |
| Check digit | yes, verified by this package |

People mistype identifiers. A check digit, where the scheme has one, catches most single-digit
mistakes and swapped neighbours; format and date rules catch much of the rest. Validating at
the point of entry turns a silent data-quality problem into an immediate, specific message.

Validation is not verification. A valid value is well formed; only the issuing authority can say
whether it was issued, and to whom.

## Installation

```sh
go get github.com/publicprojects-io/ecuador-cedula-de-identidad/implementations/go
```

The module needs Go 1.22 or later. Import it as `ecuador_cedula_de_identidad "github.com/publicprojects-io/ecuador-cedula-de-identidad/implementations/go"`.

## Quick start

```go
// A well-formed value passes.
ecuador_cedula_de_identidad.Validate("1710034065") // nil
ecuador_cedula_de_identidad.IsValid("1710034065") // true

// A malformed value fails with the rule it broke.
errors.Is(ecuador_cedula_de_identidad.Validate("§710034065"), ecuador_cedula_de_identidad.Characters) // true
```

## Tutorial

### 1. Validate what the user typed

```go
package main

import (
	"fmt"

	ecuador_cedula_de_identidad "github.com/publicprojects-io/ecuador-cedula-de-identidad/implementations/go"
)

func main() {
	typed := "1710034065"
	if err := ecuador_cedula_de_identidad.Validate(typed); err == nil {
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

	ecuador_cedula_de_identidad "github.com/publicprojects-io/ecuador-cedula-de-identidad/implementations/go"
)

func main() {
	message := func(err error) string {
		switch {
		case errors.Is(err, ecuador_cedula_de_identidad.Characters):
			return "This number contains characters that are not allowed."
		case errors.Is(err, ecuador_cedula_de_identidad.Length):
			return "This number has the wrong number of characters."
		case errors.Is(err, ecuador_cedula_de_identidad.Checksum):
			return "This number looks mistyped: its check digit does not match."
		case errors.Is(err, ecuador_cedula_de_identidad.Date):
			return "The date of birth in this number is not a real date."
		case errors.Is(err, ecuador_cedula_de_identidad.Structure):
			return "This number does not follow the issuing rules."
		}
		return "This number is not valid."
	}

	fmt.Println(message(ecuador_cedula_de_identidad.Validate("§710034065")))
	// Output:
	// This number contains characters that are not allowed.
}
```

### 3. Keep the validated value

```go
package main

import (
	"fmt"

	ecuador_cedula_de_identidad "github.com/publicprojects-io/ecuador-cedula-de-identidad/implementations/go"
)

func main() {
	id, err := ecuador_cedula_de_identidad.Parse("1710034065")
	if err != nil {
		panic(err)
	}
	fmt.Println(id)
	fmt.Printf("stored %d characters\n", len(id.String()))
	// Output:
	// 1710034065
	// stored 10 characters
}
```

### 4. Normalize before storing

```go
package main

import (
	"fmt"

	ecuador_cedula_de_identidad "github.com/publicprojects-io/ecuador-cedula-de-identidad/implementations/go"
)

func main() {
	fmt.Println(ecuador_cedula_de_identidad.Compact("1710034065"))
	// Output:
	// 1710034065
}
```

### 5. Check many values at once

```go
package main

import (
	"fmt"

	ecuador_cedula_de_identidad "github.com/publicprojects-io/ecuador-cedula-de-identidad/implementations/go"
)

func main() {
	inputs := []string{"1710034065", "§710034065", ""}
	var accepted []string
	problems := 0
	for _, value := range inputs {
		if ecuador_cedula_de_identidad.IsValid(value) {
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

	ecuador_cedula_de_identidad "github.com/publicprojects-io/ecuador-cedula-de-identidad/implementations/go"
)

func main() {
	_, err := ecuador_cedula_de_identidad.Parse("§710034065")
	var kind ecuador_cedula_de_identidad.ErrorKind
	fmt.Println(errors.As(err, &kind), kind == ecuador_cedula_de_identidad.Characters)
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
| `1710034065` | `nil` |
| `1710034066` | `ecuador_cedula_de_identidad.Checksum` |
| `9910034065` | `ecuador_cedula_de_identidad.Structure` |
| `1760034065` | `ecuador_cedula_de_identidad.Structure` |
| `171003406` | `ecuador_cedula_de_identidad.Length` |
| `171003406x` | `ecuador_cedula_de_identidad.Characters` |
| `3010034068` | `nil` |
| `2510034065` | `ecuador_cedula_de_identidad.Structure` |
| `§710034065` | `ecuador_cedula_de_identidad.Characters` |

## Format

Ten digits: a two-digit province code (01 to 24, or 30 for those born abroad), a third digit below 6 for a natural person, six more digits, and a check digit. The first nine digits are multiplied alternately by 2 and 1 (starting with 2), subtracting 9 from any product above 9, and the check digit brings the sum to the next multiple of 10.

## Validation rules

Ten digits: a province 01 to 24 or 30, a third digit under 6, and a check from weights 2 1 2 1 2 1 2 1 2 (a product over 9 loses 9) bringing the sum to a multiple of 10.

The rules run in order, and the first one broken is reported:

| Kind | Meaning for this identifier | Example input |
|---|---|---|
| `Characters` | a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol | `171003406x` |
| `Length` | too few or too many characters once separators are removed | `171003406` |
| `Structure` | a rule of the scheme is broken, such as an unassigned prefix, a reserved block, a region code that does not exist, or a serial that is never issued | `9910034065` |
| `Checksum` | the check digit or check letter does not match the rest of the number, which usually means a typing mistake | `1710034066` |

Nothing is repaired: a value is never trimmed, padded, re-cased or guessed. A value that breaks a
rule is reported, so the person who typed it can correct it.

## API

| Item | Purpose |
|---|---|
| `Validate(value string) error` | Check a value; on failure, return the `ErrorKind` of the rule it broke. |
| `IsValid(value string) bool` | Check a value when only yes or no matters. |
| `Compact(value string) string` | The normalized form that is validated and stored. |
| `EcuadorCedulaDeIdentidad` | A validated value: `Parse` (returns an error), `String`, `MarshalText`, `UnmarshalText`; comparable with `==`. |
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
- **Same as Rust.** Results match the Rust crate `ecuador-cedula-de-identidad` for every input.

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

- [Cédula de identidad](https://en.wikipedia.org/wiki/C%C3%A9dula_de_identidad)
- [Specification](spec/index.md)
- Lily Design System `ecuador-cedula-de-identidad-input` and `ecuador-cedula-de-identidad-view` components, whose documented format
  and validator this package follows.

## License

MIT, Apache-2.0, BSD-3-Clause, GPL-2.0-only, GPL-3.0-only, OGL-UK-3.0, CC-BY-SA-4.0; see [LICENSE.md](LICENSE.md).
