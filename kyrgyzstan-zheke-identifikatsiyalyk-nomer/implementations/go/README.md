# kyrgyzstan-zheke-identifikatsiyalyk-nomer-with-go

Validate the **Personal Identification Number (PIN)** of **Kyrgyzstan** — Жеке идентификациялык номер / Персональный идентификационный номер (ПИН) (Кыргызстан (Kyrgyzstan)) — in Go.

- No runtime dependencies.
- One function to check a value, one type to carry a checked value.
- Every error names the rule that failed.
- Rules and worked examples are written down in a [specification](spec/index.md).
- The Go twin of the Rust crate [`kyrgyzstan-zheke-identifikatsiyalyk-nomer`](https://github.com/publicprojects-io/kyrgyzstan-zheke-identifikatsiyalyk-nomer/tree/main/implementations/rust): same rules, same results.

## Introduction

Fourteen digits: a sex digit (1 female, 2 male), the date of birth as DDMMYYYY, a registration sign, a three-digit serial and a check digit whose algorithm is not published. The same number is the individual's tax number (INN).

**Where to find it:** Printed on the Kyrgyz identity card and passport, and on birth certificates; used as the tax number on tax and social-insurance documents.

| | |
|---|---|
| Country | Kyrgyzstan (Кыргызстан (Kyrgyzstan)), ISO 3166 code `KG` |
| Identifier | Personal Identification Number (PIN) |
| Native name | Жеке идентификациялык номер / Персональный идентификационный номер (ПИН) |
| Check digit | none published; format rules only |

People mistype identifiers. A check digit, where the scheme has one, catches most single-digit
mistakes and swapped neighbours; format and date rules catch much of the rest. Validating at
the point of entry turns a silent data-quality problem into an immediate, specific message.

Validation is not verification. A valid value is well formed; only the issuing authority can say
whether it was issued, and to whom.

## Installation

```sh
go get github.com/publicprojects-io/kyrgyzstan-zheke-identifikatsiyalyk-nomer/implementations/go
```

The module needs Go 1.22 or later. Import it as `kyrgyzstan_zheke_identifikatsiyalyk_nomer "github.com/publicprojects-io/kyrgyzstan-zheke-identifikatsiyalyk-nomer/implementations/go"`.

## Quick start

```go
// A well-formed value passes.
kyrgyzstan_zheke_identifikatsiyalyk_nomer.Validate("21501199010012") // nil
kyrgyzstan_zheke_identifikatsiyalyk_nomer.IsValid("21501199010012") // true

// A malformed value fails with the rule it broke.
errors.Is(kyrgyzstan_zheke_identifikatsiyalyk_nomer.Validate("§1501199010012"), kyrgyzstan_zheke_identifikatsiyalyk_nomer.Characters) // true
```

## Tutorial

### 1. Validate what the user typed

```go
package main

import (
	"fmt"

	kyrgyzstan_zheke_identifikatsiyalyk_nomer "github.com/publicprojects-io/kyrgyzstan-zheke-identifikatsiyalyk-nomer/implementations/go"
)

func main() {
	typed := "21501199010012"
	if err := kyrgyzstan_zheke_identifikatsiyalyk_nomer.Validate(typed); err == nil {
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

	kyrgyzstan_zheke_identifikatsiyalyk_nomer "github.com/publicprojects-io/kyrgyzstan-zheke-identifikatsiyalyk-nomer/implementations/go"
)

func main() {
	message := func(err error) string {
		switch {
		case errors.Is(err, kyrgyzstan_zheke_identifikatsiyalyk_nomer.Characters):
			return "This number contains characters that are not allowed."
		case errors.Is(err, kyrgyzstan_zheke_identifikatsiyalyk_nomer.Length):
			return "This number has the wrong number of characters."
		case errors.Is(err, kyrgyzstan_zheke_identifikatsiyalyk_nomer.Checksum):
			return "This number looks mistyped: its check digit does not match."
		case errors.Is(err, kyrgyzstan_zheke_identifikatsiyalyk_nomer.Date):
			return "The date of birth in this number is not a real date."
		case errors.Is(err, kyrgyzstan_zheke_identifikatsiyalyk_nomer.Structure):
			return "This number does not follow the issuing rules."
		}
		return "This number is not valid."
	}

	fmt.Println(message(kyrgyzstan_zheke_identifikatsiyalyk_nomer.Validate("§1501199010012")))
	// Output:
	// This number contains characters that are not allowed.
}
```

### 3. Keep the validated value

```go
package main

import (
	"fmt"

	kyrgyzstan_zheke_identifikatsiyalyk_nomer "github.com/publicprojects-io/kyrgyzstan-zheke-identifikatsiyalyk-nomer/implementations/go"
)

func main() {
	id, err := kyrgyzstan_zheke_identifikatsiyalyk_nomer.Parse("21501199010012")
	if err != nil {
		panic(err)
	}
	fmt.Println(id)
	fmt.Printf("stored %d characters\n", len(id.String()))
	// Output:
	// 21501199010012
	// stored 14 characters
}
```

### 4. Normalize before storing

```go
package main

import (
	"fmt"

	kyrgyzstan_zheke_identifikatsiyalyk_nomer "github.com/publicprojects-io/kyrgyzstan-zheke-identifikatsiyalyk-nomer/implementations/go"
)

func main() {
	fmt.Println(kyrgyzstan_zheke_identifikatsiyalyk_nomer.Compact("21501199010012"))
	// Output:
	// 21501199010012
}
```

### 5. Check many values at once

```go
package main

import (
	"fmt"

	kyrgyzstan_zheke_identifikatsiyalyk_nomer "github.com/publicprojects-io/kyrgyzstan-zheke-identifikatsiyalyk-nomer/implementations/go"
)

func main() {
	inputs := []string{"21501199010012", "§1501199010012", ""}
	var accepted []string
	problems := 0
	for _, value := range inputs {
		if kyrgyzstan_zheke_identifikatsiyalyk_nomer.IsValid(value) {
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

	kyrgyzstan_zheke_identifikatsiyalyk_nomer "github.com/publicprojects-io/kyrgyzstan-zheke-identifikatsiyalyk-nomer/implementations/go"
)

func main() {
	_, err := kyrgyzstan_zheke_identifikatsiyalyk_nomer.Parse("§1501199010012")
	var kind kyrgyzstan_zheke_identifikatsiyalyk_nomer.ErrorKind
	fmt.Println(errors.As(err, &kind), kind == kyrgyzstan_zheke_identifikatsiyalyk_nomer.Characters)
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
| `21501199010012` | `nil` |
| `2150119901001` | `kyrgyzstan_zheke_identifikatsiyalyk_nomer.Length` |
| `01501199010012` | `kyrgyzstan_zheke_identifikatsiyalyk_nomer.Structure` |
| `23002199010012` | `kyrgyzstan_zheke_identifikatsiyalyk_nomer.Date` |
| `12902200050011` | `nil` |
| `§1501199010012` | `kyrgyzstan_zheke_identifikatsiyalyk_nomer.Characters` |

## Format

Fourteen digits: a sex digit (1 female, 2 male), the date of birth as DDMMYYYY, a registration sign, a three-digit serial and a check digit whose algorithm is not published. The same number is the individual's tax number (INN).

## Validation rules

Fourteen digits: a sex digit (1 female, 2 male), the date of birth as DDMMYYYY, a registration sign, a three-digit serial and a check digit whose algorithm is not published. The same number is the individual's tax number (INN); a legal entity's begins with 0.

The rules run in order, and the first one broken is reported:

| Kind | Meaning for this identifier | Example input |
|---|---|---|
| `Characters` | a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol | `§1501199010012` |
| `Length` | too few or too many characters once separators are removed | `2150119901001` |
| `Structure` | a rule of the scheme is broken, such as an unassigned prefix, a reserved block, a region code that does not exist, or a serial that is never issued | `01501199010012` |
| `Date` | the embedded date of birth is not a real calendar date | `23002199010012` |

Nothing is repaired: a value is never trimmed, padded, re-cased or guessed. A value that breaks a
rule is reported, so the person who typed it can correct it.

## API

| Item | Purpose |
|---|---|
| `Validate(value string) error` | Check a value; on failure, return the `ErrorKind` of the rule it broke. |
| `IsValid(value string) bool` | Check a value when only yes or no matters. |
| `Compact(value string) string` | The normalized form that is validated and stored. |
| `KyrgyzstanZhekeIdentifikatsiyalykNomer` | A validated value: `Parse` (returns an error), `String`, `MarshalText`, `UnmarshalText`; comparable with `==`. |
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
- **Same as Rust.** Results match the Rust crate `kyrgyzstan-zheke-identifikatsiyalyk-nomer` for every input.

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
- Lily Design System `kyrgyzstan-zheke-identifikatsiyalyk-nomer-input` and `kyrgyzstan-zheke-identifikatsiyalyk-nomer-view` components, whose documented format
  and validator this package follows.

## License

MIT, Apache-2.0, BSD-3-Clause, GPL-2.0-only, GPL-3.0-only, OGL-UK-3.0, CC-BY-SA-4.0; see [LICENSE.md](LICENSE.md).
