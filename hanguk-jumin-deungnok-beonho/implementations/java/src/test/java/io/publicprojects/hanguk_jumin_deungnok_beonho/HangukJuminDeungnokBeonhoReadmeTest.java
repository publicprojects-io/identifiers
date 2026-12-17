// The README's code examples, run as tests so that the README cannot drift from the code.
// Generated from the same snippets as the README.
package io.publicprojects.hanguk_jumin_deungnok_beonho;

import static org.junit.jupiter.api.Assertions.*;

import java.util.List;
import java.util.Optional;
import org.junit.jupiter.api.Test;

class HangukJuminDeungnokBeonhoReadmeTest {
    /** README: 1. Validate what the user typed */
    @Test
    void tutorial1() {
        String typed = "800101-1234567";
        if (HangukJuminDeungnokBeonho.validate(typed).isEmpty()) {
            // Accept the value.
        }
        assertTrue(HangukJuminDeungnokBeonho.isValid(typed));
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

        Optional<ErrorKind> error = HangukJuminDeungnokBeonho.validate("\u00a700101-1234567");
        assertEquals("This number contains characters that are not allowed.", error.map(message).orElse(""));
    }

    /** README: 3. Keep the validated value */
    @Test
    void tutorial3() {
        HangukJuminDeungnokBeonho id = HangukJuminDeungnokBeonho.parse("800101-1234567");
        assertEquals("8001011234567", id.value());
        assertEquals("stored 13 characters", "stored " + id.value().length() + " characters");
    }

    /** README: 4. Normalize before storing */
    @Test
    void tutorial4() {
        assertEquals("8001011234567", HangukJuminDeungnokBeonho.compact("800101-1234567"));
    }

    /** README: 5. Check many values at once */
    @Test
    void tutorial5() {
        List<String> inputs = List.of("800101-1234567", "\u00a700101-1234567", "");
        List<String> accepted = inputs.stream().filter(HangukJuminDeungnokBeonho::isValid).toList();
        assertEquals(List.of("800101-1234567"), accepted);

        long problems = inputs.stream().map(HangukJuminDeungnokBeonho::validate).filter(Optional::isPresent).count();
        assertEquals(2, problems);
    }

    /** README: 6. Catch an invalid value */
    @Test
    void tutorial6() {
        IdentifierException thrown = assertThrows(IdentifierException.class, () -> HangukJuminDeungnokBeonho.parse("\u00a700101-1234567"));
        assertEquals(ErrorKind.CHARACTERS, thrown.kind());
        assertTrue(HangukJuminDeungnokBeonho.tryParse("\u00a700101-1234567").isEmpty());
    }
}
