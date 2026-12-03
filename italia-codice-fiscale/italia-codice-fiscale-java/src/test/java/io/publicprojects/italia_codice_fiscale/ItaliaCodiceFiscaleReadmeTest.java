// The README's code examples, run as tests so that the README cannot drift from the code.
// Generated from the same snippets as the README.
package io.publicprojects.italia_codice_fiscale;

import static org.junit.jupiter.api.Assertions.*;

import java.util.List;
import java.util.Optional;
import org.junit.jupiter.api.Test;

class ItaliaCodiceFiscaleReadmeTest {
    /** README: 1. Validate what the user typed */
    @Test
    void tutorial1() {
        String typed = "RSSMRA85T10A562S";
        if (ItaliaCodiceFiscale.validate(typed).isEmpty()) {
            // Accept the value.
        }
        assertTrue(ItaliaCodiceFiscale.isValid(typed));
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

        Optional<ErrorKind> error = ItaliaCodiceFiscale.validate("\u00a7SSMRA85T10A562S");
        assertEquals("This number contains characters that are not allowed.", error.map(message).orElse(""));
    }

    /** README: 3. Keep the validated value */
    @Test
    void tutorial3() {
        ItaliaCodiceFiscale id = ItaliaCodiceFiscale.parse("RSSMRA85T10A562S");
        assertEquals("RSSMRA85T10A562S", id.value());
        assertEquals("stored 16 characters", "stored " + id.value().length() + " characters");
    }

    /** README: 4. Normalize before storing */
    @Test
    void tutorial4() {
        assertEquals("RSSMRA85T10A562S", ItaliaCodiceFiscale.compact("RSSMRA85T10A562S"));
    }

    /** README: 5. Check many values at once */
    @Test
    void tutorial5() {
        List<String> inputs = List.of("RSSMRA85T10A562S", "\u00a7SSMRA85T10A562S", "");
        List<String> accepted = inputs.stream().filter(ItaliaCodiceFiscale::isValid).toList();
        assertEquals(List.of("RSSMRA85T10A562S"), accepted);

        long problems = inputs.stream().map(ItaliaCodiceFiscale::validate).filter(Optional::isPresent).count();
        assertEquals(2, problems);
    }

    /** README: 6. Catch an invalid value */
    @Test
    void tutorial6() {
        IdentifierException thrown = assertThrows(IdentifierException.class, () -> ItaliaCodiceFiscale.parse("\u00a7SSMRA85T10A562S"));
        assertEquals(ErrorKind.CHARACTERS, thrown.kind());
        assertTrue(ItaliaCodiceFiscale.tryParse("\u00a7SSMRA85T10A562S").isEmpty());
    }
}
