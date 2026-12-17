// The README's code examples, run as tests so that the README cannot drift from the code.
// Generated from the same snippets as the README.
package io.publicprojects.italia_codice_fiscale

import kotlin.test.Test
import kotlin.test.assertEquals
import kotlin.test.assertFailsWith
import kotlin.test.assertNull
import kotlin.test.assertTrue

class ReadmeTest {
    /** README: 1. Validate what the user typed */
    @Test
    fun tutorial1() {
        val typed = "RSSMRA85T10A562S"
        if (ItaliaCodiceFiscale.validate(typed) == null) {
            // Accept the value.
        }
        assertTrue(ItaliaCodiceFiscale.isValid(typed))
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

        val error = ItaliaCodiceFiscale.validate("\u00a7SSMRA85T10A562S")
        assertEquals("This number contains characters that are not allowed.", error?.let { message(it) })
    }

    /** README: 3. Keep the validated value */
    @Test
    fun tutorial3() {
        val id = ItaliaCodiceFiscale.parse("RSSMRA85T10A562S")
        assertEquals("RSSMRA85T10A562S", id.value)
        assertEquals("stored 16 characters", "stored ${id.value.length} characters")
    }

    /** README: 4. Normalize before storing */
    @Test
    fun tutorial4() {
        assertEquals("RSSMRA85T10A562S", ItaliaCodiceFiscale.compact("RSSMRA85T10A562S"))
    }

    /** README: 5. Check many values at once */
    @Test
    fun tutorial5() {
        val inputs = listOf("RSSMRA85T10A562S", "\u00a7SSMRA85T10A562S", "")
        val accepted = inputs.filter { ItaliaCodiceFiscale.isValid(it) }
        assertEquals(listOf("RSSMRA85T10A562S"), accepted)

        val problems = inputs.mapNotNull { ItaliaCodiceFiscale.validate(it) }
        assertEquals(2, problems.size)
    }

    /** README: 6. Catch an invalid value */
    @Test
    fun tutorial6() {
        val thrown = assertFailsWith<IdentifierException> { ItaliaCodiceFiscale.parse("\u00a7SSMRA85T10A562S") }
        assertEquals(ErrorKind.CHARACTERS, thrown.kind)
        assertNull(ItaliaCodiceFiscale.parseOrNull("\u00a7SSMRA85T10A562S"))
    }
}
