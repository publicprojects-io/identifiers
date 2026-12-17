// The README's code examples, run as tests so that the README cannot drift from the code.
// Generated from the same snippets as the README.
package io.publicprojects.luxembourg_matricule;

import static org.junit.jupiter.api.Assertions.*;

import java.util.List;
import java.util.Optional;
import org.junit.jupiter.api.Test;

class LuxembourgMatriculeReadmeTest {
    /** README: 1. Validate what the user typed */
    @Test
    void tutorial1() {
        String typed = "1893 1201 05732";
        if (LuxembourgMatricule.validate(typed).isEmpty()) {
            // Accept the value.
        }
        assertTrue(LuxembourgMatricule.isValid(typed));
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

        Optional<ErrorKind> error = LuxembourgMatricule.validate("\u00a7893 1201 05732");
        assertEquals("This number contains characters that are not allowed.", error.map(message).orElse(""));
    }

    /** README: 3. Keep the validated value */
    @Test
    void tutorial3() {
        LuxembourgMatricule id = LuxembourgMatricule.parse("1893 1201 05732");
        assertEquals("1893120105732", id.value());
        assertEquals("stored 13 characters", "stored " + id.value().length() + " characters");
    }

    /** README: 4. Normalize before storing */
    @Test
    void tutorial4() {
        assertEquals("1893120105732", LuxembourgMatricule.compact("1893 1201 05732"));
    }

    /** README: 5. Check many values at once */
    @Test
    void tutorial5() {
        List<String> inputs = List.of("1893 1201 05732", "\u00a7893 1201 05732", "");
        List<String> accepted = inputs.stream().filter(LuxembourgMatricule::isValid).toList();
        assertEquals(List.of("1893 1201 05732"), accepted);

        long problems = inputs.stream().map(LuxembourgMatricule::validate).filter(Optional::isPresent).count();
        assertEquals(2, problems);
    }

    /** README: 6. Catch an invalid value */
    @Test
    void tutorial6() {
        IdentifierException thrown = assertThrows(IdentifierException.class, () -> LuxembourgMatricule.parse("\u00a7893 1201 05732"));
        assertEquals(ErrorKind.CHARACTERS, thrown.kind());
        assertTrue(LuxembourgMatricule.tryParse("\u00a7893 1201 05732").isEmpty());
    }
}
