# bharat-permanent-account-number-with-go

Validate the **Permanent Account Number (PAN)** of **India** — Permanent Account Number (PAN) (भारत (Bhārat)) — in Go.

- No runtime dependencies.
- One function to check a value, one type to carry a checked value.
- Every error names the rule that failed.
- Rules and worked examples are written down in a [specification](spec/index.md).
- The Go twin of the Rust crate [`bharat-permanent-account-number`](https://github.com/publicprojects-io/bharat-permanent-account-number/tree/main/implementations/rust): same rules, same results.

## Introduction

Ten characters, AAAAA9999A, issued by the Income Tax Department: a three-letter series, a letter for the holder's status (P for an individual), the first letter of the surname or name, a four-digit serial from 0001 to 9999 and a check letter whose algorithm is not published.

**Where to find it:** Printed on the PAN card and e-PAN, and on tax returns, Form 16 and TDS certificates, bank account opening forms and invoices.

| | |
|---|---|
| Country | India (भारत (Bhārat)), ISO 3166 code `IN` |
| Identifier | Permanent Account Number (PAN) |
| Native name | Permanent Account Number (PAN) |
| Check digit | none published; format rules only |

People mistype identifiers. A check digit, where the scheme has one, catches most single-digit
mistakes and swapped neighbours; format and date rules catch much of the rest. Validating at
the point of entry turns a silent data-quality problem into an immediate, specific message.

Validation is not verification. A valid value is well formed; only the issuing authority can say
whether it was issued, and to whom.

## Installation

```sh
go get github.com/publicprojects-io/bharat-permanent-account-number/implementations/go
```

The module needs Go 1.22 or later. Import it as `bharat_permanent_account_number "github.com/publicprojects-io/bharat-permanent-account-number/implementations/go"`.

## Quick start

```go
// A well-formed value passes.
bharat_permanent_account_number.Validate("ABCPE1234F") // nil
bharat_permanent_account_number.IsValid("ABCPE1234F") // true

// A malformed value fails with the rule it broke.
errors.Is(bharat_permanent_account_number.Validate("§BCPE1234F"), bharat_permanent_account_number.Characters) // true
```

## Tutorial

### 1. Validate what the user typed

```go
package main

import (
	"fmt"

	bharat_permanent_account_number "github.com/publicprojects-io/bharat-permanent-account-number/implementations/go"
)

func main() {
	typed := "ABCPE1234F"
	if err := bharat_permanent_account_number.Validate(typed); err == nil {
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

	bharat_permanent_account_number "github.com/publicprojects-io/bharat-permanent-account-number/implementations/go"
)

func main() {
	message := func(err error) string {
		switch {
		case errors.Is(err, bharat_permanent_account_number.Characters):
			return "This number contains characters that are not allowed."
		case errors.Is(err, bharat_permanent_account_number.Length):
			return "This number has the wrong number of characters."
		case errors.Is(err, bharat_permanent_account_number.Checksum):
			return "This number looks mistyped: its check digit does not match."
		case errors.Is(err, bharat_permanent_account_number.Date):
			return "The date of birth in this number is not a real date."
		case errors.Is(err, bharat_permanent_account_number.Structure):
			return "This number does not follow the issuing rules."
		}
		return "This number is not valid."
	}

	fmt.Println(message(bharat_permanent_account_number.Validate("§BCPE1234F")))
	// Output:
	// This number contains characters that are not allowed.
}
```

### 3. Keep the validated value

```go
package main

import (
	"fmt"

	bharat_permanent_account_number "github.com/publicprojects-io/bharat-permanent-account-number/implementations/go"
)

func main() {
	id, err := bharat_permanent_account_number.Parse("ABCPE1234F")
	if err != nil {
		panic(err)
	}
	fmt.Println(id)
	fmt.Printf("stored %d characters\n", len(id.String()))
	// Output:
	// ABCPE1234F
	// stored 10 characters
}
```

### 4. Normalize before storing

```go
package main

import (
	"fmt"

	bharat_permanent_account_number "github.com/publicprojects-io/bharat-permanent-account-number/implementations/go"
)

func main() {
	fmt.Println(bharat_permanent_account_number.Compact("ABCPE1234F"))
	// Output:
	// ABCPE1234F
}
```

### 5. Check many values at once

```go
package main

import (
	"fmt"

	bharat_permanent_account_number "github.com/publicprojects-io/bharat-permanent-account-number/implementations/go"
)

func main() {
	inputs := []string{"ABCPE1234F", "§BCPE1234F", ""}
	var accepted []string
	problems := 0
	for _, value := range inputs {
		if bharat_permanent_account_number.IsValid(value) {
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

	bharat_permanent_account_number "github.com/publicprojects-io/bharat-permanent-account-number/implementations/go"
)

func main() {
	_, err := bharat_permanent_account_number.Parse("§BCPE1234F")
	var kind bharat_permanent_account_number.ErrorKind
	fmt.Println(errors.As(err, &kind), kind == bharat_permanent_account_number.Characters)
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
| `ABCPE1234F` | `nil` |
| `ABCPE1234` | `bharat_permanent_account_number.Length` |
| `ABCPE12345` | `bharat_permanent_account_number.Structure` |
| `ABCXE1234F` | `bharat_permanent_account_number.Structure` |
| `ABCPE0000F` | `bharat_permanent_account_number.Structure` |
| `ABCCE1234F` | `nil` |
| `§BCPE1234F` | `bharat_permanent_account_number.Characters` |

## Format

Ten characters, AAAAA9999A, issued by the Income Tax Department: a three-letter series, a letter for the holder's status (P for an individual), the first letter of the surname or name, a four-digit serial from 0001 to 9999 and a check letter whose algorithm is not published.

## Validation rules

Ten characters, AAAAA9999A: a three-letter series, a letter for the holder's status (P individual, C company, H Hindu undivided family, F firm, A association of persons, T trust, B body of individuals, L local authority, J artificial juridical person, G government), the first letter of the surname or name, a serial from 0001 to 9999 and a check letter whose algorithm is not published.

The rules run in order, and the first one broken is reported:

| Kind | Meaning for this identifier | Example input |
|---|---|---|
| `Characters` | a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol | `§BCPE1234F` |
| `Length` | too few or too many characters once separators are removed | `ABCPE1234` |
| `Structure` | a rule of the scheme is broken, such as an unassigned prefix, a reserved block, a region code that does not exist, or a serial that is never issued | `ABCPE12345` |

Nothing is repaired: a value is never trimmed, padded, re-cased or guessed. A value that breaks a
rule is reported, so the person who typed it can correct it.

## API

| Item | Purpose |
|---|---|
| `Validate(value string) error` | Check a value; on failure, return the `ErrorKind` of the rule it broke. |
| `IsValid(value string) bool` | Check a value when only yes or no matters. |
| `Compact(value string) string` | The normalized form that is validated and stored. |
| `BharatPermanentAccountNumber` | A validated value: `Parse` (returns an error), `String`, `MarshalText`, `UnmarshalText`; comparable with `==`. |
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
- **Same as Rust.** Results match the Rust crate `bharat-permanent-account-number` for every input.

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

- [Permanent account number](https://en.wikipedia.org/wiki/Permanent_account_number)
- [Specification](spec/index.md)
- Lily Design System `bharat-permanent-account-number-input` and `bharat-permanent-account-number-view` components, whose documented format
  and validator this package follows.

## License

MIT, Apache-2.0, BSD-3-Clause, GPL-2.0-only, GPL-3.0-only, OGL-UK-3.0, CC-BY-SA-4.0; see [LICENSE.md](LICENSE.md).
