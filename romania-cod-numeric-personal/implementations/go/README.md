# romania-cod-numeric-personal-with-go

Validate the **Personal Numerical Code (CNP)** of **Romania** — Cod Numeric Personal (CNP) (România) — in Go.

- No runtime dependencies.
- One function to check a value, one type to carry a checked value.
- Every error names the rule that failed.
- Rules and worked examples are written down in a [specification](spec/index.md).
- The Go twin of the Rust crate [`romania-cod-numeric-personal`](https://github.com/publicprojects-io/romania-cod-numeric-personal/tree/main/implementations/rust): same rules, same results.

## Introduction

Thirteen digits: a leading sex/century digit (1 male 1900–1999, 2 female 1900–1999, 3 male 1800–1899, 4 female 1800–1899, 5 male 2000+, 6 female 2000+, 7 male resident, 8 female resident, 9 foreign citizen); date of birth (YYMMDD); two-digit county code (01–52, or 99 for non-Romanians, or 4 followed by a Bucharest sector number); a three-digit serial number; and a check digit computed by weighted multiplication with the constant 279146358279 modulo 11 (remainder 10 maps to 1).

**Where to find it:** Romanian Birth Certificate, Identity Card (Carte de Identitate), and Driving Licence.

| | |
|---|---|
| Country | Romania (România), ISO 3166 code `RO` |
| Identifier | Personal Numerical Code (CNP) |
| Native name | Cod Numeric Personal (CNP) |
| Check digit | yes, verified by this package |

People mistype identifiers. A check digit, where the scheme has one, catches most single-digit
mistakes and swapped neighbours; format and date rules catch much of the rest. Validating at
the point of entry turns a silent data-quality problem into an immediate, specific message.

Validation is not verification. A valid value is well formed; only the issuing authority can say
whether it was issued, and to whom.

## Installation

```sh
go get github.com/publicprojects-io/romania-cod-numeric-personal/implementations/go
```

The module needs Go 1.22 or later. Import it as `romania_cod_numeric_personal "github.com/publicprojects-io/romania-cod-numeric-personal/implementations/go"`.

## Quick start

```go
// A well-formed value passes.
romania_cod_numeric_personal.Validate("1800101221144") // nil
romania_cod_numeric_personal.IsValid("1800101221144") // true

// A malformed value fails with the rule it broke.
errors.Is(romania_cod_numeric_personal.Validate("§800101221144"), romania_cod_numeric_personal.Characters) // true
```

## Tutorial

### 1. Validate what the user typed

```go
package main

import (
	"fmt"

	romania_cod_numeric_personal "github.com/publicprojects-io/romania-cod-numeric-personal/implementations/go"
)

func main() {
	typed := "1800101221144"
	if err := romania_cod_numeric_personal.Validate(typed); err == nil {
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

	romania_cod_numeric_personal "github.com/publicprojects-io/romania-cod-numeric-personal/implementations/go"
)

func main() {
	message := func(err error) string {
		switch {
		case errors.Is(err, romania_cod_numeric_personal.Characters):
			return "This number contains characters that are not allowed."
		case errors.Is(err, romania_cod_numeric_personal.Length):
			return "This number has the wrong number of characters."
		case errors.Is(err, romania_cod_numeric_personal.Checksum):
			return "This number looks mistyped: its check digit does not match."
		case errors.Is(err, romania_cod_numeric_personal.Date):
			return "The date of birth in this number is not a real date."
		case errors.Is(err, romania_cod_numeric_personal.Structure):
			return "This number does not follow the issuing rules."
		}
		return "This number is not valid."
	}

	fmt.Println(message(romania_cod_numeric_personal.Validate("§800101221144")))
	// Output:
	// This number contains characters that are not allowed.
}
```

### 3. Keep the validated value

```go
package main

import (
	"fmt"

	romania_cod_numeric_personal "github.com/publicprojects-io/romania-cod-numeric-personal/implementations/go"
)

func main() {
	id, err := romania_cod_numeric_personal.Parse("1800101221144")
	if err != nil {
		panic(err)
	}
	fmt.Println(id)
	fmt.Printf("stored %d characters\n", len(id.String()))
	// Output:
	// 1800101221144
	// stored 13 characters
}
```

### 4. Normalize before storing

```go
package main

import (
	"fmt"

	romania_cod_numeric_personal "github.com/publicprojects-io/romania-cod-numeric-personal/implementations/go"
)

func main() {
	fmt.Println(romania_cod_numeric_personal.Compact("1800101221144"))
	// Output:
	// 1800101221144
}
```

### 5. Check many values at once

```go
package main

import (
	"fmt"

	romania_cod_numeric_personal "github.com/publicprojects-io/romania-cod-numeric-personal/implementations/go"
)

func main() {
	inputs := []string{"1800101221144", "§800101221144", ""}
	var accepted []string
	problems := 0
	for _, value := range inputs {
		if romania_cod_numeric_personal.IsValid(value) {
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

	romania_cod_numeric_personal "github.com/publicprojects-io/romania-cod-numeric-personal/implementations/go"
)

func main() {
	_, err := romania_cod_numeric_personal.Parse("§800101221144")
	var kind romania_cod_numeric_personal.ErrorKind
	fmt.Println(errors.As(err, &kind), kind == romania_cod_numeric_personal.Characters)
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
| `1800101221144` | `nil` |
| `1800101221145` | `romania_cod_numeric_personal.Checksum` |
| `1800101991144` | `romania_cod_numeric_personal.Structure` |
| `1800231221144` | `romania_cod_numeric_personal.Date` |
| `180010122114` | `romania_cod_numeric_personal.Length` |
| `180010122114x` | `romania_cod_numeric_personal.Characters` |
| `5000229510010` | `nil` |
| `7990229010012` | `nil` |
| `1800101010041` | `nil` |
| `0800101221144` | `romania_cod_numeric_personal.Structure` |
| `1800101471144` | `romania_cod_numeric_personal.Structure` |
| `3000229010010` | `romania_cod_numeric_personal.Date` |
| `§800101221144` | `romania_cod_numeric_personal.Characters` |

## Format

13 digits: gender and century (1/3/5/7 male; 2/4/6/8 female; 9 foreigner), date of birth (YYMMDD), country zone (01-52, or 99 for Bucharest sectors), serial (3 digits), and a Modulus-11 checksum digit.

## Validation rules

Thirteen digits: a sex-and-century digit (1 to 9), YYMMDD, a county code (01 to 46, 51 or 52) and a serial, and a check from weights 2 7 9 1 4 6 3 5 8 2 7 9 modulo 11 (10 gives 1). A resident's century comes from the first digit (1 and 2 the 1900s, 3 and 4 the 1800s, 5 and 6 the 2000s); a foreign resident's (7, 8, 9) is not encoded.

The rules run in order, and the first one broken is reported:

| Kind | Meaning for this identifier | Example input |
|---|---|---|
| `Characters` | a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol | `180010122114x` |
| `Length` | too few or too many characters once separators are removed | `180010122114` |
| `Structure` | a rule of the scheme is broken, such as an unassigned prefix, a reserved block, a region code that does not exist, or a serial that is never issued | `1800101991144` |
| `Date` | the embedded date of birth is not a real calendar date | `1800231221144` |
| `Checksum` | the check digit or check letter does not match the rest of the number, which usually means a typing mistake | `1800101221145` |

Nothing is repaired: a value is never trimmed, padded, re-cased or guessed. A value that breaks a
rule is reported, so the person who typed it can correct it.

## API

| Item | Purpose |
|---|---|
| `Validate(value string) error` | Check a value; on failure, return the `ErrorKind` of the rule it broke. |
| `IsValid(value string) bool` | Check a value when only yes or no matters. |
| `Compact(value string) string` | The normalized form that is validated and stored. |
| `RomaniaCodNumericPersonal` | A validated value: `Parse` (returns an error), `String`, `MarshalText`, `UnmarshalText`; comparable with `==`. |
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
- **Same as Rust.** Results match the Rust crate `romania-cod-numeric-personal` for every input.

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

- [National identification number — Romania](https://en.wikipedia.org/wiki/National_identification_number#Romania)
- [Specification](spec/index.md)
- Lily Design System `romania-cod-numeric-personal-input` and `romania-cod-numeric-personal-view` components, whose documented format
  and validator this package follows.

## License

MIT, Apache-2.0, BSD-3-Clause, GPL-2.0-only, GPL-3.0-only, OGL-UK-3.0, CC-BY-SA-4.0; see [LICENSE.md](LICENSE.md).
