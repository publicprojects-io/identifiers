// The README's code examples, run as tests so that the README cannot drift from the code.
// Generated from the same snippets as the README.
package io.publicprojects.libya_al_raqm_al_watani;

import static org.junit.jupiter.api.Assertions.*;

import java.util.List;
import java.util.Optional;
import org.junit.jupiter.api.Test;

class LibyaAlRaqmAlWataniReadmeTest {
    /** README: 1. Validate what the user typed */
    @Test
    void tutorial1() {
        String typed = "119800012345";
        if (LibyaAlRaqmAlWatani.validate(typed).isEmpty()) {
            // Accept the value.
        }
        assertTrue(LibyaAlRaqmAlWatani.isValid(typed));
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

        Optional<ErrorKind> error = LibyaAlRaqmAlWatani.validate("\u00a719800012345");
        assertEquals("This number contains characters that are not allowed.", error.map(message).orElse(""));
    }

    /** README: 3. Keep the validated value */
    @Test
    void tutorial3() {
        LibyaAlRaqmAlWatani id = LibyaAlRaqmAlWatani.parse("119800012345");
        assertEquals("119800012345", id.value());
        assertEquals("stored 12 characters", "stored " + id.value().length() + " characters");
    }

    /** README: 4. Normalize before storing */
    @Test
    void tutorial4() {
        assertEquals("119800012345", LibyaAlRaqmAlWatani.compact("119800012345"));
    }

    /** README: 5. Check many values at once */
    @Test
    void tutorial5() {
        List<String> inputs = List.of("119800012345", "\u00a719800012345", "");
        List<String> accepted = inputs.stream().filter(LibyaAlRaqmAlWatani::isValid).toList();
        assertEquals(List.of("119800012345"), accepted);

        long problems = inputs.stream().map(LibyaAlRaqmAlWatani::validate).filter(Optional::isPresent).count();
        assertEquals(2, problems);
    }

    /** README: 6. Catch an invalid value */
    @Test
    void tutorial6() {
        IdentifierException thrown = assertThrows(IdentifierException.class, () -> LibyaAlRaqmAlWatani.parse("\u00a719800012345"));
        assertEquals(ErrorKind.CHARACTERS, thrown.kind());
        assertTrue(LibyaAlRaqmAlWatani.tryParse("\u00a719800012345").isEmpty());
    }
}
