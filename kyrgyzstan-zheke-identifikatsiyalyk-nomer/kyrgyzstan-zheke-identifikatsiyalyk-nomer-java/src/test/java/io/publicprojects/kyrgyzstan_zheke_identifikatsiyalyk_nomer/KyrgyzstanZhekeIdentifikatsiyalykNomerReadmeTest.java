// The README's code examples, run as tests so that the README cannot drift from the code.
// Generated from the same snippets as the README.
package io.publicprojects.kyrgyzstan_zheke_identifikatsiyalyk_nomer;

import static org.junit.jupiter.api.Assertions.*;

import java.util.List;
import java.util.Optional;
import org.junit.jupiter.api.Test;

class KyrgyzstanZhekeIdentifikatsiyalykNomerReadmeTest {
    /** README: 1. Validate what the user typed */
    @Test
    void tutorial1() {
        String typed = "21501199010012";
        if (KyrgyzstanZhekeIdentifikatsiyalykNomer.validate(typed).isEmpty()) {
            // Accept the value.
        }
        assertTrue(KyrgyzstanZhekeIdentifikatsiyalykNomer.isValid(typed));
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

        Optional<ErrorKind> error = KyrgyzstanZhekeIdentifikatsiyalykNomer.validate("\u00a71501199010012");
        assertEquals("This number contains characters that are not allowed.", error.map(message).orElse(""));
    }

    /** README: 3. Keep the validated value */
    @Test
    void tutorial3() {
        KyrgyzstanZhekeIdentifikatsiyalykNomer id = KyrgyzstanZhekeIdentifikatsiyalykNomer.parse("21501199010012");
        assertEquals("21501199010012", id.value());
        assertEquals("stored 14 characters", "stored " + id.value().length() + " characters");
    }

    /** README: 4. Normalize before storing */
    @Test
    void tutorial4() {
        assertEquals("21501199010012", KyrgyzstanZhekeIdentifikatsiyalykNomer.compact("21501199010012"));
    }

    /** README: 5. Check many values at once */
    @Test
    void tutorial5() {
        List<String> inputs = List.of("21501199010012", "\u00a71501199010012", "");
        List<String> accepted = inputs.stream().filter(KyrgyzstanZhekeIdentifikatsiyalykNomer::isValid).toList();
        assertEquals(List.of("21501199010012"), accepted);

        long problems = inputs.stream().map(KyrgyzstanZhekeIdentifikatsiyalykNomer::validate).filter(Optional::isPresent).count();
        assertEquals(2, problems);
    }

    /** README: 6. Catch an invalid value */
    @Test
    void tutorial6() {
        IdentifierException thrown = assertThrows(IdentifierException.class, () -> KyrgyzstanZhekeIdentifikatsiyalykNomer.parse("\u00a71501199010012"));
        assertEquals(ErrorKind.CHARACTERS, thrown.kind());
        assertTrue(KyrgyzstanZhekeIdentifikatsiyalykNomer.tryParse("\u00a71501199010012").isEmpty());
    }
}
