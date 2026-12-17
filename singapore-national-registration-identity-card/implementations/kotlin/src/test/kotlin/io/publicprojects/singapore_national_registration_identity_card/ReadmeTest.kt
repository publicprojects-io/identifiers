// The README's code examples, run as tests so that the README cannot drift from the code.
// Generated from the same snippets as the README.
package io.publicprojects.singapore_national_registration_identity_card

import kotlin.test.Test
import kotlin.test.assertEquals
import kotlin.test.assertFailsWith
import kotlin.test.assertNull
import kotlin.test.assertTrue

class ReadmeTest {
    /** README: 1. Validate what the user typed */
    @Test
    fun tutorial1() {
        val typed = "S1234567D"
        if (SingaporeNationalRegistrationIdentityCard.validate(typed) == null) {
            // Accept the value.
        }
        assertTrue(SingaporeNationalRegistrationIdentityCard.isValid(typed))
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

        val error = SingaporeNationalRegistrationIdentityCard.validate("\u00a71234567D")
        assertEquals("This number contains characters that are not allowed.", error?.let { message(it) })
    }

    /** README: 3. Keep the validated value */
    @Test
    fun tutorial3() {
        val id = SingaporeNationalRegistrationIdentityCard.parse("S1234567D")
        assertEquals("S1234567D", id.value)
        assertEquals("stored 9 characters", "stored ${id.value.length} characters")
    }

    /** README: 4. Normalize before storing */
    @Test
    fun tutorial4() {
        assertEquals("S1234567D", SingaporeNationalRegistrationIdentityCard.compact("S1234567D"))
    }

    /** README: 5. Check many values at once */
    @Test
    fun tutorial5() {
        val inputs = listOf("S1234567D", "\u00a71234567D", "")
        val accepted = inputs.filter { SingaporeNationalRegistrationIdentityCard.isValid(it) }
        assertEquals(listOf("S1234567D"), accepted)

        val problems = inputs.mapNotNull { SingaporeNationalRegistrationIdentityCard.validate(it) }
        assertEquals(2, problems.size)
    }

    /** README: 6. Catch an invalid value */
    @Test
    fun tutorial6() {
        val thrown = assertFailsWith<IdentifierException> { SingaporeNationalRegistrationIdentityCard.parse("\u00a71234567D") }
        assertEquals(ErrorKind.CHARACTERS, thrown.kind)
        assertNull(SingaporeNationalRegistrationIdentityCard.parseOrNull("\u00a71234567D"))
    }
}
