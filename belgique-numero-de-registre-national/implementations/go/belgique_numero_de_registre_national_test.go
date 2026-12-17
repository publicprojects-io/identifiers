package belgique_numero_de_registre_national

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
	{"85.07.30-033.28", none},
	{"85.07.30-033.29", Checksum},
	{"85.19.30-033.28", Date},
	{"85.07.32-033.28", Date},
	{"85.07.30-000.28", Structure},
	{"85.07.30-033.2", Length},
	{"85.07.30-033.2x", Characters},
	{"20.01.01-001.37", none},
	{"00.01.01-001.05", none},
	{"85.27.30-033.71", none},
	{"85.47.30-033.17", none},
	{"85.00.00-001.38", none},
	{"85.13.01-001.00", Date},
	{"85.07.30-000.61", Structure},
	{"§5.07.30-033.28", Characters},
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
	expect(t, "85.07.30-033.28", none)
	if !IsValid("85.07.30-033.28") {
		t.Fatal("IsValid(example) = false")
	}
	id, err := Parse("85.07.30-033.28")
	if err != nil {
		t.Fatal(err)
	}
	if id.String() != Compact("85.07.30-033.28") || id.String() != "85073003328" {
		t.Errorf("Parse(example) = %q", id.String())
	}
	again, _ := Parse(Compact("85.07.30-033.28"))
	if id != again {
		t.Error("two spellings of one identifier differ")
	}
	data, err := json.Marshal(id)
	if err != nil || string(data) != "\"85073003328\"" {
		t.Errorf("json.Marshal = %s, %v", data, err)
	}
	var decoded BelgiqueNumeroDeRegistreNational
	if err := json.Unmarshal(data, &decoded); err != nil || decoded != id {
		t.Errorf("json.Unmarshal = %v, %v", decoded, err)
	}
	var badDecoded BelgiqueNumeroDeRegistreNational
	if err := json.Unmarshal([]byte("\"§5.07.30-033.28\""), &badDecoded); !errors.Is(err, Characters) {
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
	chars := []rune("85.07.30-033.28")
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
	err := Validate("§5.07.30-033.28")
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
	expect(t, "20.01.01-001.37", none)
}

func TestChecksCenturyBisMonthsAndSerial(t *testing.T) {
	expect(t, "00.01.01-001.05", none)
	expect(t, "85.27.30-033.71", none)
	expect(t, "85.47.30-033.17", none)
	expect(t, "85.00.00-001.38", none)
	expect(t, "85.13.01-001.00", Date)
	expect(t, "85.07.30-000.61", Structure)
	expect(t, "85.07.30-033.29", Checksum)
}
