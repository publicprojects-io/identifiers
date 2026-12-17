# united-states-social-security-number-with-go

Validate the **Social Security Number (SSN)** of **United States** in Go.

- No runtime dependencies.
- One function to check a value, one type to carry a checked value.
- Every error names the rule that failed.
- Rules and worked examples are written down in a [specification](spec/index.md).
- The Go twin of the Rust crate [`united-states-social-security-number`](https://github.com/publicprojects-io/united-states-social-security-number/tree/main/implementations/rust): same rules, same results.

## Introduction

Nine-digit number in XXX-XX-XXXX format issued by the Social Security Administration since 1936 to track workers' earnings; randomised since 2011. Now a de facto national identifier in the United States.

**Where to find it:** Social Security card, W-2 forms, tax returns (IRS Form 1040), payslips, and the SSA "my Social Security" portal.

| | |
|---|---|
| Country | United States, ISO 3166 code `US` |
| Identifier | Social Security Number (SSN) |
| Native name | Social Security Number (SSN) |
| Check digit | none published; format rules only |

People mistype identifiers. A check digit, where the scheme has one, catches most single-digit
mistakes and swapped neighbours; format and date rules catch much of the rest. Validating at
the point of entry turns a silent data-quality problem into an immediate, specific message.

Validation is not verification. A valid value is well formed; only the issuing authority can say
whether it was issued, and to whom.

## Installation

```sh
go get github.com/publicprojects-io/united-states-social-security-number/implementations/go
```

The module needs Go 1.22 or later. Import it as `united_states_social_security_number "github.com/publicprojects-io/united-states-social-security-number/implementations/go"`.

## Quick start

```go
// A well-formed value passes.
united_states_social_security_number.Validate("123-45-6789") // nil
united_states_social_security_number.IsValid("123-45-6789") // true

// A malformed value fails with the rule it broke.
errors.Is(united_states_social_security_number.Validate("§23-45-6789"), united_states_social_security_number.Characters) // true
```

## Tutorial

### 1. Validate what the user typed

```go
package main

import (
	"fmt"

	united_states_social_security_number "github.com/publicprojects-io/united-states-social-security-number/implementations/go"
)

func main() {
	typed := "123-45-6789"
	if err := united_states_social_security_number.Validate(typed); err == nil {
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

	united_states_social_security_number "github.com/publicprojects-io/united-states-social-security-number/implementations/go"
)

func main() {
	message := func(err error) string {
		switch {
		case errors.Is(err, united_states_social_security_number.Characters):
			return "This number contains characters that are not allowed."
		case errors.Is(err, united_states_social_security_number.Length):
			return "This number has the wrong number of characters."
		case errors.Is(err, united_states_social_security_number.Checksum):
			return "This number looks mistyped: its check digit does not match."
		case errors.Is(err, united_states_social_security_number.Date):
			return "The date of birth in this number is not a real date."
		case errors.Is(err, united_states_social_security_number.Structure):
			return "This number does not follow the issuing rules."
		}
		return "This number is not valid."
	}

	fmt.Println(message(united_states_social_security_number.Validate("§23-45-6789")))
	// Output:
	// This number contains characters that are not allowed.
}
```

### 3. Keep the validated value

```go
package main

import (
	"fmt"

	united_states_social_security_number "github.com/publicprojects-io/united-states-social-security-number/implementations/go"
)

func main() {
	id, err := united_states_social_security_number.Parse("123-45-6789")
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

	united_states_social_security_number "github.com/publicprojects-io/united-states-social-security-number/implementations/go"
)

func main() {
	fmt.Println(united_states_social_security_number.Compact("123-45-6789"))
	// Output:
	// 123456789
}
```

### 5. Check many values at once

```go
package main

import (
	"fmt"

	united_states_social_security_number "github.com/publicprojects-io/united-states-social-security-number/implementations/go"
)

func main() {
	inputs := []string{"123-45-6789", "§23-45-6789", ""}
	var accepted []string
	problems := 0
	for _, value := range inputs {
		if united_states_social_security_number.IsValid(value) {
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

	united_states_social_security_number "github.com/publicprojects-io/united-states-social-security-number/implementations/go"
)

func main() {
	_, err := united_states_social_security_number.Parse("§23-45-6789")
	var kind united_states_social_security_number.ErrorKind
	fmt.Println(errors.As(err, &kind), kind == united_states_social_security_number.Characters)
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
| `123-45-6789` | `nil` |
| `899-99-9999` | `nil` |
| `000-12-3456` | `united_states_social_security_number.Structure` |
| `666-12-3456` | `united_states_social_security_number.Structure` |
| `900-12-3456` | `united_states_social_security_number.Structure` |
| `123-00-6789` | `united_states_social_security_number.Structure` |
| `123-45-0000` | `united_states_social_security_number.Structure` |
| `123-45-678` | `united_states_social_security_number.Length` |
| `123-45-678x` | `united_states_social_security_number.Characters` |
| `000-45-6789` | `united_states_social_security_number.Structure` |
| `666-45-6789` | `united_states_social_security_number.Structure` |
| `900-45-6789` | `united_states_social_security_number.Structure` |
| `§23-45-6789` | `united_states_social_security_number.Characters` |

## Format

9 digits written XXX-XX-XXXX (3-digit area, 2-digit group, 4-digit serial); no published check digit.

## Validation rules

Nine digits as area (3), group (2) and serial (4). It has no check digit; the rules are an area of 001 to 899 other than 666, a group of 01 to 99 and a serial of 0001 to 9999.

The rules run in order, and the first one broken is reported:

| Kind | Meaning for this identifier | Example input |
|---|---|---|
| `Characters` | a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol | `123-45-678x` |
| `Length` | too few or too many characters once separators are removed | `123-45-678` |
| `Structure` | a rule of the scheme is broken, such as an unassigned prefix, a reserved block, a region code that does not exist, or a serial that is never issued | `000-12-3456` |

Nothing is repaired: a value is never trimmed, padded, re-cased or guessed. A value that breaks a
rule is reported, so the person who typed it can correct it.

## API

| Item | Purpose |
|---|---|
| `Validate(value string) error` | Check a value; on failure, return the `ErrorKind` of the rule it broke. |
| `IsValid(value string) bool` | Check a value when only yes or no matters. |
| `Compact(value string) string` | The normalized form that is validated and stored. |
| `UnitedStatesSocialSecurityNumber` | A validated value: `Parse` (returns an error), `String`, `MarshalText`, `UnmarshalText`; comparable with `==`. |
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
- **Same as Rust.** Results match the Rust crate `united-states-social-security-number` for every input.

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

- [Social Security number](https://en.wikipedia.org/wiki/Social_Security_number)
- [Specification](spec/index.md)
- Lily Design System `united-states-social-security-number-input` and `united-states-social-security-number-view` components, whose documented format
  and validator this package follows.

## License

MIT, Apache-2.0, BSD-3-Clause, GPL-2.0-only, GPL-3.0-only, OGL-UK-3.0, CC-BY-SA-4.0; see [LICENSE.md](LICENSE.md).
