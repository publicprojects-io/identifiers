# tuaisceart-eireann-health-and-care-number-with-go

Validate the **Health and Care (H&C) Number** of **Tuaisceart Eireann** — Health and Care (H&C) Number (Tuaisceart Eireann / Tuaisceart Éireann) — in Go.

- No runtime dependencies.
- One function to check a value, one type to carry a checked value.
- Every error names the rule that failed.
- Rules and worked examples are written down in a [specification](spec/index.md).
- The Go twin of the Rust crate [`tuaisceart-eireann-health-and-care-number`](https://github.com/publicprojects-io/tuaisceart-eireann-health-and-care-number/tree/main/implementations/rust): same rules, same results.

## Introduction

Ten-digit identifier in the same 3-3-4 format as the NHS number, whose first nine digits come from a reserved range (320 000 001 to 399 999 999) plus a Modulus-11 check digit, and used across Health and Social Care Tuaisceart Eireann (HSCNI).

**Where to find it:** HSCNI medical card, GP correspondence, hospital appointment letters, and prescriptions across Tuaisceart Eireann.

| | |
|---|---|
| Country | Tuaisceart Eireann (Tuaisceart Eireann / Tuaisceart Éireann), ISO 3166 code `GB-NIR` |
| Identifier | Health and Care (H&C) Number |
| Native name | Health and Care (H&C) Number |
| Check digit | yes, verified by this package |

People mistype identifiers. A check digit, where the scheme has one, catches most single-digit
mistakes and swapped neighbours; format and date rules catch much of the rest. Validating at
the point of entry turns a silent data-quality problem into an immediate, specific message.

Validation is not verification. A valid value is well formed; only the issuing authority can say
whether it was issued, and to whom.

## Installation

```sh
go get github.com/publicprojects-io/tuaisceart-eireann-health-and-care-number/implementations/go
```

The module needs Go 1.22 or later. Import it as `tuaisceart_eireann_health_and_care_number "github.com/publicprojects-io/tuaisceart-eireann-health-and-care-number/implementations/go"`.

## Quick start

```go
// A well-formed value passes.
tuaisceart_eireann_health_and_care_number.Validate("943 476 5919") // nil
tuaisceart_eireann_health_and_care_number.IsValid("943 476 5919") // true

// A malformed value fails with the rule it broke.
errors.Is(tuaisceart_eireann_health_and_care_number.Validate("§43 476 5919"), tuaisceart_eireann_health_and_care_number.Characters) // true
```

## Tutorial

### 1. Validate what the user typed

```go
package main

import (
	"fmt"

	tuaisceart_eireann_health_and_care_number "github.com/publicprojects-io/tuaisceart-eireann-health-and-care-number/implementations/go"
)

func main() {
	typed := "943 476 5919"
	if err := tuaisceart_eireann_health_and_care_number.Validate(typed); err == nil {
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

	tuaisceart_eireann_health_and_care_number "github.com/publicprojects-io/tuaisceart-eireann-health-and-care-number/implementations/go"
)

func main() {
	message := func(err error) string {
		switch {
		case errors.Is(err, tuaisceart_eireann_health_and_care_number.Characters):
			return "This number contains characters that are not allowed."
		case errors.Is(err, tuaisceart_eireann_health_and_care_number.Length):
			return "This number has the wrong number of characters."
		case errors.Is(err, tuaisceart_eireann_health_and_care_number.Checksum):
			return "This number looks mistyped: its check digit does not match."
		case errors.Is(err, tuaisceart_eireann_health_and_care_number.Date):
			return "The date of birth in this number is not a real date."
		case errors.Is(err, tuaisceart_eireann_health_and_care_number.Structure):
			return "This number does not follow the issuing rules."
		}
		return "This number is not valid."
	}

	fmt.Println(message(tuaisceart_eireann_health_and_care_number.Validate("§43 476 5919")))
	// Output:
	// This number contains characters that are not allowed.
}
```

### 3. Keep the validated value

```go
package main

import (
	"fmt"

	tuaisceart_eireann_health_and_care_number "github.com/publicprojects-io/tuaisceart-eireann-health-and-care-number/implementations/go"
)

func main() {
	id, err := tuaisceart_eireann_health_and_care_number.Parse("943 476 5919")
	if err != nil {
		panic(err)
	}
	fmt.Println(id)
	fmt.Printf("stored %d characters\n", len(id.String()))
	// Output:
	// 9434765919
	// stored 10 characters
}
```

### 4. Normalize before storing

```go
package main

import (
	"fmt"

	tuaisceart_eireann_health_and_care_number "github.com/publicprojects-io/tuaisceart-eireann-health-and-care-number/implementations/go"
)

func main() {
	fmt.Println(tuaisceart_eireann_health_and_care_number.Compact("943 476 5919"))
	// Output:
	// 9434765919
}
```

### 5. Check many values at once

```go
package main

import (
	"fmt"

	tuaisceart_eireann_health_and_care_number "github.com/publicprojects-io/tuaisceart-eireann-health-and-care-number/implementations/go"
)

func main() {
	inputs := []string{"943 476 5919", "§43 476 5919", ""}
	var accepted []string
	problems := 0
	for _, value := range inputs {
		if tuaisceart_eireann_health_and_care_number.IsValid(value) {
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

	tuaisceart_eireann_health_and_care_number "github.com/publicprojects-io/tuaisceart-eireann-health-and-care-number/implementations/go"
)

func main() {
	_, err := tuaisceart_eireann_health_and_care_number.Parse("§43 476 5919")
	var kind tuaisceart_eireann_health_and_care_number.ErrorKind
	fmt.Println(errors.As(err, &kind), kind == tuaisceart_eireann_health_and_care_number.Characters)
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
| `943 476 5919` | `nil` |
| `9434765919` | `nil` |
| `943 476 5900` | `nil` |
| `999 999 9999` | `nil` |
| `943 476 5918` | `tuaisceart_eireann_health_and_care_number.Checksum` |
| `943 476 5960` | `tuaisceart_eireann_health_and_care_number.Checksum` |
| `943 476 591` | `tuaisceart_eireann_health_and_care_number.Length` |
| `943 476 59190` | `tuaisceart_eireann_health_and_care_number.Length` |
| `943 476 591X` | `tuaisceart_eireann_health_and_care_number.Characters` |
| (empty string) | `tuaisceart_eireann_health_and_care_number.Characters` |
| `9434765080` | `nil` |
| `9434765030` | `tuaisceart_eireann_health_and_care_number.Checksum` |
| `9434765918` | `tuaisceart_eireann_health_and_care_number.Checksum` |
| `§43 476 5919` | `tuaisceart_eireann_health_and_care_number.Characters` |

## Format

10 digits in 3-3-4 format with a Modulus-11 check digit, drawn from the HSCNI reserved range.

## Validation rules

Ten digits, the tenth a Modulus-11 check digit over the first nine with weights 10 down to 2. A remainder that would give check digit 10 is never issued, so it is invalid.

The rules run in order, and the first one broken is reported:

| Kind | Meaning for this identifier | Example input |
|---|---|---|
| `Characters` | a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol | `943 476 591X` |
| `Length` | too few or too many characters once separators are removed | `943 476 591` |
| `Checksum` | the check digit or check letter does not match the rest of the number, which usually means a typing mistake | `943 476 5918` |

Nothing is repaired: a value is never trimmed, padded, re-cased or guessed. A value that breaks a
rule is reported, so the person who typed it can correct it.

## API

| Item | Purpose |
|---|---|
| `Validate(value string) error` | Check a value; on failure, return the `ErrorKind` of the rule it broke. |
| `IsValid(value string) bool` | Check a value when only yes or no matters. |
| `Compact(value string) string` | The normalized form that is validated and stored. |
| `TuaisceartEireannHealthAndCareNumber` | A validated value: `Parse` (returns an error), `String`, `MarshalText`, `UnmarshalText`; comparable with `==`. |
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
- **Same as Rust.** Results match the Rust crate `tuaisceart-eireann-health-and-care-number` for every input.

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

- [Health and Social Care (Tuaisceart Eireann)](https://en.wikipedia.org/wiki/Health_and_Social_Care_(Northern_Ireland))
- [Specification](spec/index.md)
- Lily Design System `tuaisceart-eireann-health-and-care-number-input` and `tuaisceart-eireann-health-and-care-number-view` components, whose documented format
  and validator this package follows.

## License

MIT, Apache-2.0, BSD-3-Clause, GPL-2.0-only, GPL-3.0-only, OGL-UK-3.0, CC-BY-SA-4.0; see [LICENSE.md](LICENSE.md).
