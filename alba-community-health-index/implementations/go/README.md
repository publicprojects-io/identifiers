# alba-community-health-index-with-go

Validate the **Community Health Index (CHI) Number** of **Scotland** — Community Health Index (CHI) Number (Alba) — in Go.

- No runtime dependencies.
- One function to check a value, one type to carry a checked value.
- Every error names the rule that failed.
- Rules and worked examples are written down in a [specification](spec/index.md).
- The Go twin of the Rust crate [`alba-community-health-index`](https://github.com/publicprojects-io/alba-community-health-index/tree/main/implementations/rust): same rules, same results.

## Introduction

Ten-digit number identifying every patient registered with NHS Scotland; encodes the date of birth (DDMMYY), two random digits, a sex digit (odd male, even female), and a Modulus-11 check digit.

**Where to find it:** Printed on the NHS Scotland medical card, prescriptions, GP correspondence, hospital appointment letters, and the NHS Inform patient portal.

| | |
|---|---|
| Country | Scotland (Alba), ISO 3166 code `GB-SCT` |
| Identifier | Community Health Index (CHI) Number |
| Native name | Community Health Index (CHI) Number |
| Check digit | yes, verified by this package |

People mistype identifiers. A check digit, where the scheme has one, catches most single-digit
mistakes and swapped neighbours; format and date rules catch much of the rest. Validating at
the point of entry turns a silent data-quality problem into an immediate, specific message.

Validation is not verification. A valid value is well formed; only the issuing authority can say
whether it was issued, and to whom.

## Installation

```sh
go get github.com/publicprojects-io/alba-community-health-index/implementations/go
```

The module needs Go 1.22 or later. Import it as `alba_community_health_index "github.com/publicprojects-io/alba-community-health-index/implementations/go"`.

## Quick start

```go
// A well-formed value passes.
alba_community_health_index.Validate("010180 1238") // nil
alba_community_health_index.IsValid("010180 1238") // true

// A malformed value fails with the rule it broke.
errors.Is(alba_community_health_index.Validate("§10180 1238"), alba_community_health_index.Characters) // true
```

## Tutorial

### 1. Validate what the user typed

```go
package main

import (
	"fmt"

	alba_community_health_index "github.com/publicprojects-io/alba-community-health-index/implementations/go"
)

func main() {
	typed := "010180 1238"
	if err := alba_community_health_index.Validate(typed); err == nil {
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

	alba_community_health_index "github.com/publicprojects-io/alba-community-health-index/implementations/go"
)

func main() {
	message := func(err error) string {
		switch {
		case errors.Is(err, alba_community_health_index.Characters):
			return "This number contains characters that are not allowed."
		case errors.Is(err, alba_community_health_index.Length):
			return "This number has the wrong number of characters."
		case errors.Is(err, alba_community_health_index.Checksum):
			return "This number looks mistyped: its check digit does not match."
		case errors.Is(err, alba_community_health_index.Date):
			return "The date of birth in this number is not a real date."
		case errors.Is(err, alba_community_health_index.Structure):
			return "This number does not follow the issuing rules."
		}
		return "This number is not valid."
	}

	fmt.Println(message(alba_community_health_index.Validate("§10180 1238")))
	// Output:
	// This number contains characters that are not allowed.
}
```

### 3. Keep the validated value

```go
package main

import (
	"fmt"

	alba_community_health_index "github.com/publicprojects-io/alba-community-health-index/implementations/go"
)

func main() {
	id, err := alba_community_health_index.Parse("010180 1238")
	if err != nil {
		panic(err)
	}
	fmt.Println(id)
	fmt.Printf("stored %d characters\n", len(id.String()))
	// Output:
	// 0101801238
	// stored 10 characters
}
```

### 4. Normalize before storing

```go
package main

import (
	"fmt"

	alba_community_health_index "github.com/publicprojects-io/alba-community-health-index/implementations/go"
)

func main() {
	fmt.Println(alba_community_health_index.Compact("010180 1238"))
	// Output:
	// 0101801238
}
```

### 5. Check many values at once

```go
package main

import (
	"fmt"

	alba_community_health_index "github.com/publicprojects-io/alba-community-health-index/implementations/go"
)

func main() {
	inputs := []string{"010180 1238", "§10180 1238", ""}
	var accepted []string
	problems := 0
	for _, value := range inputs {
		if alba_community_health_index.IsValid(value) {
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

	alba_community_health_index "github.com/publicprojects-io/alba-community-health-index/implementations/go"
)

func main() {
	_, err := alba_community_health_index.Parse("§10180 1238")
	var kind alba_community_health_index.ErrorKind
	fmt.Println(errors.As(err, &kind), kind == alba_community_health_index.Characters)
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
| `010180 1238` | `nil` |
| `0101801239` | `alba_community_health_index.Checksum` |
| `3201801238` | `alba_community_health_index.Date` |
| `010101001` | `alba_community_health_index.Length` |
| `§10180 1238` | `alba_community_health_index.Characters` |

## Format

10 digits encoding date of birth (DDMMYY) + two random digits + a sex digit (odd male, even female) + a Modulus-11 check digit.

## Validation rules

Ten digits: the date of birth as DDMMYY (the century is not encoded, so 29 February is always allowed), two digits, a sex digit, and a Modulus-11 check digit over the first nine with weights 10 down to 2, the same check as the NHS number; a check of 10 is never issued.

The rules run in order, and the first one broken is reported:

| Kind | Meaning for this identifier | Example input |
|---|---|---|
| `Characters` | a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol | `§10180 1238` |
| `Length` | too few or too many characters once separators are removed | `010101001` |
| `Date` | the embedded date of birth is not a real calendar date | `3201801238` |
| `Checksum` | the check digit or check letter does not match the rest of the number, which usually means a typing mistake | `0101801239` |

Nothing is repaired: a value is never trimmed, padded, re-cased or guessed. A value that breaks a
rule is reported, so the person who typed it can correct it.

## API

| Item | Purpose |
|---|---|
| `Validate(value string) error` | Check a value; on failure, return the `ErrorKind` of the rule it broke. |
| `IsValid(value string) bool` | Check a value when only yes or no matters. |
| `Compact(value string) string` | The normalized form that is validated and stored. |
| `AlbaCommunityHealthIndex` | A validated value: `Parse` (returns an error), `String`, `MarshalText`, `UnmarshalText`; comparable with `==`. |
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
- **Same as Rust.** Results match the Rust crate `alba-community-health-index` for every input.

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

- [National Health Service Central Register](https://en.wikipedia.org/wiki/National_Health_Service_Central_Register)
- [Specification](spec/index.md)
- Lily Design System `alba-community-health-index-input` and `alba-community-health-index-view` components, whose documented format
  and validator this package follows.

## License

MIT, Apache-2.0, BSD-3-Clause, GPL-2.0-only, GPL-3.0-only, OGL-UK-3.0, CC-BY-SA-4.0; see [LICENSE.md](LICENSE.md).
