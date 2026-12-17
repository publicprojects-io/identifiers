# ozbekiston-jismoniy-shaxsning-shaxsiy-identifikatsion-raqami-with-go

Validate the **Personal Identification Number of an Individual (PINFL)** of **Uzbekistan** — Jismoniy shaxsning shaxsiy identifikatsion raqami (JShShIR) (Oʻzbekiston) — in Go.

- No runtime dependencies.
- One function to check a value, one type to carry a checked value.
- Every error names the rule that failed.
- Rules and worked examples are written down in a [specification](spec/index.md).
- The Go twin of the Rust crate [`ozbekiston-jismoniy-shaxsning-shaxsiy-identifikatsion-raqami`](https://github.com/publicprojects-io/ozbekiston-jismoniy-shaxsning-shaxsiy-identifikatsion-raqami/tree/main/implementations/rust): same rules, same results.

## Introduction

Fourteen digits in five groups (Cabinet of Ministers Resolution No. 177 of 2022): a first digit from 1 to 6 for sex and century of birth, then groups for the date of birth and the issuing district, a three-digit sequence and a final check digit. The check-digit formula is not published, so check the length, the digits and the first digit's range.

**Where to find it:** Printed on the back of the ID card and in the machine-readable zone of the passport, and used as the personal tax number.

| | |
|---|---|
| Country | Uzbekistan (Oʻzbekiston), ISO 3166 code `UZ` |
| Identifier | Personal Identification Number of an Individual (PINFL) |
| Native name | Jismoniy shaxsning shaxsiy identifikatsion raqami (JShShIR) |
| Check digit | none published; format rules only |

People mistype identifiers. A check digit, where the scheme has one, catches most single-digit
mistakes and swapped neighbours; format and date rules catch much of the rest. Validating at
the point of entry turns a silent data-quality problem into an immediate, specific message.

Validation is not verification. A valid value is well formed; only the issuing authority can say
whether it was issued, and to whom.

## Installation

```sh
go get github.com/publicprojects-io/ozbekiston-jismoniy-shaxsning-shaxsiy-identifikatsion-raqami/implementations/go
```

The module needs Go 1.22 or later. Import it as `ozbekiston_jismoniy_shaxsning_shaxsiy_identifikatsion_raqami "github.com/publicprojects-io/ozbekiston-jismoniy-shaxsning-shaxsiy-identifikatsion-raqami/implementations/go"`.

## Quick start

```go
// A well-formed value passes.
ozbekiston_jismoniy_shaxsning_shaxsiy_identifikatsion_raqami.Validate("31234567890123") // nil
ozbekiston_jismoniy_shaxsning_shaxsiy_identifikatsion_raqami.IsValid("31234567890123") // true

// A malformed value fails with the rule it broke.
errors.Is(ozbekiston_jismoniy_shaxsning_shaxsiy_identifikatsion_raqami.Validate("§1234567890123"), ozbekiston_jismoniy_shaxsning_shaxsiy_identifikatsion_raqami.Characters) // true
```

## Tutorial

### 1. Validate what the user typed

```go
package main

import (
	"fmt"

	ozbekiston_jismoniy_shaxsning_shaxsiy_identifikatsion_raqami "github.com/publicprojects-io/ozbekiston-jismoniy-shaxsning-shaxsiy-identifikatsion-raqami/implementations/go"
)

func main() {
	typed := "31234567890123"
	if err := ozbekiston_jismoniy_shaxsning_shaxsiy_identifikatsion_raqami.Validate(typed); err == nil {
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

	ozbekiston_jismoniy_shaxsning_shaxsiy_identifikatsion_raqami "github.com/publicprojects-io/ozbekiston-jismoniy-shaxsning-shaxsiy-identifikatsion-raqami/implementations/go"
)

func main() {
	message := func(err error) string {
		switch {
		case errors.Is(err, ozbekiston_jismoniy_shaxsning_shaxsiy_identifikatsion_raqami.Characters):
			return "This number contains characters that are not allowed."
		case errors.Is(err, ozbekiston_jismoniy_shaxsning_shaxsiy_identifikatsion_raqami.Length):
			return "This number has the wrong number of characters."
		case errors.Is(err, ozbekiston_jismoniy_shaxsning_shaxsiy_identifikatsion_raqami.Checksum):
			return "This number looks mistyped: its check digit does not match."
		case errors.Is(err, ozbekiston_jismoniy_shaxsning_shaxsiy_identifikatsion_raqami.Date):
			return "The date of birth in this number is not a real date."
		case errors.Is(err, ozbekiston_jismoniy_shaxsning_shaxsiy_identifikatsion_raqami.Structure):
			return "This number does not follow the issuing rules."
		}
		return "This number is not valid."
	}

	fmt.Println(message(ozbekiston_jismoniy_shaxsning_shaxsiy_identifikatsion_raqami.Validate("§1234567890123")))
	// Output:
	// This number contains characters that are not allowed.
}
```

### 3. Keep the validated value

```go
package main

import (
	"fmt"

	ozbekiston_jismoniy_shaxsning_shaxsiy_identifikatsion_raqami "github.com/publicprojects-io/ozbekiston-jismoniy-shaxsning-shaxsiy-identifikatsion-raqami/implementations/go"
)

func main() {
	id, err := ozbekiston_jismoniy_shaxsning_shaxsiy_identifikatsion_raqami.Parse("31234567890123")
	if err != nil {
		panic(err)
	}
	fmt.Println(id)
	fmt.Printf("stored %d characters\n", len(id.String()))
	// Output:
	// 31234567890123
	// stored 14 characters
}
```

### 4. Normalize before storing

```go
package main

import (
	"fmt"

	ozbekiston_jismoniy_shaxsning_shaxsiy_identifikatsion_raqami "github.com/publicprojects-io/ozbekiston-jismoniy-shaxsning-shaxsiy-identifikatsion-raqami/implementations/go"
)

func main() {
	fmt.Println(ozbekiston_jismoniy_shaxsning_shaxsiy_identifikatsion_raqami.Compact("31234567890123"))
	// Output:
	// 31234567890123
}
```

### 5. Check many values at once

```go
package main

import (
	"fmt"

	ozbekiston_jismoniy_shaxsning_shaxsiy_identifikatsion_raqami "github.com/publicprojects-io/ozbekiston-jismoniy-shaxsning-shaxsiy-identifikatsion-raqami/implementations/go"
)

func main() {
	inputs := []string{"31234567890123", "§1234567890123", ""}
	var accepted []string
	problems := 0
	for _, value := range inputs {
		if ozbekiston_jismoniy_shaxsning_shaxsiy_identifikatsion_raqami.IsValid(value) {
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

	ozbekiston_jismoniy_shaxsning_shaxsiy_identifikatsion_raqami "github.com/publicprojects-io/ozbekiston-jismoniy-shaxsning-shaxsiy-identifikatsion-raqami/implementations/go"
)

func main() {
	_, err := ozbekiston_jismoniy_shaxsning_shaxsiy_identifikatsion_raqami.Parse("§1234567890123")
	var kind ozbekiston_jismoniy_shaxsning_shaxsiy_identifikatsion_raqami.ErrorKind
	fmt.Println(errors.As(err, &kind), kind == ozbekiston_jismoniy_shaxsning_shaxsiy_identifikatsion_raqami.Characters)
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
| `31234567890123` | `nil` |
| `3123456789012` | `ozbekiston_jismoniy_shaxsning_shaxsiy_identifikatsion_raqami.Length` |
| `01234567890123` | `ozbekiston_jismoniy_shaxsning_shaxsiy_identifikatsion_raqami.Structure` |
| `§1234567890123` | `ozbekiston_jismoniy_shaxsning_shaxsiy_identifikatsion_raqami.Characters` |

## Format

Fourteen digits in five groups (Cabinet of Ministers Resolution No. 177 of 2022): a first digit from 1 to 6 for sex and century of birth, then groups for the date of birth and the issuing district, a three-digit sequence and a final check digit. The check-digit formula is not published, so check the length, the digits and the first digit's range.

## Validation rules

Fourteen digits: a first digit from 1 to 6 for sex and century of birth, then the date of birth, the issuing district, a sequence and a check digit. The check-digit formula is not published, so the length, the digits and the first digit's range are checked.

The rules run in order, and the first one broken is reported:

| Kind | Meaning for this identifier | Example input |
|---|---|---|
| `Characters` | a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol | `§1234567890123` |
| `Length` | too few or too many characters once separators are removed | `3123456789012` |
| `Structure` | a rule of the scheme is broken, such as an unassigned prefix, a reserved block, a region code that does not exist, or a serial that is never issued | `01234567890123` |

Nothing is repaired: a value is never trimmed, padded, re-cased or guessed. A value that breaks a
rule is reported, so the person who typed it can correct it.

## API

| Item | Purpose |
|---|---|
| `Validate(value string) error` | Check a value; on failure, return the `ErrorKind` of the rule it broke. |
| `IsValid(value string) bool` | Check a value when only yes or no matters. |
| `Compact(value string) string` | The normalized form that is validated and stored. |
| `OzbekistonJismoniyShaxsningShaxsiyIdentifikatsionRaqami` | A validated value: `Parse` (returns an error), `String`, `MarshalText`, `UnmarshalText`; comparable with `==`. |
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
- **Same as Rust.** Results match the Rust crate `ozbekiston-jismoniy-shaxsning-shaxsiy-identifikatsion-raqami` for every input.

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

- [Kun.uz: Where to find your PINFL](https://kun.uz/en/news/2026/01/26/how-to-find-your-pinfl)
- [Specification](spec/index.md)
- Lily Design System `ozbekiston-jismoniy-shaxsning-shaxsiy-identifikatsion-raqami-input` and `ozbekiston-jismoniy-shaxsning-shaxsiy-identifikatsion-raqami-view` components, whose documented format
  and validator this package follows.

## License

MIT, Apache-2.0, BSD-3-Clause, GPL-2.0-only, GPL-3.0-only, OGL-UK-3.0, CC-BY-SA-4.0; see [LICENSE.md](LICENSE.md).
