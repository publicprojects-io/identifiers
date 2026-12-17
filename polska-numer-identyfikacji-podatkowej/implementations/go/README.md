# polska-numer-identyfikacji-podatkowej-with-go

Validate the **Tax Identification Number (NIP)** of **Poland** — Numer Identyfikacji Podatkowej (NIP) (Polska) — in Go.

- No runtime dependencies.
- One function to check a value, one type to carry a checked value.
- Every error names the rule that failed.
- Rules and worked examples are written down in a [specification](spec/index.md).
- The Go twin of the Rust crate [`polska-numer-identyfikacji-podatkowej`](https://github.com/publicprojects-io/polska-numer-identyfikacji-podatkowej/tree/main/implementations/rust): same rules, same results.

## Introduction

Ten numeric digits with a Modulus-11 weighted check digit, used by investment firms and the tax administration to identify a person or organisation for tax purposes.

**Where to find it:** NIP confirmation document, tax forms (PIT, including the PIT-8 issued by investment firms), invoices, and contracts.

| | |
|---|---|
| Country | Poland (Polska), ISO 3166 code `PL` |
| Identifier | Tax Identification Number (NIP) |
| Native name | Numer Identyfikacji Podatkowej (NIP) |
| Check digit | yes, verified by this package |

People mistype identifiers. A check digit, where the scheme has one, catches most single-digit
mistakes and swapped neighbours; format and date rules catch much of the rest. Validating at
the point of entry turns a silent data-quality problem into an immediate, specific message.

Validation is not verification. A valid value is well formed; only the issuing authority can say
whether it was issued, and to whom.

## Installation

```sh
go get github.com/publicprojects-io/polska-numer-identyfikacji-podatkowej/implementations/go
```

The module needs Go 1.22 or later. Import it as `polska_numer_identyfikacji_podatkowej "github.com/publicprojects-io/polska-numer-identyfikacji-podatkowej/implementations/go"`.

## Quick start

```go
// A well-formed value passes.
polska_numer_identyfikacji_podatkowej.Validate("123-456-32-18") // nil
polska_numer_identyfikacji_podatkowej.IsValid("123-456-32-18") // true

// A malformed value fails with the rule it broke.
errors.Is(polska_numer_identyfikacji_podatkowej.Validate("§23-456-32-18"), polska_numer_identyfikacji_podatkowej.Characters) // true
```

## Tutorial

### 1. Validate what the user typed

```go
package main

import (
	"fmt"

	polska_numer_identyfikacji_podatkowej "github.com/publicprojects-io/polska-numer-identyfikacji-podatkowej/implementations/go"
)

func main() {
	typed := "123-456-32-18"
	if err := polska_numer_identyfikacji_podatkowej.Validate(typed); err == nil {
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

	polska_numer_identyfikacji_podatkowej "github.com/publicprojects-io/polska-numer-identyfikacji-podatkowej/implementations/go"
)

func main() {
	message := func(err error) string {
		switch {
		case errors.Is(err, polska_numer_identyfikacji_podatkowej.Characters):
			return "This number contains characters that are not allowed."
		case errors.Is(err, polska_numer_identyfikacji_podatkowej.Length):
			return "This number has the wrong number of characters."
		case errors.Is(err, polska_numer_identyfikacji_podatkowej.Checksum):
			return "This number looks mistyped: its check digit does not match."
		case errors.Is(err, polska_numer_identyfikacji_podatkowej.Date):
			return "The date of birth in this number is not a real date."
		case errors.Is(err, polska_numer_identyfikacji_podatkowej.Structure):
			return "This number does not follow the issuing rules."
		}
		return "This number is not valid."
	}

	fmt.Println(message(polska_numer_identyfikacji_podatkowej.Validate("§23-456-32-18")))
	// Output:
	// This number contains characters that are not allowed.
}
```

### 3. Keep the validated value

```go
package main

import (
	"fmt"

	polska_numer_identyfikacji_podatkowej "github.com/publicprojects-io/polska-numer-identyfikacji-podatkowej/implementations/go"
)

func main() {
	id, err := polska_numer_identyfikacji_podatkowej.Parse("123-456-32-18")
	if err != nil {
		panic(err)
	}
	fmt.Println(id)
	fmt.Printf("stored %d characters\n", len(id.String()))
	// Output:
	// 1234563218
	// stored 10 characters
}
```

### 4. Normalize before storing

```go
package main

import (
	"fmt"

	polska_numer_identyfikacji_podatkowej "github.com/publicprojects-io/polska-numer-identyfikacji-podatkowej/implementations/go"
)

func main() {
	fmt.Println(polska_numer_identyfikacji_podatkowej.Compact("123-456-32-18"))
	// Output:
	// 1234563218
}
```

### 5. Check many values at once

```go
package main

import (
	"fmt"

	polska_numer_identyfikacji_podatkowej "github.com/publicprojects-io/polska-numer-identyfikacji-podatkowej/implementations/go"
)

func main() {
	inputs := []string{"123-456-32-18", "§23-456-32-18", ""}
	var accepted []string
	problems := 0
	for _, value := range inputs {
		if polska_numer_identyfikacji_podatkowej.IsValid(value) {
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

	polska_numer_identyfikacji_podatkowej "github.com/publicprojects-io/polska-numer-identyfikacji-podatkowej/implementations/go"
)

func main() {
	_, err := polska_numer_identyfikacji_podatkowej.Parse("§23-456-32-18")
	var kind polska_numer_identyfikacji_podatkowej.ErrorKind
	fmt.Println(errors.As(err, &kind), kind == polska_numer_identyfikacji_podatkowej.Characters)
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
| `123-456-32-18` | `nil` |
| `526-025-02-74` | `nil` |
| `526-025-02` | `polska_numer_identyfikacji_podatkowej.Length` |
| `0234563218` | `polska_numer_identyfikacji_podatkowej.Checksum` |
| `§23-456-32-18` | `polska_numer_identyfikacji_podatkowej.Characters` |

## Format

10 numeric digits used for tax identification.

## Validation rules

Ten digits, the tenth the first nine times 6 5 7 2 3 4 5 6 7 modulo 11 (10 is never issued).

The rules run in order, and the first one broken is reported:

| Kind | Meaning for this identifier | Example input |
|---|---|---|
| `Characters` | a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol | `§23-456-32-18` |
| `Length` | too few or too many characters once separators are removed | `526-025-02` |
| `Checksum` | the check digit or check letter does not match the rest of the number, which usually means a typing mistake | `0234563218` |

Nothing is repaired: a value is never trimmed, padded, re-cased or guessed. A value that breaks a
rule is reported, so the person who typed it can correct it.

## API

| Item | Purpose |
|---|---|
| `Validate(value string) error` | Check a value; on failure, return the `ErrorKind` of the rule it broke. |
| `IsValid(value string) bool` | Check a value when only yes or no matters. |
| `Compact(value string) string` | The normalized form that is validated and stored. |
| `PolskaNumerIdentyfikacjiPodatkowej` | A validated value: `Parse` (returns an error), `String`, `MarshalText`, `UnmarshalText`; comparable with `==`. |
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
- **Same as Rust.** Results match the Rust crate `polska-numer-identyfikacji-podatkowej` for every input.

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

- [National identification number — Poland](https://en.wikipedia.org/wiki/National_identification_number#Poland)
- [Specification](spec/index.md)
- Lily Design System `polska-numer-identyfikacji-podatkowej-input` and `polska-numer-identyfikacji-podatkowej-view` components, whose documented format
  and validator this package follows.

## License

MIT, Apache-2.0, BSD-3-Clause, GPL-2.0-only, GPL-3.0-only, OGL-UK-3.0, CC-BY-SA-4.0; see [LICENSE.md](LICENSE.md).
