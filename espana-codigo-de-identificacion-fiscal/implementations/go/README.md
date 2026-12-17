# espana-codigo-de-identificacion-fiscal-with-go

Validate the **Tax Identification Number** of **Spain** — Código de Identificación Fiscal (CIF) / Número de Identificación Fiscal (NIF) (España) — in Go.

- No runtime dependencies.
- One function to check a value, one type to carry a checked value.
- Every error names the rule that failed.
- Rules and worked examples are written down in a [specification](spec/index.md).
- The Go twin of the Rust crate [`espana-codigo-de-identificacion-fiscal`](https://github.com/publicprojects-io/espana-codigo-de-identificacion-fiscal/tree/main/implementations/rust): same rules, same results.

## Introduction

Nine characters: eight digits plus a control letter (the letters I, Ñ, O, and U are not used). Example: 99111222J. For Spanish citizens the NIF equals the DNI; foreign residents use the NIE (leading letter X, Y, or Z). Since 2008 the CIF form is reserved for legal entities, while NIF designates natural persons.

**Where to find it:** Spanish national identity card (DNI), the residence card (NIE) for foreign residents, the driving licence, and the social security card.

| | |
|---|---|
| Country | Spain (España), ISO 3166 code `ES` |
| Identifier | Tax Identification Number |
| Native name | Código de Identificación Fiscal (CIF) / Número de Identificación Fiscal (NIF) |
| Check digit | yes, verified by this package |

People mistype identifiers. A check digit, where the scheme has one, catches most single-digit
mistakes and swapped neighbours; format and date rules catch much of the rest. Validating at
the point of entry turns a silent data-quality problem into an immediate, specific message.

Validation is not verification. A valid value is well formed; only the issuing authority can say
whether it was issued, and to whom.

## Installation

```sh
go get github.com/publicprojects-io/espana-codigo-de-identificacion-fiscal/implementations/go
```

The module needs Go 1.22 or later. Import it as `espana_codigo_de_identificacion_fiscal "github.com/publicprojects-io/espana-codigo-de-identificacion-fiscal/implementations/go"`.

## Quick start

```go
// A well-formed value passes.
espana_codigo_de_identificacion_fiscal.Validate("12345678Z") // nil
espana_codigo_de_identificacion_fiscal.IsValid("12345678Z") // true

// A malformed value fails with the rule it broke.
errors.Is(espana_codigo_de_identificacion_fiscal.Validate("§2345678Z"), espana_codigo_de_identificacion_fiscal.Characters) // true
```

## Tutorial

### 1. Validate what the user typed

```go
package main

import (
	"fmt"

	espana_codigo_de_identificacion_fiscal "github.com/publicprojects-io/espana-codigo-de-identificacion-fiscal/implementations/go"
)

func main() {
	typed := "12345678Z"
	if err := espana_codigo_de_identificacion_fiscal.Validate(typed); err == nil {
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

	espana_codigo_de_identificacion_fiscal "github.com/publicprojects-io/espana-codigo-de-identificacion-fiscal/implementations/go"
)

func main() {
	message := func(err error) string {
		switch {
		case errors.Is(err, espana_codigo_de_identificacion_fiscal.Characters):
			return "This number contains characters that are not allowed."
		case errors.Is(err, espana_codigo_de_identificacion_fiscal.Length):
			return "This number has the wrong number of characters."
		case errors.Is(err, espana_codigo_de_identificacion_fiscal.Checksum):
			return "This number looks mistyped: its check digit does not match."
		case errors.Is(err, espana_codigo_de_identificacion_fiscal.Date):
			return "The date of birth in this number is not a real date."
		case errors.Is(err, espana_codigo_de_identificacion_fiscal.Structure):
			return "This number does not follow the issuing rules."
		}
		return "This number is not valid."
	}

	fmt.Println(message(espana_codigo_de_identificacion_fiscal.Validate("§2345678Z")))
	// Output:
	// This number contains characters that are not allowed.
}
```

### 3. Keep the validated value

```go
package main

import (
	"fmt"

	espana_codigo_de_identificacion_fiscal "github.com/publicprojects-io/espana-codigo-de-identificacion-fiscal/implementations/go"
)

func main() {
	id, err := espana_codigo_de_identificacion_fiscal.Parse("12345678Z")
	if err != nil {
		panic(err)
	}
	fmt.Println(id)
	fmt.Printf("stored %d characters\n", len(id.String()))
	// Output:
	// 12345678Z
	// stored 9 characters
}
```

### 4. Normalize before storing

```go
package main

import (
	"fmt"

	espana_codigo_de_identificacion_fiscal "github.com/publicprojects-io/espana-codigo-de-identificacion-fiscal/implementations/go"
)

func main() {
	fmt.Println(espana_codigo_de_identificacion_fiscal.Compact("12345678Z"))
	// Output:
	// 12345678Z
}
```

### 5. Check many values at once

```go
package main

import (
	"fmt"

	espana_codigo_de_identificacion_fiscal "github.com/publicprojects-io/espana-codigo-de-identificacion-fiscal/implementations/go"
)

func main() {
	inputs := []string{"12345678Z", "§2345678Z", ""}
	var accepted []string
	problems := 0
	for _, value := range inputs {
		if espana_codigo_de_identificacion_fiscal.IsValid(value) {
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

	espana_codigo_de_identificacion_fiscal "github.com/publicprojects-io/espana-codigo-de-identificacion-fiscal/implementations/go"
)

func main() {
	_, err := espana_codigo_de_identificacion_fiscal.Parse("§2345678Z")
	var kind espana_codigo_de_identificacion_fiscal.ErrorKind
	fmt.Println(errors.As(err, &kind), kind == espana_codigo_de_identificacion_fiscal.Characters)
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
| `12345678Z` | `nil` |
| `00000000T` | `nil` |
| `00000022E` | `nil` |
| `12345678A` | `espana_codigo_de_identificacion_fiscal.Checksum` |
| `12345678U` | `espana_codigo_de_identificacion_fiscal.Checksum` |
| `1234567Z` | `espana_codigo_de_identificacion_fiscal.Length` |
| `12345678z` | `espana_codigo_de_identificacion_fiscal.Characters` |
| `X2345678Z` | `espana_codigo_de_identificacion_fiscal.Structure` |
| `99111222J` | `nil` |
| `99111222M` | `espana_codigo_de_identificacion_fiscal.Checksum` |
| `§2345678Z` | `espana_codigo_de_identificacion_fiscal.Characters` |

## Format

9 characters: 8 numbers and a control letter (the letters I, Ñ, O, and U are not used).

## Validation rules

Eight digits and a control letter: the number modulo 23 looked up in TRWAGMYFPDXBNJZSQVHLCKE (so the letters I, Ñ, O and U are never used). Upper case; a foreigner's NIE and a company's CIF have other shapes and are not covered.

The rules run in order, and the first one broken is reported:

| Kind | Meaning for this identifier | Example input |
|---|---|---|
| `Characters` | a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol | `12345678z` |
| `Length` | too few or too many characters once separators are removed | `1234567Z` |
| `Structure` | a rule of the scheme is broken, such as an unassigned prefix, a reserved block, a region code that does not exist, or a serial that is never issued | `X2345678Z` |
| `Checksum` | the check digit or check letter does not match the rest of the number, which usually means a typing mistake | `12345678A` |

Nothing is repaired: a value is never trimmed, padded, re-cased or guessed. A value that breaks a
rule is reported, so the person who typed it can correct it.

## API

| Item | Purpose |
|---|---|
| `Validate(value string) error` | Check a value; on failure, return the `ErrorKind` of the rule it broke. |
| `IsValid(value string) bool` | Check a value when only yes or no matters. |
| `Compact(value string) string` | The normalized form that is validated and stored. |
| `EspanaCodigoDeIdentificacionFiscal` | A validated value: `Parse` (returns an error), `String`, `MarshalText`, `UnmarshalText`; comparable with `==`. |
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
- **Same as Rust.** Results match the Rust crate `espana-codigo-de-identificacion-fiscal` for every input.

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

- [VAT identification number — Spain](https://en.wikipedia.org/wiki/VAT_identification_number#Spain)
- [Specification](spec/index.md)
- Lily Design System `espana-codigo-de-identificacion-fiscal-input` and `espana-codigo-de-identificacion-fiscal-view` components, whose documented format
  and validator this package follows.

## License

MIT, Apache-2.0, BSD-3-Clause, GPL-2.0-only, GPL-3.0-only, OGL-UK-3.0, CC-BY-SA-4.0; see [LICENSE.md](LICENSE.md).
