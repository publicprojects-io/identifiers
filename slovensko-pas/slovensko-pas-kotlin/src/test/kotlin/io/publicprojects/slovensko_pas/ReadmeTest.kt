// The README's code examples, run as tests so that the README cannot drift from the code.
// Generated from the same snippets as the README.
package io.publicprojects.slovensko_pas

import kotlin.test.Test
import kotlin.test.assertEquals
import kotlin.test.assertFailsWith
import kotlin.test.assertNull
import kotlin.test.assertTrue

class ReadmeTest {
    /** README: 1. Validate what the user typed */
    @Test
    fun tutorial1() {
        val typed = "AB1234567"
        if (SlovenskoPas.validate(typed) == null) {
            // Accept the value.
        }
        assertTrue(SlovenskoPas.isValid(typed))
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

        val error = SlovenskoPas.validate("\u00a7B1234567")
        assertEquals("This number contains characters that are not allowed.", error?.let { message(it) })
    }

    /** README: 3. Keep the validated value */
    @Test
    fun tutorial3() {
        val id = SlovenskoPas.parse("AB1234567")
        assertEquals("AB1234567", id.value)
        assertEquals("stored 9 characters", "stored ${id.value.length} characters")
    }

    /** README: 4. Normalize before storing */
    @Test
    fun tutorial4() {
        assertEquals("AB1234567", SlovenskoPas.compact("AB1234567"))
    }

    /** README: 5. Check many values at once */
    @Test
    fun tutorial5() {
        val inputs = listOf("AB1234567", "\u00a7B1234567", "")
        val accepted = inputs.filter { SlovenskoPas.isValid(it) }
        assertEquals(listOf("AB1234567"), accepted)

        val problems = inputs.mapNotNull { SlovenskoPas.validate(it) }
        assertEquals(2, problems.size)
    }

    /** README: 6. Catch an invalid value */
    @Test
    fun tutorial6() {
        val thrown = assertFailsWith<IdentifierException> { SlovenskoPas.parse("\u00a7B1234567") }
        assertEquals(ErrorKind.CHARACTERS, thrown.kind)
        assertNull(SlovenskoPas.parseOrNull("\u00a7B1234567"))
    }
}
