# mongol-registriin-dugaar-with-go

Validate the **Civil Registration Number** of **Mongolia** — Регистрийн дугаар (Registriin dugaar) (Монгол Улс (Mongol Uls)) — in Go.

- No runtime dependencies.
- One function to check a value, one type to carry a checked value.
- Every error names the rule that failed.
- Rules and worked examples are written down in a [specification](spec/index.md).
- The Go twin of the Rust crate [`mongol-registriin-dugaar`](https://github.com/publicprojects-io/mongol-registriin-dugaar/tree/main/implementations/rust): same rules, same results.

## Introduction

Two Mongolian Cyrillic letters for the place of registration, then eight digits: the date of birth as YYMMDD, with 20 added to the month for a birth in 2000 or later, a sex digit (odd male, even female) and a control digit whose algorithm is not published.

**Where to find it:** Printed on the Mongolian citizen identity card, passport and birth certificate, and on tax receipts.

| | |
|---|---|
| Country | Mongolia (Монгол Улс (Mongol Uls)), ISO 3166 code `MN` |
| Identifier | Civil Registration Number |
| Native name | Регистрийн дугаар (Registriin dugaar) |
| Check digit | none published; format rules only |

People mistype identifiers. A check digit, where the scheme has one, catches most single-digit
mistakes and swapped neighbours; format and date rules catch much of the rest. Validating at
the point of entry turns a silent data-quality problem into an immediate, specific message.

Validation is not verification. A valid value is well formed; only the issuing authority can say
whether it was issued, and to whom.

## Installation

```sh
go get github.com/publicprojects-io/mongol-registriin-dugaar/implementations/go
```

The module needs Go 1.22 or later. Import it as `mongol_registriin_dugaar "github.com/publicprojects-io/mongol-registriin-dugaar/implementations/go"`.

## Quick start

```go
// A well-formed value passes.
mongol_registriin_dugaar.Validate("УБ90010112") // nil
mongol_registriin_dugaar.IsValid("УБ90010112") // true

// A malformed value fails with the rule it broke.
errors.Is(mongol_registriin_dugaar.Validate("§Б90010112"), mongol_registriin_dugaar.Characters) // true
```

## Tutorial

### 1. Validate what the user typed

```go
package main

import (
	"fmt"

	mongol_registriin_dugaar "github.com/publicprojects-io/mongol-registriin-dugaar/implementations/go"
)

func main() {
	typed := "УБ90010112"
	if err := mongol_registriin_dugaar.Validate(typed); err == nil {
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

	mongol_registriin_dugaar "github.com/publicprojects-io/mongol-registriin-dugaar/implementations/go"
)

func main() {
	message := func(err error) string {
		switch {
		case errors.Is(err, mongol_registriin_dugaar.Characters):
			return "This number contains characters that are not allowed."
		case errors.Is(err, mongol_registriin_dugaar.Length):
			return "This number has the wrong number of characters."
		case errors.Is(err, mongol_registriin_dugaar.Checksum):
			return "This number looks mistyped: its check digit does not match."
		case errors.Is(err, mongol_registriin_dugaar.Date):
			return "The date of birth in this number is not a real date."
		case errors.Is(err, mongol_registriin_dugaar.Structure):
			return "This number does not follow the issuing rules."
		}
		return "This number is not valid."
	}

	fmt.Println(message(mongol_registriin_dugaar.Validate("§Б90010112")))
	// Output:
	// This number contains characters that are not allowed.
}
```

### 3. Keep the validated value

```go
package main

import (
	"fmt"

	mongol_registriin_dugaar "github.com/publicprojects-io/mongol-registriin-dugaar/implementations/go"
)

func main() {
	id, err := mongol_registriin_dugaar.Parse("УБ90010112")
	if err != nil {
		panic(err)
	}
	fmt.Println(id)
	fmt.Printf("stored %d characters\n", len([]rune(id.String())))
	// Output:
	// УБ90010112
	// stored 10 characters
}
```

### 4. Normalize before storing

```go
package main

import (
	"fmt"

	mongol_registriin_dugaar "github.com/publicprojects-io/mongol-registriin-dugaar/implementations/go"
)

func main() {
	fmt.Println(mongol_registriin_dugaar.Compact("УБ90010112"))
	// Output:
	// УБ90010112
}
```

### 5. Check many values at once

```go
package main

import (
	"fmt"

	mongol_registriin_dugaar "github.com/publicprojects-io/mongol-registriin-dugaar/implementations/go"
)

func main() {
	inputs := []string{"УБ90010112", "§Б90010112", ""}
	var accepted []string
	problems := 0
	for _, value := range inputs {
		if mongol_registriin_dugaar.IsValid(value) {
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

	mongol_registriin_dugaar "github.com/publicprojects-io/mongol-registriin-dugaar/implementations/go"
)

func main() {
	_, err := mongol_registriin_dugaar.Parse("§Б90010112")
	var kind mongol_registriin_dugaar.ErrorKind
	fmt.Println(errors.As(err, &kind), kind == mongol_registriin_dugaar.Characters)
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
| `УБ90010112` | `nil` |
| `УБ9001011` | `mongol_registriin_dugaar.Length` |
| `У190010112` | `mongol_registriin_dugaar.Structure` |
| `УБ90130112` | `mongol_registriin_dugaar.Date` |
| `ӨҮ02270934` | `nil` |
| `уб90010112` | `mongol_registriin_dugaar.Characters` |
| `UB90010112` | `mongol_registriin_dugaar.Characters` |
| `§Б90010112` | `mongol_registriin_dugaar.Characters` |

## Format

Two Mongolian Cyrillic letters for the place of registration, then eight digits: the date of birth as YYMMDD, with 20 added to the month for a birth in 2000 or later, a sex digit (odd male, even female) and a control digit whose algorithm is not published.

## Validation rules

Two Mongolian Cyrillic upper-case letters for the place of registration, then eight digits: the date of birth as YYMMDD (20 is added to the month for a birth in 2000 or later), a sex digit (odd male, even female) and a control digit whose algorithm is not published.

The rules run in order, and the first one broken is reported:

| Kind | Meaning for this identifier | Example input |
|---|---|---|
| `Characters` | a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol | `уб90010112` |
| `Length` | too few or too many characters once separators are removed | `УБ9001011` |
| `Structure` | a rule of the scheme is broken, such as an unassigned prefix, a reserved block, a region code that does not exist, or a serial that is never issued | `У190010112` |
| `Date` | the embedded date of birth is not a real calendar date | `УБ90130112` |

Nothing is repaired: a value is never trimmed, padded, re-cased or guessed. A value that breaks a
rule is reported, so the person who typed it can correct it.

## API

| Item | Purpose |
|---|---|
| `Validate(value string) error` | Check a value; on failure, return the `ErrorKind` of the rule it broke. |
| `IsValid(value string) bool` | Check a value when only yes or no matters. |
| `Compact(value string) string` | The normalized form that is validated and stored. |
| `MongolRegistriinDugaar` | A validated value: `Parse` (returns an error), `String`, `MarshalText`, `UnmarshalText`; comparable with `==`. |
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
- **Same as Rust.** Results match the Rust crate `mongol-registriin-dugaar` for every input.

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

- [National identification number](https://en.wikipedia.org/wiki/National_identification_number)
- [Specification](spec/index.md)
- Lily Design System `mongol-registriin-dugaar-input` and `mongol-registriin-dugaar-view` components, whose documented format
  and validator this package follows.

## License

MIT, Apache-2.0, BSD-3-Clause, GPL-2.0-only, GPL-3.0-only, OGL-UK-3.0, CC-BY-SA-4.0; see [LICENSE.md](LICENSE.md).
