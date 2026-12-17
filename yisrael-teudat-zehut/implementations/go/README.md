# yisrael-teudat-zehut-with-go

Validate the **Israeli Identity Number** of **Israel** — תעודת זהות (Teudat Zehut) (ישראל (Yisrael)) — in Go.

- No runtime dependencies.
- One function to check a value, one type to carry a checked value.
- Every error names the rule that failed.
- Rules and worked examples are written down in a [specification](spec/index.md).
- The Go twin of the Rust crate [`yisrael-teudat-zehut`](https://github.com/publicprojects-io/yisrael-teudat-zehut/tree/main/implementations/rust): same rules, same results.

## Introduction

Nine digits (left-padded with zeros when shorter), with the ninth a Luhn (Modulus-10) check digit: digits alternate between weights of 1 and 2 from the left, any doubled product over 9 has its own two digits summed, and the total must be a multiple of 10. Every resident registers with a Kupat Cholim (statutory health fund) against this number.

**Where to find it:** Printed on the Teudat Zehut identity card and required to register with a Kupat Cholim (health fund) under Israel's National Health Insurance Law.

| | |
|---|---|
| Country | Israel (ישראל (Yisrael)), ISO 3166 code `IL` |
| Identifier | Israeli Identity Number |
| Native name | תעודת זהות (Teudat Zehut) |
| Check digit | yes, verified by this package |

People mistype identifiers. A check digit, where the scheme has one, catches most single-digit
mistakes and swapped neighbours; format and date rules catch much of the rest. Validating at
the point of entry turns a silent data-quality problem into an immediate, specific message.

Validation is not verification. A valid value is well formed; only the issuing authority can say
whether it was issued, and to whom.

## Installation

```sh
go get github.com/publicprojects-io/yisrael-teudat-zehut/implementations/go
```

The module needs Go 1.22 or later. Import it as `yisrael_teudat_zehut "github.com/publicprojects-io/yisrael-teudat-zehut/implementations/go"`.

## Quick start

```go
// A well-formed value passes.
yisrael_teudat_zehut.Validate("000000018") // nil
yisrael_teudat_zehut.IsValid("000000018") // true

// A malformed value fails with the rule it broke.
errors.Is(yisrael_teudat_zehut.Validate("§00000018"), yisrael_teudat_zehut.Characters) // true
```

## Tutorial

### 1. Validate what the user typed

```go
package main

import (
	"fmt"

	yisrael_teudat_zehut "github.com/publicprojects-io/yisrael-teudat-zehut/implementations/go"
)

func main() {
	typed := "000000018"
	if err := yisrael_teudat_zehut.Validate(typed); err == nil {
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

	yisrael_teudat_zehut "github.com/publicprojects-io/yisrael-teudat-zehut/implementations/go"
)

func main() {
	message := func(err error) string {
		switch {
		case errors.Is(err, yisrael_teudat_zehut.Characters):
			return "This number contains characters that are not allowed."
		case errors.Is(err, yisrael_teudat_zehut.Length):
			return "This number has the wrong number of characters."
		case errors.Is(err, yisrael_teudat_zehut.Checksum):
			return "This number looks mistyped: its check digit does not match."
		case errors.Is(err, yisrael_teudat_zehut.Date):
			return "The date of birth in this number is not a real date."
		case errors.Is(err, yisrael_teudat_zehut.Structure):
			return "This number does not follow the issuing rules."
		}
		return "This number is not valid."
	}

	fmt.Println(message(yisrael_teudat_zehut.Validate("§00000018")))
	// Output:
	// This number contains characters that are not allowed.
}
```

### 3. Keep the validated value

```go
package main

import (
	"fmt"

	yisrael_teudat_zehut "github.com/publicprojects-io/yisrael-teudat-zehut/implementations/go"
)

func main() {
	id, err := yisrael_teudat_zehut.Parse("000000018")
	if err != nil {
		panic(err)
	}
	fmt.Println(id)
	fmt.Printf("stored %d characters\n", len(id.String()))
	// Output:
	// 000000018
	// stored 9 characters
}
```

### 4. Normalize before storing

```go
package main

import (
	"fmt"

	yisrael_teudat_zehut "github.com/publicprojects-io/yisrael-teudat-zehut/implementations/go"
)

func main() {
	fmt.Println(yisrael_teudat_zehut.Compact("000000018"))
	// Output:
	// 000000018
}
```

### 5. Check many values at once

```go
package main

import (
	"fmt"

	yisrael_teudat_zehut "github.com/publicprojects-io/yisrael-teudat-zehut/implementations/go"
)

func main() {
	inputs := []string{"000000018", "§00000018", ""}
	var accepted []string
	problems := 0
	for _, value := range inputs {
		if yisrael_teudat_zehut.IsValid(value) {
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

	yisrael_teudat_zehut "github.com/publicprojects-io/yisrael-teudat-zehut/implementations/go"
)

func main() {
	_, err := yisrael_teudat_zehut.Parse("§00000018")
	var kind yisrael_teudat_zehut.ErrorKind
	fmt.Println(errors.As(err, &kind), kind == yisrael_teudat_zehut.Characters)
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
| `000000018` | `nil` |
| `123456782` | `nil` |
| `123456783` | `yisrael_teudat_zehut.Checksum` |
| `18` | `yisrael_teudat_zehut.Length` |
| `12345678x` | `yisrael_teudat_zehut.Characters` |
| `000000019` | `yisrael_teudat_zehut.Checksum` |
| `§00000018` | `yisrael_teudat_zehut.Characters` |

## Format

Nine digits (left-padded with zeros when shorter), with the ninth a Luhn (Modulus-10) check digit: digits alternate between weights of 1 and 2 from the left, any doubled product over 9 has its own two digits summed, and the total must be a multiple of 10.

## Validation rules

Nine digits (a shorter number is not padded): the digits times 1 2 1 2 ..., each product's digits added, the total divisible by 10.

The rules run in order, and the first one broken is reported:

| Kind | Meaning for this identifier | Example input |
|---|---|---|
| `Characters` | a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol | `12345678x` |
| `Length` | too few or too many characters once separators are removed | `18` |
| `Checksum` | the check digit or check letter does not match the rest of the number, which usually means a typing mistake | `123456783` |

Nothing is repaired: a value is never trimmed, padded, re-cased or guessed. A value that breaks a
rule is reported, so the person who typed it can correct it.

## API

| Item | Purpose |
|---|---|
| `Validate(value string) error` | Check a value; on failure, return the `ErrorKind` of the rule it broke. |
| `IsValid(value string) bool` | Check a value when only yes or no matters. |
| `Compact(value string) string` | The normalized form that is validated and stored. |
| `YisraelTeudatZehut` | A validated value: `Parse` (returns an error), `String`, `MarshalText`, `UnmarshalText`; comparable with `==`. |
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
- **Same as Rust.** Results match the Rust crate `yisrael-teudat-zehut` for every input.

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

- [Israeli identity card](https://en.wikipedia.org/wiki/Israeli_identity_card)
- [Specification](spec/index.md)
- Lily Design System `yisrael-teudat-zehut-input` and `yisrael-teudat-zehut-view` components, whose documented format
  and validator this package follows.

## License

MIT, Apache-2.0, BSD-3-Clause, GPL-2.0-only, GPL-3.0-only, OGL-UK-3.0, CC-BY-SA-4.0; see [LICENSE.md](LICENSE.md).
