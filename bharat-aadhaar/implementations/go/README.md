# bharat-aadhaar-with-go

Validate the **Aadhaar** of **India** — आधार (Aadhaar) (भारत (Bhārat)) — in Go.

- No runtime dependencies.
- One function to check a value, one type to carry a checked value.
- Every error names the rule that failed.
- Rules and worked examples are written down in a [specification](spec/index.md).
- The Go twin of the Rust crate [`bharat-aadhaar`](https://github.com/publicprojects-io/bharat-aadhaar/tree/main/implementations/rust): same rules, same results.

## Introduction

Twelve digits, the first of which is never 0 or 1. The twelfth digit is a check digit computed with the Verhoeff algorithm, a checksum that (unlike a simple weighted sum) detects every single-digit error and every adjacent-digit transposition. Issued by the Unique Identification Authority of India (UIDAI); increasingly required to enrol in government health schemes such as Ayushman Bharat.

**Where to find it:** Printed on the Aadhaar letter/card issued by UIDAI, and retrievable through the mAadhaar app and UIDAI's online portal.

| | |
|---|---|
| Country | India (भारत (Bhārat)), ISO 3166 code `IN` |
| Identifier | Aadhaar |
| Native name | आधार (Aadhaar) |
| Check digit | yes, verified by this package |

People mistype identifiers. A check digit, where the scheme has one, catches most single-digit
mistakes and swapped neighbours; format and date rules catch much of the rest. Validating at
the point of entry turns a silent data-quality problem into an immediate, specific message.

Validation is not verification. A valid value is well formed; only the issuing authority can say
whether it was issued, and to whom.

## Installation

```sh
go get github.com/publicprojects-io/bharat-aadhaar/implementations/go
```

The module needs Go 1.22 or later. Import it as `bharat_aadhaar "github.com/publicprojects-io/bharat-aadhaar/implementations/go"`.

## Quick start

```go
// A well-formed value passes.
bharat_aadhaar.Validate("2341 2341 2346") // nil
bharat_aadhaar.IsValid("2341 2341 2346") // true

// A malformed value fails with the rule it broke.
errors.Is(bharat_aadhaar.Validate("§341 2341 2346"), bharat_aadhaar.Characters) // true
```

## Tutorial

### 1. Validate what the user typed

```go
package main

import (
	"fmt"

	bharat_aadhaar "github.com/publicprojects-io/bharat-aadhaar/implementations/go"
)

func main() {
	typed := "2341 2341 2346"
	if err := bharat_aadhaar.Validate(typed); err == nil {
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

	bharat_aadhaar "github.com/publicprojects-io/bharat-aadhaar/implementations/go"
)

func main() {
	message := func(err error) string {
		switch {
		case errors.Is(err, bharat_aadhaar.Characters):
			return "This number contains characters that are not allowed."
		case errors.Is(err, bharat_aadhaar.Length):
			return "This number has the wrong number of characters."
		case errors.Is(err, bharat_aadhaar.Checksum):
			return "This number looks mistyped: its check digit does not match."
		case errors.Is(err, bharat_aadhaar.Date):
			return "The date of birth in this number is not a real date."
		case errors.Is(err, bharat_aadhaar.Structure):
			return "This number does not follow the issuing rules."
		}
		return "This number is not valid."
	}

	fmt.Println(message(bharat_aadhaar.Validate("§341 2341 2346")))
	// Output:
	// This number contains characters that are not allowed.
}
```

### 3. Keep the validated value

```go
package main

import (
	"fmt"

	bharat_aadhaar "github.com/publicprojects-io/bharat-aadhaar/implementations/go"
)

func main() {
	id, err := bharat_aadhaar.Parse("2341 2341 2346")
	if err != nil {
		panic(err)
	}
	fmt.Println(id)
	fmt.Printf("stored %d characters\n", len(id.String()))
	// Output:
	// 234123412346
	// stored 12 characters
}
```

### 4. Normalize before storing

```go
package main

import (
	"fmt"

	bharat_aadhaar "github.com/publicprojects-io/bharat-aadhaar/implementations/go"
)

func main() {
	fmt.Println(bharat_aadhaar.Compact("2341 2341 2346"))
	// Output:
	// 234123412346
}
```

### 5. Check many values at once

```go
package main

import (
	"fmt"

	bharat_aadhaar "github.com/publicprojects-io/bharat-aadhaar/implementations/go"
)

func main() {
	inputs := []string{"2341 2341 2346", "§341 2341 2346", ""}
	var accepted []string
	problems := 0
	for _, value := range inputs {
		if bharat_aadhaar.IsValid(value) {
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

	bharat_aadhaar "github.com/publicprojects-io/bharat-aadhaar/implementations/go"
)

func main() {
	_, err := bharat_aadhaar.Parse("§341 2341 2346")
	var kind bharat_aadhaar.ErrorKind
	fmt.Println(errors.As(err, &kind), kind == bharat_aadhaar.Characters)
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
| `2341 2341 2346` | `nil` |
| `2345678901` | `bharat_aadhaar.Length` |
| `23456789012x` | `bharat_aadhaar.Characters` |
| `1341 2341 2346` | `bharat_aadhaar.Structure` |
| `2341 2341 2345` | `bharat_aadhaar.Checksum` |
| `§341 2341 2346` | `bharat_aadhaar.Characters` |

## Format

Twelve digits, the first of which is never 0 or 1. The twelfth digit is a check digit computed with the Verhoeff algorithm, a checksum that detects every single-digit error and every adjacent-digit transposition. Issued by the Unique Identification Authority of India (UIDAI).

## Validation rules

Twelve digits, the first 2 to 9, the last a Verhoeff check digit.

The rules run in order, and the first one broken is reported:

| Kind | Meaning for this identifier | Example input |
|---|---|---|
| `Characters` | a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol | `23456789012x` |
| `Length` | too few or too many characters once separators are removed | `2345678901` |
| `Structure` | a rule of the scheme is broken, such as an unassigned prefix, a reserved block, a region code that does not exist, or a serial that is never issued | `1341 2341 2346` |
| `Checksum` | the check digit or check letter does not match the rest of the number, which usually means a typing mistake | `2341 2341 2345` |

Nothing is repaired: a value is never trimmed, padded, re-cased or guessed. A value that breaks a
rule is reported, so the person who typed it can correct it.

## API

| Item | Purpose |
|---|---|
| `Validate(value string) error` | Check a value; on failure, return the `ErrorKind` of the rule it broke. |
| `IsValid(value string) bool` | Check a value when only yes or no matters. |
| `Compact(value string) string` | The normalized form that is validated and stored. |
| `BharatAadhaar` | A validated value: `Parse` (returns an error), `String`, `MarshalText`, `UnmarshalText`; comparable with `==`. |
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
- **Same as Rust.** Results match the Rust crate `bharat-aadhaar` for every input.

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

- [Aadhaar](https://en.wikipedia.org/wiki/Aadhaar)
- [Specification](spec/index.md)
- Lily Design System `bharat-aadhaar-input` and `bharat-aadhaar-view` components, whose documented format
  and validator this package follows.

## License

MIT, Apache-2.0, BSD-3-Clause, GPL-2.0-only, GPL-3.0-only, OGL-UK-3.0, CC-BY-SA-4.0; see [LICENSE.md](LICENSE.md).
