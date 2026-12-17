package io.publicprojects.italia_codice_fiscale;

import static io.publicprojects.italia_codice_fiscale.ItaliaCodiceFiscale.*;
import static org.junit.jupiter.api.Assertions.*;

import java.util.Arrays;
import java.util.List;
import java.util.Optional;
import java.util.stream.Stream;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.params.ParameterizedTest;
import org.junit.jupiter.params.provider.MethodSource;

class ItaliaCodiceFiscaleTest {
    /** Every worked example in spec/index.md, with its documented result (null when valid). */
    static Stream<Object[]> worked() {
        return Stream.of(
            new Object[] {"RSSMRA85T10A562S", null},
            new Object[] {"RSSMRA85T10A562T", ErrorKind.CHECKSUM},
            new Object[] {"RSSMRA85F10A562S", ErrorKind.DATE},
            new Object[] {"RSSMRA85T32A562S", ErrorKind.DATE},
            new Object[] {"1SSMRA85T10A562S", ErrorKind.STRUCTURE},
            new Object[] {"RSSMRA85T10A562", ErrorKind.LENGTH},
            new Object[] {"rssmra85t10a562s", ErrorKind.CHARACTERS},
            new Object[] {"RSSMRA62B25E205I", null},
            new Object[] {"RSSMRA62B25E205Y", ErrorKind.CHECKSUM},
            new Object[] {"RSSMRA85T50A562W", null},
            new Object[] {"RSSMRA85T10A56NH", null},
            new Object[] {"RSSMRA85G10A562S", ErrorKind.DATE},
            new Object[] {"RSSMRA85B70A562S", ErrorKind.DATE},
            new Object[] {"RSSMRA85T101562S", ErrorKind.STRUCTURE},
            new Object[] {"\u00a7SSMRA85T10A562S", ErrorKind.CHARACTERS});
    }

    /** Asserts the result of validate for one value; a null expected kind means valid. */
    static void expect(String value, ErrorKind expected) {
        assertEquals(Optional.ofNullable(expected), validate(value), value);
    }

    @Test
    void exampleIsValidAndEveryConstructorAgrees() {
        expect("RSSMRA85T10A562S", null);
        assertTrue(isValid("RSSMRA85T10A562S"));
        ItaliaCodiceFiscale id = parse("RSSMRA85T10A562S");
        assertEquals(compact("RSSMRA85T10A562S"), id.value());
        assertEquals("RSSMRA85T10A562S", id.value());
        assertEquals(id.value(), id.toString());
        assertEquals(Optional.of(id), tryParse("RSSMRA85T10A562S"));
        assertEquals(id.hashCode(), tryParse("RSSMRA85T10A562S").orElseThrow().hashCode());
        assertEquals(0, id.compareTo(parse("RSSMRA85T10A562S")));
    }

    @ParameterizedTest
    @MethodSource("worked")
    void workedExamples(String value, ErrorKind expected) {
        expect(value, expected);
        assertEquals(expected == null, isValid(value));
        if (expected == null) {
            assertEquals(compact(value), parse(value).value());
        } else {
            IdentifierException thrown = assertThrows(IdentifierException.class, () -> parse(value));
            assertEquals(expected, thrown.kind());
            assertTrue(tryParse(value).isEmpty());
        }
    }

    @ParameterizedTest
    @MethodSource("worked")
    void compactIsIdempotent(String value, ErrorKind expected) {
        String once = compact(value);
        assertEquals(once, compact(once));
        expect(once, expected);
    }

    @Test
    void validationIsTotal() {
        String[] chars = "RSSMRA85T10A562S".codePoints().mapToObj(Character::toString).toArray(String[]::new);
        for (int i = 0; i < chars.length; i++) {
            for (String replacement : List.of("\u00e9", "\u20ac", "\ud835\udfd8", "\u0000", "a", "Z", "-", " ")) {
                String[] copy = chars.clone();
                copy[i] = replacement;
                String value = String.join("", copy);
                assertDoesNotThrow(() -> validate(value));
                assertDoesNotThrow(() -> compact(value));
            }
        }
        for (int i = 0; i + 1 < chars.length; i++) {
            for (String replacement : List.of("\u00e9", "\u00df", "\u00d1", "\ud835\udfd8")) {
                String value = String.join("", Arrays.copyOfRange(chars, 0, i)) + replacement
                        + String.join("", Arrays.copyOfRange(chars, i + 2, chars.length));
                assertDoesNotThrow(() -> validate(value));
            }
        }
        for (int n = 0; n < 40; n++) {
            for (String c : List.of("0", "9", "A", "\u00e9", "\u20ac", "\u00a7")) {
                String value = c.repeat(n);
                assertDoesNotThrow(() -> validate(value));
            }
        }
        assertThrows(NullPointerException.class, () -> validate(null));
        assertThrows(NullPointerException.class, () -> compact(null));
        assertThrows(NullPointerException.class, () -> parse(null));
    }

    @Test
    void errorsNameTheRuleAndNeverEchoTheInput() {
        expect("\u00a7SSMRA85T10A562S", ErrorKind.CHARACTERS);
        IdentifierException thrown = assertThrows(IdentifierException.class, () -> parse("\u00a7SSMRA85T10A562S"));
        assertEquals(ErrorKind.CHARACTERS, thrown.kind());
        assertEquals(ErrorKind.CHARACTERS.description(), thrown.getMessage());
        assertFalse(thrown.getMessage().contains("\u00a7"));
        assertEquals("the check digit or check letter does not match", ErrorKind.CHECKSUM.description());
        assertEquals(
                List.of(ErrorKind.CHARACTERS, ErrorKind.LENGTH, ErrorKind.CHECKSUM, ErrorKind.DATE, ErrorKind.STRUCTURE),
                List.of(ErrorKind.values()));
    }

    // Scheme-specific cases, ported from the Rust crate's tests.

    @Test
    void coversWorkedCases() {
        expect("RSSMRA62B25E205I", null);
        expect("RSSMRA62B25E205Y", ErrorKind.CHECKSUM);
    }

    @Test
    void checksFemaleDayAndOmocodia() {
        expect("RSSMRA85T50A562W", null);
        expect("RSSMRA85T10A56NH", null);
        expect("RSSMRA85G10A562S", ErrorKind.DATE);
        expect("RSSMRA85B70A562S", ErrorKind.DATE);
        expect("RSSMRA85T101562S", ErrorKind.STRUCTURE);
    }
}
