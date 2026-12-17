# lietuva-asmens-kodas-with-go

Validate the **Personal Code** of **Lithuania** — Asmens kodas (AK) (Lietuva) — in Go.

- No runtime dependencies.
- One function to check a value, one type to carry a checked value.
- Every error names the rule that failed.
- Rules and worked examples are written down in a [specification](spec/index.md).
- The Go twin of the Rust crate [`lietuva-asmens-kodas`](https://github.com/publicprojects-io/lietuva-asmens-kodas/tree/main/implementations/rust): same rules, same results.

## Introduction

Eleven digits in the form GYYMMDDNNNC: G encodes sex and century of birth (3/5 for men born in the 20th/21st century, 4/6 for women born in the 20th/21st century); YYMMDD is the date of birth; NNN is a serial number; and C is a Modulus-11 check digit.

**Where to find it:** Lithuanian ID card (Asmens tapatybės kortelė), passport, driving licence, residence permit, and most government correspondence.

| | |
|---|---|
| Country | Lithuania (Lietuva), ISO 3166 code `LT` |
| Identifier | Personal Code |
| Native name | Asmens kodas (AK) |
| Check digit | yes, verified by this package |

People mistype identifiers. A check digit, where the scheme has one, catches most single-digit
mistakes and swapped neighbours; format and date rules catch much of the rest. Validating at
the point of entry turns a silent data-quality problem into an immediate, specific message.

Validation is not verification. A valid value is well formed; only the issuing authority can say
whether it was issued, and to whom.

## Installation

```sh
go get github.com/publicprojects-io/lietuva-asmens-kodas/implementations/go
```

The module needs Go 1.22 or later. Import it as `lietuva_asmens_kodas "github.com/publicprojects-io/lietuva-asmens-kodas/implementations/go"`.

## Quick start

```go
// A well-formed value passes.
lietuva_asmens_kodas.Validate("33309240064") // nil
lietuva_asmens_kodas.IsValid("33309240064") // true

// A malformed value fails with the rule it broke.
errors.Is(lietuva_asmens_kodas.Validate("§3309240064"), lietuva_asmens_kodas.Characters) // true
```

## Tutorial

### 1. Validate what the user typed

```go
package main

import (
	"fmt"

	lietuva_asmens_kodas "github.com/publicprojects-io/lietuva-asmens-kodas/implementations/go"
)

func main() {
	typed := "33309240064"
	if err := lietuva_asmens_kodas.Validate(typed); err == nil {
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

	lietuva_asmens_kodas "github.com/publicprojects-io/lietuva-asmens-kodas/implementations/go"
)

func main() {
	message := func(err error) string {
		switch {
		case errors.Is(err, lietuva_asmens_kodas.Characters):
			return "This number contains characters that are not allowed."
		case errors.Is(err, lietuva_asmens_kodas.Length):
			return "This number has the wrong number of characters."
		case errors.Is(err, lietuva_asmens_kodas.Checksum):
			return "This number looks mistyped: its check digit does not match."
		case errors.Is(err, lietuva_asmens_kodas.Date):
			return "The date of birth in this number is not a real date."
		case errors.Is(err, lietuva_asmens_kodas.Structure):
			return "This number does not follow the issuing rules."
		}
		return "This number is not valid."
	}

	fmt.Println(message(lietuva_asmens_kodas.Validate("§3309240064")))
	// Output:
	// This number contains characters that are not allowed.
}
```

### 3. Keep the validated value

```go
package main

import (
	"fmt"

	lietuva_asmens_kodas "github.com/publicprojects-io/lietuva-asmens-kodas/implementations/go"
)

func main() {
	id, err := lietuva_asmens_kodas.Parse("33309240064")
	if err != nil {
		panic(err)
	}
	fmt.Println(id)
	fmt.Printf("stored %d characters\n", len(id.String()))
	// Output:
	// 33309240064
	// stored 11 characters
}
```

### 4. Normalize before storing

```go
package main

import (
	"fmt"

	lietuva_asmens_kodas "github.com/publicprojects-io/lietuva-asmens-kodas/implementations/go"
)

func main() {
	fmt.Println(lietuva_asmens_kodas.Compact("33309240064"))
	// Output:
	// 33309240064
}
```

### 5. Check many values at once

```go
package main

import (
	"fmt"

	lietuva_asmens_kodas "github.com/publicprojects-io/lietuva-asmens-kodas/implementations/go"
)

func main() {
	inputs := []string{"33309240064", "§3309240064", ""}
	var accepted []string
	problems := 0
	for _, value := range inputs {
		if lietuva_asmens_kodas.IsValid(value) {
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

	lietuva_asmens_kodas "github.com/publicprojects-io/lietuva-asmens-kodas/implementations/go"
)

func main() {
	_, err := lietuva_asmens_kodas.Parse("§3309240064")
	var kind lietuva_asmens_kodas.ErrorKind
	fmt.Println(errors.As(err, &kind), kind == lietuva_asmens_kodas.Characters)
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
| `33309240064` | `nil` |
| `39001010841` | `nil` |
| `39001010590` | `nil` |
| `3900101000` | `lietuva_asmens_kodas.Length` |
| `3900101000x` | `lietuva_asmens_kodas.Characters` |
| `03309240064` | `lietuva_asmens_kodas.Structure` |
| `33319240064` | `lietuva_asmens_kodas.Date` |
| `13309240064` | `lietuva_asmens_kodas.Checksum` |
| `§3309240064` | `lietuva_asmens_kodas.Characters` |

## Format

11 digits in the format GYYMMDDNNNC: G encodes sex and century (4 or 6 women, 3 or 5 men), YYMMDD is the date of birth, NNN is a serial, C is the check digit.

## Validation rules

Eleven digits with the Estonian layout and check: a century-and-sex digit 1 to 6 (1 and 2 for the 1800s, 3 and 4 for the 1900s, 5 and 6 for the 2000s), YYMMDD, a serial, and the same two-pass Modulus-11 check (weights 1 2 3 4 5 6 7 8 9 1, then 3 4 5 6 7 8 9 1 2 3).

The rules run in order, and the first one broken is reported:

| Kind | Meaning for this identifier | Example input |
|---|---|---|
| `Characters` | a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol | `3900101000x` |
| `Length` | too few or too many characters once separators are removed | `3900101000` |
| `Structure` | a rule of the scheme is broken, such as an unassigned prefix, a reserved block, a region code that does not exist, or a serial that is never issued | `03309240064` |
| `Date` | the embedded date of birth is not a real calendar date | `33319240064` |
| `Checksum` | the check digit or check letter does not match the rest of the number, which usually means a typing mistake | `13309240064` |

Nothing is repaired: a value is never trimmed, padded, re-cased or guessed. A value that breaks a
rule is reported, so the person who typed it can correct it.

## API

| Item | Purpose |
|---|---|
| `Validate(value string) error` | Check a value; on failure, return the `ErrorKind` of the rule it broke. |
| `IsValid(value string) bool` | Check a value when only yes or no matters. |
| `Compact(value string) string` | The normalized form that is validated and stored. |
| `LietuvaAsmensKodas` | A validated value: `Parse` (returns an error), `String`, `MarshalText`, `UnmarshalText`; comparable with `==`. |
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
- **Same as Rust.** Results match the Rust crate `lietuva-asmens-kodas` for every input.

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

- [National identification number — Lithuania](https://en.wikipedia.org/wiki/National_identification_number#Lithuania)
- [Specification](spec/index.md)
- Lily Design System `lietuva-asmens-kodas-input` and `lietuva-asmens-kodas-view` components, whose documented format
  and validator this package follows.

## License

MIT, Apache-2.0, BSD-3-Clause, GPL-2.0-only, GPL-3.0-only, OGL-UK-3.0, CC-BY-SA-4.0; see [LICENSE.md](LICENSE.md).
