// The README's code examples, run as tests so that the README cannot drift from the code.
// Generated from the same snippets as the README.
package io.publicprojects.liechtenstein_national_identity_card_number;

import static org.junit.jupiter.api.Assertions.*;

import java.util.List;
import java.util.Optional;
import org.junit.jupiter.api.Test;

class LiechtensteinNationalIdentityCardNumberReadmeTest {
    /** README: 1. Validate what the user typed */
    @Test
    void tutorial1() {
        String typed = "ID022143586";
        if (LiechtensteinNationalIdentityCardNumber.validate(typed).isEmpty()) {
            // Accept the value.
        }
        assertTrue(LiechtensteinNationalIdentityCardNumber.isValid(typed));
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

        Optional<ErrorKind> error = LiechtensteinNationalIdentityCardNumber.validate("\u00a7D022143586");
        assertEquals("This number contains characters that are not allowed.", error.map(message).orElse(""));
    }

    /** README: 3. Keep the validated value */
    @Test
    void tutorial3() {
        LiechtensteinNationalIdentityCardNumber id = LiechtensteinNationalIdentityCardNumber.parse("ID022143586");
        assertEquals("ID022143586", id.value());
        assertEquals("stored 11 characters", "stored " + id.value().length() + " characters");
    }

    /** README: 4. Normalize before storing */
    @Test
    void tutorial4() {
        assertEquals("ID022143586", LiechtensteinNationalIdentityCardNumber.compact("ID022143586"));
    }

    /** README: 5. Check many values at once */
    @Test
    void tutorial5() {
        List<String> inputs = List.of("ID022143586", "\u00a7D022143586", "");
        List<String> accepted = inputs.stream().filter(LiechtensteinNationalIdentityCardNumber::isValid).toList();
        assertEquals(List.of("ID022143586"), accepted);

        long problems = inputs.stream().map(LiechtensteinNationalIdentityCardNumber::validate).filter(Optional::isPresent).count();
        assertEquals(2, problems);
    }

    /** README: 6. Catch an invalid value */
    @Test
    void tutorial6() {
        IdentifierException thrown = assertThrows(IdentifierException.class, () -> LiechtensteinNationalIdentityCardNumber.parse("\u00a7D022143586"));
        assertEquals(ErrorKind.CHARACTERS, thrown.kind());
        assertTrue(LiechtensteinNationalIdentityCardNumber.tryParse("\u00a7D022143586").isEmpty());
    }
}
