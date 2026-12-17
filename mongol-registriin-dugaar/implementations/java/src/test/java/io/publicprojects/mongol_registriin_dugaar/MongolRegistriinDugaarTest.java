package io.publicprojects.mongol_registriin_dugaar;

import static io.publicprojects.mongol_registriin_dugaar.MongolRegistriinDugaar.*;
import static org.junit.jupiter.api.Assertions.*;

import java.util.Arrays;
import java.util.List;
import java.util.Optional;
import java.util.stream.Stream;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.params.ParameterizedTest;
import org.junit.jupiter.params.provider.MethodSource;

class MongolRegistriinDugaarTest {
    /** Every worked example in spec/index.md, with its documented result (null when valid). */
    static Stream<Object[]> worked() {
        return Stream.of(
            new Object[] {"\u0423\u041190010112", null},
            new Object[] {"\u0423\u04119001011", ErrorKind.LENGTH},
            new Object[] {"\u0423190010112", ErrorKind.STRUCTURE},
            new Object[] {"\u0423\u041190130112", ErrorKind.DATE},
            new Object[] {"\u04e8\u04ae02270934", null},
            new Object[] {"\u0443\u043190010112", ErrorKind.CHARACTERS},
            new Object[] {"UB90010112", ErrorKind.CHARACTERS},
            new Object[] {"\u00a7\u041190010112", ErrorKind.CHARACTERS});
    }

    /** Asserts the result of validate for one value; a null expected kind means valid. */
    static void expect(String value, ErrorKind expected) {
        assertEquals(Optional.ofNullable(expected), validate(value), value);
    }

    @Test
    void exampleIsValidAndEveryConstructorAgrees() {
        expect("\u0423\u041190010112", null);
        assertTrue(isValid("\u0423\u041190010112"));
        MongolRegistriinDugaar id = parse("\u0423\u041190010112");
        assertEquals(compact("\u0423\u041190010112"), id.value());
        assertEquals("\u0423\u041190010112", id.value());
        assertEquals(id.value(), id.toString());
        assertEquals(Optional.of(id), tryParse("\u0423\u041190010112"));
        assertEquals(id.hashCode(), tryParse("\u0423\u041190010112").orElseThrow().hashCode());
        assertEquals(0, id.compareTo(parse("\u0423\u041190010112")));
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
        String[] chars = "\u0423\u041190010112".codePoints().mapToObj(Character::toString).toArray(String[]::new);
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
        expect("\u00a7\u041190010112", ErrorKind.CHARACTERS);
        IdentifierException thrown = assertThrows(IdentifierException.class, () -> parse("\u00a7\u041190010112"));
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
        expect("УБ9001011", ErrorKind.LENGTH);
        expect("У190010112", ErrorKind.STRUCTURE);
        expect("УБ90130112", ErrorKind.DATE);
        expect("ӨҮ02270934", null);
        expect("уб90010112", ErrorKind.CHARACTERS);
        expect("UB90010112", ErrorKind.CHARACTERS);
    }
}
