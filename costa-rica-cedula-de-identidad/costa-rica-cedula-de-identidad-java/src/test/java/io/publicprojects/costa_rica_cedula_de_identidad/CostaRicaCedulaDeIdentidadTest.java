package io.publicprojects.costa_rica_cedula_de_identidad;

import static io.publicprojects.costa_rica_cedula_de_identidad.CostaRicaCedulaDeIdentidad.*;
import static org.junit.jupiter.api.Assertions.*;

import java.util.Arrays;
import java.util.List;
import java.util.Optional;
import java.util.stream.Stream;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.params.ParameterizedTest;
import org.junit.jupiter.params.provider.MethodSource;

class CostaRicaCedulaDeIdentidadTest {
    /** Every worked example in spec/index.md, with its documented result (null when valid). */
    static Stream<Object[]> worked() {
        return Stream.of(
            new Object[] {"1-0613-0584", null},
            new Object[] {"1-613-584", null},
            new Object[] {"0106130584", null},
            new Object[] {"0006130584", ErrorKind.STRUCTURE},
            new Object[] {"10613058", ErrorKind.LENGTH},
            new Object[] {"\u00a7-0613-0584", ErrorKind.CHARACTERS});
    }

    /** Asserts the result of validate for one value; a null expected kind means valid. */
    static void expect(String value, ErrorKind expected) {
        assertEquals(Optional.ofNullable(expected), validate(value), value);
    }

    @Test
    void exampleIsValidAndEveryConstructorAgrees() {
        expect("1-0613-0584", null);
        assertTrue(isValid("1-0613-0584"));
        CostaRicaCedulaDeIdentidad id = parse("1-0613-0584");
        assertEquals(compact("1-0613-0584"), id.value());
        assertEquals("106130584", id.value());
        assertEquals(id.value(), id.toString());
        assertEquals(Optional.of(id), tryParse("1-0613-0584"));
        assertEquals(id.hashCode(), tryParse("1-0613-0584").orElseThrow().hashCode());
        assertEquals(0, id.compareTo(parse("1-0613-0584")));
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
        String[] chars = "1-0613-0584".codePoints().mapToObj(Character::toString).toArray(String[]::new);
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
        expect("\u00a7-0613-0584", ErrorKind.CHARACTERS);
        IdentifierException thrown = assertThrows(IdentifierException.class, () -> parse("\u00a7-0613-0584"));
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
    void readsTheDashedForm() {
        // The dashed form with short parts is zero-padded to nine digits.
        assertEquals("106130584", compact("1-613-584"));
        // That padded form is then accepted.
        expect("1-613-584", null);
        // Unicode White_Space around the dashed form is trimmed; U+001C is not White_Space.
        assertEquals("106130584", compact("\u00a01-613-584\u3000"));
        expect("\u00a01-613-584\u3000", null);
        expect("\u001c1-613-584", ErrorKind.CHARACTERS);
        // The ten-digit form with a leading zero is accepted.
        expect("0106130584", null);
        // After the leading zero is dropped, province 0 remains, which does not exist.
        expect("0006130584", ErrorKind.STRUCTURE);
    }

    @Test
    void coversWorkedCases() {
        expect("10613058", ErrorKind.LENGTH);
    }
}
