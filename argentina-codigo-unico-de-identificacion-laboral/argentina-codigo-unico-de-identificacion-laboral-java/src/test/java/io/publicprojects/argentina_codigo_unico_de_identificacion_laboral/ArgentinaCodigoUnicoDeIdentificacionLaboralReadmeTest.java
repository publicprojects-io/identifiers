// The README's code examples, run as tests so that the README cannot drift from the code.
// Generated from the same snippets as the README.
package io.publicprojects.argentina_codigo_unico_de_identificacion_laboral;

import static org.junit.jupiter.api.Assertions.*;

import java.util.List;
import java.util.Optional;
import org.junit.jupiter.api.Test;

class ArgentinaCodigoUnicoDeIdentificacionLaboralReadmeTest {
    /** README: 1. Validate what the user typed */
    @Test
    void tutorial1() {
        String typed = "20-12345678-6";
        if (ArgentinaCodigoUnicoDeIdentificacionLaboral.validate(typed).isEmpty()) {
            // Accept the value.
        }
        assertTrue(ArgentinaCodigoUnicoDeIdentificacionLaboral.isValid(typed));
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

        Optional<ErrorKind> error = ArgentinaCodigoUnicoDeIdentificacionLaboral.validate("\u00a70-12345678-6");
        assertEquals("This number contains characters that are not allowed.", error.map(message).orElse(""));
    }

    /** README: 3. Keep the validated value */
    @Test
    void tutorial3() {
        ArgentinaCodigoUnicoDeIdentificacionLaboral id = ArgentinaCodigoUnicoDeIdentificacionLaboral.parse("20-12345678-6");
        assertEquals("20123456786", id.value());
        assertEquals("stored 11 characters", "stored " + id.value().length() + " characters");
    }

    /** README: 4. Normalize before storing */
    @Test
    void tutorial4() {
        assertEquals("20123456786", ArgentinaCodigoUnicoDeIdentificacionLaboral.compact("20-12345678-6"));
    }

    /** README: 5. Check many values at once */
    @Test
    void tutorial5() {
        List<String> inputs = List.of("20-12345678-6", "\u00a70-12345678-6", "");
        List<String> accepted = inputs.stream().filter(ArgentinaCodigoUnicoDeIdentificacionLaboral::isValid).toList();
        assertEquals(List.of("20-12345678-6"), accepted);

        long problems = inputs.stream().map(ArgentinaCodigoUnicoDeIdentificacionLaboral::validate).filter(Optional::isPresent).count();
        assertEquals(2, problems);
    }

    /** README: 6. Catch an invalid value */
    @Test
    void tutorial6() {
        IdentifierException thrown = assertThrows(IdentifierException.class, () -> ArgentinaCodigoUnicoDeIdentificacionLaboral.parse("\u00a70-12345678-6"));
        assertEquals(ErrorKind.CHARACTERS, thrown.kind());
        assertTrue(ArgentinaCodigoUnicoDeIdentificacionLaboral.tryParse("\u00a70-12345678-6").isEmpty());
    }
}
