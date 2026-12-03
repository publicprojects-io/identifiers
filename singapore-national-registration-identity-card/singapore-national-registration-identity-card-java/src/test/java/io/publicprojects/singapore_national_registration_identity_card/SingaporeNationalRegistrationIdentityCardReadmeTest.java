// The README's code examples, run as tests so that the README cannot drift from the code.
// Generated from the same snippets as the README.
package io.publicprojects.singapore_national_registration_identity_card;

import static org.junit.jupiter.api.Assertions.*;

import java.util.List;
import java.util.Optional;
import org.junit.jupiter.api.Test;

class SingaporeNationalRegistrationIdentityCardReadmeTest {
    /** README: 1. Validate what the user typed */
    @Test
    void tutorial1() {
        String typed = "S1234567D";
        if (SingaporeNationalRegistrationIdentityCard.validate(typed).isEmpty()) {
            // Accept the value.
        }
        assertTrue(SingaporeNationalRegistrationIdentityCard.isValid(typed));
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

        Optional<ErrorKind> error = SingaporeNationalRegistrationIdentityCard.validate("\u00a71234567D");
        assertEquals("This number contains characters that are not allowed.", error.map(message).orElse(""));
    }

    /** README: 3. Keep the validated value */
    @Test
    void tutorial3() {
        SingaporeNationalRegistrationIdentityCard id = SingaporeNationalRegistrationIdentityCard.parse("S1234567D");
        assertEquals("S1234567D", id.value());
        assertEquals("stored 9 characters", "stored " + id.value().length() + " characters");
    }

    /** README: 4. Normalize before storing */
    @Test
    void tutorial4() {
        assertEquals("S1234567D", SingaporeNationalRegistrationIdentityCard.compact("S1234567D"));
    }

    /** README: 5. Check many values at once */
    @Test
    void tutorial5() {
        List<String> inputs = List.of("S1234567D", "\u00a71234567D", "");
        List<String> accepted = inputs.stream().filter(SingaporeNationalRegistrationIdentityCard::isValid).toList();
        assertEquals(List.of("S1234567D"), accepted);

        long problems = inputs.stream().map(SingaporeNationalRegistrationIdentityCard::validate).filter(Optional::isPresent).count();
        assertEquals(2, problems);
    }

    /** README: 6. Catch an invalid value */
    @Test
    void tutorial6() {
        IdentifierException thrown = assertThrows(IdentifierException.class, () -> SingaporeNationalRegistrationIdentityCard.parse("\u00a71234567D"));
        assertEquals(ErrorKind.CHARACTERS, thrown.kind());
        assertTrue(SingaporeNationalRegistrationIdentityCard.tryParse("\u00a71234567D").isEmpty());
    }
}
