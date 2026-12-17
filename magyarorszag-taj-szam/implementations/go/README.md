# magyarorszag-taj-szam-with-go

Validate the **Social Security Identification Sign (TAJ)** of **Hungary** — Társadalombiztosítási Azonosító Jel (TAJ) (Magyarország) — in Go.

- No runtime dependencies.
- One function to check a value, one type to carry a checked value.
- Every error names the rule that failed.
- Rules and worked examples are written down in a [specification](spec/index.md).
- The Go twin of the Rust crate [`magyarorszag-taj-szam`](https://github.com/publicprojects-io/magyarorszag-taj-szam/tree/main/implementations/rust): same rules, same results.

## Introduction

Nine digits, displayed as SSS SSS SSK. The first eight digits are a simple issued-in-order serial number; the ninth is a check digit computed by multiplying the first eight digits by alternating weights 3 and 7, summing the products, and taking the result Modulus 10 — an algorithm unique to Hungary, distinct from Luhn.

**Where to find it:** Printed on the TAJ card and required at every doctor visit, pharmacy, and hospital admission under Hungary's National Health Insurance Fund (NEAK).

| | |
|---|---|
| Country | Hungary (Magyarország), ISO 3166 code `HU` |
| Identifier | Social Security Identification Sign (TAJ) |
| Native name | Társadalombiztosítási Azonosító Jel (TAJ) |
| Check digit | yes, verified by this package |

People mistype identifiers. A check digit, where the scheme has one, catches most single-digit
mistakes and swapped neighbours; format and date rules catch much of the rest. Validating at
the point of entry turns a silent data-quality problem into an immediate, specific message.

Validation is not verification. A valid value is well formed; only the issuing authority can say
whether it was issued, and to whom.

## Installation

```sh
go get github.com/publicprojects-io/magyarorszag-taj-szam/implementations/go
```

The module needs Go 1.22 or later. Import it as `magyarorszag_taj_szam "github.com/publicprojects-io/magyarorszag-taj-szam/implementations/go"`.

## Quick start

```go
// A well-formed value passes.
magyarorszag_taj_szam.Validate("111 111 110") // nil
magyarorszag_taj_szam.IsValid("111 111 110") // true

// A malformed value fails with the rule it broke.
errors.Is(magyarorszag_taj_szam.Validate("§11 111 110"), magyarorszag_taj_szam.Characters) // true
```

## Tutorial

### 1. Validate what the user typed

```go
package main

import (
	"fmt"

	magyarorszag_taj_szam "github.com/publicprojects-io/magyarorszag-taj-szam/implementations/go"
)

func main() {
	typed := "111 111 110"
	if err := magyarorszag_taj_szam.Validate(typed); err == nil {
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

	magyarorszag_taj_szam "github.com/publicprojects-io/magyarorszag-taj-szam/implementations/go"
)

func main() {
	message := func(err error) string {
		switch {
		case errors.Is(err, magyarorszag_taj_szam.Characters):
			return "This number contains characters that are not allowed."
		case errors.Is(err, magyarorszag_taj_szam.Length):
			return "This number has the wrong number of characters."
		case errors.Is(err, magyarorszag_taj_szam.Checksum):
			return "This number looks mistyped: its check digit does not match."
		case errors.Is(err, magyarorszag_taj_szam.Date):
			return "The date of birth in this number is not a real date."
		case errors.Is(err, magyarorszag_taj_szam.Structure):
			return "This number does not follow the issuing rules."
		}
		return "This number is not valid."
	}

	fmt.Println(message(magyarorszag_taj_szam.Validate("§11 111 110")))
	// Output:
	// This number contains characters that are not allowed.
}
```

### 3. Keep the validated value

```go
package main

import (
	"fmt"

	magyarorszag_taj_szam "github.com/publicprojects-io/magyarorszag-taj-szam/implementations/go"
)

func main() {
	id, err := magyarorszag_taj_szam.Parse("111 111 110")
	if err != nil {
		panic(err)
	}
	fmt.Println(id)
	fmt.Printf("stored %d characters\n", len(id.String()))
	// Output:
	// 111111110
	// stored 9 characters
}
```

### 4. Normalize before storing

```go
package main

import (
	"fmt"

	magyarorszag_taj_szam "github.com/publicprojects-io/magyarorszag-taj-szam/implementations/go"
)

func main() {
	fmt.Println(magyarorszag_taj_szam.Compact("111 111 110"))
	// Output:
	// 111111110
}
```

### 5. Check many values at once

```go
package main

import (
	"fmt"

	magyarorszag_taj_szam "github.com/publicprojects-io/magyarorszag-taj-szam/implementations/go"
)

func main() {
	inputs := []string{"111 111 110", "§11 111 110", ""}
	var accepted []string
	problems := 0
	for _, value := range inputs {
		if magyarorszag_taj_szam.IsValid(value) {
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

	magyarorszag_taj_szam "github.com/publicprojects-io/magyarorszag-taj-szam/implementations/go"
)

func main() {
	_, err := magyarorszag_taj_szam.Parse("§11 111 110")
	var kind magyarorszag_taj_szam.ErrorKind
	fmt.Println(errors.As(err, &kind), kind == magyarorszag_taj_szam.Characters)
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
| `111 111 110` | `nil` |
| `123 456 788` | `nil` |
| `123 456 789` | `magyarorszag_taj_szam.Checksum` |
| `123 456 78` | `magyarorszag_taj_szam.Length` |
| `123 456 78x` | `magyarorszag_taj_szam.Characters` |
| `111 111 111` | `magyarorszag_taj_szam.Checksum` |
| `§11 111 110` | `magyarorszag_taj_szam.Characters` |

## Format

Nine digits, displayed as SSS SSS SSK. The first eight digits are a simple issued-in-order serial number; the ninth is a check digit computed by multiplying the first eight digits by alternating weights 3 and 7, summing the products, and taking the result Modulus 10 — an algorithm unique to Hungary, distinct from Luhn.

## Validation rules

Nine digits, the ninth the sum of the first eight times 3 and 7 alternately, modulo 10.

The rules run in order, and the first one broken is reported:

| Kind | Meaning for this identifier | Example input |
|---|---|---|
| `Characters` | a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol | `123 456 78x` |
| `Length` | too few or too many characters once separators are removed | `123 456 78` |
| `Checksum` | the check digit or check letter does not match the rest of the number, which usually means a typing mistake | `123 456 789` |

Nothing is repaired: a value is never trimmed, padded, re-cased or guessed. A value that breaks a
rule is reported, so the person who typed it can correct it.

## API

| Item | Purpose |
|---|---|
| `Validate(value string) error` | Check a value; on failure, return the `ErrorKind` of the rule it broke. |
| `IsValid(value string) bool` | Check a value when only yes or no matters. |
| `Compact(value string) string` | The normalized form that is validated and stored. |
| `MagyarorszagTajSzam` | A validated value: `Parse` (returns an error), `String`, `MarshalText`, `UnmarshalText`; comparable with `==`. |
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
- **Same as Rust.** Results match the Rust crate `magyarorszag-taj-szam` for every input.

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

- [Társadalombiztosítási azonosító jel](https://hu.wikipedia.org/wiki/T%C3%A1rsadalombiztos%C3%ADt%C3%A1si_azonos%C3%ADt%C3%B3_jel)
- [Specification](spec/index.md)
- Lily Design System `magyarorszag-taj-szam-input` and `magyarorszag-taj-szam-view` components, whose documented format
  and validator this package follows.

## License

MIT, Apache-2.0, BSD-3-Clause, GPL-2.0-only, GPL-3.0-only, OGL-UK-3.0, CC-BY-SA-4.0; see [LICENSE.md](LICENSE.md).
