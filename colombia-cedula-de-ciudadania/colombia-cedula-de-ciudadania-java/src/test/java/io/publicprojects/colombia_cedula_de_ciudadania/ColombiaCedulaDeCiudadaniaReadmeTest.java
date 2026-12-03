// The README's code examples, run as tests so that the README cannot drift from the code.
// Generated from the same snippets as the README.
package io.publicprojects.colombia_cedula_de_ciudadania;

import static org.junit.jupiter.api.Assertions.*;

import java.util.List;
import java.util.Optional;
import org.junit.jupiter.api.Test;

class ColombiaCedulaDeCiudadaniaReadmeTest {
    /** README: 1. Validate what the user typed */
    @Test
    void tutorial1() {
        String typed = "1.020.304.050";
        if (ColombiaCedulaDeCiudadania.validate(typed).isEmpty()) {
            // Accept the value.
        }
        assertTrue(ColombiaCedulaDeCiudadania.isValid(typed));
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

        Optional<ErrorKind> error = ColombiaCedulaDeCiudadania.validate("\u00a7.020.304.050");
        assertEquals("This number contains characters that are not allowed.", error.map(message).orElse(""));
    }

    /** README: 3. Keep the validated value */
    @Test
    void tutorial3() {
        ColombiaCedulaDeCiudadania id = ColombiaCedulaDeCiudadania.parse("1.020.304.050");
        assertEquals("1020304050", id.value());
        assertEquals("stored 10 characters", "stored " + id.value().length() + " characters");
    }

    /** README: 4. Normalize before storing */
    @Test
    void tutorial4() {
        assertEquals("1020304050", ColombiaCedulaDeCiudadania.compact("1.020.304.050"));
    }

    /** README: 5. Check many values at once */
    @Test
    void tutorial5() {
        List<String> inputs = List.of("1.020.304.050", "\u00a7.020.304.050", "");
        List<String> accepted = inputs.stream().filter(ColombiaCedulaDeCiudadania::isValid).toList();
        assertEquals(List.of("1.020.304.050"), accepted);

        long problems = inputs.stream().map(ColombiaCedulaDeCiudadania::validate).filter(Optional::isPresent).count();
        assertEquals(2, problems);
    }

    /** README: 6. Catch an invalid value */
    @Test
    void tutorial6() {
        IdentifierException thrown = assertThrows(IdentifierException.class, () -> ColombiaCedulaDeCiudadania.parse("\u00a7.020.304.050"));
        assertEquals(ErrorKind.CHARACTERS, thrown.kind());
        assertTrue(ColombiaCedulaDeCiudadania.tryParse("\u00a7.020.304.050").isEmpty());
    }
}
