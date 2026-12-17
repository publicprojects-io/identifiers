package hanguk_jumin_deungnok_beonho

import (
	"encoding/json"
	"errors"
	"strings"
	"testing"
)

// worked holds every worked example in spec/index.md, with its documented result (none when
// valid).
var worked = []struct {
	value string
	want  ErrorKind
}{
	{"800101-1234567", none},
	{"000229-3000000", none},
	{"000229-1000000", Date},
	{"800101123456", Length},
	{"§00101-1234567", Characters},
}

// expect asserts the result of Validate for one value; want none means valid.
func expect(t *testing.T, value string, want ErrorKind) {
	t.Helper()
	err := Validate(value)
	if want == none {
		if err != nil {
			t.Errorf("Validate(%q) = %v, want nil", value, err)
		}
		return
	}
	if !errors.Is(err, want) {
		t.Errorf("Validate(%q) = %v, want %v", value, err, want)
	}
}

func TestExampleIsValidAndEveryConstructorAgrees(t *testing.T) {
	expect(t, "800101-1234567", none)
	if !IsValid("800101-1234567") {
		t.Fatal("IsValid(example) = false")
	}
	id, err := Parse("800101-1234567")
	if err != nil {
		t.Fatal(err)
	}
	if id.String() != Compact("800101-1234567") || id.String() != "8001011234567" {
		t.Errorf("Parse(example) = %q", id.String())
	}
	again, _ := Parse(Compact("800101-1234567"))
	if id != again {
		t.Error("two spellings of one identifier differ")
	}
	data, err := json.Marshal(id)
	if err != nil || string(data) != "\"8001011234567\"" {
		t.Errorf("json.Marshal = %s, %v", data, err)
	}
	var decoded HangukJuminDeungnokBeonho
	if err := json.Unmarshal(data, &decoded); err != nil || decoded != id {
		t.Errorf("json.Unmarshal = %v, %v", decoded, err)
	}
	var badDecoded HangukJuminDeungnokBeonho
	if err := json.Unmarshal([]byte("\"§00101-1234567\""), &badDecoded); !errors.Is(err, Characters) {
		t.Errorf("json.Unmarshal(bad) = %v, want Characters", err)
	}
	if err := json.Unmarshal([]byte("123"), &badDecoded); err == nil {
		t.Error("json.Unmarshal(123) unexpectedly succeeded")
	}
}

func TestWorkedExamples(t *testing.T) {
	for _, w := range worked {
		expect(t, w.value, w.want)
		if IsValid(w.value) != (w.want == none) {
			t.Errorf("IsValid(%q) disagrees with Validate", w.value)
		}
		id, err := Parse(w.value)
		if w.want == none {
			if err != nil || id.String() != Compact(w.value) {
				t.Errorf("Parse(%q) = %v, %v", w.value, id, err)
			}
		} else if !errors.Is(err, w.want) {
			t.Errorf("Parse(%q) error = %v, want %v", w.value, err, w.want)
		}
	}
}

func TestCompactIsIdempotent(t *testing.T) {
	for _, w := range worked {
		once := Compact(w.value)
		if Compact(once) != once {
			t.Errorf("Compact is not idempotent for %q", w.value)
		}
		expect(t, once, w.want)
	}
}

func TestValidationIsTotal(t *testing.T) {
	chars := []rune("800101-1234567")
	for i := range chars {
		for _, r := range []rune{'é', '€', '𝟘', 0, 'a', 'Z', '-', ' '} {
			copied := append([]rune(nil), chars...)
			copied[i] = r
			_ = Validate(string(copied))
			_ = Compact(string(copied))
		}
	}
	for i := 0; i+1 < len(chars); i++ {
		for _, r := range []rune{'é', 'ß', 'Ñ', '𝟘'} {
			value := string(chars[:i]) + string(r) + string(chars[i+2:])
			_ = Validate(value)
		}
	}
	for n := 0; n < 40; n++ {
		for _, c := range []string{"0", "9", "A", "é", "€", "§"} {
			_ = Validate(strings.Repeat(c, n))
		}
	}
	// Overlong UTF-8, surrogates, sub-digit bytes, and invalid UTF-8 are strings too.
	for _, edge := range []string{"\xff\xfe", "\xc0\xa0", "\xed\xa0\x80", "\x00\x01\x1f\xff"} {
		_ = Validate(edge)
		_ = Compact(edge)
	}
}

func TestErrorsNameTheRuleAndNeverEchoTheInput(t *testing.T) {
	err := Validate("§00101-1234567")
	var kind ErrorKind
	if !errors.As(err, &kind) || kind != Characters {
		t.Fatalf("Validate(bad) = %v", err)
	}
	if err.Error() != "characters that cannot appear in this identifier" || strings.Contains(err.Error(), "§") {
		t.Errorf("message = %q", err.Error())
	}
	if Checksum.Error() != "the check digit or check letter does not match" {
		t.Errorf("Checksum.Error() = %q", Checksum.Error())
	}
	for i, k := range []ErrorKind{Characters, Length, Checksum, Date, Structure} {
		if int(k) != i || k.String() == "ErrorKind(?)" {
			t.Errorf("kind %d = %v", i, k)
		}
	}
}

// Scheme-specific cases, ported from the Rust crate's tests.

func TestUsesTheCenturyDigit(t *testing.T) {
	// Century digit 3 means 2000, a leap year, so 29 February exists.
	expect(t, "000229-3000000", none)
	// Century digit 1 means 1900, not a leap year, so 29 February does not exist.
	expect(t, "000229-1000000", Date)
}

func TestCoversWorkedCases(t *testing.T) {
	expect(t, "800101123456", Length)
}
