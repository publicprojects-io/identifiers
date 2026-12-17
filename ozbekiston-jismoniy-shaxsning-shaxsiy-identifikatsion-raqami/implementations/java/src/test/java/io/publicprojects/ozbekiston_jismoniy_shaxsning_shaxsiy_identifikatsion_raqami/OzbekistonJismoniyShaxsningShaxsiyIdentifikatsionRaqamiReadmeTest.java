// The README's code examples, run as tests so that the README cannot drift from the code.
// Generated from the same snippets as the README.
package io.publicprojects.ozbekiston_jismoniy_shaxsning_shaxsiy_identifikatsion_raqami;

import static org.junit.jupiter.api.Assertions.*;

import java.util.List;
import java.util.Optional;
import org.junit.jupiter.api.Test;

class OzbekistonJismoniyShaxsningShaxsiyIdentifikatsionRaqamiReadmeTest {
    /** README: 1. Validate what the user typed */
    @Test
    void tutorial1() {
        String typed = "31234567890123";
        if (OzbekistonJismoniyShaxsningShaxsiyIdentifikatsionRaqami.validate(typed).isEmpty()) {
            // Accept the value.
        }
        assertTrue(OzbekistonJismoniyShaxsningShaxsiyIdentifikatsionRaqami.isValid(typed));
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

        Optional<ErrorKind> error = OzbekistonJismoniyShaxsningShaxsiyIdentifikatsionRaqami.validate("\u00a71234567890123");
        assertEquals("This number contains characters that are not allowed.", error.map(message).orElse(""));
    }

    /** README: 3. Keep the validated value */
    @Test
    void tutorial3() {
        OzbekistonJismoniyShaxsningShaxsiyIdentifikatsionRaqami id = OzbekistonJismoniyShaxsningShaxsiyIdentifikatsionRaqami.parse("31234567890123");
        assertEquals("31234567890123", id.value());
        assertEquals("stored 14 characters", "stored " + id.value().length() + " characters");
    }

    /** README: 4. Normalize before storing */
    @Test
    void tutorial4() {
        assertEquals("31234567890123", OzbekistonJismoniyShaxsningShaxsiyIdentifikatsionRaqami.compact("31234567890123"));
    }

    /** README: 5. Check many values at once */
    @Test
    void tutorial5() {
        List<String> inputs = List.of("31234567890123", "\u00a71234567890123", "");
        List<String> accepted = inputs.stream().filter(OzbekistonJismoniyShaxsningShaxsiyIdentifikatsionRaqami::isValid).toList();
        assertEquals(List.of("31234567890123"), accepted);

        long problems = inputs.stream().map(OzbekistonJismoniyShaxsningShaxsiyIdentifikatsionRaqami::validate).filter(Optional::isPresent).count();
        assertEquals(2, problems);
    }

    /** README: 6. Catch an invalid value */
    @Test
    void tutorial6() {
        IdentifierException thrown = assertThrows(IdentifierException.class, () -> OzbekistonJismoniyShaxsningShaxsiyIdentifikatsionRaqami.parse("\u00a71234567890123"));
        assertEquals(ErrorKind.CHARACTERS, thrown.kind());
        assertTrue(OzbekistonJismoniyShaxsningShaxsiyIdentifikatsionRaqami.tryParse("\u00a71234567890123").isEmpty());
    }
}
