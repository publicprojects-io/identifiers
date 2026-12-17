# portugal-numero-de-identificacao-fiscal-with-go

Validate the **Tax Identification Number (NIF)** of **Portugal** — Número de Identificação Fiscal (NIF) (Portugal) — in Go.

- No runtime dependencies.
- One function to check a value, one type to carry a checked value.
- Every error names the rule that failed.
- Rules and worked examples are written down in a [specification](spec/index.md).
- The Go twin of the Rust crate [`portugal-numero-de-identificacao-fiscal`](https://github.com/publicprojects-io/portugal-numero-de-identificacao-fiscal/tree/main/implementations/rust): same rules, same results.

## Introduction

Nine digits, the first eight sequential and the ninth a check digit. The leading digit encodes the entity type: 1–3 individuals; 45 non-residents earning Portuguese income subject to withholding; 5 resident legal entities; 6 public administration; 70/74/75 indivisible estates; 71 non-resident entities subject to definitive withholding; 72 investment funds; 77 NIFs allocated by the tax authority; 78 non-residents in the VAT refund scheme; 79 special cases; 8 sole traders (legacy); 90/91 condominiums, irregular societies, undivided inheritances; 98 non-residents without permanent establishment; 99 civil societies without legal personality.

**Where to find it:** Portuguese Cartão de Cidadão (which carries the NIF alongside the civil identification number), tax invoices, employer/contract documents, and the Portal das Finanças.

| | |
|---|---|
| Country | Portugal, ISO 3166 code `PT` |
| Identifier | Tax Identification Number (NIF) |
| Native name | Número de Identificação Fiscal (NIF) |
| Check digit | yes, verified by this package |

People mistype identifiers. A check digit, where the scheme has one, catches most single-digit
mistakes and swapped neighbours; format and date rules catch much of the rest. Validating at
the point of entry turns a silent data-quality problem into an immediate, specific message.

Validation is not verification. A valid value is well formed; only the issuing authority can say
whether it was issued, and to whom.

## Installation

```sh
go get github.com/publicprojects-io/portugal-numero-de-identificacao-fiscal/implementations/go
```

The module needs Go 1.22 or later. Import it as `portugal_numero_de_identificacao_fiscal "github.com/publicprojects-io/portugal-numero-de-identificacao-fiscal/implementations/go"`.

## Quick start

```go
// A well-formed value passes.
portugal_numero_de_identificacao_fiscal.Validate("123456789") // nil
portugal_numero_de_identificacao_fiscal.IsValid("123456789") // true

// A malformed value fails with the rule it broke.
errors.Is(portugal_numero_de_identificacao_fiscal.Validate("§23456789"), portugal_numero_de_identificacao_fiscal.Characters) // true
```

## Tutorial

### 1. Validate what the user typed

```go
package main

import (
	"fmt"

	portugal_numero_de_identificacao_fiscal "github.com/publicprojects-io/portugal-numero-de-identificacao-fiscal/implementations/go"
)

func main() {
	typed := "123456789"
	if err := portugal_numero_de_identificacao_fiscal.Validate(typed); err == nil {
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

	portugal_numero_de_identificacao_fiscal "github.com/publicprojects-io/portugal-numero-de-identificacao-fiscal/implementations/go"
)

func main() {
	message := func(err error) string {
		switch {
		case errors.Is(err, portugal_numero_de_identificacao_fiscal.Characters):
			return "This number contains characters that are not allowed."
		case errors.Is(err, portugal_numero_de_identificacao_fiscal.Length):
			return "This number has the wrong number of characters."
		case errors.Is(err, portugal_numero_de_identificacao_fiscal.Checksum):
			return "This number looks mistyped: its check digit does not match."
		case errors.Is(err, portugal_numero_de_identificacao_fiscal.Date):
			return "The date of birth in this number is not a real date."
		case errors.Is(err, portugal_numero_de_identificacao_fiscal.Structure):
			return "This number does not follow the issuing rules."
		}
		return "This number is not valid."
	}

	fmt.Println(message(portugal_numero_de_identificacao_fiscal.Validate("§23456789")))
	// Output:
	// This number contains characters that are not allowed.
}
```

### 3. Keep the validated value

```go
package main

import (
	"fmt"

	portugal_numero_de_identificacao_fiscal "github.com/publicprojects-io/portugal-numero-de-identificacao-fiscal/implementations/go"
)

func main() {
	id, err := portugal_numero_de_identificacao_fiscal.Parse("123456789")
	if err != nil {
		panic(err)
	}
	fmt.Println(id)
	fmt.Printf("stored %d characters\n", len(id.String()))
	// Output:
	// 123456789
	// stored 9 characters
}
```

### 4. Normalize before storing

```go
package main

import (
	"fmt"

	portugal_numero_de_identificacao_fiscal "github.com/publicprojects-io/portugal-numero-de-identificacao-fiscal/implementations/go"
)

func main() {
	fmt.Println(portugal_numero_de_identificacao_fiscal.Compact("123456789"))
	// Output:
	// 123456789
}
```

### 5. Check many values at once

```go
package main

import (
	"fmt"

	portugal_numero_de_identificacao_fiscal "github.com/publicprojects-io/portugal-numero-de-identificacao-fiscal/implementations/go"
)

func main() {
	inputs := []string{"123456789", "§23456789", ""}
	var accepted []string
	problems := 0
	for _, value := range inputs {
		if portugal_numero_de_identificacao_fiscal.IsValid(value) {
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

	portugal_numero_de_identificacao_fiscal "github.com/publicprojects-io/portugal-numero-de-identificacao-fiscal/implementations/go"
)

func main() {
	_, err := portugal_numero_de_identificacao_fiscal.Parse("§23456789")
	var kind portugal_numero_de_identificacao_fiscal.ErrorKind
	fmt.Println(errors.As(err, &kind), kind == portugal_numero_de_identificacao_fiscal.Characters)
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
| `123456789` | `nil` |
| `123456788` | `portugal_numero_de_identificacao_fiscal.Checksum` |
| `12345678` | `portugal_numero_de_identificacao_fiscal.Length` |
| `12345678x` | `portugal_numero_de_identificacao_fiscal.Characters` |
| `200000080` | `nil` |
| `200000020` | `nil` |
| `123456780` | `portugal_numero_de_identificacao_fiscal.Checksum` |
| `§23456789` | `portugal_numero_de_identificacao_fiscal.Characters` |

## Format

9 digits; the leading digit(s) encode the kind of taxpayer (1-3 personal, 45 non-resident citizen, 5 legal person, etc.).

## Validation rules

Nine digits, the ninth 11 minus the first eight (weights 9 to 2) modulo 11, or 0 when that is 10 or 11.

The rules run in order, and the first one broken is reported:

| Kind | Meaning for this identifier | Example input |
|---|---|---|
| `Characters` | a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol | `12345678x` |
| `Length` | too few or too many characters once separators are removed | `12345678` |
| `Checksum` | the check digit or check letter does not match the rest of the number, which usually means a typing mistake | `123456788` |

Nothing is repaired: a value is never trimmed, padded, re-cased or guessed. A value that breaks a
rule is reported, so the person who typed it can correct it.

## API

| Item | Purpose |
|---|---|
| `Validate(value string) error` | Check a value; on failure, return the `ErrorKind` of the rule it broke. |
| `IsValid(value string) bool` | Check a value when only yes or no matters. |
| `Compact(value string) string` | The normalized form that is validated and stored. |
| `PortugalNumeroDeIdentificacaoFiscal` | A validated value: `Parse` (returns an error), `String`, `MarshalText`, `UnmarshalText`; comparable with `==`. |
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
- **Same as Rust.** Results match the Rust crate `portugal-numero-de-identificacao-fiscal` for every input.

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

- [Personal identification number (Portugal)](https://en.wikipedia.org/wiki/Personal_identification_number_(Portugal))
- [Specification](spec/index.md)
- Lily Design System `portugal-numero-de-identificacao-fiscal-input` and `portugal-numero-de-identificacao-fiscal-view` components, whose documented format
  and validator this package follows.

## License

MIT, Apache-2.0, BSD-3-Clause, GPL-2.0-only, GPL-3.0-only, OGL-UK-3.0, CC-BY-SA-4.0; see [LICENSE.md](LICENSE.md).
