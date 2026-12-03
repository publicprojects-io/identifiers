// The README's code examples, run as tests so that the README cannot drift from the code.
// Generated from the same snippets as the README.
package io.publicprojects.polska_numer_identyfikacji_podatkowej;

import static org.junit.jupiter.api.Assertions.*;

import java.util.List;
import java.util.Optional;
import org.junit.jupiter.api.Test;

class PolskaNumerIdentyfikacjiPodatkowejReadmeTest {
    /** README: 1. Validate what the user typed */
    @Test
    void tutorial1() {
        String typed = "123-456-32-18";
        if (PolskaNumerIdentyfikacjiPodatkowej.validate(typed).isEmpty()) {
            // Accept the value.
        }
        assertTrue(PolskaNumerIdentyfikacjiPodatkowej.isValid(typed));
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

        Optional<ErrorKind> error = PolskaNumerIdentyfikacjiPodatkowej.validate("\u00a723-456-32-18");
        assertEquals("This number contains characters that are not allowed.", error.map(message).orElse(""));
    }

    /** README: 3. Keep the validated value */
    @Test
    void tutorial3() {
        PolskaNumerIdentyfikacjiPodatkowej id = PolskaNumerIdentyfikacjiPodatkowej.parse("123-456-32-18");
        assertEquals("1234563218", id.value());
        assertEquals("stored 10 characters", "stored " + id.value().length() + " characters");
    }

    /** README: 4. Normalize before storing */
    @Test
    void tutorial4() {
        assertEquals("1234563218", PolskaNumerIdentyfikacjiPodatkowej.compact("123-456-32-18"));
    }

    /** README: 5. Check many values at once */
    @Test
    void tutorial5() {
        List<String> inputs = List.of("123-456-32-18", "\u00a723-456-32-18", "");
        List<String> accepted = inputs.stream().filter(PolskaNumerIdentyfikacjiPodatkowej::isValid).toList();
        assertEquals(List.of("123-456-32-18"), accepted);

        long problems = inputs.stream().map(PolskaNumerIdentyfikacjiPodatkowej::validate).filter(Optional::isPresent).count();
        assertEquals(2, problems);
    }

    /** README: 6. Catch an invalid value */
    @Test
    void tutorial6() {
        IdentifierException thrown = assertThrows(IdentifierException.class, () -> PolskaNumerIdentyfikacjiPodatkowej.parse("\u00a723-456-32-18"));
        assertEquals(ErrorKind.CHARACTERS, thrown.kind());
        assertTrue(PolskaNumerIdentyfikacjiPodatkowej.tryParse("\u00a723-456-32-18").isEmpty());
    }
}
