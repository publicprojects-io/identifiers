# peru-documento-nacional-de-identidad-with-go

Validate the **National Identity Document (DNI)** of **Peru** — Documento Nacional de Identidad (DNI) (Perú) — in Go.

- No runtime dependencies.
- One function to check a value, one type to carry a checked value.
- Every error names the rule that failed.
- Rules and worked examples are written down in a [specification](spec/index.md).
- The Go twin of the Rust crate [`peru-documento-nacional-de-identidad`](https://github.com/publicprojects-io/peru-documento-nacional-de-identidad/tree/main/implementations/rust): same rules, same results.

## Introduction

Eight digits, the Código Único de Identificación (CUI), often followed by a hyphen and a check character (10117410-2). The check character is a digit or a letter: multiply the eight digits by the weights 3, 2, 7, 6, 5, 4, 3, 2, sum them and take the remainder modulo 11, r; the digit is "65432110987"[r] and the letter "KJIHGFEDCBA"[r], and either is accepted.

**Where to find it:** Printed on the front of the DNI card issued by RENIEC, and asked for in almost every dealing with the state, a bank or a health service.

| | |
|---|---|
| Country | Peru (Perú), ISO 3166 code `PE` |
| Identifier | National Identity Document (DNI) |
| Native name | Documento Nacional de Identidad (DNI) |
| Check digit | yes, verified by this package |

People mistype identifiers. A check digit, where the scheme has one, catches most single-digit
mistakes and swapped neighbours; format and date rules catch much of the rest. Validating at
the point of entry turns a silent data-quality problem into an immediate, specific message.

Validation is not verification. A valid value is well formed; only the issuing authority can say
whether it was issued, and to whom.

## Installation

```sh
go get github.com/publicprojects-io/peru-documento-nacional-de-identidad/implementations/go
```

The module needs Go 1.22 or later. Import it as `peru_documento_nacional_de_identidad "github.com/publicprojects-io/peru-documento-nacional-de-identidad/implementations/go"`.

## Quick start

```go
// A well-formed value passes.
peru_documento_nacional_de_identidad.Validate("10117410-2") // nil
peru_documento_nacional_de_identidad.IsValid("10117410-2") // true

// A malformed value fails with the rule it broke.
errors.Is(peru_documento_nacional_de_identidad.Validate("§0117410-2"), peru_documento_nacional_de_identidad.Characters) // true
```

## Tutorial

### 1. Validate what the user typed

```go
package main

import (
	"fmt"

	peru_documento_nacional_de_identidad "github.com/publicprojects-io/peru-documento-nacional-de-identidad/implementations/go"
)

func main() {
	typed := "10117410-2"
	if err := peru_documento_nacional_de_identidad.Validate(typed); err == nil {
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

	peru_documento_nacional_de_identidad "github.com/publicprojects-io/peru-documento-nacional-de-identidad/implementations/go"
)

func main() {
	message := func(err error) string {
		switch {
		case errors.Is(err, peru_documento_nacional_de_identidad.Characters):
			return "This number contains characters that are not allowed."
		case errors.Is(err, peru_documento_nacional_de_identidad.Length):
			return "This number has the wrong number of characters."
		case errors.Is(err, peru_documento_nacional_de_identidad.Checksum):
			return "This number looks mistyped: its check digit does not match."
		case errors.Is(err, peru_documento_nacional_de_identidad.Date):
			return "The date of birth in this number is not a real date."
		case errors.Is(err, peru_documento_nacional_de_identidad.Structure):
			return "This number does not follow the issuing rules."
		}
		return "This number is not valid."
	}

	fmt.Println(message(peru_documento_nacional_de_identidad.Validate("§0117410-2")))
	// Output:
	// This number contains characters that are not allowed.
}
```

### 3. Keep the validated value

```go
package main

import (
	"fmt"

	peru_documento_nacional_de_identidad "github.com/publicprojects-io/peru-documento-nacional-de-identidad/implementations/go"
)

func main() {
	id, err := peru_documento_nacional_de_identidad.Parse("10117410-2")
	if err != nil {
		panic(err)
	}
	fmt.Println(id)
	fmt.Printf("stored %d characters\n", len(id.String()))
	// Output:
	// 101174102
	// stored 9 characters
}
```

### 4. Normalize before storing

```go
package main

import (
	"fmt"

	peru_documento_nacional_de_identidad "github.com/publicprojects-io/peru-documento-nacional-de-identidad/implementations/go"
)

func main() {
	fmt.Println(peru_documento_nacional_de_identidad.Compact("10117410-2"))
	// Output:
	// 101174102
}
```

### 5. Check many values at once

```go
package main

import (
	"fmt"

	peru_documento_nacional_de_identidad "github.com/publicprojects-io/peru-documento-nacional-de-identidad/implementations/go"
)

func main() {
	inputs := []string{"10117410-2", "§0117410-2", ""}
	var accepted []string
	problems := 0
	for _, value := range inputs {
		if peru_documento_nacional_de_identidad.IsValid(value) {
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

	peru_documento_nacional_de_identidad "github.com/publicprojects-io/peru-documento-nacional-de-identidad/implementations/go"
)

func main() {
	_, err := peru_documento_nacional_de_identidad.Parse("§0117410-2")
	var kind peru_documento_nacional_de_identidad.ErrorKind
	fmt.Println(errors.As(err, &kind), kind == peru_documento_nacional_de_identidad.Characters)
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
| `10117410-2` | `nil` |
| `10117410` | `nil` |
| `10117410-G` | `nil` |
| `10117410-3` | `peru_documento_nacional_de_identidad.Checksum` |
| `1011741020` | `peru_documento_nacional_de_identidad.Length` |
| `§0117410-2` | `peru_documento_nacional_de_identidad.Characters` |

## Format

Eight digits, the Código Único de Identificación (CUI), often followed by a hyphen and a check character (10117410-2). The check character is a digit or a letter: multiply the eight digits by the weights 3, 2, 7, 6, 5, 4, 3, 2, sum them and take the remainder modulo 11, r; the digit is "65432110987"[r] and the letter "KJIHGFEDCBA"[r], and either is accepted.

## Validation rules

Eight digits, optionally followed by a check character. With weights 3 2 7 6 5 4 3 2 and r the sum modulo 11, the check is the digit at position r of `65432110987` or the letter at position r of `KJIHGFEDCBA`; either is accepted.

The rules run in order, and the first one broken is reported:

| Kind | Meaning for this identifier | Example input |
|---|---|---|
| `Characters` | a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol | `§0117410-2` |
| `Length` | too few or too many characters once separators are removed | `1011741020` |
| `Checksum` | the check digit or check letter does not match the rest of the number, which usually means a typing mistake | `10117410-3` |

Nothing is repaired: a value is never trimmed, padded, re-cased or guessed. A value that breaks a
rule is reported, so the person who typed it can correct it.

## API

| Item | Purpose |
|---|---|
| `Validate(value string) error` | Check a value; on failure, return the `ErrorKind` of the rule it broke. |
| `IsValid(value string) bool` | Check a value when only yes or no matters. |
| `Compact(value string) string` | The normalized form that is validated and stored. |
| `PeruDocumentoNacionalDeIdentidad` | A validated value: `Parse` (returns an error), `String`, `MarshalText`, `UnmarshalText`; comparable with `==`. |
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
- **Same as Rust.** Results match the Rust crate `peru-documento-nacional-de-identidad` for every input.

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

- [Documento Nacional de Identidad (Perú)](https://es.wikipedia.org/wiki/Documento_Nacional_de_Identidad_(Per%C3%BA))
- [Specification](spec/index.md)
- Lily Design System `peru-documento-nacional-de-identidad-input` and `peru-documento-nacional-de-identidad-view` components, whose documented format
  and validator this package follows.

## License

MIT, Apache-2.0, BSD-3-Clause, GPL-2.0-only, GPL-3.0-only, OGL-UK-3.0, CC-BY-SA-4.0; see [LICENSE.md](LICENSE.md).
