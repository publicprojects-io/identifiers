// The README's code examples, run as tests so that the README cannot drift from the code.
// Generated from the same snippets as the README.
package io.publicprojects.bharat_aadhaar;

import static org.junit.jupiter.api.Assertions.*;

import java.util.List;
import java.util.Optional;
import org.junit.jupiter.api.Test;

class BharatAadhaarReadmeTest {
    /** README: 1. Validate what the user typed */
    @Test
    void tutorial1() {
        String typed = "2341 2341 2346";
        if (BharatAadhaar.validate(typed).isEmpty()) {
            // Accept the value.
        }
        assertTrue(BharatAadhaar.isValid(typed));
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

        Optional<ErrorKind> error = BharatAadhaar.validate("\u00a7341 2341 2346");
        assertEquals("This number contains characters that are not allowed.", error.map(message).orElse(""));
    }

    /** README: 3. Keep the validated value */
    @Test
    void tutorial3() {
        BharatAadhaar id = BharatAadhaar.parse("2341 2341 2346");
        assertEquals("234123412346", id.value());
        assertEquals("stored 12 characters", "stored " + id.value().length() + " characters");
    }

    /** README: 4. Normalize before storing */
    @Test
    void tutorial4() {
        assertEquals("234123412346", BharatAadhaar.compact("2341 2341 2346"));
    }

    /** README: 5. Check many values at once */
    @Test
    void tutorial5() {
        List<String> inputs = List.of("2341 2341 2346", "\u00a7341 2341 2346", "");
        List<String> accepted = inputs.stream().filter(BharatAadhaar::isValid).toList();
        assertEquals(List.of("2341 2341 2346"), accepted);

        long problems = inputs.stream().map(BharatAadhaar::validate).filter(Optional::isPresent).count();
        assertEquals(2, problems);
    }

    /** README: 6. Catch an invalid value */
    @Test
    void tutorial6() {
        IdentifierException thrown = assertThrows(IdentifierException.class, () -> BharatAadhaar.parse("\u00a7341 2341 2346"));
        assertEquals(ErrorKind.CHARACTERS, thrown.kind());
        assertTrue(BharatAadhaar.tryParse("\u00a7341 2341 2346").isEmpty());
    }
}
