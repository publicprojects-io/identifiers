# singapore-national-registration-identity-card-with-go

Validate the **National Registration Identity Card Number (NRIC) / Foreign Identification Number (FIN)** of **Singapore** in Go.

- No runtime dependencies.
- One function to check a value, one type to carry a checked value.
- Every error names the rule that failed.
- Rules and worked examples are written down in a [specification](spec/index.md).
- The Go twin of the Rust crate [`singapore-national-registration-identity-card`](https://github.com/publicprojects-io/singapore-national-registration-identity-card/tree/main/implementations/rust): same rules, same results.

## Introduction

One letter (S or T for citizens/permanent residents born before/after 2000; F or G for long-term foreign residents; M for newer FIN series), seven digits, and a trailing check letter. The check letter is computed by multiplying the seven digits by fixed weights (2,7,6,5,4,3,2), summing the products (adding 4 for a G/T prefix or 3 for an M prefix), taking the sum Modulus 11, and mapping (10 - remainder) through a lookup table to a letter.

**Where to find it:** Printed on the pink (citizen), blue (permanent resident), or FIN-series NRIC/employment/work-pass card, and required to enrol in Singapore's MediSave/MediShield Life national health schemes.

| | |
|---|---|
| Country | Singapore, ISO 3166 code `SG` |
| Identifier | National Registration Identity Card Number (NRIC) / Foreign Identification Number (FIN) |
| Native name | National Registration Identity Card Number (NRIC) / Foreign Identification Number (FIN) |
| Check digit | yes, verified by this package |

People mistype identifiers. A check digit, where the scheme has one, catches most single-digit
mistakes and swapped neighbours; format and date rules catch much of the rest. Validating at
the point of entry turns a silent data-quality problem into an immediate, specific message.

Validation is not verification. A valid value is well formed; only the issuing authority can say
whether it was issued, and to whom.

## Installation

```sh
go get github.com/publicprojects-io/singapore-national-registration-identity-card/implementations/go
```

The module needs Go 1.22 or later. Import it as `singapore_national_registration_identity_card "github.com/publicprojects-io/singapore-national-registration-identity-card/implementations/go"`.

## Quick start

```go
// A well-formed value passes.
singapore_national_registration_identity_card.Validate("S1234567D") // nil
singapore_national_registration_identity_card.IsValid("S1234567D") // true

// A malformed value fails with the rule it broke.
errors.Is(singapore_national_registration_identity_card.Validate("§1234567D"), singapore_national_registration_identity_card.Characters) // true
```

## Tutorial

### 1. Validate what the user typed

```go
package main

import (
	"fmt"

	singapore_national_registration_identity_card "github.com/publicprojects-io/singapore-national-registration-identity-card/implementations/go"
)

func main() {
	typed := "S1234567D"
	if err := singapore_national_registration_identity_card.Validate(typed); err == nil {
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

	singapore_national_registration_identity_card "github.com/publicprojects-io/singapore-national-registration-identity-card/implementations/go"
)

func main() {
	message := func(err error) string {
		switch {
		case errors.Is(err, singapore_national_registration_identity_card.Characters):
			return "This number contains characters that are not allowed."
		case errors.Is(err, singapore_national_registration_identity_card.Length):
			return "This number has the wrong number of characters."
		case errors.Is(err, singapore_national_registration_identity_card.Checksum):
			return "This number looks mistyped: its check digit does not match."
		case errors.Is(err, singapore_national_registration_identity_card.Date):
			return "The date of birth in this number is not a real date."
		case errors.Is(err, singapore_national_registration_identity_card.Structure):
			return "This number does not follow the issuing rules."
		}
		return "This number is not valid."
	}

	fmt.Println(message(singapore_national_registration_identity_card.Validate("§1234567D")))
	// Output:
	// This number contains characters that are not allowed.
}
```

### 3. Keep the validated value

```go
package main

import (
	"fmt"

	singapore_national_registration_identity_card "github.com/publicprojects-io/singapore-national-registration-identity-card/implementations/go"
)

func main() {
	id, err := singapore_national_registration_identity_card.Parse("S1234567D")
	if err != nil {
		panic(err)
	}
	fmt.Println(id)
	fmt.Printf("stored %d characters\n", len(id.String()))
	// Output:
	// S1234567D
	// stored 9 characters
}
```

### 4. Normalize before storing

```go
package main

import (
	"fmt"

	singapore_national_registration_identity_card "github.com/publicprojects-io/singapore-national-registration-identity-card/implementations/go"
)

func main() {
	fmt.Println(singapore_national_registration_identity_card.Compact("S1234567D"))
	// Output:
	// S1234567D
}
```

### 5. Check many values at once

```go
package main

import (
	"fmt"

	singapore_national_registration_identity_card "github.com/publicprojects-io/singapore-national-registration-identity-card/implementations/go"
)

func main() {
	inputs := []string{"S1234567D", "§1234567D", ""}
	var accepted []string
	problems := 0
	for _, value := range inputs {
		if singapore_national_registration_identity_card.IsValid(value) {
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

	singapore_national_registration_identity_card "github.com/publicprojects-io/singapore-national-registration-identity-card/implementations/go"
)

func main() {
	_, err := singapore_national_registration_identity_card.Parse("§1234567D")
	var kind singapore_national_registration_identity_card.ErrorKind
	fmt.Println(errors.As(err, &kind), kind == singapore_national_registration_identity_card.Characters)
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
| `S1234567D` | `nil` |
| `T1234567J` | `nil` |
| `F1234567N` | `nil` |
| `G1234567X` | `nil` |
| `S1234567` | `singapore_national_registration_identity_card.Length` |
| `01234567D` | `singapore_national_registration_identity_card.Structure` |
| `F1234567D` | `singapore_national_registration_identity_card.Checksum` |
| `§1234567D` | `singapore_national_registration_identity_card.Characters` |

## Format

One letter (S or T for citizens/permanent residents; F or G for long-term foreign residents; M for newer FIN series), seven digits, and a trailing check letter. The check letter is computed by multiplying the seven digits by fixed weights (2,7,6,5,4,3,2), summing the products (adding 4 for a G/T prefix or 3 for an M prefix), taking the sum Modulus 11, and mapping (10 - remainder) through a lookup table to a letter.

## Validation rules

A prefix letter (S or T for citizens and permanent residents, F or G for foreigners), seven digits and a check letter: the weights 2 7 6 5 4 3 2 (plus 4 for T and G) modulo 11, looked up in JZIHGFEDCBA (S, T) or XWUTRQPNMLK (F, G).

The rules run in order, and the first one broken is reported:

| Kind | Meaning for this identifier | Example input |
|---|---|---|
| `Characters` | a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol | `§1234567D` |
| `Length` | too few or too many characters once separators are removed | `S1234567` |
| `Structure` | a rule of the scheme is broken, such as an unassigned prefix, a reserved block, a region code that does not exist, or a serial that is never issued | `01234567D` |
| `Checksum` | the check digit or check letter does not match the rest of the number, which usually means a typing mistake | `F1234567D` |

Nothing is repaired: a value is never trimmed, padded, re-cased or guessed. A value that breaks a
rule is reported, so the person who typed it can correct it.

## API

| Item | Purpose |
|---|---|
| `Validate(value string) error` | Check a value; on failure, return the `ErrorKind` of the rule it broke. |
| `IsValid(value string) bool` | Check a value when only yes or no matters. |
| `Compact(value string) string` | The normalized form that is validated and stored. |
| `SingaporeNationalRegistrationIdentityCard` | A validated value: `Parse` (returns an error), `String`, `MarshalText`, `UnmarshalText`; comparable with `==`. |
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
- **Same as Rust.** Results match the Rust crate `singapore-national-registration-identity-card` for every input.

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

- [National Registration Identity Card](https://en.wikipedia.org/wiki/National_Registration_Identity_Card)
- [Specification](spec/index.md)
- Lily Design System `singapore-national-registration-identity-card-input` and `singapore-national-registration-identity-card-view` components, whose documented format
  and validator this package follows.

## License

MIT, Apache-2.0, BSD-3-Clause, GPL-2.0-only, GPL-3.0-only, OGL-UK-3.0, CC-BY-SA-4.0; see [LICENSE.md](LICENSE.md).
