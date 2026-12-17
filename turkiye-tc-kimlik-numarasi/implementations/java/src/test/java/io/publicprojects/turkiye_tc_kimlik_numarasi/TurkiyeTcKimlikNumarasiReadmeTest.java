// The README's code examples, run as tests so that the README cannot drift from the code.
// Generated from the same snippets as the README.
package io.publicprojects.turkiye_tc_kimlik_numarasi;

import static org.junit.jupiter.api.Assertions.*;

import java.util.List;
import java.util.Optional;
import org.junit.jupiter.api.Test;

class TurkiyeTcKimlikNumarasiReadmeTest {
    /** README: 1. Validate what the user typed */
    @Test
    void tutorial1() {
        String typed = "10000000146";
        if (TurkiyeTcKimlikNumarasi.validate(typed).isEmpty()) {
            // Accept the value.
        }
        assertTrue(TurkiyeTcKimlikNumarasi.isValid(typed));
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

        Optional<ErrorKind> error = TurkiyeTcKimlikNumarasi.validate("\u00a70000000146");
        assertEquals("This number contains characters that are not allowed.", error.map(message).orElse(""));
    }

    /** README: 3. Keep the validated value */
    @Test
    void tutorial3() {
        TurkiyeTcKimlikNumarasi id = TurkiyeTcKimlikNumarasi.parse("10000000146");
        assertEquals("10000000146", id.value());
        assertEquals("stored 11 characters", "stored " + id.value().length() + " characters");
    }

    /** README: 4. Normalize before storing */
    @Test
    void tutorial4() {
        assertEquals("10000000146", TurkiyeTcKimlikNumarasi.compact("10000000146"));
    }

    /** README: 5. Check many values at once */
    @Test
    void tutorial5() {
        List<String> inputs = List.of("10000000146", "\u00a70000000146", "");
        List<String> accepted = inputs.stream().filter(TurkiyeTcKimlikNumarasi::isValid).toList();
        assertEquals(List.of("10000000146"), accepted);

        long problems = inputs.stream().map(TurkiyeTcKimlikNumarasi::validate).filter(Optional::isPresent).count();
        assertEquals(2, problems);
    }

    /** README: 6. Catch an invalid value */
    @Test
    void tutorial6() {
        IdentifierException thrown = assertThrows(IdentifierException.class, () -> TurkiyeTcKimlikNumarasi.parse("\u00a70000000146"));
        assertEquals(ErrorKind.CHARACTERS, thrown.kind());
        assertTrue(TurkiyeTcKimlikNumarasi.tryParse("\u00a70000000146").isEmpty());
    }
}
