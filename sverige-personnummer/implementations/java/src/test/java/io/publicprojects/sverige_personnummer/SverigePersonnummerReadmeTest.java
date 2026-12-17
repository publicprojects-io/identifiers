// The README's code examples, run as tests so that the README cannot drift from the code.
// Generated from the same snippets as the README.
package io.publicprojects.sverige_personnummer;

import static org.junit.jupiter.api.Assertions.*;

import java.util.List;
import java.util.Optional;
import org.junit.jupiter.api.Test;

class SverigePersonnummerReadmeTest {
    /** README: 1. Validate what the user typed */
    @Test
    void tutorial1() {
        String typed = "811218-9876";
        if (SverigePersonnummer.validate(typed).isEmpty()) {
            // Accept the value.
        }
        assertTrue(SverigePersonnummer.isValid(typed));
    }

    /** README: 2. Tell the user what is wrong */
    @Test
    void tutorial2() {
        java.util.function.Function<ErrorKind, String> message = error -> switch (error) {
                case CHARACTERS -> "This number contains characters that are not allowed.";
                case LENGTH -> "This number has the wrong number of characters.";
                case CHECKSUM -> "This number looks mistyped: its check digit does not match.";
                case DATE -> "The date of birth in this number is not a real date.";
                case STRUCTURE -> "This number does not follow the issuing rules.";
        };

        Optional<ErrorKind> error = SverigePersonnummer.validate("\u00a711218-9876");
        assertEquals("This number contains characters that are not allowed.", error.map(message).orElse(""));
    }

    /** README: 3. Keep the validated value */
    @Test
    void tutorial3() {
        SverigePersonnummer id = SverigePersonnummer.parse("811218-9876");
        assertEquals("8112189876", id.value());
        assertEquals("stored 10 characters", "stored " + id.value().length() + " characters");
    }

    /** README: 4. Normalize before storing */
    @Test
    void tutorial4() {
        assertEquals("8112189876", SverigePersonnummer.compact("811218-9876"));
    }

    /** README: 5. Check many values at once */
    @Test
    void tutorial5() {
        List<String> inputs = List.of("811218-9876", "\u00a711218-9876", "");
        List<String> accepted = inputs.stream().filter(SverigePersonnummer::isValid).toList();
        assertEquals(List.of("811218-9876"), accepted);

        long problems = inputs.stream().map(SverigePersonnummer::validate).filter(Optional::isPresent).count();
        assertEquals(2, problems);
    }

    /** README: 6. Catch an invalid value */
    @Test
    void tutorial6() {
        IdentifierException thrown = assertThrows(IdentifierException.class, () -> SverigePersonnummer.parse("\u00a711218-9876"));
        assertEquals(ErrorKind.CHARACTERS, thrown.kind());
        assertTrue(SverigePersonnummer.tryParse("\u00a711218-9876").isEmpty());
    }
}
