package italia_codice_fiscale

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
	{"RSSMRA85T10A562S", none},
	{"RSSMRA85T10A562T", Checksum},
	{"RSSMRA85F10A562S", Date},
	{"RSSMRA85T32A562S", Date},
	{"1SSMRA85T10A562S", Structure},
	{"RSSMRA85T10A562", Length},
	{"rssmra85t10a562s", Characters},
	{"RSSMRA62B25E205I", none},
	{"RSSMRA62B25E205Y", Checksum},
	{"RSSMRA85T50A562W", none},
	{"RSSMRA85T10A56NH", none},
	{"RSSMRA85G10A562S", Date},
	{"RSSMRA85B70A562S", Date},
	{"RSSMRA85T101562S", Structure},
	{"§SSMRA85T10A562S", Characters},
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
	expect(t, "RSSMRA85T10A562S", none)
	if !IsValid("RSSMRA85T10A562S") {
		t.Fatal("IsValid(example) = false")
	}
	id, err := Parse("RSSMRA85T10A562S")
	if err != nil {
		t.Fatal(err)
	}
	if id.String() != Compact("RSSMRA85T10A562S") || id.String() != "RSSMRA85T10A562S" {
		t.Errorf("Parse(example) = %q", id.String())
	}
	again, _ := Parse(Compact("RSSMRA85T10A562S"))
	if id != again {
		t.Error("two spellings of one identifier differ")
	}
	data, err := json.Marshal(id)
	if err != nil || string(data) != "\"RSSMRA85T10A562S\"" {
		t.Errorf("json.Marshal = %s, %v", data, err)
	}
	var decoded ItaliaCodiceFiscale
	if err := json.Unmarshal(data, &decoded); err != nil || decoded != id {
		t.Errorf("json.Unmarshal = %v, %v", decoded, err)
	}
	var badDecoded ItaliaCodiceFiscale
	if err := json.Unmarshal([]byte("\"§SSMRA85T10A562S\""), &badDecoded); !errors.Is(err, Characters) {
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
	chars := []rune("RSSMRA85T10A562S")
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
	err := Validate("§SSMRA85T10A562S")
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

func TestCoversWorkedCases(t *testing.T) {
	expect(t, "RSSMRA62B25E205I", none)
	expect(t, "RSSMRA62B25E205Y", Checksum)
}

func TestChecksFemaleDayAndOmocodia(t *testing.T) {
	expect(t, "RSSMRA85T50A562W", none)
	expect(t, "RSSMRA85T10A56NH", none)
	expect(t, "RSSMRA85G10A562S", Date)
	expect(t, "RSSMRA85B70A562S", Date)
	expect(t, "RSSMRA85T101562S", Structure)
}
