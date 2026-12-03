// The README's code examples, run as tests so that the README cannot drift from the code.
// Generated from the same snippets as the README.
package io.publicprojects.liechtenstein_national_identity_card_number

import kotlin.test.Test
import kotlin.test.assertEquals
import kotlin.test.assertFailsWith
import kotlin.test.assertNull
import kotlin.test.assertTrue

class ReadmeTest {
    /** README: 1. Validate what the user typed */
    @Test
    fun tutorial1() {
        val typed = "ID022143586"
        if (LiechtensteinNationalIdentityCardNumber.validate(typed) == null) {
            // Accept the value.
        }
        assertTrue(LiechtensteinNationalIdentityCardNumber.isValid(typed))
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

        val error = LiechtensteinNationalIdentityCardNumber.validate("\u00a7D022143586")
        assertEquals("This number contains characters that are not allowed.", error?.let { message(it) })
    }

    /** README: 3. Keep the validated value */
    @Test
    fun tutorial3() {
        val id = LiechtensteinNationalIdentityCardNumber.parse("ID022143586")
        assertEquals("ID022143586", id.value)
        assertEquals("stored 11 characters", "stored ${id.value.length} characters")
    }

    /** README: 4. Normalize before storing */
    @Test
    fun tutorial4() {
        assertEquals("ID022143586", LiechtensteinNationalIdentityCardNumber.compact("ID022143586"))
    }

    /** README: 5. Check many values at once */
    @Test
    fun tutorial5() {
        val inputs = listOf("ID022143586", "\u00a7D022143586", "")
        val accepted = inputs.filter { LiechtensteinNationalIdentityCardNumber.isValid(it) }
        assertEquals(listOf("ID022143586"), accepted)

        val problems = inputs.mapNotNull { LiechtensteinNationalIdentityCardNumber.validate(it) }
        assertEquals(2, problems.size)
    }

    /** README: 6. Catch an invalid value */
    @Test
    fun tutorial6() {
        val thrown = assertFailsWith<IdentifierException> { LiechtensteinNationalIdentityCardNumber.parse("\u00a7D022143586") }
        assertEquals(ErrorKind.CHARACTERS, thrown.kind)
        assertNull(LiechtensteinNationalIdentityCardNumber.parseOrNull("\u00a7D022143586"))
    }
}
