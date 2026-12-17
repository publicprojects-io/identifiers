# slovenija-emso-with-go

Validate the **Unique Master Citizen Number (EMŠO)** of **Slovenia** — Enotna Matična Številka Občana (EMŠO) (Slovenija) — in Go.

- No runtime dependencies.
- One function to check a value, one type to carry a checked value.
- Every error names the rule that failed.
- Rules and worked examples are written down in a [specification](spec/index.md).
- The Go twin of the Rust crate [`slovenija-emso`](https://github.com/publicprojects-io/slovenija-emso/tree/main/implementations/rust): same rules, same results.

## Introduction

Thirteen digits in the form DDMMYYY-RR-GGGC: seven-digit date of birth (last three digits of the year), a two-digit registry/republic code (50/59 for Slovenia after 18 February 1999, with 10–19 Bosnia and Herzegovina, 20–29 Montenegro, 30–39 Croatia, 40–49 Macedonia, 70–79 Serbia, 80–89 Autonomous Province of Vojvodina, 90–99 Kosovo for pre-1999 issuance), three digits combining sex and serial number (000–499 male, 500–999 female), and a weighted Modulus-11 check digit defined in Article 4 of the Regulation on the way of assigning the personal identification number.

**Where to find it:** Slovenian Personal Identity Card (Osebna izkaznica), passport, birth certificate, and tax records.

| | |
|---|---|
| Country | Slovenia (Slovenija), ISO 3166 code `SI` |
| Identifier | Unique Master Citizen Number (EMŠO) |
| Native name | Enotna Matična Številka Občana (EMŠO) |
| Check digit | yes, verified by this package |

People mistype identifiers. A check digit, where the scheme has one, catches most single-digit
mistakes and swapped neighbours; format and date rules catch much of the rest. Validating at
the point of entry turns a silent data-quality problem into an immediate, specific message.

Validation is not verification. A valid value is well formed; only the issuing authority can say
whether it was issued, and to whom.

## Installation

```sh
go get github.com/publicprojects-io/slovenija-emso/implementations/go
```

The module needs Go 1.22 or later. Import it as `slovenija_emso "github.com/publicprojects-io/slovenija-emso/implementations/go"`.

## Quick start

```go
// A well-formed value passes.
slovenija_emso.Validate("0101006500006") // nil
slovenija_emso.IsValid("0101006500006") // true

// A malformed value fails with the rule it broke.
errors.Is(slovenija_emso.Validate("§101006500006"), slovenija_emso.Characters) // true
```

## Tutorial

### 1. Validate what the user typed

```go
package main

import (
	"fmt"

	slovenija_emso "github.com/publicprojects-io/slovenija-emso/implementations/go"
)

func main() {
	typed := "0101006500006"
	if err := slovenija_emso.Validate(typed); err == nil {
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

	slovenija_emso "github.com/publicprojects-io/slovenija-emso/implementations/go"
)

func main() {
	message := func(err error) string {
		switch {
		case errors.Is(err, slovenija_emso.Characters):
			return "This number contains characters that are not allowed."
		case errors.Is(err, slovenija_emso.Length):
			return "This number has the wrong number of characters."
		case errors.Is(err, slovenija_emso.Checksum):
			return "This number looks mistyped: its check digit does not match."
		case errors.Is(err, slovenija_emso.Date):
			return "The date of birth in this number is not a real date."
		case errors.Is(err, slovenija_emso.Structure):
			return "This number does not follow the issuing rules."
		}
		return "This number is not valid."
	}

	fmt.Println(message(slovenija_emso.Validate("§101006500006")))
	// Output:
	// This number contains characters that are not allowed.
}
```

### 3. Keep the validated value

```go
package main

import (
	"fmt"

	slovenija_emso "github.com/publicprojects-io/slovenija-emso/implementations/go"
)

func main() {
	id, err := slovenija_emso.Parse("0101006500006")
	if err != nil {
		panic(err)
	}
	fmt.Println(id)
	fmt.Printf("stored %d characters\n", len(id.String()))
	// Output:
	// 0101006500006
	// stored 13 characters
}
```

### 4. Normalize before storing

```go
package main

import (
	"fmt"

	slovenija_emso "github.com/publicprojects-io/slovenija-emso/implementations/go"
)

func main() {
	fmt.Println(slovenija_emso.Compact("0101006500006"))
	// Output:
	// 0101006500006
}
```

### 5. Check many values at once

```go
package main

import (
	"fmt"

	slovenija_emso "github.com/publicprojects-io/slovenija-emso/implementations/go"
)

func main() {
	inputs := []string{"0101006500006", "§101006500006", ""}
	var accepted []string
	problems := 0
	for _, value := range inputs {
		if slovenija_emso.IsValid(value) {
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

	slovenija_emso "github.com/publicprojects-io/slovenija-emso/implementations/go"
)

func main() {
	_, err := slovenija_emso.Parse("§101006500006")
	var kind slovenija_emso.ErrorKind
	fmt.Println(errors.As(err, &kind), kind == slovenija_emso.Characters)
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
| `0101006500006` | `nil` |
| `0101006500007` | `slovenija_emso.Checksum` |
| `3102006500006` | `slovenija_emso.Date` |
| `010100650000` | `slovenija_emso.Length` |
| `010100650000x` | `slovenija_emso.Characters` |
| `2902000500004` | `nil` |
| `0101006500030` | `nil` |
| `0101006500090` | `slovenija_emso.Checksum` |
| `2902900500004` | `slovenija_emso.Date` |
| `§101006500006` | `slovenija_emso.Characters` |

## Format

13 digits: the first 7 are the date of birth (DDMMYYY), digits 8-9 the register, 10-12 a sex-and-serial component (000-499 male, 500-999 female), 13 a check digit.

## Validation rules

Thirteen digits: DDMMYYY (a three-digit year, 2000 to 2099 below 100 and 1000 to 1999 above), a two-digit region, a serial, and a check from weights 7 6 5 4 3 2 7 6 5 4 3 2 modulo 11 (11 minus the remainder; 11 gives 0, and 10 is never issued).

The rules run in order, and the first one broken is reported:

| Kind | Meaning for this identifier | Example input |
|---|---|---|
| `Characters` | a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol | `010100650000x` |
| `Length` | too few or too many characters once separators are removed | `010100650000` |
| `Date` | the embedded date of birth is not a real calendar date | `3102006500006` |
| `Checksum` | the check digit or check letter does not match the rest of the number, which usually means a typing mistake | `0101006500007` |

Nothing is repaired: a value is never trimmed, padded, re-cased or guessed. A value that breaks a
rule is reported, so the person who typed it can correct it.

## API

| Item | Purpose |
|---|---|
| `Validate(value string) error` | Check a value; on failure, return the `ErrorKind` of the rule it broke. |
| `IsValid(value string) bool` | Check a value when only yes or no matters. |
| `Compact(value string) string` | The normalized form that is validated and stored. |
| `SlovenijaEmso` | A validated value: `Parse` (returns an error), `String`, `MarshalText`, `UnmarshalText`; comparable with `==`. |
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
- **Same as Rust.** Results match the Rust crate `slovenija-emso` for every input.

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

- [Unique Master Citizen Number](https://en.wikipedia.org/wiki/Unique_Master_Citizen_Number)
- [Specification](spec/index.md)
- Lily Design System `slovenija-emso-input` and `slovenija-emso-view` components, whose documented format
  and validator this package follows.

## License

MIT, Apache-2.0, BSD-3-Clause, GPL-2.0-only, GPL-3.0-only, OGL-UK-3.0, CC-BY-SA-4.0; see [LICENSE.md](LICENSE.md).
