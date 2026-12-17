// The README's code examples, run as tests so that the README cannot drift from the code.
// Generated from the same snippets as the README.
package io.publicprojects.bharat_ayushman_bharat_health_account_number;

import static org.junit.jupiter.api.Assertions.*;

import java.util.List;
import java.util.Optional;
import org.junit.jupiter.api.Test;

class BharatAyushmanBharatHealthAccountNumberReadmeTest {
    /** README: 1. Validate what the user typed */
    @Test
    void tutorial1() {
        String typed = "12-3456-7890-1234";
        if (BharatAyushmanBharatHealthAccountNumber.validate(typed).isEmpty()) {
            // Accept the value.
        }
        assertTrue(BharatAyushmanBharatHealthAccountNumber.isValid(typed));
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

        Optional<ErrorKind> error = BharatAyushmanBharatHealthAccountNumber.validate("\u00a72-3456-7890-1234");
        assertEquals("This number contains characters that are not allowed.", error.map(message).orElse(""));
    }

    /** README: 3. Keep the validated value */
    @Test
    void tutorial3() {
        BharatAyushmanBharatHealthAccountNumber id = BharatAyushmanBharatHealthAccountNumber.parse("12-3456-7890-1234");
        assertEquals("12345678901234", id.value());
        assertEquals("stored 14 characters", "stored " + id.value().length() + " characters");
    }

    /** README: 4. Normalize before storing */
    @Test
    void tutorial4() {
        assertEquals("12345678901234", BharatAyushmanBharatHealthAccountNumber.compact("12-3456-7890-1234"));
    }

    /** README: 5. Check many values at once */
    @Test
    void tutorial5() {
        List<String> inputs = List.of("12-3456-7890-1234", "\u00a72-3456-7890-1234", "");
        List<String> accepted = inputs.stream().filter(BharatAyushmanBharatHealthAccountNumber::isValid).toList();
        assertEquals(List.of("12-3456-7890-1234"), accepted);

        long problems = inputs.stream().map(BharatAyushmanBharatHealthAccountNumber::validate).filter(Optional::isPresent).count();
        assertEquals(2, problems);
    }

    /** README: 6. Catch an invalid value */
    @Test
    void tutorial6() {
        IdentifierException thrown = assertThrows(IdentifierException.class, () -> BharatAyushmanBharatHealthAccountNumber.parse("\u00a72-3456-7890-1234"));
        assertEquals(ErrorKind.CHARACTERS, thrown.kind());
        assertTrue(BharatAyushmanBharatHealthAccountNumber.tryParse("\u00a72-3456-7890-1234").isEmpty());
    }
}
