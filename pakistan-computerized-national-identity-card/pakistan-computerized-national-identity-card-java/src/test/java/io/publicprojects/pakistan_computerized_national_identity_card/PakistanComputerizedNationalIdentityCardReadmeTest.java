// The README's code examples, run as tests so that the README cannot drift from the code.
// Generated from the same snippets as the README.
package io.publicprojects.pakistan_computerized_national_identity_card;

import static org.junit.jupiter.api.Assertions.*;

import java.util.List;
import java.util.Optional;
import org.junit.jupiter.api.Test;

class PakistanComputerizedNationalIdentityCardReadmeTest {
    /** README: 1. Validate what the user typed */
    @Test
    void tutorial1() {
        String typed = "35202-1234567-1";
        if (PakistanComputerizedNationalIdentityCard.validate(typed).isEmpty()) {
            // Accept the value.
        }
        assertTrue(PakistanComputerizedNationalIdentityCard.isValid(typed));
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

        Optional<ErrorKind> error = PakistanComputerizedNationalIdentityCard.validate("\u00a75202-1234567-1");
        assertEquals("This number contains characters that are not allowed.", error.map(message).orElse(""));
    }

    /** README: 3. Keep the validated value */
    @Test
    void tutorial3() {
        PakistanComputerizedNationalIdentityCard id = PakistanComputerizedNationalIdentityCard.parse("35202-1234567-1");
        assertEquals("3520212345671", id.value());
        assertEquals("stored 13 characters", "stored " + id.value().length() + " characters");
    }

    /** README: 4. Normalize before storing */
    @Test
    void tutorial4() {
        assertEquals("3520212345671", PakistanComputerizedNationalIdentityCard.compact("35202-1234567-1"));
    }

    /** README: 5. Check many values at once */
    @Test
    void tutorial5() {
        List<String> inputs = List.of("35202-1234567-1", "\u00a75202-1234567-1", "");
        List<String> accepted = inputs.stream().filter(PakistanComputerizedNationalIdentityCard::isValid).toList();
        assertEquals(List.of("35202-1234567-1"), accepted);

        long problems = inputs.stream().map(PakistanComputerizedNationalIdentityCard::validate).filter(Optional::isPresent).count();
        assertEquals(2, problems);
    }

    /** README: 6. Catch an invalid value */
    @Test
    void tutorial6() {
        IdentifierException thrown = assertThrows(IdentifierException.class, () -> PakistanComputerizedNationalIdentityCard.parse("\u00a75202-1234567-1"));
        assertEquals(ErrorKind.CHARACTERS, thrown.kind());
        assertTrue(PakistanComputerizedNationalIdentityCard.tryParse("\u00a75202-1234567-1").isEmpty());
    }
}
