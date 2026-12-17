# argentina-codigo-unico-de-identificacion-laboral-with-go

Validate the **Unique Labour Identification Code (CUIL)** of **Argentina** — Código Único de Identificación Laboral (CUIL) (Argentina) — in Go.

- No runtime dependencies.
- One function to check a value, one type to carry a checked value.
- Every error names the rule that failed.
- Rules and worked examples are written down in a [specification](spec/index.md).
- The Go twin of the Rust crate [`argentina-codigo-unico-de-identificacion-laboral`](https://github.com/publicprojects-io/argentina-codigo-unico-de-identificacion-laboral/tree/main/implementations/rust): same rules, same results.

## Introduction

Displayed as XX-NNNNNNNN-X: a two-digit prefix denoting registration type/sex (historically 20 male, 27 female, though this classification was discontinued in 2012), the eight-digit DNI (national identity document) number, and a Modulus-11 check digit computed over the ten preceding digits.

**Where to find it:** Printed on the CUIL confirmation letter issued by ANSES, and required to register with an obra social (health-insurance fund) and for all employment and pension records.

| | |
|---|---|
| Country | Argentina, ISO 3166 code `AR` |
| Identifier | Unique Labour Identification Code (CUIL) |
| Native name | Código Único de Identificación Laboral (CUIL) |
| Check digit | yes, verified by this package |

People mistype identifiers. A check digit, where the scheme has one, catches most single-digit
mistakes and swapped neighbours; format and date rules catch much of the rest. Validating at
the point of entry turns a silent data-quality problem into an immediate, specific message.

Validation is not verification. A valid value is well formed; only the issuing authority can say
whether it was issued, and to whom.

## Installation

```sh
go get github.com/publicprojects-io/argentina-codigo-unico-de-identificacion-laboral/implementations/go
```

The module needs Go 1.22 or later. Import it as `argentina_codigo_unico_de_identificacion_laboral "github.com/publicprojects-io/argentina-codigo-unico-de-identificacion-laboral/implementations/go"`.

## Quick start

```go
// A well-formed value passes.
argentina_codigo_unico_de_identificacion_laboral.Validate("20-12345678-6") // nil
argentina_codigo_unico_de_identificacion_laboral.IsValid("20-12345678-6") // true

// A malformed value fails with the rule it broke.
errors.Is(argentina_codigo_unico_de_identificacion_laboral.Validate("§0-12345678-6"), argentina_codigo_unico_de_identificacion_laboral.Characters) // true
```

## Tutorial

### 1. Validate what the user typed

```go
package main

import (
	"fmt"

	argentina_codigo_unico_de_identificacion_laboral "github.com/publicprojects-io/argentina-codigo-unico-de-identificacion-laboral/implementations/go"
)

func main() {
	typed := "20-12345678-6"
	if err := argentina_codigo_unico_de_identificacion_laboral.Validate(typed); err == nil {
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

	argentina_codigo_unico_de_identificacion_laboral "github.com/publicprojects-io/argentina-codigo-unico-de-identificacion-laboral/implementations/go"
)

func main() {
	message := func(err error) string {
		switch {
		case errors.Is(err, argentina_codigo_unico_de_identificacion_laboral.Characters):
			return "This number contains characters that are not allowed."
		case errors.Is(err, argentina_codigo_unico_de_identificacion_laboral.Length):
			return "This number has the wrong number of characters."
		case errors.Is(err, argentina_codigo_unico_de_identificacion_laboral.Checksum):
			return "This number looks mistyped: its check digit does not match."
		case errors.Is(err, argentina_codigo_unico_de_identificacion_laboral.Date):
			return "The date of birth in this number is not a real date."
		case errors.Is(err, argentina_codigo_unico_de_identificacion_laboral.Structure):
			return "This number does not follow the issuing rules."
		}
		return "This number is not valid."
	}

	fmt.Println(message(argentina_codigo_unico_de_identificacion_laboral.Validate("§0-12345678-6")))
	// Output:
	// This number contains characters that are not allowed.
}
```

### 3. Keep the validated value

```go
package main

import (
	"fmt"

	argentina_codigo_unico_de_identificacion_laboral "github.com/publicprojects-io/argentina-codigo-unico-de-identificacion-laboral/implementations/go"
)

func main() {
	id, err := argentina_codigo_unico_de_identificacion_laboral.Parse("20-12345678-6")
	if err != nil {
		panic(err)
	}
	fmt.Println(id)
	fmt.Printf("stored %d characters\n", len(id.String()))
	// Output:
	// 20123456786
	// stored 11 characters
}
```

### 4. Normalize before storing

```go
package main

import (
	"fmt"

	argentina_codigo_unico_de_identificacion_laboral "github.com/publicprojects-io/argentina-codigo-unico-de-identificacion-laboral/implementations/go"
)

func main() {
	fmt.Println(argentina_codigo_unico_de_identificacion_laboral.Compact("20-12345678-6"))
	// Output:
	// 20123456786
}
```

### 5. Check many values at once

```go
package main

import (
	"fmt"

	argentina_codigo_unico_de_identificacion_laboral "github.com/publicprojects-io/argentina-codigo-unico-de-identificacion-laboral/implementations/go"
)

func main() {
	inputs := []string{"20-12345678-6", "§0-12345678-6", ""}
	var accepted []string
	problems := 0
	for _, value := range inputs {
		if argentina_codigo_unico_de_identificacion_laboral.IsValid(value) {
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

	argentina_codigo_unico_de_identificacion_laboral "github.com/publicprojects-io/argentina-codigo-unico-de-identificacion-laboral/implementations/go"
)

func main() {
	_, err := argentina_codigo_unico_de_identificacion_laboral.Parse("§0-12345678-6")
	var kind argentina_codigo_unico_de_identificacion_laboral.ErrorKind
	fmt.Println(errors.As(err, &kind), kind == argentina_codigo_unico_de_identificacion_laboral.Characters)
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
| `20-12345678-6` | `nil` |
| `2012345678` | `argentina_codigo_unico_de_identificacion_laboral.Length` |
| `00123456786` | `argentina_codigo_unico_de_identificacion_laboral.Structure` |
| `30123456786` | `argentina_codigo_unico_de_identificacion_laboral.Checksum` |
| `§0-12345678-6` | `argentina_codigo_unico_de_identificacion_laboral.Characters` |

## Format

Displayed as XX-NNNNNNNN-X: a two-digit prefix denoting registration type/sex (historically 20 male, 27 female, though this classification was discontinued in 2012), the eight-digit DNI (national identity document) number, and a Modulus-11 check digit computed over the ten preceding digits.

## Validation rules

Eleven digits: a type prefix (20, 23, 24, 27, 30, 33, 34), the eight-digit DNI, and a check from weights 5 4 3 2 7 6 5 4 3 2, 11 minus the sum modulo 11 (11 is 0; 10 is never issued).

The rules run in order, and the first one broken is reported:

| Kind | Meaning for this identifier | Example input |
|---|---|---|
| `Characters` | a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol | `§0-12345678-6` |
| `Length` | too few or too many characters once separators are removed | `2012345678` |
| `Structure` | a rule of the scheme is broken, such as an unassigned prefix, a reserved block, a region code that does not exist, or a serial that is never issued | `00123456786` |
| `Checksum` | the check digit or check letter does not match the rest of the number, which usually means a typing mistake | `30123456786` |

Nothing is repaired: a value is never trimmed, padded, re-cased or guessed. A value that breaks a
rule is reported, so the person who typed it can correct it.

## API

| Item | Purpose |
|---|---|
| `Validate(value string) error` | Check a value; on failure, return the `ErrorKind` of the rule it broke. |
| `IsValid(value string) bool` | Check a value when only yes or no matters. |
| `Compact(value string) string` | The normalized form that is validated and stored. |
| `ArgentinaCodigoUnicoDeIdentificacionLaboral` | A validated value: `Parse` (returns an error), `String`, `MarshalText`, `UnmarshalText`; comparable with `==`. |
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
- **Same as Rust.** Results match the Rust crate `argentina-codigo-unico-de-identificacion-laboral` for every input.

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

- [Código Único de Identificación Laboral](https://en.wikipedia.org/wiki/C%C3%B3digo_%C3%9Anico_de_Identificaci%C3%B3n_Laboral)
- [Specification](spec/index.md)
- Lily Design System `argentina-codigo-unico-de-identificacion-laboral-input` and `argentina-codigo-unico-de-identificacion-laboral-view` components, whose documented format
  and validator this package follows.

## License

MIT, Apache-2.0, BSD-3-Clause, GPL-2.0-only, GPL-3.0-only, OGL-UK-3.0, CC-BY-SA-4.0; see [LICENSE.md](LICENSE.md).
