# united-kingdom-national-insurance-number-with-go

Validate the **National Insurance Number (NINO)** of **United Kingdom** in Go.

- No runtime dependencies.
- One function to check a value, one type to carry a checked value.
- Every error names the rule that failed.
- Rules and worked examples are written down in a [specification](spec/index.md).
- The Go twin of the Rust crate [`united-kingdom-national-insurance-number`](https://github.com/publicprojects-io/united-kingdom-national-insurance-number/tree/main/implementations/rust): same rules, same results.

## Introduction

Two prefix letters, six digits, and one suffix letter (always A, B, C, or D). Example: AB123456A. The letters D, F, I, Q, U, and V are not used as either of the first two letters of the prefix; O is not used as the second letter. Administrative prefixes used internally by HMRC and DWP (OO, CR, FY, MW, NC, PP, PZ, TN) are not valid NINOs.

**Where to find it:** Plastic National Insurance card (legacy), letters from HMRC or DWP, payslips, form P60, tax returns, and the HMRC personal tax account.

| | |
|---|---|
| Country | United Kingdom, ISO 3166 code `GB` |
| Identifier | National Insurance Number (NINO) |
| Native name | National Insurance Number (NINO) |
| Check digit | none published; format rules only |

People mistype identifiers. A check digit, where the scheme has one, catches most single-digit
mistakes and swapped neighbours; format and date rules catch much of the rest. Validating at
the point of entry turns a silent data-quality problem into an immediate, specific message.

Validation is not verification. A valid value is well formed; only the issuing authority can say
whether it was issued, and to whom.

## Installation

```sh
go get github.com/publicprojects-io/united-kingdom-national-insurance-number/implementations/go
```

The module needs Go 1.22 or later. Import it as `united_kingdom_national_insurance_number "github.com/publicprojects-io/united-kingdom-national-insurance-number/implementations/go"`.

## Quick start

```go
// A well-formed value passes.
united_kingdom_national_insurance_number.Validate("AB 12 34 56 C") // nil
united_kingdom_national_insurance_number.IsValid("AB 12 34 56 C") // true

// A malformed value fails with the rule it broke.
errors.Is(united_kingdom_national_insurance_number.Validate("§B 12 34 56 C"), united_kingdom_national_insurance_number.Characters) // true
```

## Tutorial

### 1. Validate what the user typed

```go
package main

import (
	"fmt"

	united_kingdom_national_insurance_number "github.com/publicprojects-io/united-kingdom-national-insurance-number/implementations/go"
)

func main() {
	typed := "AB 12 34 56 C"
	if err := united_kingdom_national_insurance_number.Validate(typed); err == nil {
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

	united_kingdom_national_insurance_number "github.com/publicprojects-io/united-kingdom-national-insurance-number/implementations/go"
)

func main() {
	message := func(err error) string {
		switch {
		case errors.Is(err, united_kingdom_national_insurance_number.Characters):
			return "This number contains characters that are not allowed."
		case errors.Is(err, united_kingdom_national_insurance_number.Length):
			return "This number has the wrong number of characters."
		case errors.Is(err, united_kingdom_national_insurance_number.Checksum):
			return "This number looks mistyped: its check digit does not match."
		case errors.Is(err, united_kingdom_national_insurance_number.Date):
			return "The date of birth in this number is not a real date."
		case errors.Is(err, united_kingdom_national_insurance_number.Structure):
			return "This number does not follow the issuing rules."
		}
		return "This number is not valid."
	}

	fmt.Println(message(united_kingdom_national_insurance_number.Validate("§B 12 34 56 C")))
	// Output:
	// This number contains characters that are not allowed.
}
```

### 3. Keep the validated value

```go
package main

import (
	"fmt"

	united_kingdom_national_insurance_number "github.com/publicprojects-io/united-kingdom-national-insurance-number/implementations/go"
)

func main() {
	id, err := united_kingdom_national_insurance_number.Parse("AB 12 34 56 C")
	if err != nil {
		panic(err)
	}
	fmt.Println(id)
	fmt.Printf("stored %d characters\n", len(id.String()))
	// Output:
	// AB123456C
	// stored 9 characters
}
```

### 4. Normalize before storing

```go
package main

import (
	"fmt"

	united_kingdom_national_insurance_number "github.com/publicprojects-io/united-kingdom-national-insurance-number/implementations/go"
)

func main() {
	fmt.Println(united_kingdom_national_insurance_number.Compact("AB 12 34 56 C"))
	// Output:
	// AB123456C
}
```

### 5. Check many values at once

```go
package main

import (
	"fmt"

	united_kingdom_national_insurance_number "github.com/publicprojects-io/united-kingdom-national-insurance-number/implementations/go"
)

func main() {
	inputs := []string{"AB 12 34 56 C", "§B 12 34 56 C", ""}
	var accepted []string
	problems := 0
	for _, value := range inputs {
		if united_kingdom_national_insurance_number.IsValid(value) {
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

	united_kingdom_national_insurance_number "github.com/publicprojects-io/united-kingdom-national-insurance-number/implementations/go"
)

func main() {
	_, err := united_kingdom_national_insurance_number.Parse("§B 12 34 56 C")
	var kind united_kingdom_national_insurance_number.ErrorKind
	fmt.Println(errors.As(err, &kind), kind == united_kingdom_national_insurance_number.Characters)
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
| `AB 12 34 56 C` | `nil` |
| `JG103759A` | `nil` |
| `DA123456C` | `united_kingdom_national_insurance_number.Structure` |
| `AO123456C` | `united_kingdom_national_insurance_number.Structure` |
| `BG123456C` | `united_kingdom_national_insurance_number.Structure` |
| `ZZ123456C` | `united_kingdom_national_insurance_number.Structure` |
| `AB123456E` | `united_kingdom_national_insurance_number.Structure` |
| `AB12345C` | `united_kingdom_national_insurance_number.Length` |
| `AB123456A` | `nil` |
| `§B 12 34 56 C` | `united_kingdom_national_insurance_number.Characters` |

## Format

two prefix letters, six digits, and a suffix letter (A, B, C, or D) — e.g. AB123456A; the letters D, F, I, Q, U, V and the prefix-2 letter O are excluded.

## Validation rules

Two letters, six digits and a suffix letter A to D, in upper case. It has no check digit; the rules are the prefix letters (neither D, F, I, Q, U or V; the second also not O) and the prefixes BG, GB, KN, NK, NT, TN and ZZ, which are never issued.

The rules run in order, and the first one broken is reported:

| Kind | Meaning for this identifier | Example input |
|---|---|---|
| `Characters` | a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol | `§B 12 34 56 C` |
| `Length` | too few or too many characters once separators are removed | `AB12345C` |
| `Structure` | a rule of the scheme is broken, such as an unassigned prefix, a reserved block, a region code that does not exist, or a serial that is never issued | `DA123456C` |

Nothing is repaired: a value is never trimmed, padded, re-cased or guessed. A value that breaks a
rule is reported, so the person who typed it can correct it.

## API

| Item | Purpose |
|---|---|
| `Validate(value string) error` | Check a value; on failure, return the `ErrorKind` of the rule it broke. |
| `IsValid(value string) bool` | Check a value when only yes or no matters. |
| `Compact(value string) string` | The normalized form that is validated and stored. |
| `UnitedKingdomNationalInsuranceNumber` | A validated value: `Parse` (returns an error), `String`, `MarshalText`, `UnmarshalText`; comparable with `==`. |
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
- **Same as Rust.** Results match the Rust crate `united-kingdom-national-insurance-number` for every input.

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

- [National Insurance number](https://en.wikipedia.org/wiki/National_Insurance_number)
- [Specification](spec/index.md)
- Lily Design System `united-kingdom-national-insurance-number-input` and `united-kingdom-national-insurance-number-view` components, whose documented format
  and validator this package follows.

## License

MIT, Apache-2.0, BSD-3-Clause, GPL-2.0-only, GPL-3.0-only, OGL-UK-3.0, CC-BY-SA-4.0; see [LICENSE.md](LICENSE.md).
