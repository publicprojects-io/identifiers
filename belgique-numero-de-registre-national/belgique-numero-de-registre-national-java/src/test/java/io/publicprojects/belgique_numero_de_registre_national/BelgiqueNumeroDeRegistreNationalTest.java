package io.publicprojects.belgique_numero_de_registre_national;

import static io.publicprojects.belgique_numero_de_registre_national.BelgiqueNumeroDeRegistreNational.*;
import static org.junit.jupiter.api.Assertions.*;

import java.util.Arrays;
import java.util.List;
import java.util.Optional;
import java.util.stream.Stream;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.params.ParameterizedTest;
import org.junit.jupiter.params.provider.MethodSource;

class BelgiqueNumeroDeRegistreNationalTest {
    /** Every worked example in spec/index.md, with its documented result (null when valid). */
    static Stream<Object[]> worked() {
        return Stream.of(
            new Object[] {"85.07.30-033.28", null},
            new Object[] {"85.07.30-033.29", ErrorKind.CHECKSUM},
            new Object[] {"85.19.30-033.28", ErrorKind.DATE},
            new Object[] {"85.07.32-033.28", ErrorKind.DATE},
            new Object[] {"85.07.30-000.28", ErrorKind.STRUCTURE},
            new Object[] {"85.07.30-033.2", ErrorKind.LENGTH},
            new Object[] {"85.07.30-033.2x", ErrorKind.CHARACTERS},
            new Object[] {"20.01.01-001.37", null},
            new Object[] {"00.01.01-001.05", null},
            new Object[] {"85.27.30-033.71", null},
            new Object[] {"85.47.30-033.17", null},
            new Object[] {"85.00.00-001.38", null},
            new Object[] {"85.13.01-001.00", ErrorKind.DATE},
            new Object[] {"85.07.30-000.61", ErrorKind.STRUCTURE},
            new Object[] {"\u00a75.07.30-033.28", ErrorKind.CHARACTERS});
    }

    /** Asserts the result of validate for one value; a null expected kind means valid. */
    static void expect(String value, ErrorKind expected) {
        assertEquals(Optional.ofNullable(expected), validate(value), value);
    }

    @Test
    void exampleIsValidAndEveryConstructorAgrees() {
        expect("85.07.30-033.28", null);
        assertTrue(isValid("85.07.30-033.28"));
        BelgiqueNumeroDeRegistreNational id = parse("85.07.30-033.28");
        assertEquals(compact("85.07.30-033.28"), id.value());
        assertEquals("85073003328", id.value());
        assertEquals(id.value(), id.toString());
        assertEquals(Optional.of(id), tryParse("85.07.30-033.28"));
        assertEquals(id.hashCode(), tryParse("85.07.30-033.28").orElseThrow().hashCode());
        assertEquals(0, id.compareTo(parse("85.07.30-033.28")));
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
        String[] chars = "85.07.30-033.28".codePoints().mapToObj(Character::toString).toArray(String[]::new);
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
        expect("\u00a75.07.30-033.28", ErrorKind.CHARACTERS);
        IdentifierException thrown = assertThrows(IdentifierException.class, () -> parse("\u00a75.07.30-033.28"));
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
        expect("20.01.01-001.37", null);
    }

    @Test
    void checksCenturyBisMonthsAndSerial() {
        expect("00.01.01-001.05", null);
        expect("85.27.30-033.71", null);
        expect("85.47.30-033.17", null);
        expect("85.00.00-001.38", null);
        expect("85.13.01-001.00", ErrorKind.DATE);
        expect("85.07.30-000.61", ErrorKind.STRUCTURE);
        expect("85.07.30-033.29", ErrorKind.CHECKSUM);
    }
}
