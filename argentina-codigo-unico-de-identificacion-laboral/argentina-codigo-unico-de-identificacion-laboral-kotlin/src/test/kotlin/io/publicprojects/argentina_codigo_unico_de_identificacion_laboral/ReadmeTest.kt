// The README's code examples, run as tests so that the README cannot drift from the code.
// Generated from the same snippets as the README.
package io.publicprojects.argentina_codigo_unico_de_identificacion_laboral

import kotlin.test.Test
import kotlin.test.assertEquals
import kotlin.test.assertFailsWith
import kotlin.test.assertNull
import kotlin.test.assertTrue

class ReadmeTest {
    /** README: 1. Validate what the user typed */
    @Test
    fun tutorial1() {
        val typed = "20-12345678-6"
        if (ArgentinaCodigoUnicoDeIdentificacionLaboral.validate(typed) == null) {
            // Accept the value.
        }
        assertTrue(ArgentinaCodigoUnicoDeIdentificacionLaboral.isValid(typed))
    }

    /** README: 2. Tell the user what is wrong */
    @Test
    fun tutorial2() {
        fun message(error: ErrorKind): String = when (error) {
            ErrorKind.CHARACTERS -> "This number contains characters that are not allowed."
            ErrorKind.LENGTH -> "This number has the wrong number of characters."
            ErrorKind.CHECKSUM -> "This number looks mistyped: its check digit does not match."
            ErrorKind.DATE -> "The date of birth in this number is not a real date."
            ErrorKind.STRUCTURE -> "This number does not follow the issuing rules."
        }

        val error = ArgentinaCodigoUnicoDeIdentificacionLaboral.validate("\u00a70-12345678-6")
        assertEquals("This number contains characters that are not allowed.", error?.let { message(it) })
    }

    /** README: 3. Keep the validated value */
    @Test
    fun tutorial3() {
        val id = ArgentinaCodigoUnicoDeIdentificacionLaboral.parse("20-12345678-6")
        assertEquals("20123456786", id.value)
        assertEquals("stored 11 characters", "stored ${id.value.length} characters")
    }

    /** README: 4. Normalize before storing */
    @Test
    fun tutorial4() {
        assertEquals("20123456786", ArgentinaCodigoUnicoDeIdentificacionLaboral.compact("20-12345678-6"))
    }

    /** README: 5. Check many values at once */
    @Test
    fun tutorial5() {
        val inputs = listOf("20-12345678-6", "\u00a70-12345678-6", "")
        val accepted = inputs.filter { ArgentinaCodigoUnicoDeIdentificacionLaboral.isValid(it) }
        assertEquals(listOf("20-12345678-6"), accepted)

        val problems = inputs.mapNotNull { ArgentinaCodigoUnicoDeIdentificacionLaboral.validate(it) }
        assertEquals(2, problems.size)
    }

    /** README: 6. Catch an invalid value */
    @Test
    fun tutorial6() {
        val thrown = assertFailsWith<IdentifierException> { ArgentinaCodigoUnicoDeIdentificacionLaboral.parse("\u00a70-12345678-6") }
        assertEquals(ErrorKind.CHARACTERS, thrown.kind)
        assertNull(ArgentinaCodigoUnicoDeIdentificacionLaboral.parseOrNull("\u00a70-12345678-6"))
    }
}
