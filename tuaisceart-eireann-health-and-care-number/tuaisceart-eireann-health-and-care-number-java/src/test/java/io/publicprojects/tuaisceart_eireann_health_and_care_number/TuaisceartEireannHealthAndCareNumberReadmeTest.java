// The README's code examples, run as tests so that the README cannot drift from the code.
// Generated from the same snippets as the README.
package io.publicprojects.tuaisceart_eireann_health_and_care_number;

import static org.junit.jupiter.api.Assertions.*;

import java.util.List;
import java.util.Optional;
import org.junit.jupiter.api.Test;

class TuaisceartEireannHealthAndCareNumberReadmeTest {
    /** README: 1. Validate what the user typed */
    @Test
    void tutorial1() {
        String typed = "943 476 5919";
        if (TuaisceartEireannHealthAndCareNumber.validate(typed).isEmpty()) {
            // Accept the value.
        }
        assertTrue(TuaisceartEireannHealthAndCareNumber.isValid(typed));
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

        Optional<ErrorKind> error = TuaisceartEireannHealthAndCareNumber.validate("\u00a743 476 5919");
        assertEquals("This number contains characters that are not allowed.", error.map(message).orElse(""));
    }

    /** README: 3. Keep the validated value */
    @Test
    void tutorial3() {
        TuaisceartEireannHealthAndCareNumber id = TuaisceartEireannHealthAndCareNumber.parse("943 476 5919");
        assertEquals("9434765919", id.value());
        assertEquals("stored 10 characters", "stored " + id.value().length() + " characters");
    }

    /** README: 4. Normalize before storing */
    @Test
    void tutorial4() {
        assertEquals("9434765919", TuaisceartEireannHealthAndCareNumber.compact("943 476 5919"));
    }

    /** README: 5. Check many values at once */
    @Test
    void tutorial5() {
        List<String> inputs = List.of("943 476 5919", "\u00a743 476 5919", "");
        List<String> accepted = inputs.stream().filter(TuaisceartEireannHealthAndCareNumber::isValid).toList();
        assertEquals(List.of("943 476 5919"), accepted);

        long problems = inputs.stream().map(TuaisceartEireannHealthAndCareNumber::validate).filter(Optional::isPresent).count();
        assertEquals(2, problems);
    }

    /** README: 6. Catch an invalid value */
    @Test
    void tutorial6() {
        IdentifierException thrown = assertThrows(IdentifierException.class, () -> TuaisceartEireannHealthAndCareNumber.parse("\u00a743 476 5919"));
        assertEquals(ErrorKind.CHARACTERS, thrown.kind());
        assertTrue(TuaisceartEireannHealthAndCareNumber.tryParse("\u00a743 476 5919").isEmpty());
    }
}
