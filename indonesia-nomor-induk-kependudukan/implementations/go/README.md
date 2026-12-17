# indonesia-nomor-induk-kependudukan-with-go

Validate the **Population Identification Number (NIK)** of **Indonesia** — Nomor Induk Kependudukan (NIK) (Indonesia) — in Go.

- No runtime dependencies.
- One function to check a value, one type to carry a checked value.
- Every error names the rule that failed.
- Rules and worked examples are written down in a [specification](spec/index.md).
- The Go twin of the Rust crate [`indonesia-nomor-induk-kependudukan`](https://github.com/publicprojects-io/indonesia-nomor-induk-kependudukan/tree/main/implementations/rust): same rules, same results.

## Introduction

Sixteen digits in the form PPKKCC-DDMMYY-NNNN: the first six digits encode province, regency/city, and sub-district of first registration; the next six encode date of birth (with 40 added to the day-of-month digits for a female holder, e.g. day 10 becomes 50); the final four digits are a sequence number disambiguating same-day-same-subdistrict registrations. No published check digit.

**Where to find it:** Printed on the Kartu Tanda Penduduk (KTP) national ID card, and required to enrol in BPJS Kesehatan, Indonesia's national government health-insurance body.

| | |
|---|---|
| Country | Indonesia, ISO 3166 code `ID` |
| Identifier | Population Identification Number (NIK) |
| Native name | Nomor Induk Kependudukan (NIK) |
| Check digit | none published; format rules only |

People mistype identifiers. A check digit, where the scheme has one, catches most single-digit
mistakes and swapped neighbours; format and date rules catch much of the rest. Validating at
the point of entry turns a silent data-quality problem into an immediate, specific message.

Validation is not verification. A valid value is well formed; only the issuing authority can say
whether it was issued, and to whom.

## Installation

```sh
go get github.com/publicprojects-io/indonesia-nomor-induk-kependudukan/implementations/go
```

The module needs Go 1.22 or later. Import it as `indonesia_nomor_induk_kependudukan "github.com/publicprojects-io/indonesia-nomor-induk-kependudukan/implementations/go"`.

## Quick start

```go
// A well-formed value passes.
indonesia_nomor_induk_kependudukan.Validate("3171 0145 0180 0001") // nil
indonesia_nomor_induk_kependudukan.IsValid("3171 0145 0180 0001") // true

// A malformed value fails with the rule it broke.
errors.Is(indonesia_nomor_induk_kependudukan.Validate("§171 0145 0180 0001"), indonesia_nomor_induk_kependudukan.Characters) // true
```

## Tutorial

### 1. Validate what the user typed

```go
package main

import (
	"fmt"

	indonesia_nomor_induk_kependudukan "github.com/publicprojects-io/indonesia-nomor-induk-kependudukan/implementations/go"
)

func main() {
	typed := "3171 0145 0180 0001"
	if err := indonesia_nomor_induk_kependudukan.Validate(typed); err == nil {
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

	indonesia_nomor_induk_kependudukan "github.com/publicprojects-io/indonesia-nomor-induk-kependudukan/implementations/go"
)

func main() {
	message := func(err error) string {
		switch {
		case errors.Is(err, indonesia_nomor_induk_kependudukan.Characters):
			return "This number contains characters that are not allowed."
		case errors.Is(err, indonesia_nomor_induk_kependudukan.Length):
			return "This number has the wrong number of characters."
		case errors.Is(err, indonesia_nomor_induk_kependudukan.Checksum):
			return "This number looks mistyped: its check digit does not match."
		case errors.Is(err, indonesia_nomor_induk_kependudukan.Date):
			return "The date of birth in this number is not a real date."
		case errors.Is(err, indonesia_nomor_induk_kependudukan.Structure):
			return "This number does not follow the issuing rules."
		}
		return "This number is not valid."
	}

	fmt.Println(message(indonesia_nomor_induk_kependudukan.Validate("§171 0145 0180 0001")))
	// Output:
	// This number contains characters that are not allowed.
}
```

### 3. Keep the validated value

```go
package main

import (
	"fmt"

	indonesia_nomor_induk_kependudukan "github.com/publicprojects-io/indonesia-nomor-induk-kependudukan/implementations/go"
)

func main() {
	id, err := indonesia_nomor_induk_kependudukan.Parse("3171 0145 0180 0001")
	if err != nil {
		panic(err)
	}
	fmt.Println(id)
	fmt.Printf("stored %d characters\n", len(id.String()))
	// Output:
	// 3171014501800001
	// stored 16 characters
}
```

### 4. Normalize before storing

```go
package main

import (
	"fmt"

	indonesia_nomor_induk_kependudukan "github.com/publicprojects-io/indonesia-nomor-induk-kependudukan/implementations/go"
)

func main() {
	fmt.Println(indonesia_nomor_induk_kependudukan.Compact("3171 0145 0180 0001"))
	// Output:
	// 3171014501800001
}
```

### 5. Check many values at once

```go
package main

import (
	"fmt"

	indonesia_nomor_induk_kependudukan "github.com/publicprojects-io/indonesia-nomor-induk-kependudukan/implementations/go"
)

func main() {
	inputs := []string{"3171 0145 0180 0001", "§171 0145 0180 0001", ""}
	var accepted []string
	problems := 0
	for _, value := range inputs {
		if indonesia_nomor_induk_kependudukan.IsValid(value) {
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

	indonesia_nomor_induk_kependudukan "github.com/publicprojects-io/indonesia-nomor-induk-kependudukan/implementations/go"
)

func main() {
	_, err := indonesia_nomor_induk_kependudukan.Parse("§171 0145 0180 0001")
	var kind indonesia_nomor_induk_kependudukan.ErrorKind
	fmt.Println(errors.As(err, &kind), kind == indonesia_nomor_induk_kependudukan.Characters)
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
| `3171 0145 0180 0001` | `nil` |
| `3171010110800001` | `nil` |
| `3171015110800001` | `nil` |
| `3171013110800001` | `nil` |
| `3171011113800001` | `indonesia_nomor_induk_kependudukan.Date` |
| `317101011080000` | `indonesia_nomor_induk_kependudukan.Length` |
| `0071014501800001` | `indonesia_nomor_induk_kependudukan.Structure` |
| `§171 0145 0180 0001` | `indonesia_nomor_induk_kependudukan.Characters` |

## Format

Sixteen digits in the form PPKKCC-DDMMYY-NNNN: the first six digits encode province, regency/city, and sub-district of first registration; the next six encode date of birth (with 40 added to the day-of-month digits for a female holder, e.g. day 10 becomes 50); the final four digits are a sequence number disambiguating same-day-same-subdistrict registrations. No published check digit.

## Validation rules

Sixteen digits: a region code (not 00 for the province), DDMMYY with 40 added to the day for a woman, and a four-digit sequence. No published check digit, so the date is the only other rule.

The rules run in order, and the first one broken is reported:

| Kind | Meaning for this identifier | Example input |
|---|---|---|
| `Characters` | a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol | `§171 0145 0180 0001` |
| `Length` | too few or too many characters once separators are removed | `317101011080000` |
| `Structure` | a rule of the scheme is broken, such as an unassigned prefix, a reserved block, a region code that does not exist, or a serial that is never issued | `0071014501800001` |
| `Date` | the embedded date of birth is not a real calendar date | `3171011113800001` |

Nothing is repaired: a value is never trimmed, padded, re-cased or guessed. A value that breaks a
rule is reported, so the person who typed it can correct it.

## API

| Item | Purpose |
|---|---|
| `Validate(value string) error` | Check a value; on failure, return the `ErrorKind` of the rule it broke. |
| `IsValid(value string) bool` | Check a value when only yes or no matters. |
| `Compact(value string) string` | The normalized form that is validated and stored. |
| `IndonesiaNomorIndukKependudukan` | A validated value: `Parse` (returns an error), `String`, `MarshalText`, `UnmarshalText`; comparable with `==`. |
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
- **Same as Rust.** Results match the Rust crate `indonesia-nomor-induk-kependudukan` for every input.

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

- [Nomor Induk Kependudukan](https://en.wikipedia.org/wiki/National_identification_number#Indonesia)
- [Specification](spec/index.md)
- Lily Design System `indonesia-nomor-induk-kependudukan-input` and `indonesia-nomor-induk-kependudukan-view` components, whose documented format
  and validator this package follows.

## License

MIT, Apache-2.0, BSD-3-Clause, GPL-2.0-only, GPL-3.0-only, OGL-UK-3.0, CC-BY-SA-4.0; see [LICENSE.md](LICENSE.md).
