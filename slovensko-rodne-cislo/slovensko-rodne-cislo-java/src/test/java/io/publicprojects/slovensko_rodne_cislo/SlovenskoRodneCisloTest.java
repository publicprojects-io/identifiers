package io.publicprojects.slovensko_rodne_cislo;

import static io.publicprojects.slovensko_rodne_cislo.SlovenskoRodneCislo.*;
import static org.junit.jupiter.api.Assertions.*;

import java.util.Arrays;
import java.util.List;
import java.util.Optional;
import java.util.stream.Stream;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.params.ParameterizedTest;
import org.junit.jupiter.params.provider.MethodSource;

class SlovenskoRodneCisloTest {
    /** Every worked example in spec/index.md, with its documented result (null when valid). */
    static Stream<Object[]> worked() {
        return Stream.of(
            new Object[] {"736028/5163", null},
            new Object[] {"710319/2745", null},
            new Object[] {"535319/123", null},
            new Object[] {"710319/2746", ErrorKind.CHECKSUM},
            new Object[] {"711319/2745", ErrorKind.DATE},
            new Object[] {"710319/123", ErrorKind.STRUCTURE},
            new Object[] {"71031927", ErrorKind.LENGTH},
            new Object[] {"530101/123", null},
            new Object[] {"540101/123", ErrorKind.STRUCTURE},
            new Object[] {"047101/0012", null},
            new Object[] {"800101/0040", null},
            new Object[] {"010229/0016", ErrorKind.DATE},
            new Object[] {"736028/5164", ErrorKind.CHECKSUM},
            new Object[] {"\u00a736028/5163", ErrorKind.CHARACTERS});
    }

    /** Asserts the result of validate for one value; a null expected kind means valid. */
    static void expect(String value, ErrorKind expected) {
        assertEquals(Optional.ofNullable(expected), validate(value), value);
    }

    @Test
    void exampleIsValidAndEveryConstructorAgrees() {
        expect("736028/5163", null);
        assertTrue(isValid("736028/5163"));
        SlovenskoRodneCislo id = parse("736028/5163");
        assertEquals(compact("736028/5163"), id.value());
        assertEquals("7360285163", id.value());
        assertEquals(id.value(), id.toString());
        assertEquals(Optional.of(id), tryParse("736028/5163"));
        assertEquals(id.hashCode(), tryParse("736028/5163").orElseThrow().hashCode());
        assertEquals(0, id.compareTo(parse("736028/5163")));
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
        String[] chars = "736028/5163".codePoints().mapToObj(Character::toString).toArray(String[]::new);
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
        expect("\u00a736028/5163", ErrorKind.CHARACTERS);
        IdentifierException thrown = assertThrows(IdentifierException.class, () -> parse("\u00a736028/5163"));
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
    void checksNineDigitOverflowMonthAndMod11() {
        expect("530101/123", null);
        expect("540101/123", ErrorKind.STRUCTURE);
        expect("047101/0012", null);
        expect("800101/0040", null);
        expect("010229/0016", ErrorKind.DATE);
        expect("736028/5164", ErrorKind.CHECKSUM);
    }
}
