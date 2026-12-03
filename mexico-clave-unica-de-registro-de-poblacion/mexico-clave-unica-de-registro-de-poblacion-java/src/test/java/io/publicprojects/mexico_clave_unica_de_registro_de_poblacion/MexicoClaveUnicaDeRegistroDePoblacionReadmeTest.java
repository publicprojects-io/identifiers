// The README's code examples, run as tests so that the README cannot drift from the code.
// Generated from the same snippets as the README.
package io.publicprojects.mexico_clave_unica_de_registro_de_poblacion;

import static org.junit.jupiter.api.Assertions.*;

import java.util.List;
import java.util.Optional;
import org.junit.jupiter.api.Test;

class MexicoClaveUnicaDeRegistroDePoblacionReadmeTest {
    /** README: 1. Validate what the user typed */
    @Test
    void tutorial1() {
        String typed = "GODE561231HDFRRN00";
        if (MexicoClaveUnicaDeRegistroDePoblacion.validate(typed).isEmpty()) {
            // Accept the value.
        }
        assertTrue(MexicoClaveUnicaDeRegistroDePoblacion.isValid(typed));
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

        Optional<ErrorKind> error = MexicoClaveUnicaDeRegistroDePoblacion.validate("\u00a7ODE561231HDFRRN00");
        assertEquals("This number contains characters that are not allowed.", error.map(message).orElse(""));
    }

    /** README: 3. Keep the validated value */
    @Test
    void tutorial3() {
        MexicoClaveUnicaDeRegistroDePoblacion id = MexicoClaveUnicaDeRegistroDePoblacion.parse("GODE561231HDFRRN00");
        assertEquals("GODE561231HDFRRN00", id.value());
        assertEquals("stored 18 characters", "stored " + id.value().length() + " characters");
    }

    /** README: 4. Normalize before storing */
    @Test
    void tutorial4() {
        assertEquals("GODE561231HDFRRN00", MexicoClaveUnicaDeRegistroDePoblacion.compact("GODE561231HDFRRN00"));
    }

    /** README: 5. Check many values at once */
    @Test
    void tutorial5() {
        List<String> inputs = List.of("GODE561231HDFRRN00", "\u00a7ODE561231HDFRRN00", "");
        List<String> accepted = inputs.stream().filter(MexicoClaveUnicaDeRegistroDePoblacion::isValid).toList();
        assertEquals(List.of("GODE561231HDFRRN00"), accepted);

        long problems = inputs.stream().map(MexicoClaveUnicaDeRegistroDePoblacion::validate).filter(Optional::isPresent).count();
        assertEquals(2, problems);
    }

    /** README: 6. Catch an invalid value */
    @Test
    void tutorial6() {
        IdentifierException thrown = assertThrows(IdentifierException.class, () -> MexicoClaveUnicaDeRegistroDePoblacion.parse("\u00a7ODE561231HDFRRN00"));
        assertEquals(ErrorKind.CHARACTERS, thrown.kind());
        assertTrue(MexicoClaveUnicaDeRegistroDePoblacion.tryParse("\u00a7ODE561231HDFRRN00").isEmpty());
    }
}
