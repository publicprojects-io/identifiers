# qazaqstan-zheke-saikestendiru-nomiri-with-go

Validate the **Individual Identification Number (IIN)** of **Kazakhstan** — Жеке сәйкестендіру нөмірі, ЖСН (Jeke säikestendıru nömırı) (Қазақстан (Qazaqstan)) — in Go.

- No runtime dependencies.
- One function to check a value, one type to carry a checked value.
- Every error names the rule that failed.
- Rules and worked examples are written down in a [specification](spec/index.md).
- The Go twin of the Rust crate [`qazaqstan-zheke-saikestendiru-nomiri`](https://github.com/publicprojects-io/qazaqstan-zheke-saikestendiru-nomiri/tree/main/implementations/rust): same rules, same results.

## Introduction

Twelve digits: the date of birth as YYMMDD, a digit for century and sex, a four-digit serial and a check digit. The check digit is the sum of the first eleven digits times the weights 1 to 11, modulo 11; if that is 10, repeat with the weights 3, 4, 5, 6, 7, 8, 9, 10, 11, 1, 2, and if it is 10 again the number is not issued.

**Where to find it:** Printed on the identity card and passport, and used as the personal tax number and in every eGov service.

| | |
|---|---|
| Country | Kazakhstan (Қазақстан (Qazaqstan)), ISO 3166 code `KZ` |
| Identifier | Individual Identification Number (IIN) |
| Native name | Жеке сәйкестендіру нөмірі, ЖСН (Jeke säikestendıru nömırı) |
| Check digit | yes, verified by this package |

People mistype identifiers. A check digit, where the scheme has one, catches most single-digit
mistakes and swapped neighbours; format and date rules catch much of the rest. Validating at
the point of entry turns a silent data-quality problem into an immediate, specific message.

Validation is not verification. A valid value is well formed; only the issuing authority can say
whether it was issued, and to whom.

## Installation

```sh
go get github.com/publicprojects-io/qazaqstan-zheke-saikestendiru-nomiri/implementations/go
```

The module needs Go 1.22 or later. Import it as `qazaqstan_zheke_saikestendiru_nomiri "github.com/publicprojects-io/qazaqstan-zheke-saikestendiru-nomiri/implementations/go"`.

## Quick start

```go
// A well-formed value passes.
qazaqstan_zheke_saikestendiru_nomiri.Validate("950101300016") // nil
qazaqstan_zheke_saikestendiru_nomiri.IsValid("950101300016") // true

// A malformed value fails with the rule it broke.
errors.Is(qazaqstan_zheke_saikestendiru_nomiri.Validate("§50101300016"), qazaqstan_zheke_saikestendiru_nomiri.Characters) // true
```

## Tutorial

### 1. Validate what the user typed

```go
package main

import (
	"fmt"

	qazaqstan_zheke_saikestendiru_nomiri "github.com/publicprojects-io/qazaqstan-zheke-saikestendiru-nomiri/implementations/go"
)

func main() {
	typed := "950101300016"
	if err := qazaqstan_zheke_saikestendiru_nomiri.Validate(typed); err == nil {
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

	qazaqstan_zheke_saikestendiru_nomiri "github.com/publicprojects-io/qazaqstan-zheke-saikestendiru-nomiri/implementations/go"
)

func main() {
	message := func(err error) string {
		switch {
		case errors.Is(err, qazaqstan_zheke_saikestendiru_nomiri.Characters):
			return "This number contains characters that are not allowed."
		case errors.Is(err, qazaqstan_zheke_saikestendiru_nomiri.Length):
			return "This number has the wrong number of characters."
		case errors.Is(err, qazaqstan_zheke_saikestendiru_nomiri.Checksum):
			return "This number looks mistyped: its check digit does not match."
		case errors.Is(err, qazaqstan_zheke_saikestendiru_nomiri.Date):
			return "The date of birth in this number is not a real date."
		case errors.Is(err, qazaqstan_zheke_saikestendiru_nomiri.Structure):
			return "This number does not follow the issuing rules."
		}
		return "This number is not valid."
	}

	fmt.Println(message(qazaqstan_zheke_saikestendiru_nomiri.Validate("§50101300016")))
	// Output:
	// This number contains characters that are not allowed.
}
```

### 3. Keep the validated value

```go
package main

import (
	"fmt"

	qazaqstan_zheke_saikestendiru_nomiri "github.com/publicprojects-io/qazaqstan-zheke-saikestendiru-nomiri/implementations/go"
)

func main() {
	id, err := qazaqstan_zheke_saikestendiru_nomiri.Parse("950101300016")
	if err != nil {
		panic(err)
	}
	fmt.Println(id)
	fmt.Printf("stored %d characters\n", len(id.String()))
	// Output:
	// 950101300016
	// stored 12 characters
}
```

### 4. Normalize before storing

```go
package main

import (
	"fmt"

	qazaqstan_zheke_saikestendiru_nomiri "github.com/publicprojects-io/qazaqstan-zheke-saikestendiru-nomiri/implementations/go"
)

func main() {
	fmt.Println(qazaqstan_zheke_saikestendiru_nomiri.Compact("950101300016"))
	// Output:
	// 950101300016
}
```

### 5. Check many values at once

```go
package main

import (
	"fmt"

	qazaqstan_zheke_saikestendiru_nomiri "github.com/publicprojects-io/qazaqstan-zheke-saikestendiru-nomiri/implementations/go"
)

func main() {
	inputs := []string{"950101300016", "§50101300016", ""}
	var accepted []string
	problems := 0
	for _, value := range inputs {
		if qazaqstan_zheke_saikestendiru_nomiri.IsValid(value) {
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

	qazaqstan_zheke_saikestendiru_nomiri "github.com/publicprojects-io/qazaqstan-zheke-saikestendiru-nomiri/implementations/go"
)

func main() {
	_, err := qazaqstan_zheke_saikestendiru_nomiri.Parse("§50101300016")
	var kind qazaqstan_zheke_saikestendiru_nomiri.ErrorKind
	fmt.Println(errors.As(err, &kind), kind == qazaqstan_zheke_saikestendiru_nomiri.Characters)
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
| `950101300016` | `nil` |
| `850101701234` | `qazaqstan_zheke_saikestendiru_nomiri.Structure` |
| `851301501234` | `qazaqstan_zheke_saikestendiru_nomiri.Date` |
| `8501015012` | `qazaqstan_zheke_saikestendiru_nomiri.Length` |
| `050101300016` | `qazaqstan_zheke_saikestendiru_nomiri.Checksum` |
| `§50101300016` | `qazaqstan_zheke_saikestendiru_nomiri.Characters` |

## Format

Twelve digits: the date of birth as YYMMDD, a digit for century and sex, a four-digit serial and a check digit. The check digit is the sum of the first eleven digits times the weights 1 to 11, modulo 11; if that is 10, repeat with the weights 3, 4, 5, 6, 7, 8, 9, 10, 11, 1, 2, and if it is 10 again the number is not issued.

## Validation rules

Twelve digits: YYMMDD, a century-and-sex digit 1 to 6 (1 and 2 the 1800s, 3 and 4 the 1900s, 5 and 6 the 2000s), four more digits, and a check: the first eleven digits times 1 to 11 modulo 11, or when that is 10 times 3 to 11, 1, 2 modulo 11; a check of 10 again is never issued.

The rules run in order, and the first one broken is reported:

| Kind | Meaning for this identifier | Example input |
|---|---|---|
| `Characters` | a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol | `§50101300016` |
| `Length` | too few or too many characters once separators are removed | `8501015012` |
| `Structure` | a rule of the scheme is broken, such as an unassigned prefix, a reserved block, a region code that does not exist, or a serial that is never issued | `850101701234` |
| `Date` | the embedded date of birth is not a real calendar date | `851301501234` |
| `Checksum` | the check digit or check letter does not match the rest of the number, which usually means a typing mistake | `050101300016` |

Nothing is repaired: a value is never trimmed, padded, re-cased or guessed. A value that breaks a
rule is reported, so the person who typed it can correct it.

## API

| Item | Purpose |
|---|---|
| `Validate(value string) error` | Check a value; on failure, return the `ErrorKind` of the rule it broke. |
| `IsValid(value string) bool` | Check a value when only yes or no matters. |
| `Compact(value string) string` | The normalized form that is validated and stored. |
| `QazaqstanZhekeSaikestendiruNomiri` | A validated value: `Parse` (returns an error), `String`, `MarshalText`, `UnmarshalText`; comparable with `==`. |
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
- **Same as Rust.** Results match the Rust crate `qazaqstan-zheke-saikestendiru-nomiri` for every input.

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

- [OECD: Kazakhstan TIN](https://www.oecd.org/tax/automatic-exchange/crs-implementation-and-assistance/tax-identification-numbers/Kazakhstan-TIN.pdf)
- [Specification](spec/index.md)
- Lily Design System `qazaqstan-zheke-saikestendiru-nomiri-input` and `qazaqstan-zheke-saikestendiru-nomiri-view` components, whose documented format
  and validator this package follows.

## License

MIT, Apache-2.0, BSD-3-Clause, GPL-2.0-only, GPL-3.0-only, OGL-UK-3.0, CC-BY-SA-4.0; see [LICENSE.md](LICENSE.md).
