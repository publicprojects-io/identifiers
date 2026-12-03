// The README's code examples, run as tests so that the README cannot drift from the code.
// Generated from the same snippets as the README.
package io.publicprojects.malaysia_kad_pengenalan

import kotlin.test.Test
import kotlin.test.assertEquals
import kotlin.test.assertFailsWith
import kotlin.test.assertNull
import kotlin.test.assertTrue

class ReadmeTest {
    /** README: 1. Validate what the user typed */
    @Test
    fun tutorial1() {
        val typed = "800101-14-5678"
        if (MalaysiaKadPengenalan.validate(typed) == null) {
            // Accept the value.
        }
        assertTrue(MalaysiaKadPengenalan.isValid(typed))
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

        val error = MalaysiaKadPengenalan.validate("\u00a700101-14-5678")
        assertEquals("This number contains characters that are not allowed.", error?.let { message(it) })
    }

    /** README: 3. Keep the validated value */
    @Test
    fun tutorial3() {
        val id = MalaysiaKadPengenalan.parse("800101-14-5678")
        assertEquals("800101145678", id.value)
        assertEquals("stored 12 characters", "stored ${id.value.length} characters")
    }

    /** README: 4. Normalize before storing */
    @Test
    fun tutorial4() {
        assertEquals("800101145678", MalaysiaKadPengenalan.compact("800101-14-5678"))
    }

    /** README: 5. Check many values at once */
    @Test
    fun tutorial5() {
        val inputs = listOf("800101-14-5678", "\u00a700101-14-5678", "")
        val accepted = inputs.filter { MalaysiaKadPengenalan.isValid(it) }
        assertEquals(listOf("800101-14-5678"), accepted)

        val problems = inputs.mapNotNull { MalaysiaKadPengenalan.validate(it) }
        assertEquals(2, problems.size)
    }

    /** README: 6. Catch an invalid value */
    @Test
    fun tutorial6() {
        val thrown = assertFailsWith<IdentifierException> { MalaysiaKadPengenalan.parse("\u00a700101-14-5678") }
        assertEquals(ErrorKind.CHARACTERS, thrown.kind)
        assertNull(MalaysiaKadPengenalan.parseOrNull("\u00a700101-14-5678"))
    }
}
