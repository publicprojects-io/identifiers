# al-kuwayt-al-raqm-al-madani-with-go

Validate the **Civil ID Number** of **Kuwait** — الرقم المدني (al-Raqm al-Madanī) (الكويت (al-Kuwayt)) — in Go.

- No runtime dependencies.
- One function to check a value, one type to carry a checked value.
- Every error names the rule that failed.
- Rules and worked examples are written down in a [specification](spec/index.md).
- The Go twin of the Rust crate [`al-kuwayt-al-raqm-al-madani`](https://github.com/publicprojects-io/al-kuwayt-al-raqm-al-madani/tree/main/implementations/rust): same rules, same results.

## Introduction

Twelve digits issued by the Public Authority for Civil Information (PACI): a century digit (2 for the 1900s, 3 for the 2000s), the date of birth as YYMMDD, a four-digit serial and a Modulus-11 check digit with weights 2 1 6 3 7 9 10 5 8 4 2. PACI does not publish the weights; they are the ones community validators agree on. The same number is the individual tax identification number.

**Where to find it:** Printed on the Kuwaiti Civil ID card for citizens and residents, and shown in the Kuwait Mobile ID and Sahel apps.

| | |
|---|---|
| Country | Kuwait (الكويت (al-Kuwayt)), ISO 3166 code `KW` |
| Identifier | Civil ID Number |
| Native name | الرقم المدني (al-Raqm al-Madanī) |
| Check digit | yes, verified by this package |

People mistype identifiers. A check digit, where the scheme has one, catches most single-digit
mistakes and swapped neighbours; format and date rules catch much of the rest. Validating at
the point of entry turns a silent data-quality problem into an immediate, specific message.

Validation is not verification. A valid value is well formed; only the issuing authority can say
whether it was issued, and to whom.

## Installation

```sh
go get github.com/publicprojects-io/al-kuwayt-al-raqm-al-madani/implementations/go
```

The module needs Go 1.22 or later. Import it as `al_kuwayt_al_raqm_al_madani "github.com/publicprojects-io/al-kuwayt-al-raqm-al-madani/implementations/go"`.

## Quick start

```go
// A well-formed value passes.
al_kuwayt_al_raqm_al_madani.Validate("290011501239") // nil
al_kuwayt_al_raqm_al_madani.IsValid("290011501239") // true

// A malformed value fails with the rule it broke.
errors.Is(al_kuwayt_al_raqm_al_madani.Validate("§90011501239"), al_kuwayt_al_raqm_al_madani.Characters) // true
```

## Tutorial

### 1. Validate what the user typed

```go
package main

import (
	"fmt"

	al_kuwayt_al_raqm_al_madani "github.com/publicprojects-io/al-kuwayt-al-raqm-al-madani/implementations/go"
)

func main() {
	typed := "290011501239"
	if err := al_kuwayt_al_raqm_al_madani.Validate(typed); err == nil {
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

	al_kuwayt_al_raqm_al_madani "github.com/publicprojects-io/al-kuwayt-al-raqm-al-madani/implementations/go"
)

func main() {
	message := func(err error) string {
		switch {
		case errors.Is(err, al_kuwayt_al_raqm_al_madani.Characters):
			return "This number contains characters that are not allowed."
		case errors.Is(err, al_kuwayt_al_raqm_al_madani.Length):
			return "This number has the wrong number of characters."
		case errors.Is(err, al_kuwayt_al_raqm_al_madani.Checksum):
			return "This number looks mistyped: its check digit does not match."
		case errors.Is(err, al_kuwayt_al_raqm_al_madani.Date):
			return "The date of birth in this number is not a real date."
		case errors.Is(err, al_kuwayt_al_raqm_al_madani.Structure):
			return "This number does not follow the issuing rules."
		}
		return "This number is not valid."
	}

	fmt.Println(message(al_kuwayt_al_raqm_al_madani.Validate("§90011501239")))
	// Output:
	// This number contains characters that are not allowed.
}
```

### 3. Keep the validated value

```go
package main

import (
	"fmt"

	al_kuwayt_al_raqm_al_madani "github.com/publicprojects-io/al-kuwayt-al-raqm-al-madani/implementations/go"
)

func main() {
	id, err := al_kuwayt_al_raqm_al_madani.Parse("290011501239")
	if err != nil {
		panic(err)
	}
	fmt.Println(id)
	fmt.Printf("stored %d characters\n", len(id.String()))
	// Output:
	// 290011501239
	// stored 12 characters
}
```

### 4. Normalize before storing

```go
package main

import (
	"fmt"

	al_kuwayt_al_raqm_al_madani "github.com/publicprojects-io/al-kuwayt-al-raqm-al-madani/implementations/go"
)

func main() {
	fmt.Println(al_kuwayt_al_raqm_al_madani.Compact("290011501239"))
	// Output:
	// 290011501239
}
```

### 5. Check many values at once

```go
package main

import (
	"fmt"

	al_kuwayt_al_raqm_al_madani "github.com/publicprojects-io/al-kuwayt-al-raqm-al-madani/implementations/go"
)

func main() {
	inputs := []string{"290011501239", "§90011501239", ""}
	var accepted []string
	problems := 0
	for _, value := range inputs {
		if al_kuwayt_al_raqm_al_madani.IsValid(value) {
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

	al_kuwayt_al_raqm_al_madani "github.com/publicprojects-io/al-kuwayt-al-raqm-al-madani/implementations/go"
)

func main() {
	_, err := al_kuwayt_al_raqm_al_madani.Parse("§90011501239")
	var kind al_kuwayt_al_raqm_al_madani.ErrorKind
	fmt.Println(errors.As(err, &kind), kind == al_kuwayt_al_raqm_al_madani.Characters)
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
| `290011501239` | `nil` |
| `29001150123` | `al_kuwayt_al_raqm_al_madani.Length` |
| `190011501239` | `al_kuwayt_al_raqm_al_madani.Structure` |
| `290013501239` | `al_kuwayt_al_raqm_al_madani.Date` |
| `290011501238` | `al_kuwayt_al_raqm_al_madani.Checksum` |
| `290011501247` | `nil` |
| `000000000027` | `al_kuwayt_al_raqm_al_madani.Structure` |
| `§90011501239` | `al_kuwayt_al_raqm_al_madani.Characters` |

## Format

Twelve digits issued by the Public Authority for Civil Information (PACI): a century digit (2 for the 1900s, 3 for the 2000s), the date of birth as YYMMDD, a four-digit serial and a Modulus-11 check digit with weights 2 1 6 3 7 9 10 5 8 4 2. PACI does not publish the weights; they are the ones community validators agree on. The same number is the individual tax identification number.

## Validation rules

Twelve digits: a century digit (2 for the 1900s, 3 for the 2000s), the date of birth as YYMMDD, a four-digit serial and a check digit: the first eleven digits times 2 1 6 3 7 9 10 5 8 4 2, summed, modulo 11, subtracted from 11. A result of 10 or 11 is never issued. The Public Authority for Civil Information does not publish the weights; they are the ones community validators agree on, so a checksum failure deserves a second look.

The rules run in order, and the first one broken is reported:

| Kind | Meaning for this identifier | Example input |
|---|---|---|
| `Characters` | a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol | `§90011501239` |
| `Length` | too few or too many characters once separators are removed | `29001150123` |
| `Structure` | a rule of the scheme is broken, such as an unassigned prefix, a reserved block, a region code that does not exist, or a serial that is never issued | `190011501239` |
| `Date` | the embedded date of birth is not a real calendar date | `290013501239` |
| `Checksum` | the check digit or check letter does not match the rest of the number, which usually means a typing mistake | `290011501238` |

Nothing is repaired: a value is never trimmed, padded, re-cased or guessed. A value that breaks a
rule is reported, so the person who typed it can correct it.

## API

| Item | Purpose |
|---|---|
| `Validate(value string) error` | Check a value; on failure, return the `ErrorKind` of the rule it broke. |
| `IsValid(value string) bool` | Check a value when only yes or no matters. |
| `Compact(value string) string` | The normalized form that is validated and stored. |
| `AlKuwaytAlRaqmAlMadani` | A validated value: `Parse` (returns an error), `String`, `MarshalText`, `UnmarshalText`; comparable with `==`. |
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
- **Same as Rust.** Results match the Rust crate `al-kuwayt-al-raqm-al-madani` for every input.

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

- [National identification number](https://en.wikipedia.org/wiki/National_identification_number)
- [Specification](spec/index.md)
- Lily Design System `al-kuwayt-al-raqm-al-madani-input` and `al-kuwayt-al-raqm-al-madani-view` components, whose documented format
  and validator this package follows.

## License

MIT, Apache-2.0, BSD-3-Clause, GPL-2.0-only, GPL-3.0-only, OGL-UK-3.0, CC-BY-SA-4.0; see [LICENSE.md](LICENSE.md).
