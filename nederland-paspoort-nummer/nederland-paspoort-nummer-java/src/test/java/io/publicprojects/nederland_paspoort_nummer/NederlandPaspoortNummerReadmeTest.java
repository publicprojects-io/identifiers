// The README's code examples, run as tests so that the README cannot drift from the code.
// Generated from the same snippets as the README.
package io.publicprojects.nederland_paspoort_nummer;

import static org.junit.jupiter.api.Assertions.*;

import java.util.List;
import java.util.Optional;
import org.junit.jupiter.api.Test;

class NederlandPaspoortNummerReadmeTest {
    /** README: 1. Validate what the user typed */
    @Test
    void tutorial1() {
        String typed = "SPECI2014";
        if (NederlandPaspoortNummer.validate(typed).isEmpty()) {
            // Accept the value.
        }
        assertTrue(NederlandPaspoortNummer.isValid(typed));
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

        Optional<ErrorKind> error = NederlandPaspoortNummer.validate("\u00a7PECI2014");
        assertEquals("This number contains characters that are not allowed.", error.map(message).orElse(""));
    }

    /** README: 3. Keep the validated value */
    @Test
    void tutorial3() {
        NederlandPaspoortNummer id = NederlandPaspoortNummer.parse("SPECI2014");
        assertEquals("SPECI2014", id.value());
        assertEquals("stored 9 characters", "stored " + id.value().length() + " characters");
    }

    /** README: 4. Normalize before storing */
    @Test
    void tutorial4() {
        assertEquals("SPECI2014", NederlandPaspoortNummer.compact("SPECI2014"));
    }

    /** README: 5. Check many values at once */
    @Test
    void tutorial5() {
        List<String> inputs = List.of("SPECI2014", "\u00a7PECI2014", "");
        List<String> accepted = inputs.stream().filter(NederlandPaspoortNummer::isValid).toList();
        assertEquals(List.of("SPECI2014"), accepted);

        long problems = inputs.stream().map(NederlandPaspoortNummer::validate).filter(Optional::isPresent).count();
        assertEquals(2, problems);
    }

    /** README: 6. Catch an invalid value */
    @Test
    void tutorial6() {
        IdentifierException thrown = assertThrows(IdentifierException.class, () -> NederlandPaspoortNummer.parse("\u00a7PECI2014"));
        assertEquals(ErrorKind.CHARACTERS, thrown.kind());
        assertTrue(NederlandPaspoortNummer.tryParse("\u00a7PECI2014").isEmpty());
    }
}
