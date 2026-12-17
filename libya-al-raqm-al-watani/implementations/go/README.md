# libya-al-raqm-al-watani-with-go

Validate the **National Number** of **Libya** — الرقم الوطني (al-Raqm al-Waṭanī) (ليبيا (Lībiyā)) — in Go.

- No runtime dependencies.
- One function to check a value, one type to carry a checked value.
- Every error names the rule that failed.
- Rules and worked examples are written down in a [specification](spec/index.md).
- The Go twin of the Rust crate [`libya-al-raqm-al-watani`](https://github.com/publicprojects-io/libya-al-raqm-al-watani/tree/main/implementations/rust): same rules, same results.

## Introduction

Twelve digits under Law 8 of 2014: a sex digit (1 male, 2 female), the four-digit year of birth, a six-digit serial within that year and sex, and a check digit whose algorithm is not published.

**Where to find it:** Printed on the family book, birth certificate and passport, and asked for by salary, banking and civil registry services.

| | |
|---|---|
| Country | Libya (ليبيا (Lībiyā)), ISO 3166 code `LY` |
| Identifier | National Number |
| Native name | الرقم الوطني (al-Raqm al-Waṭanī) |
| Check digit | none published; format rules only |

People mistype identifiers. A check digit, where the scheme has one, catches most single-digit
mistakes and swapped neighbours; format and date rules catch much of the rest. Validating at
the point of entry turns a silent data-quality problem into an immediate, specific message.

Validation is not verification. A valid value is well formed; only the issuing authority can say
whether it was issued, and to whom.

## Installation

```sh
go get github.com/publicprojects-io/libya-al-raqm-al-watani/implementations/go
```

The module needs Go 1.22 or later. Import it as `libya_al_raqm_al_watani "github.com/publicprojects-io/libya-al-raqm-al-watani/implementations/go"`.

## Quick start

```go
// A well-formed value passes.
libya_al_raqm_al_watani.Validate("119800012345") // nil
libya_al_raqm_al_watani.IsValid("119800012345") // true

// A malformed value fails with the rule it broke.
errors.Is(libya_al_raqm_al_watani.Validate("§19800012345"), libya_al_raqm_al_watani.Characters) // true
```

## Tutorial

### 1. Validate what the user typed

```go
package main

import (
	"fmt"

	libya_al_raqm_al_watani "github.com/publicprojects-io/libya-al-raqm-al-watani/implementations/go"
)

func main() {
	typed := "119800012345"
	if err := libya_al_raqm_al_watani.Validate(typed); err == nil {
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

	libya_al_raqm_al_watani "github.com/publicprojects-io/libya-al-raqm-al-watani/implementations/go"
)

func main() {
	message := func(err error) string {
		switch {
		case errors.Is(err, libya_al_raqm_al_watani.Characters):
			return "This number contains characters that are not allowed."
		case errors.Is(err, libya_al_raqm_al_watani.Length):
			return "This number has the wrong number of characters."
		case errors.Is(err, libya_al_raqm_al_watani.Checksum):
			return "This number looks mistyped: its check digit does not match."
		case errors.Is(err, libya_al_raqm_al_watani.Date):
			return "The date of birth in this number is not a real date."
		case errors.Is(err, libya_al_raqm_al_watani.Structure):
			return "This number does not follow the issuing rules."
		}
		return "This number is not valid."
	}

	fmt.Println(message(libya_al_raqm_al_watani.Validate("§19800012345")))
	// Output:
	// This number contains characters that are not allowed.
}
```

### 3. Keep the validated value

```go
package main

import (
	"fmt"

	libya_al_raqm_al_watani "github.com/publicprojects-io/libya-al-raqm-al-watani/implementations/go"
)

func main() {
	id, err := libya_al_raqm_al_watani.Parse("119800012345")
	if err != nil {
		panic(err)
	}
	fmt.Println(id)
	fmt.Printf("stored %d characters\n", len(id.String()))
	// Output:
	// 119800012345
	// stored 12 characters
}
```

### 4. Normalize before storing

```go
package main

import (
	"fmt"

	libya_al_raqm_al_watani "github.com/publicprojects-io/libya-al-raqm-al-watani/implementations/go"
)

func main() {
	fmt.Println(libya_al_raqm_al_watani.Compact("119800012345"))
	// Output:
	// 119800012345
}
```

### 5. Check many values at once

```go
package main

import (
	"fmt"

	libya_al_raqm_al_watani "github.com/publicprojects-io/libya-al-raqm-al-watani/implementations/go"
)

func main() {
	inputs := []string{"119800012345", "§19800012345", ""}
	var accepted []string
	problems := 0
	for _, value := range inputs {
		if libya_al_raqm_al_watani.IsValid(value) {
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

	libya_al_raqm_al_watani "github.com/publicprojects-io/libya-al-raqm-al-watani/implementations/go"
)

func main() {
	_, err := libya_al_raqm_al_watani.Parse("§19800012345")
	var kind libya_al_raqm_al_watani.ErrorKind
	fmt.Println(errors.As(err, &kind), kind == libya_al_raqm_al_watani.Characters)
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
| `119800012345` | `nil` |
| `11980001234` | `libya_al_raqm_al_watani.Length` |
| `319800012345` | `libya_al_raqm_al_watani.Structure` |
| `118800012345` | `libya_al_raqm_al_watani.Structure` |
| `220050012345` | `nil` |
| `§19800012345` | `libya_al_raqm_al_watani.Characters` |

## Format

Twelve digits under Law 8 of 2014: a sex digit (1 male, 2 female), the four-digit year of birth, a six-digit serial within that year and sex, and a check digit whose algorithm is not published.

## Validation rules

Twelve digits (Law 8 of 2014, article 2): a sex digit (1 male, 2 female), the four-digit year of birth, a six-digit serial within that year and sex, and a check digit whose algorithm is not published.

The rules run in order, and the first one broken is reported:

| Kind | Meaning for this identifier | Example input |
|---|---|---|
| `Characters` | a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol | `§19800012345` |
| `Length` | too few or too many characters once separators are removed | `11980001234` |
| `Structure` | a rule of the scheme is broken, such as an unassigned prefix, a reserved block, a region code that does not exist, or a serial that is never issued | `319800012345` |

Nothing is repaired: a value is never trimmed, padded, re-cased or guessed. A value that breaks a
rule is reported, so the person who typed it can correct it.

## API

| Item | Purpose |
|---|---|
| `Validate(value string) error` | Check a value; on failure, return the `ErrorKind` of the rule it broke. |
| `IsValid(value string) bool` | Check a value when only yes or no matters. |
| `Compact(value string) string` | The normalized form that is validated and stored. |
| `LibyaAlRaqmAlWatani` | A validated value: `Parse` (returns an error), `String`, `MarshalText`, `UnmarshalText`; comparable with `==`. |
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
- **Same as Rust.** Results match the Rust crate `libya-al-raqm-al-watani` for every input.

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

- [National identification number](https://en.wikipedia.org/wiki/National_identification_number)
- [Specification](spec/index.md)
- Lily Design System `libya-al-raqm-al-watani-input` and `libya-al-raqm-al-watani-view` components, whose documented format
  and validator this package follows.

## License

MIT, Apache-2.0, BSD-3-Clause, GPL-2.0-only, GPL-3.0-only, OGL-UK-3.0, CC-BY-SA-4.0; see [LICENSE.md](LICENSE.md).
