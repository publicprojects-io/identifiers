// The README's code examples, run as tests so that the README cannot drift from the code.
// Generated from the same snippets as the README.
package io.publicprojects.indonesia_nomor_induk_kependudukan;

import static org.junit.jupiter.api.Assertions.*;

import java.util.List;
import java.util.Optional;
import org.junit.jupiter.api.Test;

class IndonesiaNomorIndukKependudukanReadmeTest {
    /** README: 1. Validate what the user typed */
    @Test
    void tutorial1() {
        String typed = "3171 0145 0180 0001";
        if (IndonesiaNomorIndukKependudukan.validate(typed).isEmpty()) {
            // Accept the value.
        }
        assertTrue(IndonesiaNomorIndukKependudukan.isValid(typed));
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

        Optional<ErrorKind> error = IndonesiaNomorIndukKependudukan.validate("\u00a7171 0145 0180 0001");
        assertEquals("This number contains characters that are not allowed.", error.map(message).orElse(""));
    }

    /** README: 3. Keep the validated value */
    @Test
    void tutorial3() {
        IndonesiaNomorIndukKependudukan id = IndonesiaNomorIndukKependudukan.parse("3171 0145 0180 0001");
        assertEquals("3171014501800001", id.value());
        assertEquals("stored 16 characters", "stored " + id.value().length() + " characters");
    }

    /** README: 4. Normalize before storing */
    @Test
    void tutorial4() {
        assertEquals("3171014501800001", IndonesiaNomorIndukKependudukan.compact("3171 0145 0180 0001"));
    }

    /** README: 5. Check many values at once */
    @Test
    void tutorial5() {
        List<String> inputs = List.of("3171 0145 0180 0001", "\u00a7171 0145 0180 0001", "");
        List<String> accepted = inputs.stream().filter(IndonesiaNomorIndukKependudukan::isValid).toList();
        assertEquals(List.of("3171 0145 0180 0001"), accepted);

        long problems = inputs.stream().map(IndonesiaNomorIndukKependudukan::validate).filter(Optional::isPresent).count();
        assertEquals(2, problems);
    }

    /** README: 6. Catch an invalid value */
    @Test
    void tutorial6() {
        IdentifierException thrown = assertThrows(IdentifierException.class, () -> IndonesiaNomorIndukKependudukan.parse("\u00a7171 0145 0180 0001"));
        assertEquals(ErrorKind.CHARACTERS, thrown.kind());
        assertTrue(IndonesiaNomorIndukKependudukan.tryParse("\u00a7171 0145 0180 0001").isEmpty());
    }
}
