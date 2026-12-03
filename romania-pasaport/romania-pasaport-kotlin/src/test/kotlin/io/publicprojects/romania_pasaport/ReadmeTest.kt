// The README's code examples, run as tests so that the README cannot drift from the code.
// Generated from the same snippets as the README.
package io.publicprojects.romania_pasaport

import kotlin.test.Test
import kotlin.test.assertEquals
import kotlin.test.assertFailsWith
import kotlin.test.assertNull
import kotlin.test.assertTrue

class ReadmeTest {
    /** README: 1. Validate what the user typed */
    @Test
    fun tutorial1() {
        val typed = "AB123456"
        if (RomaniaPasaport.validate(typed) == null) {
            // Accept the value.
        }
        assertTrue(RomaniaPasaport.isValid(typed))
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

        val error = RomaniaPasaport.validate("\u00a7B123456")
        assertEquals("This number contains characters that are not allowed.", error?.let { message(it) })
    }

    /** README: 3. Keep the validated value */
    @Test
    fun tutorial3() {
        val id = RomaniaPasaport.parse("AB123456")
        assertEquals("AB123456", id.value)
        assertEquals("stored 8 characters", "stored ${id.value.length} characters")
    }

    /** README: 4. Normalize before storing */
    @Test
    fun tutorial4() {
        assertEquals("AB123456", RomaniaPasaport.compact("AB123456"))
    }

    /** README: 5. Check many values at once */
    @Test
    fun tutorial5() {
        val inputs = listOf("AB123456", "\u00a7B123456", "")
        val accepted = inputs.filter { RomaniaPasaport.isValid(it) }
        assertEquals(listOf("AB123456"), accepted)

        val problems = inputs.mapNotNull { RomaniaPasaport.validate(it) }
        assertEquals(2, problems.size)
    }

    /** README: 6. Catch an invalid value */
    @Test
    fun tutorial6() {
        val thrown = assertFailsWith<IdentifierException> { RomaniaPasaport.parse("\u00a7B123456") }
        assertEquals(ErrorKind.CHARACTERS, thrown.kind)
        assertNull(RomaniaPasaport.parseOrNull("\u00a7B123456"))
    }
}
