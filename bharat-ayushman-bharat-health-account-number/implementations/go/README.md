# bharat-ayushman-bharat-health-account-number-with-go

Validate the **Ayushman Bharat Health Account (ABHA) Number** of **India** — आयुष्मान भारत स्वास्थ्य खाता संख्या (ABHA Number) (भारत (Bhārat)) — in Go.

- No runtime dependencies.
- One function to check a value, one type to carry a checked value.
- Every error names the rule that failed.
- Rules and worked examples are written down in a [specification](spec/index.md).
- The Go twin of the Rust crate [`bharat-ayushman-bharat-health-account-number`](https://github.com/publicprojects-io/bharat-ayushman-bharat-health-account-number/tree/main/implementations/rust): same rules, same results.

## Introduction

Fourteen digits, written NN-NNNN-NNNN-NNNN, issued by the National Health Authority under the Ayushman Bharat Digital Mission. No check-digit algorithm is published, so only the length and digits can be checked. Do not confuse it with the ABHA address, a handle such as name@abdm.

**Where to find it:** Shown on the ABHA card downloaded from the ABHA portal or app, and asked for at hospital and clinic registration.

| | |
|---|---|
| Country | India (भारत (Bhārat)), ISO 3166 code `IN` |
| Identifier | Ayushman Bharat Health Account (ABHA) Number |
| Native name | आयुष्मान भारत स्वास्थ्य खाता संख्या (ABHA Number) |
| Check digit | none published; format rules only |

People mistype identifiers. A check digit, where the scheme has one, catches most single-digit
mistakes and swapped neighbours; format and date rules catch much of the rest. Validating at
the point of entry turns a silent data-quality problem into an immediate, specific message.

Validation is not verification. A valid value is well formed; only the issuing authority can say
whether it was issued, and to whom.

## Installation

```sh
go get github.com/publicprojects-io/bharat-ayushman-bharat-health-account-number/implementations/go
```

The module needs Go 1.22 or later. Import it as `bharat_ayushman_bharat_health_account_number "github.com/publicprojects-io/bharat-ayushman-bharat-health-account-number/implementations/go"`.

## Quick start

```go
// A well-formed value passes.
bharat_ayushman_bharat_health_account_number.Validate("12-3456-7890-1234") // nil
bharat_ayushman_bharat_health_account_number.IsValid("12-3456-7890-1234") // true

// A malformed value fails with the rule it broke.
errors.Is(bharat_ayushman_bharat_health_account_number.Validate("§2-3456-7890-1234"), bharat_ayushman_bharat_health_account_number.Characters) // true
```

## Tutorial

### 1. Validate what the user typed

```go
package main

import (
	"fmt"

	bharat_ayushman_bharat_health_account_number "github.com/publicprojects-io/bharat-ayushman-bharat-health-account-number/implementations/go"
)

func main() {
	typed := "12-3456-7890-1234"
	if err := bharat_ayushman_bharat_health_account_number.Validate(typed); err == nil {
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

	bharat_ayushman_bharat_health_account_number "github.com/publicprojects-io/bharat-ayushman-bharat-health-account-number/implementations/go"
)

func main() {
	message := func(err error) string {
		switch {
		case errors.Is(err, bharat_ayushman_bharat_health_account_number.Characters):
			return "This number contains characters that are not allowed."
		case errors.Is(err, bharat_ayushman_bharat_health_account_number.Length):
			return "This number has the wrong number of characters."
		case errors.Is(err, bharat_ayushman_bharat_health_account_number.Checksum):
			return "This number looks mistyped: its check digit does not match."
		case errors.Is(err, bharat_ayushman_bharat_health_account_number.Date):
			return "The date of birth in this number is not a real date."
		case errors.Is(err, bharat_ayushman_bharat_health_account_number.Structure):
			return "This number does not follow the issuing rules."
		}
		return "This number is not valid."
	}

	fmt.Println(message(bharat_ayushman_bharat_health_account_number.Validate("§2-3456-7890-1234")))
	// Output:
	// This number contains characters that are not allowed.
}
```

### 3. Keep the validated value

```go
package main

import (
	"fmt"

	bharat_ayushman_bharat_health_account_number "github.com/publicprojects-io/bharat-ayushman-bharat-health-account-number/implementations/go"
)

func main() {
	id, err := bharat_ayushman_bharat_health_account_number.Parse("12-3456-7890-1234")
	if err != nil {
		panic(err)
	}
	fmt.Println(id)
	fmt.Printf("stored %d characters\n", len(id.String()))
	// Output:
	// 12345678901234
	// stored 14 characters
}
```

### 4. Normalize before storing

```go
package main

import (
	"fmt"

	bharat_ayushman_bharat_health_account_number "github.com/publicprojects-io/bharat-ayushman-bharat-health-account-number/implementations/go"
)

func main() {
	fmt.Println(bharat_ayushman_bharat_health_account_number.Compact("12-3456-7890-1234"))
	// Output:
	// 12345678901234
}
```

### 5. Check many values at once

```go
package main

import (
	"fmt"

	bharat_ayushman_bharat_health_account_number "github.com/publicprojects-io/bharat-ayushman-bharat-health-account-number/implementations/go"
)

func main() {
	inputs := []string{"12-3456-7890-1234", "§2-3456-7890-1234", ""}
	var accepted []string
	problems := 0
	for _, value := range inputs {
		if bharat_ayushman_bharat_health_account_number.IsValid(value) {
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

	bharat_ayushman_bharat_health_account_number "github.com/publicprojects-io/bharat-ayushman-bharat-health-account-number/implementations/go"
)

func main() {
	_, err := bharat_ayushman_bharat_health_account_number.Parse("§2-3456-7890-1234")
	var kind bharat_ayushman_bharat_health_account_number.ErrorKind
	fmt.Println(errors.As(err, &kind), kind == bharat_ayushman_bharat_health_account_number.Characters)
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
| `12-3456-7890-1234` | `nil` |
| `1234567890123` | `bharat_ayushman_bharat_health_account_number.Length` |
| `§2-3456-7890-1234` | `bharat_ayushman_bharat_health_account_number.Characters` |

## Format

Fourteen digits, written NN-NNNN-NNNN-NNNN, issued by the National Health Authority under the Ayushman Bharat Digital Mission. No check-digit algorithm is published, so only the length and digits can be checked. Do not confuse it with the ABHA address, a handle such as name@abdm.

## Validation rules

Fourteen digits, written NN-NNNN-NNNN-NNNN: the Ayushman Bharat Health Account (ABHA) number issued by the National Health Authority. No check-digit algorithm is published, so only the length and the digits are checked. Not the ABHA address (name@abdm).

The rules run in order, and the first one broken is reported:

| Kind | Meaning for this identifier | Example input |
|---|---|---|
| `Characters` | a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol | `§2-3456-7890-1234` |
| `Length` | too few or too many characters once separators are removed | `1234567890123` |

Nothing is repaired: a value is never trimmed, padded, re-cased or guessed. A value that breaks a
rule is reported, so the person who typed it can correct it.

## API

| Item | Purpose |
|---|---|
| `Validate(value string) error` | Check a value; on failure, return the `ErrorKind` of the rule it broke. |
| `IsValid(value string) bool` | Check a value when only yes or no matters. |
| `Compact(value string) string` | The normalized form that is validated and stored. |
| `BharatAyushmanBharatHealthAccountNumber` | A validated value: `Parse` (returns an error), `String`, `MarshalText`, `UnmarshalText`; comparable with `==`. |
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
- **Same as Rust.** Results match the Rust crate `bharat-ayushman-bharat-health-account-number` for every input.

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

- [Ayushman Bharat Digital Mission](https://en.wikipedia.org/wiki/Ayushman_Bharat_Digital_Mission)
- [Specification](spec/index.md)
- Lily Design System `bharat-ayushman-bharat-health-account-number-input` and `bharat-ayushman-bharat-health-account-number-view` components, whose documented format
  and validator this package follows.

## License

MIT, Apache-2.0, BSD-3-Clause, GPL-2.0-only, GPL-3.0-only, OGL-UK-3.0, CC-BY-SA-4.0; see [LICENSE.md](LICENSE.md).
