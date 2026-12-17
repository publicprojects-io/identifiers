package io.publicprojects.sverige_personnummer;

import static io.publicprojects.sverige_personnummer.SverigePersonnummer.*;
import static org.junit.jupiter.api.Assertions.*;

import java.util.Arrays;
import java.util.List;
import java.util.Optional;
import java.util.stream.Stream;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.params.ParameterizedTest;
import org.junit.jupiter.params.provider.MethodSource;

class SverigePersonnummerTest {
    /** Every worked example in spec/index.md, with its documented result (null when valid). */
    static Stream<Object[]> worked() {
        return Stream.of(
            new Object[] {"811218-9876", null},
            new Object[] {"811228-9874", null},
            new Object[] {"19811228-9874", null},
            new Object[] {"198112289874", null},
            new Object[] {"198102909874", ErrorKind.DATE},
            new Object[] {"811228-9875", ErrorKind.CHECKSUM},
            new Object[] {"19810230-9874", ErrorKind.DATE},
            new Object[] {"811228-987", ErrorKind.LENGTH},
            new Object[] {"81122x-9874", ErrorKind.CHARACTERS},
            new Object[] {"811218+9876", null},
            new Object[] {"811278-9873", null},
            new Object[] {"20000229-2399", null},
            new Object[] {"19000229-2399", ErrorKind.DATE},
            new Object[] {"19811218-9877", ErrorKind.CHECKSUM},
            new Object[] {"\u00a711218-9876", ErrorKind.CHARACTERS});
    }

    /** Asserts the result of validate for one value; a null expected kind means valid. */
    static void expect(String value, ErrorKind expected) {
        assertEquals(Optional.ofNullable(expected), validate(value), value);
    }

    @Test
    void exampleIsValidAndEveryConstructorAgrees() {
        expect("811218-9876", null);
        assertTrue(isValid("811218-9876"));
        SverigePersonnummer id = parse("811218-9876");
        assertEquals(compact("811218-9876"), id.value());
        assertEquals("8112189876", id.value());
        assertEquals(id.value(), id.toString());
        assertEquals(Optional.of(id), tryParse("811218-9876"));
        assertEquals(id.hashCode(), tryParse("811218-9876").orElseThrow().hashCode());
        assertEquals(0, id.compareTo(parse("811218-9876")));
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
        String[] chars = "811218-9876".codePoints().mapToObj(Character::toString).toArray(String[]::new);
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
        expect("\u00a711218-9876", ErrorKind.CHARACTERS);
        IdentifierException thrown = assertThrows(IdentifierException.class, () -> parse("\u00a711218-9876"));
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
    void checksPlusCoordinationAndLeapYears() {
        expect("811218+9876", null);
        expect("811278-9873", null);
        expect("20000229-2399", null);
        expect("19000229-2399", ErrorKind.DATE);
        expect("19811218-9877", ErrorKind.CHECKSUM);
    }
}
