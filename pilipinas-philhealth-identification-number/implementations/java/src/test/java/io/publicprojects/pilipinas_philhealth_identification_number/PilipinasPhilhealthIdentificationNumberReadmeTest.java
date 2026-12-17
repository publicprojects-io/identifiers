// The README's code examples, run as tests so that the README cannot drift from the code.
// Generated from the same snippets as the README.
package io.publicprojects.pilipinas_philhealth_identification_number;

import static org.junit.jupiter.api.Assertions.*;

import java.util.List;
import java.util.Optional;
import org.junit.jupiter.api.Test;

class PilipinasPhilhealthIdentificationNumberReadmeTest {
    /** README: 1. Validate what the user typed */
    @Test
    void tutorial1() {
        String typed = "12-345678901-2";
        if (PilipinasPhilhealthIdentificationNumber.validate(typed).isEmpty()) {
            // Accept the value.
        }
        assertTrue(PilipinasPhilhealthIdentificationNumber.isValid(typed));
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

        Optional<ErrorKind> error = PilipinasPhilhealthIdentificationNumber.validate("\u00a72-345678901-2");
        assertEquals("This number contains characters that are not allowed.", error.map(message).orElse(""));
    }

    /** README: 3. Keep the validated value */
    @Test
    void tutorial3() {
        PilipinasPhilhealthIdentificationNumber id = PilipinasPhilhealthIdentificationNumber.parse("12-345678901-2");
        assertEquals("123456789012", id.value());
        assertEquals("stored 12 characters", "stored " + id.value().length() + " characters");
    }

    /** README: 4. Normalize before storing */
    @Test
    void tutorial4() {
        assertEquals("123456789012", PilipinasPhilhealthIdentificationNumber.compact("12-345678901-2"));
    }

    /** README: 5. Check many values at once */
    @Test
    void tutorial5() {
        List<String> inputs = List.of("12-345678901-2", "\u00a72-345678901-2", "");
        List<String> accepted = inputs.stream().filter(PilipinasPhilhealthIdentificationNumber::isValid).toList();
        assertEquals(List.of("12-345678901-2"), accepted);

        long problems = inputs.stream().map(PilipinasPhilhealthIdentificationNumber::validate).filter(Optional::isPresent).count();
        assertEquals(2, problems);
    }

    /** README: 6. Catch an invalid value */
    @Test
    void tutorial6() {
        IdentifierException thrown = assertThrows(IdentifierException.class, () -> PilipinasPhilhealthIdentificationNumber.parse("\u00a72-345678901-2"));
        assertEquals(ErrorKind.CHARACTERS, thrown.kind());
        assertTrue(PilipinasPhilhealthIdentificationNumber.tryParse("\u00a72-345678901-2").isEmpty());
    }
}
