# nederland-burgerservice-nummer-with-go

Validate the **Citizen Service Number (BSN)** of **Netherlands** — Burgerservicenummer (BSN) (Nederland) — in Go.

- No runtime dependencies.
- One function to check a value, one type to carry a checked value.
- Every error names the rule that failed.
- Rules and worked examples are written down in a [specification](spec/index.md).
- The Go twin of the Rust crate [`nederland-burgerservice-nummer`](https://github.com/publicprojects-io/nederland-burgerservice-nummer/tree/main/implementations/rust): same rules, same results.

## Introduction

Nine-digit citizen service number issued through the Personal Records Database (Basisregistratie Personen, BRP); introduced in 2007, validated with a variant of the eleven-test (Luhn-style) algorithm, and required for all dealings with the Dutch government.

**Where to find it:** Dutch passport, identity card (Nederlandse identiteitskaart), driving licence, payslips, tax correspondence, and the DigiD-protected MijnOverheid portal.

| | |
|---|---|
| Country | Netherlands (Nederland), ISO 3166 code `NL` |
| Identifier | Citizen Service Number (BSN) |
| Native name | Burgerservicenummer (BSN) |
| Check digit | yes, verified by this package |

People mistype identifiers. A check digit, where the scheme has one, catches most single-digit
mistakes and swapped neighbours; format and date rules catch much of the rest. Validating at
the point of entry turns a silent data-quality problem into an immediate, specific message.

Validation is not verification. A valid value is well formed; only the issuing authority can say
whether it was issued, and to whom.

## Installation

```sh
go get github.com/publicprojects-io/nederland-burgerservice-nummer/implementations/go
```

The module needs Go 1.22 or later. Import it as `nederland_burgerservice_nummer "github.com/publicprojects-io/nederland-burgerservice-nummer/implementations/go"`.

## Quick start

```go
// A well-formed value passes.
nederland_burgerservice_nummer.Validate("111222333") // nil
nederland_burgerservice_nummer.IsValid("111222333") // true

// A malformed value fails with the rule it broke.
errors.Is(nederland_burgerservice_nummer.Validate("§11222333"), nederland_burgerservice_nummer.Characters) // true
```

## Tutorial

### 1. Validate what the user typed

```go
package main

import (
	"fmt"

	nederland_burgerservice_nummer "github.com/publicprojects-io/nederland-burgerservice-nummer/implementations/go"
)

func main() {
	typed := "111222333"
	if err := nederland_burgerservice_nummer.Validate(typed); err == nil {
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

	nederland_burgerservice_nummer "github.com/publicprojects-io/nederland-burgerservice-nummer/implementations/go"
)

func main() {
	message := func(err error) string {
		switch {
		case errors.Is(err, nederland_burgerservice_nummer.Characters):
			return "This number contains characters that are not allowed."
		case errors.Is(err, nederland_burgerservice_nummer.Length):
			return "This number has the wrong number of characters."
		case errors.Is(err, nederland_burgerservice_nummer.Checksum):
			return "This number looks mistyped: its check digit does not match."
		case errors.Is(err, nederland_burgerservice_nummer.Date):
			return "The date of birth in this number is not a real date."
		case errors.Is(err, nederland_burgerservice_nummer.Structure):
			return "This number does not follow the issuing rules."
		}
		return "This number is not valid."
	}

	fmt.Println(message(nederland_burgerservice_nummer.Validate("§11222333")))
	// Output:
	// This number contains characters that are not allowed.
}
```

### 3. Keep the validated value

```go
package main

import (
	"fmt"

	nederland_burgerservice_nummer "github.com/publicprojects-io/nederland-burgerservice-nummer/implementations/go"
)

func main() {
	id, err := nederland_burgerservice_nummer.Parse("111222333")
	if err != nil {
		panic(err)
	}
	fmt.Println(id)
	fmt.Printf("stored %d characters\n", len(id.String()))
	// Output:
	// 111222333
	// stored 9 characters
}
```

### 4. Normalize before storing

```go
package main

import (
	"fmt"

	nederland_burgerservice_nummer "github.com/publicprojects-io/nederland-burgerservice-nummer/implementations/go"
)

func main() {
	fmt.Println(nederland_burgerservice_nummer.Compact("111222333"))
	// Output:
	// 111222333
}
```

### 5. Check many values at once

```go
package main

import (
	"fmt"

	nederland_burgerservice_nummer "github.com/publicprojects-io/nederland-burgerservice-nummer/implementations/go"
)

func main() {
	inputs := []string{"111222333", "§11222333", ""}
	var accepted []string
	problems := 0
	for _, value := range inputs {
		if nederland_burgerservice_nummer.IsValid(value) {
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

	nederland_burgerservice_nummer "github.com/publicprojects-io/nederland-burgerservice-nummer/implementations/go"
)

func main() {
	_, err := nederland_burgerservice_nummer.Parse("§11222333")
	var kind nederland_burgerservice_nummer.ErrorKind
	fmt.Println(errors.As(err, &kind), kind == nederland_burgerservice_nummer.Characters)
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
| `111222333` | `nil` |
| `111222334` | `nederland_burgerservice_nummer.Checksum` |
| `000000000` | `nederland_burgerservice_nummer.Checksum` |
| `11122233` | `nederland_burgerservice_nummer.Length` |
| `11122233a` | `nederland_burgerservice_nummer.Characters` |
| `§11222333` | `nederland_burgerservice_nummer.Characters` |

## Format

9-digit number issued via the Personal Records Database (BRP); validated with a variant of the eleven-test (Luhn) algorithm.

## Validation rules

Nine digits satisfying the 11-proof (weights 9 to 2 and then -1), and not all zeros.

The rules run in order, and the first one broken is reported:

| Kind | Meaning for this identifier | Example input |
|---|---|---|
| `Characters` | a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol | `11122233a` |
| `Length` | too few or too many characters once separators are removed | `11122233` |
| `Checksum` | the check digit or check letter does not match the rest of the number, which usually means a typing mistake | `111222334` |

Nothing is repaired: a value is never trimmed, padded, re-cased or guessed. A value that breaks a
rule is reported, so the person who typed it can correct it.

## API

| Item | Purpose |
|---|---|
| `Validate(value string) error` | Check a value; on failure, return the `ErrorKind` of the rule it broke. |
| `IsValid(value string) bool` | Check a value when only yes or no matters. |
| `Compact(value string) string` | The normalized form that is validated and stored. |
| `NederlandBurgerserviceNummer` | A validated value: `Parse` (returns an error), `String`, `MarshalText`, `UnmarshalText`; comparable with `==`. |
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
- **Same as Rust.** Results match the Rust crate `nederland-burgerservice-nummer` for every input.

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

- [Burgerservicenummer](https://en.wikipedia.org/wiki/Burgerservicenummer)
- [Specification](spec/index.md)
- Lily Design System `nederland-burgerservice-nummer-input` and `nederland-burgerservice-nummer-view` components, whose documented format
  and validator this package follows.

## License

MIT, Apache-2.0, BSD-3-Clause, GPL-2.0-only, GPL-3.0-only, OGL-UK-3.0, CC-BY-SA-4.0; see [LICENSE.md](LICENSE.md).
