// The README's code examples, run as tests so that the README cannot drift from the code.
// Generated from the same snippets as the README.
package io.publicprojects.azerbaycan_vergi_odeyicisinin_eynilesdirme_nomresi;

import static org.junit.jupiter.api.Assertions.*;

import java.util.List;
import java.util.Optional;
import org.junit.jupiter.api.Test;

class AzerbaycanVergiOdeyicisininEynilesdirmeNomresiReadmeTest {
    /** README: 1. Validate what the user typed */
    @Test
    void tutorial1() {
        String typed = "1400057421";
        if (AzerbaycanVergiOdeyicisininEynilesdirmeNomresi.validate(typed).isEmpty()) {
            // Accept the value.
        }
        assertTrue(AzerbaycanVergiOdeyicisininEynilesdirmeNomresi.isValid(typed));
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

        Optional<ErrorKind> error = AzerbaycanVergiOdeyicisininEynilesdirmeNomresi.validate("\u00a7400057421");
        assertEquals("This number contains characters that are not allowed.", error.map(message).orElse(""));
    }

    /** README: 3. Keep the validated value */
    @Test
    void tutorial3() {
        AzerbaycanVergiOdeyicisininEynilesdirmeNomresi id = AzerbaycanVergiOdeyicisininEynilesdirmeNomresi.parse("1400057421");
        assertEquals("1400057421", id.value());
        assertEquals("stored 10 characters", "stored " + id.value().length() + " characters");
    }

    /** README: 4. Normalize before storing */
    @Test
    void tutorial4() {
        assertEquals("1400057421", AzerbaycanVergiOdeyicisininEynilesdirmeNomresi.compact("1400057421"));
    }

    /** README: 5. Check many values at once */
    @Test
    void tutorial5() {
        List<String> inputs = List.of("1400057421", "\u00a7400057421", "");
        List<String> accepted = inputs.stream().filter(AzerbaycanVergiOdeyicisininEynilesdirmeNomresi::isValid).toList();
        assertEquals(List.of("1400057421"), accepted);

        long problems = inputs.stream().map(AzerbaycanVergiOdeyicisininEynilesdirmeNomresi::validate).filter(Optional::isPresent).count();
        assertEquals(2, problems);
    }

    /** README: 6. Catch an invalid value */
    @Test
    void tutorial6() {
        IdentifierException thrown = assertThrows(IdentifierException.class, () -> AzerbaycanVergiOdeyicisininEynilesdirmeNomresi.parse("\u00a7400057421"));
        assertEquals(ErrorKind.CHARACTERS, thrown.kind());
        assertTrue(AzerbaycanVergiOdeyicisininEynilesdirmeNomresi.tryParse("\u00a7400057421").isEmpty());
    }
}
