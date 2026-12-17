# luxembourg-matricule-with-go

Validate the **National Identification Number (Matricule)** of **Luxembourg** — Numéro d'Identification Nationale (Matricule) (Luxembourg) — in Go.

- No runtime dependencies.
- One function to check a value, one type to carry a checked value.
- Every error names the rule that failed.
- Rules and worked examples are written down in a [specification](spec/index.md).
- The Go twin of the Rust crate [`luxembourg-matricule`](https://github.com/publicprojects-io/luxembourg-matricule/tree/main/implementations/rust): same rules, same results.

## Introduction

Thirteen digits in the form YYYYMMDDNNNCC: the first eight digits encode date of birth (YYYYMMDD); the next three are a sequence number; the twelfth digit is a Luhn (Modulus-10) check digit computed over the first eleven digits; the thirteenth digit is a second, independent check digit computed with the Verhoeff algorithm over the first eleven digits.

**Where to find it:** Printed on the Luxembourg eID card and required for CCSS (Centre commun de la sécurité sociale) health-insurance registration, tax, and social-security records.

| | |
|---|---|
| Country | Luxembourg, ISO 3166 code `LU` |
| Identifier | National Identification Number (Matricule) |
| Native name | Numéro d'Identification Nationale (Matricule) |
| Check digit | yes, verified by this package |

People mistype identifiers. A check digit, where the scheme has one, catches most single-digit
mistakes and swapped neighbours; format and date rules catch much of the rest. Validating at
the point of entry turns a silent data-quality problem into an immediate, specific message.

Validation is not verification. A valid value is well formed; only the issuing authority can say
whether it was issued, and to whom.

## Installation

```sh
go get github.com/publicprojects-io/luxembourg-matricule/implementations/go
```

The module needs Go 1.22 or later. Import it as `luxembourg_matricule "github.com/publicprojects-io/luxembourg-matricule/implementations/go"`.

## Quick start

```go
// A well-formed value passes.
luxembourg_matricule.Validate("1893 1201 05732") // nil
luxembourg_matricule.IsValid("1893 1201 05732") // true

// A malformed value fails with the rule it broke.
errors.Is(luxembourg_matricule.Validate("§893 1201 05732"), luxembourg_matricule.Characters) // true
```

## Tutorial

### 1. Validate what the user typed

```go
package main

import (
	"fmt"

	luxembourg_matricule "github.com/publicprojects-io/luxembourg-matricule/implementations/go"
)

func main() {
	typed := "1893 1201 05732"
	if err := luxembourg_matricule.Validate(typed); err == nil {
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

	luxembourg_matricule "github.com/publicprojects-io/luxembourg-matricule/implementations/go"
)

func main() {
	message := func(err error) string {
		switch {
		case errors.Is(err, luxembourg_matricule.Characters):
			return "This number contains characters that are not allowed."
		case errors.Is(err, luxembourg_matricule.Length):
			return "This number has the wrong number of characters."
		case errors.Is(err, luxembourg_matricule.Checksum):
			return "This number looks mistyped: its check digit does not match."
		case errors.Is(err, luxembourg_matricule.Date):
			return "The date of birth in this number is not a real date."
		case errors.Is(err, luxembourg_matricule.Structure):
			return "This number does not follow the issuing rules."
		}
		return "This number is not valid."
	}

	fmt.Println(message(luxembourg_matricule.Validate("§893 1201 05732")))
	// Output:
	// This number contains characters that are not allowed.
}
```

### 3. Keep the validated value

```go
package main

import (
	"fmt"

	luxembourg_matricule "github.com/publicprojects-io/luxembourg-matricule/implementations/go"
)

func main() {
	id, err := luxembourg_matricule.Parse("1893 1201 05732")
	if err != nil {
		panic(err)
	}
	fmt.Println(id)
	fmt.Printf("stored %d characters\n", len(id.String()))
	// Output:
	// 1893120105732
	// stored 13 characters
}
```

### 4. Normalize before storing

```go
package main

import (
	"fmt"

	luxembourg_matricule "github.com/publicprojects-io/luxembourg-matricule/implementations/go"
)

func main() {
	fmt.Println(luxembourg_matricule.Compact("1893 1201 05732"))
	// Output:
	// 1893120105732
}
```

### 5. Check many values at once

```go
package main

import (
	"fmt"

	luxembourg_matricule "github.com/publicprojects-io/luxembourg-matricule/implementations/go"
)

func main() {
	inputs := []string{"1893 1201 05732", "§893 1201 05732", ""}
	var accepted []string
	problems := 0
	for _, value := range inputs {
		if luxembourg_matricule.IsValid(value) {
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

	luxembourg_matricule "github.com/publicprojects-io/luxembourg-matricule/implementations/go"
)

func main() {
	_, err := luxembourg_matricule.Parse("§893 1201 05732")
	var kind luxembourg_matricule.ErrorKind
	fmt.Println(errors.As(err, &kind), kind == luxembourg_matricule.Characters)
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
| `1893 1201 05732` | `nil` |
| `1893120105742` | `luxembourg_matricule.Checksum` |
| `1893120105733` | `luxembourg_matricule.Checksum` |
| `1893130105732` | `luxembourg_matricule.Date` |
| `189312010573` | `luxembourg_matricule.Length` |
| `§893 1201 05732` | `luxembourg_matricule.Characters` |

## Format

Thirteen digits in the form YYYYMMDDNNNCC: the first eight digits encode date of birth (YYYYMMDD); the next three are a sequence number; the twelfth digit is a Luhn (Modulus-10) check digit computed over the first eleven digits; the thirteenth digit is a second, independent check digit computed with the Verhoeff algorithm over the first eleven digits.

## Validation rules

Thirteen digits: the date of birth YYYYMMDD, a three-digit serial, a Luhn check digit over the first eleven digits, and a Verhoeff check digit over the same eleven digits.

The rules run in order, and the first one broken is reported:

| Kind | Meaning for this identifier | Example input |
|---|---|---|
| `Characters` | a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol | `§893 1201 05732` |
| `Length` | too few or too many characters once separators are removed | `189312010573` |
| `Date` | the embedded date of birth is not a real calendar date | `1893130105732` |
| `Checksum` | the check digit or check letter does not match the rest of the number, which usually means a typing mistake | `1893120105742` |

Nothing is repaired: a value is never trimmed, padded, re-cased or guessed. A value that breaks a
rule is reported, so the person who typed it can correct it.

## API

| Item | Purpose |
|---|---|
| `Validate(value string) error` | Check a value; on failure, return the `ErrorKind` of the rule it broke. |
| `IsValid(value string) bool` | Check a value when only yes or no matters. |
| `Compact(value string) string` | The normalized form that is validated and stored. |
| `LuxembourgMatricule` | A validated value: `Parse` (returns an error), `String`, `MarshalText`, `UnmarshalText`; comparable with `==`. |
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
- **Same as Rust.** Results match the Rust crate `luxembourg-matricule` for every input.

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

- [Numéro d'identification national](https://ccss.public.lu/fr/glossaire/numero-identification-national/matricule-national.html)
- [Specification](spec/index.md)
- Lily Design System `luxembourg-matricule-input` and `luxembourg-matricule-view` components, whose documented format
  and validator this package follows.

## License

MIT, Apache-2.0, BSD-3-Clause, GPL-2.0-only, GPL-3.0-only, OGL-UK-3.0, CC-BY-SA-4.0; see [LICENSE.md](LICENSE.md).
