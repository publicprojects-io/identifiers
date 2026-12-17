# guatemala-codigo-unico-de-identificacion-with-go

Validate the **Unique Identification Code (CUI)** of **Guatemala** — Código Único de Identificación (CUI) (Guatemala) — in Go.

- No runtime dependencies.
- One function to check a value, one type to carry a checked value.
- Every error names the rule that failed.
- Rules and worked examples are written down in a [specification](spec/index.md).
- The Go twin of the Rust crate [`guatemala-codigo-unico-de-identificacion`](https://github.com/publicprojects-io/guatemala-codigo-unico-de-identificacion/tree/main/implementations/rust): same rules, same results.

## Introduction

Thirteen digits, written 4-5-4 on the DPI card: eight assigned in sequence, one check digit, then two for the department and two for the municipality of birth (RENAP). RENAP does not publish the check-digit formula; open-source validators use weights 2 to 9 over the first eight digits, modulo 11, but that is not confirmed by the registry.

**Where to find it:** Printed on the front of the Documento Personal de Identificación (DPI) issued by RENAP, and given at birth registration.

| | |
|---|---|
| Country | Guatemala, ISO 3166 code `GT` |
| Identifier | Unique Identification Code (CUI) |
| Native name | Código Único de Identificación (CUI) |
| Check digit | none published; format rules only |

People mistype identifiers. A check digit, where the scheme has one, catches most single-digit
mistakes and swapped neighbours; format and date rules catch much of the rest. Validating at
the point of entry turns a silent data-quality problem into an immediate, specific message.

Validation is not verification. A valid value is well formed; only the issuing authority can say
whether it was issued, and to whom.

## Installation

```sh
go get github.com/publicprojects-io/guatemala-codigo-unico-de-identificacion/implementations/go
```

The module needs Go 1.22 or later. Import it as `guatemala_codigo_unico_de_identificacion "github.com/publicprojects-io/guatemala-codigo-unico-de-identificacion/implementations/go"`.

## Quick start

```go
// A well-formed value passes.
guatemala_codigo_unico_de_identificacion.Validate("2643 13860 0101") // nil
guatemala_codigo_unico_de_identificacion.IsValid("2643 13860 0101") // true

// A malformed value fails with the rule it broke.
errors.Is(guatemala_codigo_unico_de_identificacion.Validate("§643 13860 0101"), guatemala_codigo_unico_de_identificacion.Characters) // true
```

## Tutorial

### 1. Validate what the user typed

```go
package main

import (
	"fmt"

	guatemala_codigo_unico_de_identificacion "github.com/publicprojects-io/guatemala-codigo-unico-de-identificacion/implementations/go"
)

func main() {
	typed := "2643 13860 0101"
	if err := guatemala_codigo_unico_de_identificacion.Validate(typed); err == nil {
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

	guatemala_codigo_unico_de_identificacion "github.com/publicprojects-io/guatemala-codigo-unico-de-identificacion/implementations/go"
)

func main() {
	message := func(err error) string {
		switch {
		case errors.Is(err, guatemala_codigo_unico_de_identificacion.Characters):
			return "This number contains characters that are not allowed."
		case errors.Is(err, guatemala_codigo_unico_de_identificacion.Length):
			return "This number has the wrong number of characters."
		case errors.Is(err, guatemala_codigo_unico_de_identificacion.Checksum):
			return "This number looks mistyped: its check digit does not match."
		case errors.Is(err, guatemala_codigo_unico_de_identificacion.Date):
			return "The date of birth in this number is not a real date."
		case errors.Is(err, guatemala_codigo_unico_de_identificacion.Structure):
			return "This number does not follow the issuing rules."
		}
		return "This number is not valid."
	}

	fmt.Println(message(guatemala_codigo_unico_de_identificacion.Validate("§643 13860 0101")))
	// Output:
	// This number contains characters that are not allowed.
}
```

### 3. Keep the validated value

```go
package main

import (
	"fmt"

	guatemala_codigo_unico_de_identificacion "github.com/publicprojects-io/guatemala-codigo-unico-de-identificacion/implementations/go"
)

func main() {
	id, err := guatemala_codigo_unico_de_identificacion.Parse("2643 13860 0101")
	if err != nil {
		panic(err)
	}
	fmt.Println(id)
	fmt.Printf("stored %d characters\n", len(id.String()))
	// Output:
	// 2643138600101
	// stored 13 characters
}
```

### 4. Normalize before storing

```go
package main

import (
	"fmt"

	guatemala_codigo_unico_de_identificacion "github.com/publicprojects-io/guatemala-codigo-unico-de-identificacion/implementations/go"
)

func main() {
	fmt.Println(guatemala_codigo_unico_de_identificacion.Compact("2643 13860 0101"))
	// Output:
	// 2643138600101
}
```

### 5. Check many values at once

```go
package main

import (
	"fmt"

	guatemala_codigo_unico_de_identificacion "github.com/publicprojects-io/guatemala-codigo-unico-de-identificacion/implementations/go"
)

func main() {
	inputs := []string{"2643 13860 0101", "§643 13860 0101", ""}
	var accepted []string
	problems := 0
	for _, value := range inputs {
		if guatemala_codigo_unico_de_identificacion.IsValid(value) {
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

	guatemala_codigo_unico_de_identificacion "github.com/publicprojects-io/guatemala-codigo-unico-de-identificacion/implementations/go"
)

func main() {
	_, err := guatemala_codigo_unico_de_identificacion.Parse("§643 13860 0101")
	var kind guatemala_codigo_unico_de_identificacion.ErrorKind
	fmt.Println(errors.As(err, &kind), kind == guatemala_codigo_unico_de_identificacion.Characters)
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
| `2643 13860 0101` | `nil` |
| `2643138602301` | `guatemala_codigo_unico_de_identificacion.Structure` |
| `2643138600118` | `guatemala_codigo_unico_de_identificacion.Structure` |
| `2643138600117` | `nil` |
| `264313860010` | `guatemala_codigo_unico_de_identificacion.Length` |
| `§643 13860 0101` | `guatemala_codigo_unico_de_identificacion.Characters` |

## Format

Thirteen digits, written 4-5-4 on the DPI card: eight assigned in sequence, one check digit, then two for the department and two for the municipality of birth (RENAP). RENAP does not publish the check-digit formula; open-source validators use weights 2 to 9 over the first eight digits, modulo 11, but that is not confirmed by the registry.

## Validation rules

Thirteen digits: eight assigned in sequence, a check digit, a two-digit department (01 to 22) and a two-digit municipality within it. RENAP does not publish the check-digit formula, so the department and the municipality are checked, not the check digit.

The rules run in order, and the first one broken is reported:

| Kind | Meaning for this identifier | Example input |
|---|---|---|
| `Characters` | a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol | `§643 13860 0101` |
| `Length` | too few or too many characters once separators are removed | `264313860010` |
| `Structure` | a rule of the scheme is broken, such as an unassigned prefix, a reserved block, a region code that does not exist, or a serial that is never issued | `2643138602301` |

Nothing is repaired: a value is never trimmed, padded, re-cased or guessed. A value that breaks a
rule is reported, so the person who typed it can correct it.

## API

| Item | Purpose |
|---|---|
| `Validate(value string) error` | Check a value; on failure, return the `ErrorKind` of the rule it broke. |
| `IsValid(value string) bool` | Check a value when only yes or no matters. |
| `Compact(value string) string` | The normalized form that is validated and stored. |
| `GuatemalaCodigoUnicoDeIdentificacion` | A validated value: `Parse` (returns an error), `String`, `MarshalText`, `UnmarshalText`; comparable with `==`. |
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
- **Same as Rust.** Results match the Rust crate `guatemala-codigo-unico-de-identificacion` for every input.

## Privacy and security

A national identifier is personal data, and in many countries a sensitive one. Validate it where
it is entered; store it only where it is needed; keep it out of logs, URLs, analytics and error
messages. This package never logs, stores or transmits anything, and its errors carry no part
of the input.

## Limitations

- A valid value is well formed, not necessarily issued, current or belonging to the person who
  presents it. Only the issuing authority can confirm that.
- Only published rules are applied. This scheme publishes no check-digit algorithm, so format rules are all that can be checked.
- Rules follow the scheme as documented in the references below; issuing practice can change.

## Development

```sh
go test ./...   # unit tests, worked examples and the README examples
go vet ./...
```

## References

- [RENAP: ¿Qué es el CUI?](https://www.renap.gob.gt/sites/default/files/boletines-publicaciones/inforenap_163_-_08042021_-_que_es_el_cui.pdf)
- [Specification](spec/index.md)
- Lily Design System `guatemala-codigo-unico-de-identificacion-input` and `guatemala-codigo-unico-de-identificacion-view` components, whose documented format
  and validator this package follows.

## License

MIT, Apache-2.0, BSD-3-Clause, GPL-2.0-only, GPL-3.0-only, OGL-UK-3.0, CC-BY-SA-4.0; see [LICENSE.md](LICENSE.md).
