# hong-kong-identity-card-with-go

Validate the **Hong Kong Identity Card Number** of **Hong Kong** — 香港身份證號碼 (香港 (Hēunggóng)) — in Go.

- No runtime dependencies.
- One function to check a value, one type to carry a checked value.
- Every error names the rule that failed.
- Rules and worked examples are written down in a [specification](spec/index.md).
- The Go twin of the Rust crate [`hong-kong-identity-card`](https://github.com/publicprojects-io/hong-kong-identity-card/tree/main/implementations/rust): same rules, same results.

## Introduction

One or two letters, six digits and a check digit in parentheses, such as A123456(3). The check digit is 0 to 9 or A. Each letter counts as A=10 to Z=35, and a single letter is preceded by a space counted as 36; the eight values are multiplied by 9,8,7,6,5,4,3,2 and summed, and the check digit is 11 minus the sum's Modulus-11 remainder (0 when the remainder is 0, and A when the result is 10).

**Where to find it:** Printed on the Hong Kong Identity Card, and asked for by hospitals, clinics, banks, employers and government services.

| | |
|---|---|
| Country | Hong Kong (香港 (Hēunggóng)), ISO 3166 code `HK` |
| Identifier | Hong Kong Identity Card Number |
| Native name | 香港身份證號碼 |
| Check digit | yes, verified by this package |

People mistype identifiers. A check digit, where the scheme has one, catches most single-digit
mistakes and swapped neighbours; format and date rules catch much of the rest. Validating at
the point of entry turns a silent data-quality problem into an immediate, specific message.

Validation is not verification. A valid value is well formed; only the issuing authority can say
whether it was issued, and to whom.

## Installation

```sh
go get github.com/publicprojects-io/hong-kong-identity-card/implementations/go
```

The module needs Go 1.22 or later. Import it as `hong_kong_identity_card "github.com/publicprojects-io/hong-kong-identity-card/implementations/go"`.

## Quick start

```go
// A well-formed value passes.
hong_kong_identity_card.Validate("A123456(3)") // nil
hong_kong_identity_card.IsValid("A123456(3)") // true

// A malformed value fails with the rule it broke.
errors.Is(hong_kong_identity_card.Validate("§123456(3)"), hong_kong_identity_card.Characters) // true
```

## Tutorial

### 1. Validate what the user typed

```go
package main

import (
	"fmt"

	hong_kong_identity_card "github.com/publicprojects-io/hong-kong-identity-card/implementations/go"
)

func main() {
	typed := "A123456(3)"
	if err := hong_kong_identity_card.Validate(typed); err == nil {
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

	hong_kong_identity_card "github.com/publicprojects-io/hong-kong-identity-card/implementations/go"
)

func main() {
	message := func(err error) string {
		switch {
		case errors.Is(err, hong_kong_identity_card.Characters):
			return "This number contains characters that are not allowed."
		case errors.Is(err, hong_kong_identity_card.Length):
			return "This number has the wrong number of characters."
		case errors.Is(err, hong_kong_identity_card.Checksum):
			return "This number looks mistyped: its check digit does not match."
		case errors.Is(err, hong_kong_identity_card.Date):
			return "The date of birth in this number is not a real date."
		case errors.Is(err, hong_kong_identity_card.Structure):
			return "This number does not follow the issuing rules."
		}
		return "This number is not valid."
	}

	fmt.Println(message(hong_kong_identity_card.Validate("§123456(3)")))
	// Output:
	// This number contains characters that are not allowed.
}
```

### 3. Keep the validated value

```go
package main

import (
	"fmt"

	hong_kong_identity_card "github.com/publicprojects-io/hong-kong-identity-card/implementations/go"
)

func main() {
	id, err := hong_kong_identity_card.Parse("A123456(3)")
	if err != nil {
		panic(err)
	}
	fmt.Println(id)
	fmt.Printf("stored %d characters\n", len(id.String()))
	// Output:
	// A1234563
	// stored 8 characters
}
```

### 4. Normalize before storing

```go
package main

import (
	"fmt"

	hong_kong_identity_card "github.com/publicprojects-io/hong-kong-identity-card/implementations/go"
)

func main() {
	fmt.Println(hong_kong_identity_card.Compact("A123456(3)"))
	// Output:
	// A1234563
}
```

### 5. Check many values at once

```go
package main

import (
	"fmt"

	hong_kong_identity_card "github.com/publicprojects-io/hong-kong-identity-card/implementations/go"
)

func main() {
	inputs := []string{"A123456(3)", "§123456(3)", ""}
	var accepted []string
	problems := 0
	for _, value := range inputs {
		if hong_kong_identity_card.IsValid(value) {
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

	hong_kong_identity_card "github.com/publicprojects-io/hong-kong-identity-card/implementations/go"
)

func main() {
	_, err := hong_kong_identity_card.Parse("§123456(3)")
	var kind hong_kong_identity_card.ErrorKind
	fmt.Println(errors.As(err, &kind), kind == hong_kong_identity_card.Characters)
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
| `A123456(3)` | `nil` |
| `A1234563` | `nil` |
| `A123456(4)` | `hong_kong_identity_card.Checksum` |
| `123456AB(3)` | `hong_kong_identity_card.Structure` |
| `A12345(3)` | `hong_kong_identity_card.Length` |
| `a123456(3)` | `hong_kong_identity_card.Characters` |
| `AB123402(A)` | `nil` |
| `A123404(0)` | `nil` |
| `ABC12345(6)` | `hong_kong_identity_card.Structure` |
| `A123456(B)` | `hong_kong_identity_card.Structure` |
| `§123456(3)` | `hong_kong_identity_card.Characters` |

## Format

One or two letters, six digits and a check digit in parentheses, such as A123456(3). The check digit is 0 to 9 or A. Each letter counts as A=10 to Z=35, and a single letter is preceded by a space counted as 36; the eight values are multiplied by 9,8,7,6,5,4,3,2 and summed, and the check digit is 11 minus the sum's Modulus-11 remainder (0 when the remainder is 0, and A when the result is 10).

## Validation rules

One or two letters, six digits and a check digit or A. Each letter is 10 (A) to 35 (Z), a single letter is preceded by a 36, and the weights run 9 down to 2; the check is 11 minus the sum modulo 11 (10 is A, 11 is 0).

The rules run in order, and the first one broken is reported:

| Kind | Meaning for this identifier | Example input |
|---|---|---|
| `Characters` | a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol | `a123456(3)` |
| `Structure` | a rule of the scheme is broken, such as an unassigned prefix, a reserved block, a region code that does not exist, or a serial that is never issued | `123456AB(3)` |
| `Length` | too few or too many characters once separators are removed | `A12345(3)` |
| `Checksum` | the check digit or check letter does not match the rest of the number, which usually means a typing mistake | `A123456(4)` |

Nothing is repaired: a value is never trimmed, padded, re-cased or guessed. A value that breaks a
rule is reported, so the person who typed it can correct it.

## API

| Item | Purpose |
|---|---|
| `Validate(value string) error` | Check a value; on failure, return the `ErrorKind` of the rule it broke. |
| `IsValid(value string) bool` | Check a value when only yes or no matters. |
| `Compact(value string) string` | The normalized form that is validated and stored. |
| `HongKongIdentityCard` | A validated value: `Parse` (returns an error), `String`, `MarshalText`, `UnmarshalText`; comparable with `==`. |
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
- **Same as Rust.** Results match the Rust crate `hong-kong-identity-card` for every input.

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

- [Hong Kong identity card](https://en.wikipedia.org/wiki/Hong_Kong_identity_card)
- [Specification](spec/index.md)
- Lily Design System `hong-kong-identity-card-input` and `hong-kong-identity-card-view` components, whose documented format
  and validator this package follows.

## License

MIT, Apache-2.0, BSD-3-Clause, GPL-2.0-only, GPL-3.0-only, OGL-UK-3.0, CC-BY-SA-4.0; see [LICENSE.md](LICENSE.md).
