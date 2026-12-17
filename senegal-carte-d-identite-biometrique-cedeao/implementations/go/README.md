# senegal-carte-d-identite-biometrique-cedeao-with-go

Validate the **ECOWAS Biometric Identity Card Number** of **Senegal** — Numéro de la carte d'identité biométrique CEDEAO (Sénégal) — in Go.

- No runtime dependencies.
- One function to check a value, one type to carry a checked value.
- Every error names the rule that failed.
- Rules and worked examples are written down in a [specification](spec/index.md).
- The Go twin of the Rust crate [`senegal-carte-d-identite-biometrique-cedeao`](https://github.com/publicprojects-io/senegal-carte-d-identite-biometrique-cedeao/tree/main/implementations/rust): same rules, same results.

## Introduction

Seventeen digits under Decree 2016-1536: a sex digit (1 male, 2 female), a two-digit region code, the date of birth as YYYYMMDD, five serial digits and a check digit whose algorithm is not published.

**Where to find it:** Printed on the front of the Senegalese ECOWAS biometric identity card, which is also the voter card.

| | |
|---|---|
| Country | Senegal (Sénégal), ISO 3166 code `SN` |
| Identifier | ECOWAS Biometric Identity Card Number |
| Native name | Numéro de la carte d'identité biométrique CEDEAO |
| Check digit | none published; format rules only |

People mistype identifiers. A check digit, where the scheme has one, catches most single-digit
mistakes and swapped neighbours; format and date rules catch much of the rest. Validating at
the point of entry turns a silent data-quality problem into an immediate, specific message.

Validation is not verification. A valid value is well formed; only the issuing authority can say
whether it was issued, and to whom.

## Installation

```sh
go get github.com/publicprojects-io/senegal-carte-d-identite-biometrique-cedeao/implementations/go
```

The module needs Go 1.22 or later. Import it as `senegal_carte_d_identite_biometrique_cedeao "github.com/publicprojects-io/senegal-carte-d-identite-biometrique-cedeao/implementations/go"`.

## Quick start

```go
// A well-formed value passes.
senegal_carte_d_identite_biometrique_cedeao.Validate("1 01 19800115 12345 6") // nil
senegal_carte_d_identite_biometrique_cedeao.IsValid("1 01 19800115 12345 6") // true

// A malformed value fails with the rule it broke.
errors.Is(senegal_carte_d_identite_biometrique_cedeao.Validate("§ 01 19800115 12345 6"), senegal_carte_d_identite_biometrique_cedeao.Characters) // true
```

## Tutorial

### 1. Validate what the user typed

```go
package main

import (
	"fmt"

	senegal_carte_d_identite_biometrique_cedeao "github.com/publicprojects-io/senegal-carte-d-identite-biometrique-cedeao/implementations/go"
)

func main() {
	typed := "1 01 19800115 12345 6"
	if err := senegal_carte_d_identite_biometrique_cedeao.Validate(typed); err == nil {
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

	senegal_carte_d_identite_biometrique_cedeao "github.com/publicprojects-io/senegal-carte-d-identite-biometrique-cedeao/implementations/go"
)

func main() {
	message := func(err error) string {
		switch {
		case errors.Is(err, senegal_carte_d_identite_biometrique_cedeao.Characters):
			return "This number contains characters that are not allowed."
		case errors.Is(err, senegal_carte_d_identite_biometrique_cedeao.Length):
			return "This number has the wrong number of characters."
		case errors.Is(err, senegal_carte_d_identite_biometrique_cedeao.Checksum):
			return "This number looks mistyped: its check digit does not match."
		case errors.Is(err, senegal_carte_d_identite_biometrique_cedeao.Date):
			return "The date of birth in this number is not a real date."
		case errors.Is(err, senegal_carte_d_identite_biometrique_cedeao.Structure):
			return "This number does not follow the issuing rules."
		}
		return "This number is not valid."
	}

	fmt.Println(message(senegal_carte_d_identite_biometrique_cedeao.Validate("§ 01 19800115 12345 6")))
	// Output:
	// This number contains characters that are not allowed.
}
```

### 3. Keep the validated value

```go
package main

import (
	"fmt"

	senegal_carte_d_identite_biometrique_cedeao "github.com/publicprojects-io/senegal-carte-d-identite-biometrique-cedeao/implementations/go"
)

func main() {
	id, err := senegal_carte_d_identite_biometrique_cedeao.Parse("1 01 19800115 12345 6")
	if err != nil {
		panic(err)
	}
	fmt.Println(id)
	fmt.Printf("stored %d characters\n", len(id.String()))
	// Output:
	// 10119800115123456
	// stored 17 characters
}
```

### 4. Normalize before storing

```go
package main

import (
	"fmt"

	senegal_carte_d_identite_biometrique_cedeao "github.com/publicprojects-io/senegal-carte-d-identite-biometrique-cedeao/implementations/go"
)

func main() {
	fmt.Println(senegal_carte_d_identite_biometrique_cedeao.Compact("1 01 19800115 12345 6"))
	// Output:
	// 10119800115123456
}
```

### 5. Check many values at once

```go
package main

import (
	"fmt"

	senegal_carte_d_identite_biometrique_cedeao "github.com/publicprojects-io/senegal-carte-d-identite-biometrique-cedeao/implementations/go"
)

func main() {
	inputs := []string{"1 01 19800115 12345 6", "§ 01 19800115 12345 6", ""}
	var accepted []string
	problems := 0
	for _, value := range inputs {
		if senegal_carte_d_identite_biometrique_cedeao.IsValid(value) {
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

	senegal_carte_d_identite_biometrique_cedeao "github.com/publicprojects-io/senegal-carte-d-identite-biometrique-cedeao/implementations/go"
)

func main() {
	_, err := senegal_carte_d_identite_biometrique_cedeao.Parse("§ 01 19800115 12345 6")
	var kind senegal_carte_d_identite_biometrique_cedeao.ErrorKind
	fmt.Println(errors.As(err, &kind), kind == senegal_carte_d_identite_biometrique_cedeao.Characters)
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
| `1 01 19800115 12345 6` | `nil` |
| `1011980011512345` | `senegal_carte_d_identite_biometrique_cedeao.Length` |
| `30119800115123456` | `senegal_carte_d_identite_biometrique_cedeao.Structure` |
| `10119800230123456` | `senegal_carte_d_identite_biometrique_cedeao.Date` |
| `21420000229000011` | `nil` |
| `§ 01 19800115 12345 6` | `senegal_carte_d_identite_biometrique_cedeao.Characters` |

## Format

Seventeen digits under Decree 2016-1536: a sex digit (1 male, 2 female), a two-digit region code, the date of birth as YYYYMMDD, five serial digits and a check digit whose algorithm is not published.

## Validation rules

Seventeen digits (Decree 2016-1536), the ECOWAS identity card number: a sex digit (1 male, 2 female), a two-digit region code, the date of birth as YYYYMMDD, five serial digits and a check digit whose algorithm is not published.

The rules run in order, and the first one broken is reported:

| Kind | Meaning for this identifier | Example input |
|---|---|---|
| `Characters` | a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol | `§ 01 19800115 12345 6` |
| `Length` | too few or too many characters once separators are removed | `1011980011512345` |
| `Structure` | a rule of the scheme is broken, such as an unassigned prefix, a reserved block, a region code that does not exist, or a serial that is never issued | `30119800115123456` |
| `Date` | the embedded date of birth is not a real calendar date | `10119800230123456` |

Nothing is repaired: a value is never trimmed, padded, re-cased or guessed. A value that breaks a
rule is reported, so the person who typed it can correct it.

## API

| Item | Purpose |
|---|---|
| `Validate(value string) error` | Check a value; on failure, return the `ErrorKind` of the rule it broke. |
| `IsValid(value string) bool` | Check a value when only yes or no matters. |
| `Compact(value string) string` | The normalized form that is validated and stored. |
| `SenegalCarteDIdentiteBiometriqueCedeao` | A validated value: `Parse` (returns an error), `String`, `MarshalText`, `UnmarshalText`; comparable with `==`. |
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
- **Same as Rust.** Results match the Rust crate `senegal-carte-d-identite-biometrique-cedeao` for every input.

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

- [National identification number](https://en.wikipedia.org/wiki/National_identification_number)
- [Specification](spec/index.md)
- Lily Design System `senegal-carte-d-identite-biometrique-cedeao-input` and `senegal-carte-d-identite-biometrique-cedeao-view` components, whose documented format
  and validator this package follows.

## License

MIT, Apache-2.0, BSD-3-Clause, GPL-2.0-only, GPL-3.0-only, OGL-UK-3.0, CC-BY-SA-4.0; see [LICENSE.md](LICENSE.md).
