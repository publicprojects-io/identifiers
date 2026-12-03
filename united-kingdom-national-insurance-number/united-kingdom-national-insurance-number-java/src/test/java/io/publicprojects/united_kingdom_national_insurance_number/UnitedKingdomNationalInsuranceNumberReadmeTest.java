// The README's code examples, run as tests so that the README cannot drift from the code.
// Generated from the same snippets as the README.
package io.publicprojects.united_kingdom_national_insurance_number;

import static org.junit.jupiter.api.Assertions.*;

import java.util.List;
import java.util.Optional;
import org.junit.jupiter.api.Test;

class UnitedKingdomNationalInsuranceNumberReadmeTest {
    /** README: 1. Validate what the user typed */
    @Test
    void tutorial1() {
        String typed = "AB 12 34 56 C";
        if (UnitedKingdomNationalInsuranceNumber.validate(typed).isEmpty()) {
            // Accept the value.
        }
        assertTrue(UnitedKingdomNationalInsuranceNumber.isValid(typed));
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

        Optional<ErrorKind> error = UnitedKingdomNationalInsuranceNumber.validate("\u00a7B 12 34 56 C");
        assertEquals("This number contains characters that are not allowed.", error.map(message).orElse(""));
    }

    /** README: 3. Keep the validated value */
    @Test
    void tutorial3() {
        UnitedKingdomNationalInsuranceNumber id = UnitedKingdomNationalInsuranceNumber.parse("AB 12 34 56 C");
        assertEquals("AB123456C", id.value());
        assertEquals("stored 9 characters", "stored " + id.value().length() + " characters");
    }

    /** README: 4. Normalize before storing */
    @Test
    void tutorial4() {
        assertEquals("AB123456C", UnitedKingdomNationalInsuranceNumber.compact("AB 12 34 56 C"));
    }

    /** README: 5. Check many values at once */
    @Test
    void tutorial5() {
        List<String> inputs = List.of("AB 12 34 56 C", "\u00a7B 12 34 56 C", "");
        List<String> accepted = inputs.stream().filter(UnitedKingdomNationalInsuranceNumber::isValid).toList();
        assertEquals(List.of("AB 12 34 56 C"), accepted);

        long problems = inputs.stream().map(UnitedKingdomNationalInsuranceNumber::validate).filter(Optional::isPresent).count();
        assertEquals(2, problems);
    }

    /** README: 6. Catch an invalid value */
    @Test
    void tutorial6() {
        IdentifierException thrown = assertThrows(IdentifierException.class, () -> UnitedKingdomNationalInsuranceNumber.parse("\u00a7B 12 34 56 C"));
        assertEquals(ErrorKind.CHARACTERS, thrown.kind());
        assertTrue(UnitedKingdomNationalInsuranceNumber.tryParse("\u00a7B 12 34 56 C").isEmpty());
    }
}
