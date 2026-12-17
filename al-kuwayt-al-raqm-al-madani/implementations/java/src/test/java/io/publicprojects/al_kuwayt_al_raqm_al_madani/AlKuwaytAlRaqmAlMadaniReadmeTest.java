// The README's code examples, run as tests so that the README cannot drift from the code.
// Generated from the same snippets as the README.
package io.publicprojects.al_kuwayt_al_raqm_al_madani;

import static org.junit.jupiter.api.Assertions.*;

import java.util.List;
import java.util.Optional;
import org.junit.jupiter.api.Test;

class AlKuwaytAlRaqmAlMadaniReadmeTest {
    /** README: 1. Validate what the user typed */
    @Test
    void tutorial1() {
        String typed = "290011501239";
        if (AlKuwaytAlRaqmAlMadani.validate(typed).isEmpty()) {
            // Accept the value.
        }
        assertTrue(AlKuwaytAlRaqmAlMadani.isValid(typed));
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

        Optional<ErrorKind> error = AlKuwaytAlRaqmAlMadani.validate("\u00a790011501239");
        assertEquals("This number contains characters that are not allowed.", error.map(message).orElse(""));
    }

    /** README: 3. Keep the validated value */
    @Test
    void tutorial3() {
        AlKuwaytAlRaqmAlMadani id = AlKuwaytAlRaqmAlMadani.parse("290011501239");
        assertEquals("290011501239", id.value());
        assertEquals("stored 12 characters", "stored " + id.value().length() + " characters");
    }

    /** README: 4. Normalize before storing */
    @Test
    void tutorial4() {
        assertEquals("290011501239", AlKuwaytAlRaqmAlMadani.compact("290011501239"));
    }

    /** README: 5. Check many values at once */
    @Test
    void tutorial5() {
        List<String> inputs = List.of("290011501239", "\u00a790011501239", "");
        List<String> accepted = inputs.stream().filter(AlKuwaytAlRaqmAlMadani::isValid).toList();
        assertEquals(List.of("290011501239"), accepted);

        long problems = inputs.stream().map(AlKuwaytAlRaqmAlMadani::validate).filter(Optional::isPresent).count();
        assertEquals(2, problems);
    }

    /** README: 6. Catch an invalid value */
    @Test
    void tutorial6() {
        IdentifierException thrown = assertThrows(IdentifierException.class, () -> AlKuwaytAlRaqmAlMadani.parse("\u00a790011501239"));
        assertEquals(ErrorKind.CHARACTERS, thrown.kind());
        assertTrue(AlKuwaytAlRaqmAlMadani.tryParse("\u00a790011501239").isEmpty());
    }
}
