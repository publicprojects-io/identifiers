# prathet-thai-lek-prajam-tua-prachachon-with-go

Validate the **National Identification Number** of **Thailand** — เลขประจำตัวประชาชน (Lek Prajam Tua Prachachon) (ประเทศไทย (Prathet Thai)) — in Go.

- No runtime dependencies.
- One function to check a value, one type to carry a checked value.
- Every error names the rule that failed.
- Rules and worked examples are written down in a [specification](spec/index.md).
- The Go twin of the Rust crate [`prathet-thai-lek-prajam-tua-prachachon`](https://github.com/publicprojects-io/prathet-thai-lek-prajam-tua-prachachon/tree/main/implementations/rust): same rules, same results.

## Introduction

Thirteen digits. Digit 1 denotes registration category; digits 2-5 denote the district/province office of registration; digits 6-10 form a serial number; digits 11-12 are a sequence number; digit 13 is a Modulus-11 check digit computed over the first twelve digits.

**Where to find it:** Printed on the Thai National ID Card (บัตรประจำตัวประชาชน) and required to register for the Universal Coverage Scheme (the "Gold Card"), Thailand's national health-insurance system.

| | |
|---|---|
| Country | Thailand (ประเทศไทย (Prathet Thai)), ISO 3166 code `TH` |
| Identifier | National Identification Number |
| Native name | เลขประจำตัวประชาชน (Lek Prajam Tua Prachachon) |
| Check digit | yes, verified by this package |

People mistype identifiers. A check digit, where the scheme has one, catches most single-digit
mistakes and swapped neighbours; format and date rules catch much of the rest. Validating at
the point of entry turns a silent data-quality problem into an immediate, specific message.

Validation is not verification. A valid value is well formed; only the issuing authority can say
whether it was issued, and to whom.

## Installation

```sh
go get github.com/publicprojects-io/prathet-thai-lek-prajam-tua-prachachon/implementations/go
```

The module needs Go 1.22 or later. Import it as `prathet_thai_lek_prajam_tua_prachachon "github.com/publicprojects-io/prathet-thai-lek-prajam-tua-prachachon/implementations/go"`.

## Quick start

```go
// A well-formed value passes.
prathet_thai_lek_prajam_tua_prachachon.Validate("1-1017-00203-51-4") // nil
prathet_thai_lek_prajam_tua_prachachon.IsValid("1-1017-00203-51-4") // true

// A malformed value fails with the rule it broke.
errors.Is(prathet_thai_lek_prajam_tua_prachachon.Validate("§-1017-00203-51-4"), prathet_thai_lek_prajam_tua_prachachon.Characters) // true
```

## Tutorial

### 1. Validate what the user typed

```go
package main

import (
	"fmt"

	prathet_thai_lek_prajam_tua_prachachon "github.com/publicprojects-io/prathet-thai-lek-prajam-tua-prachachon/implementations/go"
)

func main() {
	typed := "1-1017-00203-51-4"
	if err := prathet_thai_lek_prajam_tua_prachachon.Validate(typed); err == nil {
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

	prathet_thai_lek_prajam_tua_prachachon "github.com/publicprojects-io/prathet-thai-lek-prajam-tua-prachachon/implementations/go"
)

func main() {
	message := func(err error) string {
		switch {
		case errors.Is(err, prathet_thai_lek_prajam_tua_prachachon.Characters):
			return "This number contains characters that are not allowed."
		case errors.Is(err, prathet_thai_lek_prajam_tua_prachachon.Length):
			return "This number has the wrong number of characters."
		case errors.Is(err, prathet_thai_lek_prajam_tua_prachachon.Checksum):
			return "This number looks mistyped: its check digit does not match."
		case errors.Is(err, prathet_thai_lek_prajam_tua_prachachon.Date):
			return "The date of birth in this number is not a real date."
		case errors.Is(err, prathet_thai_lek_prajam_tua_prachachon.Structure):
			return "This number does not follow the issuing rules."
		}
		return "This number is not valid."
	}

	fmt.Println(message(prathet_thai_lek_prajam_tua_prachachon.Validate("§-1017-00203-51-4")))
	// Output:
	// This number contains characters that are not allowed.
}
```

### 3. Keep the validated value

```go
package main

import (
	"fmt"

	prathet_thai_lek_prajam_tua_prachachon "github.com/publicprojects-io/prathet-thai-lek-prajam-tua-prachachon/implementations/go"
)

func main() {
	id, err := prathet_thai_lek_prajam_tua_prachachon.Parse("1-1017-00203-51-4")
	if err != nil {
		panic(err)
	}
	fmt.Println(id)
	fmt.Printf("stored %d characters\n", len(id.String()))
	// Output:
	// 1101700203514
	// stored 13 characters
}
```

### 4. Normalize before storing

```go
package main

import (
	"fmt"

	prathet_thai_lek_prajam_tua_prachachon "github.com/publicprojects-io/prathet-thai-lek-prajam-tua-prachachon/implementations/go"
)

func main() {
	fmt.Println(prathet_thai_lek_prajam_tua_prachachon.Compact("1-1017-00203-51-4"))
	// Output:
	// 1101700203514
}
```

### 5. Check many values at once

```go
package main

import (
	"fmt"

	prathet_thai_lek_prajam_tua_prachachon "github.com/publicprojects-io/prathet-thai-lek-prajam-tua-prachachon/implementations/go"
)

func main() {
	inputs := []string{"1-1017-00203-51-4", "§-1017-00203-51-4", ""}
	var accepted []string
	problems := 0
	for _, value := range inputs {
		if prathet_thai_lek_prajam_tua_prachachon.IsValid(value) {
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

	prathet_thai_lek_prajam_tua_prachachon "github.com/publicprojects-io/prathet-thai-lek-prajam-tua-prachachon/implementations/go"
)

func main() {
	_, err := prathet_thai_lek_prajam_tua_prachachon.Parse("§-1017-00203-51-4")
	var kind prathet_thai_lek_prajam_tua_prachachon.ErrorKind
	fmt.Println(errors.As(err, &kind), kind == prathet_thai_lek_prajam_tua_prachachon.Characters)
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
| `1-1017-00203-51-4` | `nil` |
| `1-1017-00207-03-0` | `nil` |
| `1-1017-00207-03` | `prathet_thai_lek_prajam_tua_prachachon.Length` |
| `0101700203514` | `prathet_thai_lek_prajam_tua_prachachon.Checksum` |
| `§-1017-00203-51-4` | `prathet_thai_lek_prajam_tua_prachachon.Characters` |

## Format

Thirteen digits. Digit 1 denotes registration category; digits 2-5 denote the district/province office of registration; digits 6-10 form a serial number; digits 11-12 are a sequence number; digit 13 is a Modulus-11 check digit computed over the first twelve digits.

## Validation rules

Thirteen digits, the last (11 minus the first twelve times 13 down to 2, modulo 11) modulo 10.

The rules run in order, and the first one broken is reported:

| Kind | Meaning for this identifier | Example input |
|---|---|---|
| `Characters` | a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol | `§-1017-00203-51-4` |
| `Length` | too few or too many characters once separators are removed | `1-1017-00207-03` |
| `Checksum` | the check digit or check letter does not match the rest of the number, which usually means a typing mistake | `0101700203514` |

Nothing is repaired: a value is never trimmed, padded, re-cased or guessed. A value that breaks a
rule is reported, so the person who typed it can correct it.

## API

| Item | Purpose |
|---|---|
| `Validate(value string) error` | Check a value; on failure, return the `ErrorKind` of the rule it broke. |
| `IsValid(value string) bool` | Check a value when only yes or no matters. |
| `Compact(value string) string` | The normalized form that is validated and stored. |
| `PrathetThaiLekPrajamTuaPrachachon` | A validated value: `Parse` (returns an error), `String`, `MarshalText`, `UnmarshalText`; comparable with `==`. |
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
- **Same as Rust.** Results match the Rust crate `prathet-thai-lek-prajam-tua-prachachon` for every input.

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

- [Thai identity card](https://en.wikipedia.org/wiki/Thai_identity_card)
- [Specification](spec/index.md)
- Lily Design System `prathet-thai-lek-prajam-tua-prachachon-input` and `prathet-thai-lek-prajam-tua-prachachon-view` components, whose documented format
  and validator this package follows.

## License

MIT, Apache-2.0, BSD-3-Clause, GPL-2.0-only, GPL-3.0-only, OGL-UK-3.0, CC-BY-SA-4.0; see [LICENSE.md](LICENSE.md).
