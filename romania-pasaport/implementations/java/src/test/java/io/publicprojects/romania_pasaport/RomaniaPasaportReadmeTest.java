// The README's code examples, run as tests so that the README cannot drift from the code.
// Generated from the same snippets as the README.
package io.publicprojects.romania_pasaport;

import static org.junit.jupiter.api.Assertions.*;

import java.util.List;
import java.util.Optional;
import org.junit.jupiter.api.Test;

class RomaniaPasaportReadmeTest {
    /** README: 1. Validate what the user typed */
    @Test
    void tutorial1() {
        String typed = "AB123456";
        if (RomaniaPasaport.validate(typed).isEmpty()) {
            // Accept the value.
        }
        assertTrue(RomaniaPasaport.isValid(typed));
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

        Optional<ErrorKind> error = RomaniaPasaport.validate("\u00a7B123456");
        assertEquals("This number contains characters that are not allowed.", error.map(message).orElse(""));
    }

    /** README: 3. Keep the validated value */
    @Test
    void tutorial3() {
        RomaniaPasaport id = RomaniaPasaport.parse("AB123456");
        assertEquals("AB123456", id.value());
        assertEquals("stored 8 characters", "stored " + id.value().length() + " characters");
    }

    /** README: 4. Normalize before storing */
    @Test
    void tutorial4() {
        assertEquals("AB123456", RomaniaPasaport.compact("AB123456"));
    }

    /** README: 5. Check many values at once */
    @Test
    void tutorial5() {
        List<String> inputs = List.of("AB123456", "\u00a7B123456", "");
        List<String> accepted = inputs.stream().filter(RomaniaPasaport::isValid).toList();
        assertEquals(List.of("AB123456"), accepted);

        long problems = inputs.stream().map(RomaniaPasaport::validate).filter(Optional::isPresent).count();
        assertEquals(2, problems);
    }

    /** README: 6. Catch an invalid value */
    @Test
    void tutorial6() {
        IdentifierException thrown = assertThrows(IdentifierException.class, () -> RomaniaPasaport.parse("\u00a7B123456"));
        assertEquals(ErrorKind.CHARACTERS, thrown.kind());
        assertTrue(RomaniaPasaport.tryParse("\u00a7B123456").isEmpty());
    }
}
