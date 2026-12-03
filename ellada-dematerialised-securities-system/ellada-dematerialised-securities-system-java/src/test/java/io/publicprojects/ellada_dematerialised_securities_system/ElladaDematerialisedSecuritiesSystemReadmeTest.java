// The README's code examples, run as tests so that the README cannot drift from the code.
// Generated from the same snippets as the README.
package io.publicprojects.ellada_dematerialised_securities_system;

import static org.junit.jupiter.api.Assertions.*;

import java.util.List;
import java.util.Optional;
import org.junit.jupiter.api.Test;

class ElladaDematerialisedSecuritiesSystemReadmeTest {
    /** README: 1. Validate what the user typed */
    @Test
    void tutorial1() {
        String typed = "1234567890";
        if (ElladaDematerialisedSecuritiesSystem.validate(typed).isEmpty()) {
            // Accept the value.
        }
        assertTrue(ElladaDematerialisedSecuritiesSystem.isValid(typed));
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

        Optional<ErrorKind> error = ElladaDematerialisedSecuritiesSystem.validate("\u00a7234567890");
        assertEquals("This number contains characters that are not allowed.", error.map(message).orElse(""));
    }

    /** README: 3. Keep the validated value */
    @Test
    void tutorial3() {
        ElladaDematerialisedSecuritiesSystem id = ElladaDematerialisedSecuritiesSystem.parse("1234567890");
        assertEquals("1234567890", id.value());
        assertEquals("stored 10 characters", "stored " + id.value().length() + " characters");
    }

    /** README: 4. Normalize before storing */
    @Test
    void tutorial4() {
        assertEquals("1234567890", ElladaDematerialisedSecuritiesSystem.compact("1234567890"));
    }

    /** README: 5. Check many values at once */
    @Test
    void tutorial5() {
        List<String> inputs = List.of("1234567890", "\u00a7234567890", "");
        List<String> accepted = inputs.stream().filter(ElladaDematerialisedSecuritiesSystem::isValid).toList();
        assertEquals(List.of("1234567890"), accepted);

        long problems = inputs.stream().map(ElladaDematerialisedSecuritiesSystem::validate).filter(Optional::isPresent).count();
        assertEquals(2, problems);
    }

    /** README: 6. Catch an invalid value */
    @Test
    void tutorial6() {
        IdentifierException thrown = assertThrows(IdentifierException.class, () -> ElladaDematerialisedSecuritiesSystem.parse("\u00a7234567890"));
        assertEquals(ErrorKind.CHARACTERS, thrown.kind());
        assertTrue(ElladaDematerialisedSecuritiesSystem.tryParse("\u00a7234567890").isEmpty());
    }
}
