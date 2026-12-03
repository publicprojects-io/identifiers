// The README's code examples, run as tests so that the README cannot drift from the code.
// Generated from the same snippets as the README.
package io.publicprojects.nederland_burgerservice_nummer;

import static org.junit.jupiter.api.Assertions.*;

import java.util.List;
import java.util.Optional;
import org.junit.jupiter.api.Test;

class NederlandBurgerserviceNummerReadmeTest {
    /** README: 1. Validate what the user typed */
    @Test
    void tutorial1() {
        String typed = "111222333";
        if (NederlandBurgerserviceNummer.validate(typed).isEmpty()) {
            // Accept the value.
        }
        assertTrue(NederlandBurgerserviceNummer.isValid(typed));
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

        Optional<ErrorKind> error = NederlandBurgerserviceNummer.validate("\u00a711222333");
        assertEquals("This number contains characters that are not allowed.", error.map(message).orElse(""));
    }

    /** README: 3. Keep the validated value */
    @Test
    void tutorial3() {
        NederlandBurgerserviceNummer id = NederlandBurgerserviceNummer.parse("111222333");
        assertEquals("111222333", id.value());
        assertEquals("stored 9 characters", "stored " + id.value().length() + " characters");
    }

    /** README: 4. Normalize before storing */
    @Test
    void tutorial4() {
        assertEquals("111222333", NederlandBurgerserviceNummer.compact("111222333"));
    }

    /** README: 5. Check many values at once */
    @Test
    void tutorial5() {
        List<String> inputs = List.of("111222333", "\u00a711222333", "");
        List<String> accepted = inputs.stream().filter(NederlandBurgerserviceNummer::isValid).toList();
        assertEquals(List.of("111222333"), accepted);

        long problems = inputs.stream().map(NederlandBurgerserviceNummer::validate).filter(Optional::isPresent).count();
        assertEquals(2, problems);
    }

    /** README: 6. Catch an invalid value */
    @Test
    void tutorial6() {
        IdentifierException thrown = assertThrows(IdentifierException.class, () -> NederlandBurgerserviceNummer.parse("\u00a711222333"));
        assertEquals(ErrorKind.CHARACTERS, thrown.kind());
        assertTrue(NederlandBurgerserviceNummer.tryParse("\u00a711222333").isEmpty());
    }
}
