# taiwan-guomin-shenfenzheng-tongyi-bianhao-with-go

Validate the **National Identification Card Number** of **Taiwan** — 國民身分證統一編號 (Guómín Shēnfènzhèng Tǒngyī Biānhào) (臺灣 (Táiwān)) — in Go.

- No runtime dependencies.
- One function to check a value, one type to carry a checked value.
- Every error names the rule that failed.
- Rules and worked examples are written down in a [specification](spec/index.md).
- The Go twin of the Rust crate [`taiwan-guomin-shenfenzheng-tongyi-bianhao`](https://github.com/publicprojects-io/taiwan-guomin-shenfenzheng-tongyi-bianhao/tree/main/implementations/rust): same rules, same results.

## Introduction

One uppercase letter for the household-registration office, then nine digits. The first digit is 1 for a male and 2 for a female citizen (8 or 9 for a foreign resident), and the last digit is a check digit. The letter is converted to a two-digit number (A=10, B=11 and so on in the official order A-H, J-N, P-V, X, Y, W, Z, I, O), the eleven resulting digits are multiplied by the weights 1,9,8,7,6,5,4,3,2,1,1, and the sum must be a multiple of 10.

**Where to find it:** Printed on the National Identification Card (國民身分證) and used for National Health Insurance, banking, tax filing and household registration.

| | |
|---|---|
| Country | Taiwan (臺灣 (Táiwān)), ISO 3166 code `TW` |
| Identifier | National Identification Card Number |
| Native name | 國民身分證統一編號 (Guómín Shēnfènzhèng Tǒngyī Biānhào) |
| Check digit | yes, verified by this package |

People mistype identifiers. A check digit, where the scheme has one, catches most single-digit
mistakes and swapped neighbours; format and date rules catch much of the rest. Validating at
the point of entry turns a silent data-quality problem into an immediate, specific message.

Validation is not verification. A valid value is well formed; only the issuing authority can say
whether it was issued, and to whom.

## Installation

```sh
go get github.com/publicprojects-io/taiwan-guomin-shenfenzheng-tongyi-bianhao/implementations/go
```

The module needs Go 1.22 or later. Import it as `taiwan_guomin_shenfenzheng_tongyi_bianhao "github.com/publicprojects-io/taiwan-guomin-shenfenzheng-tongyi-bianhao/implementations/go"`.

## Quick start

```go
// A well-formed value passes.
taiwan_guomin_shenfenzheng_tongyi_bianhao.Validate("A123456789") // nil
taiwan_guomin_shenfenzheng_tongyi_bianhao.IsValid("A123456789") // true

// A malformed value fails with the rule it broke.
errors.Is(taiwan_guomin_shenfenzheng_tongyi_bianhao.Validate("§123456789"), taiwan_guomin_shenfenzheng_tongyi_bianhao.Characters) // true
```

## Tutorial

### 1. Validate what the user typed

```go
package main

import (
	"fmt"

	taiwan_guomin_shenfenzheng_tongyi_bianhao "github.com/publicprojects-io/taiwan-guomin-shenfenzheng-tongyi-bianhao/implementations/go"
)

func main() {
	typed := "A123456789"
	if err := taiwan_guomin_shenfenzheng_tongyi_bianhao.Validate(typed); err == nil {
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

	taiwan_guomin_shenfenzheng_tongyi_bianhao "github.com/publicprojects-io/taiwan-guomin-shenfenzheng-tongyi-bianhao/implementations/go"
)

func main() {
	message := func(err error) string {
		switch {
		case errors.Is(err, taiwan_guomin_shenfenzheng_tongyi_bianhao.Characters):
			return "This number contains characters that are not allowed."
		case errors.Is(err, taiwan_guomin_shenfenzheng_tongyi_bianhao.Length):
			return "This number has the wrong number of characters."
		case errors.Is(err, taiwan_guomin_shenfenzheng_tongyi_bianhao.Checksum):
			return "This number looks mistyped: its check digit does not match."
		case errors.Is(err, taiwan_guomin_shenfenzheng_tongyi_bianhao.Date):
			return "The date of birth in this number is not a real date."
		case errors.Is(err, taiwan_guomin_shenfenzheng_tongyi_bianhao.Structure):
			return "This number does not follow the issuing rules."
		}
		return "This number is not valid."
	}

	fmt.Println(message(taiwan_guomin_shenfenzheng_tongyi_bianhao.Validate("§123456789")))
	// Output:
	// This number contains characters that are not allowed.
}
```

### 3. Keep the validated value

```go
package main

import (
	"fmt"

	taiwan_guomin_shenfenzheng_tongyi_bianhao "github.com/publicprojects-io/taiwan-guomin-shenfenzheng-tongyi-bianhao/implementations/go"
)

func main() {
	id, err := taiwan_guomin_shenfenzheng_tongyi_bianhao.Parse("A123456789")
	if err != nil {
		panic(err)
	}
	fmt.Println(id)
	fmt.Printf("stored %d characters\n", len(id.String()))
	// Output:
	// A123456789
	// stored 10 characters
}
```

### 4. Normalize before storing

```go
package main

import (
	"fmt"

	taiwan_guomin_shenfenzheng_tongyi_bianhao "github.com/publicprojects-io/taiwan-guomin-shenfenzheng-tongyi-bianhao/implementations/go"
)

func main() {
	fmt.Println(taiwan_guomin_shenfenzheng_tongyi_bianhao.Compact("A123456789"))
	// Output:
	// A123456789
}
```

### 5. Check many values at once

```go
package main

import (
	"fmt"

	taiwan_guomin_shenfenzheng_tongyi_bianhao "github.com/publicprojects-io/taiwan-guomin-shenfenzheng-tongyi-bianhao/implementations/go"
)

func main() {
	inputs := []string{"A123456789", "§123456789", ""}
	var accepted []string
	problems := 0
	for _, value := range inputs {
		if taiwan_guomin_shenfenzheng_tongyi_bianhao.IsValid(value) {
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

	taiwan_guomin_shenfenzheng_tongyi_bianhao "github.com/publicprojects-io/taiwan-guomin-shenfenzheng-tongyi-bianhao/implementations/go"
)

func main() {
	_, err := taiwan_guomin_shenfenzheng_tongyi_bianhao.Parse("§123456789")
	var kind taiwan_guomin_shenfenzheng_tongyi_bianhao.ErrorKind
	fmt.Println(errors.As(err, &kind), kind == taiwan_guomin_shenfenzheng_tongyi_bianhao.Characters)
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
| `A123456789` | `nil` |
| `A12345678` | `taiwan_guomin_shenfenzheng_tongyi_bianhao.Length` |
| `0123456789` | `taiwan_guomin_shenfenzheng_tongyi_bianhao.Structure` |
| `B123456789` | `taiwan_guomin_shenfenzheng_tongyi_bianhao.Checksum` |
| `§123456789` | `taiwan_guomin_shenfenzheng_tongyi_bianhao.Characters` |

## Format

One uppercase letter for the household-registration office, then nine digits. The first digit is 1 for a male and 2 for a female citizen (8 or 9 for a foreign resident), and the last digit is a check digit. The letter is converted to a two-digit number (A=10, B=11 and so on in the official order A-H, J-N, P-V, X, Y, W, Z, I, O), the eleven resulting digits are multiplied by the weights 1,9,8,7,6,5,4,3,2,1,1, and the sum must be a multiple of 10.

## Validation rules

A letter for the issuing office, a digit 1, 2, 8 or 9, seven digits, and a check digit. The letter becomes a two-digit number (A=10 ... in the order ABCDEFGHJKLMNPQRSTUVXYWZIO) and the eleven digits times 1 9 8 7 6 5 4 3 2 1 1 must sum to a multiple of 10.

The rules run in order, and the first one broken is reported:

| Kind | Meaning for this identifier | Example input |
|---|---|---|
| `Characters` | a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol | `§123456789` |
| `Length` | too few or too many characters once separators are removed | `A12345678` |
| `Structure` | a rule of the scheme is broken, such as an unassigned prefix, a reserved block, a region code that does not exist, or a serial that is never issued | `0123456789` |
| `Checksum` | the check digit or check letter does not match the rest of the number, which usually means a typing mistake | `B123456789` |

Nothing is repaired: a value is never trimmed, padded, re-cased or guessed. A value that breaks a
rule is reported, so the person who typed it can correct it.

## API

| Item | Purpose |
|---|---|
| `Validate(value string) error` | Check a value; on failure, return the `ErrorKind` of the rule it broke. |
| `IsValid(value string) bool` | Check a value when only yes or no matters. |
| `Compact(value string) string` | The normalized form that is validated and stored. |
| `TaiwanGuominShenfenzhengTongyiBianhao` | A validated value: `Parse` (returns an error), `String`, `MarshalText`, `UnmarshalText`; comparable with `==`. |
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
- **Same as Rust.** Results match the Rust crate `taiwan-guomin-shenfenzheng-tongyi-bianhao` for every input.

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

- [National identification card (Taiwan)](https://en.wikipedia.org/wiki/National_identification_card_(Taiwan))
- [Specification](spec/index.md)
- Lily Design System `taiwan-guomin-shenfenzheng-tongyi-bianhao-input` and `taiwan-guomin-shenfenzheng-tongyi-bianhao-view` components, whose documented format
  and validator this package follows.

## License

MIT, Apache-2.0, BSD-3-Clause, GPL-2.0-only, GPL-3.0-only, OGL-UK-3.0, CC-BY-SA-4.0; see [LICENSE.md](LICENSE.md).
