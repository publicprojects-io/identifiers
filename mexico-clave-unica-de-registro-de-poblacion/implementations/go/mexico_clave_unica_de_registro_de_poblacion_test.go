package mexico_clave_unica_de_registro_de_poblacion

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
	{"GODE561231HDFRRN00", none},
	{"HEGG560427MVZRRL04", none},
	{"GODE561231HDFRRN0", Length},
	{"0ODE561231HDFRRN00", Structure},
	{"GODE560231HDFRRN00", Date},
	{"AODE561231HDFRRN00", Checksum},
	{"GODE560229XDFRRN04", none},
	{"GODE561231ÑDFRRN00", Structure},
	{"GODE561231ZDFRRN00", Structure},
	{"§ODE561231HDFRRN00", Characters},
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
	expect(t, "GODE561231HDFRRN00", none)
	if !IsValid("GODE561231HDFRRN00") {
		t.Fatal("IsValid(example) = false")
	}
	id, err := Parse("GODE561231HDFRRN00")
	if err != nil {
		t.Fatal(err)
	}
	if id.String() != Compact("GODE561231HDFRRN00") || id.String() != "GODE561231HDFRRN00" {
		t.Errorf("Parse(example) = %q", id.String())
	}
	again, _ := Parse(Compact("GODE561231HDFRRN00"))
	if id != again {
		t.Error("two spellings of one identifier differ")
	}
	data, err := json.Marshal(id)
	if err != nil || string(data) != "\"GODE561231HDFRRN00\"" {
		t.Errorf("json.Marshal = %s, %v", data, err)
	}
	var decoded MexicoClaveUnicaDeRegistroDePoblacion
	if err := json.Unmarshal(data, &decoded); err != nil || decoded != id {
		t.Errorf("json.Unmarshal = %v, %v", decoded, err)
	}
	var badDecoded MexicoClaveUnicaDeRegistroDePoblacion
	if err := json.Unmarshal([]byte("\"§ODE561231HDFRRN00\""), &badDecoded); !errors.Is(err, Characters) {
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
	chars := []rune("GODE561231HDFRRN00")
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
	err := Validate("§ODE561231HDFRRN00")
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
	expect(t, "GODE561231HDFRRN0", Length)
	expect(t, "0ODE561231HDFRRN00", Structure)
	expect(t, "GODE560231HDFRRN00", Date)
	expect(t, "AODE561231HDFRRN00", Checksum)
}

func TestChecksSexLetterAndEnye(t *testing.T) {
	expect(t, "GODE560229XDFRRN04", none)
	expect(t, "GODE561231\u00d1DFRRN00", Structure)
	expect(t, "GODE561231ZDFRRN00", Structure)
}
