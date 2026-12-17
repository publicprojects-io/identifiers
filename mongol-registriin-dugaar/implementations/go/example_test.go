// The README's code examples, run as Go examples (with checked output) so that the README
// cannot drift from the code. Generated from the same snippets as the README.
package mongol_registriin_dugaar

import (
	"errors"
	"fmt"
)

// README: 1. Validate what the user typed
func Example_validate() {
	typed := "УБ90010112"
	if err := Validate(typed); err == nil {
		// Accept the value.
		fmt.Println("accepted")
	}
	// Output:
	// accepted
}

// README: 2. Tell the user what is wrong
func Example_message() {
	message := func(err error) string {
		switch {
		case errors.Is(err, Characters):
			return "This number contains characters that are not allowed."
		case errors.Is(err, Length):
			return "This number has the wrong number of characters."
		case errors.Is(err, Checksum):
			return "This number looks mistyped: its check digit does not match."
		case errors.Is(err, Date):
			return "The date of birth in this number is not a real date."
		case errors.Is(err, Structure):
			return "This number does not follow the issuing rules."
		}
		return "This number is not valid."
	}

	fmt.Println(message(Validate("§Б90010112")))
	// Output:
	// This number contains characters that are not allowed.
}

// README: 3. Keep the validated value
func Example_parse() {
	id, err := Parse("УБ90010112")
	if err != nil {
		panic(err)
	}
	fmt.Println(id)
	fmt.Printf("stored %d characters\n", len([]rune(id.String())))
	// Output:
	// УБ90010112
	// stored 10 characters
}

// README: 4. Normalize before storing
func Example_compact() {
	fmt.Println(Compact("УБ90010112"))
	// Output:
	// УБ90010112
}

// README: 5. Check many values at once
func Example_many() {
	inputs := []string{"УБ90010112", "§Б90010112", ""}
	var accepted []string
	problems := 0
	for _, value := range inputs {
		if IsValid(value) {
			accepted = append(accepted, value)
		} else {
			problems++
		}
	}
	fmt.Println(len(accepted), problems)
	// Output:
	// 1 2
}

// README: 6. Catch an invalid value
func Example_errors() {
	_, err := Parse("§Б90010112")
	var kind ErrorKind
	fmt.Println(errors.As(err, &kind), kind == Characters)
	fmt.Println(err)
	// Output:
	// true true
	// characters that cannot appear in this identifier
}
