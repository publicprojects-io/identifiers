# viet-nam-can-cuoc-cong-dan-with-go

Validate the **Citizen Identification Number (CCCD)** of **Viet Nam** — Số căn cước công dân (CCCD) (Việt Nam) — in Go.

- No runtime dependencies.
- One function to check a value, one type to carry a checked value.
- Every error names the rule that failed.
- Rules and worked examples are written down in a [specification](spec/index.md).
- The Go twin of the Rust crate [`viet-nam-can-cuoc-cong-dan`](https://github.com/publicprojects-io/viet-nam-can-cuoc-cong-dan/tree/main/implementations/rust): same rules, same results.

## Introduction

Twelve digits: a three-digit code for the province or country of registration, one digit for gender and century of birth (0 male and 1 female for the 1900s, 2 male and 3 female for the 2000s, and so on in pairs), the last two digits of the year of birth, and six random digits. There is no published check digit.

**Where to find it:** Printed on the Citizen Identity Card (Căn cước công dân), and used for health insurance, banking, tax and government services.

| | |
|---|---|
| Country | Viet Nam (Việt Nam), ISO 3166 code `VN` |
| Identifier | Citizen Identification Number (CCCD) |
| Native name | Số căn cước công dân (CCCD) |
| Check digit | none published; format rules only |

People mistype identifiers. A check digit, where the scheme has one, catches most single-digit
mistakes and swapped neighbours; format and date rules catch much of the rest. Validating at
the point of entry turns a silent data-quality problem into an immediate, specific message.

Validation is not verification. A valid value is well formed; only the issuing authority can say
whether it was issued, and to whom.

## Installation

```sh
go get github.com/publicprojects-io/viet-nam-can-cuoc-cong-dan/implementations/go
```

The module needs Go 1.22 or later. Import it as `viet_nam_can_cuoc_cong_dan "github.com/publicprojects-io/viet-nam-can-cuoc-cong-dan/implementations/go"`.

## Quick start

```go
// A well-formed value passes.
viet_nam_can_cuoc_cong_dan.Validate("001 0 80 123456") // nil
viet_nam_can_cuoc_cong_dan.IsValid("001 0 80 123456") // true

// A malformed value fails with the rule it broke.
errors.Is(viet_nam_can_cuoc_cong_dan.Validate("§01 0 80 123456"), viet_nam_can_cuoc_cong_dan.Characters) // true
```

## Tutorial

### 1. Validate what the user typed

```go
package main

import (
	"fmt"

	viet_nam_can_cuoc_cong_dan "github.com/publicprojects-io/viet-nam-can-cuoc-cong-dan/implementations/go"
)

func main() {
	typed := "001 0 80 123456"
	if err := viet_nam_can_cuoc_cong_dan.Validate(typed); err == nil {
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

	viet_nam_can_cuoc_cong_dan "github.com/publicprojects-io/viet-nam-can-cuoc-cong-dan/implementations/go"
)

func main() {
	message := func(err error) string {
		switch {
		case errors.Is(err, viet_nam_can_cuoc_cong_dan.Characters):
			return "This number contains characters that are not allowed."
		case errors.Is(err, viet_nam_can_cuoc_cong_dan.Length):
			return "This number has the wrong number of characters."
		case errors.Is(err, viet_nam_can_cuoc_cong_dan.Checksum):
			return "This number looks mistyped: its check digit does not match."
		case errors.Is(err, viet_nam_can_cuoc_cong_dan.Date):
			return "The date of birth in this number is not a real date."
		case errors.Is(err, viet_nam_can_cuoc_cong_dan.Structure):
			return "This number does not follow the issuing rules."
		}
		return "This number is not valid."
	}

	fmt.Println(message(viet_nam_can_cuoc_cong_dan.Validate("§01 0 80 123456")))
	// Output:
	// This number contains characters that are not allowed.
}
```

### 3. Keep the validated value

```go
package main

import (
	"fmt"

	viet_nam_can_cuoc_cong_dan "github.com/publicprojects-io/viet-nam-can-cuoc-cong-dan/implementations/go"
)

func main() {
	id, err := viet_nam_can_cuoc_cong_dan.Parse("001 0 80 123456")
	if err != nil {
		panic(err)
	}
	fmt.Println(id)
	fmt.Printf("stored %d characters\n", len(id.String()))
	// Output:
	// 001080123456
	// stored 12 characters
}
```

### 4. Normalize before storing

```go
package main

import (
	"fmt"

	viet_nam_can_cuoc_cong_dan "github.com/publicprojects-io/viet-nam-can-cuoc-cong-dan/implementations/go"
)

func main() {
	fmt.Println(viet_nam_can_cuoc_cong_dan.Compact("001 0 80 123456"))
	// Output:
	// 001080123456
}
```

### 5. Check many values at once

```go
package main

import (
	"fmt"

	viet_nam_can_cuoc_cong_dan "github.com/publicprojects-io/viet-nam-can-cuoc-cong-dan/implementations/go"
)

func main() {
	inputs := []string{"001 0 80 123456", "§01 0 80 123456", ""}
	var accepted []string
	problems := 0
	for _, value := range inputs {
		if viet_nam_can_cuoc_cong_dan.IsValid(value) {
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

	viet_nam_can_cuoc_cong_dan "github.com/publicprojects-io/viet-nam-can-cuoc-cong-dan/implementations/go"
)

func main() {
	_, err := viet_nam_can_cuoc_cong_dan.Parse("§01 0 80 123456")
	var kind viet_nam_can_cuoc_cong_dan.ErrorKind
	fmt.Println(errors.As(err, &kind), kind == viet_nam_can_cuoc_cong_dan.Characters)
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
| `001 0 80 123456` | `nil` |
| `00108012345` | `viet_nam_can_cuoc_cong_dan.Length` |
| `§01 0 80 123456` | `viet_nam_can_cuoc_cong_dan.Characters` |

## Format

Twelve digits: a three-digit code for the province or country of registration, one digit for gender and century of birth (0 male and 1 female for the 1900s, 2 male and 3 female for the 2000s, and so on in pairs), the last two digits of the year of birth, and six random digits. There is no published check digit.

## Validation rules

Twelve digits: a three-digit province or country code, a sex-and-century digit, the last two digits of the year of birth, and six random digits. No check digit is published.

The rules run in order, and the first one broken is reported:

| Kind | Meaning for this identifier | Example input |
|---|---|---|
| `Characters` | a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol | `§01 0 80 123456` |
| `Length` | too few or too many characters once separators are removed | `00108012345` |

Nothing is repaired: a value is never trimmed, padded, re-cased or guessed. A value that breaks a
rule is reported, so the person who typed it can correct it.

## API

| Item | Purpose |
|---|---|
| `Validate(value string) error` | Check a value; on failure, return the `ErrorKind` of the rule it broke. |
| `IsValid(value string) bool` | Check a value when only yes or no matters. |
| `Compact(value string) string` | The normalized form that is validated and stored. |
| `VietNamCanCuocCongDan` | A validated value: `Parse` (returns an error), `String`, `MarshalText`, `UnmarshalText`; comparable with `==`. |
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
- **Same as Rust.** Results match the Rust crate `viet-nam-can-cuoc-cong-dan` for every input.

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

- [Vietnamese identity card](https://en.wikipedia.org/wiki/Vietnamese_identity_card)
- [Specification](spec/index.md)
- Lily Design System `viet-nam-can-cuoc-cong-dan-input` and `viet-nam-can-cuoc-cong-dan-view` components, whose documented format
  and validator this package follows.

## License

MIT, Apache-2.0, BSD-3-Clause, GPL-2.0-only, GPL-3.0-only, OGL-UK-3.0, CC-BY-SA-4.0; see [LICENSE.md](LICENSE.md).
