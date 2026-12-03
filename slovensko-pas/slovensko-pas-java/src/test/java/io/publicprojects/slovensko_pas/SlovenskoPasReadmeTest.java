// The README's code examples, run as tests so that the README cannot drift from the code.
// Generated from the same snippets as the README.
package io.publicprojects.slovensko_pas;

import static org.junit.jupiter.api.Assertions.*;

import java.util.List;
import java.util.Optional;
import org.junit.jupiter.api.Test;

class SlovenskoPasReadmeTest {
    /** README: 1. Validate what the user typed */
    @Test
    void tutorial1() {
        String typed = "AB1234567";
        if (SlovenskoPas.validate(typed).isEmpty()) {
            // Accept the value.
        }
        assertTrue(SlovenskoPas.isValid(typed));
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

        Optional<ErrorKind> error = SlovenskoPas.validate("\u00a7B1234567");
        assertEquals("This number contains characters that are not allowed.", error.map(message).orElse(""));
    }

    /** README: 3. Keep the validated value */
    @Test
    void tutorial3() {
        SlovenskoPas id = SlovenskoPas.parse("AB1234567");
        assertEquals("AB1234567", id.value());
        assertEquals("stored 9 characters", "stored " + id.value().length() + " characters");
    }

    /** README: 4. Normalize before storing */
    @Test
    void tutorial4() {
        assertEquals("AB1234567", SlovenskoPas.compact("AB1234567"));
    }

    /** README: 5. Check many values at once */
    @Test
    void tutorial5() {
        List<String> inputs = List.of("AB1234567", "\u00a7B1234567", "");
        List<String> accepted = inputs.stream().filter(SlovenskoPas::isValid).toList();
        assertEquals(List.of("AB1234567"), accepted);

        long problems = inputs.stream().map(SlovenskoPas::validate).filter(Optional::isPresent).count();
        assertEquals(2, problems);
    }

    /** README: 6. Catch an invalid value */
    @Test
    void tutorial6() {
        IdentifierException thrown = assertThrows(IdentifierException.class, () -> SlovenskoPas.parse("\u00a7B1234567"));
        assertEquals(ErrorKind.CHARACTERS, thrown.kind());
        assertTrue(SlovenskoPas.tryParse("\u00a7B1234567").isEmpty());
    }
}
