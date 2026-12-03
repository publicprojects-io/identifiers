// The README's code examples, run as tests so that the README cannot drift from the code.
// Generated from the same snippets as the README.
package io.publicprojects.viet_nam_can_cuoc_cong_dan

import kotlin.test.Test
import kotlin.test.assertEquals
import kotlin.test.assertFailsWith
import kotlin.test.assertNull
import kotlin.test.assertTrue

class ReadmeTest {
    /** README: 1. Validate what the user typed */
    @Test
    fun tutorial1() {
        val typed = "001 0 80 123456"
        if (VietNamCanCuocCongDan.validate(typed) == null) {
            // Accept the value.
        }
        assertTrue(VietNamCanCuocCongDan.isValid(typed))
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

        val error = VietNamCanCuocCongDan.validate("\u00a701 0 80 123456")
        assertEquals("This number contains characters that are not allowed.", error?.let { message(it) })
    }

    /** README: 3. Keep the validated value */
    @Test
    fun tutorial3() {
        val id = VietNamCanCuocCongDan.parse("001 0 80 123456")
        assertEquals("001080123456", id.value)
        assertEquals("stored 12 characters", "stored ${id.value.length} characters")
    }

    /** README: 4. Normalize before storing */
    @Test
    fun tutorial4() {
        assertEquals("001080123456", VietNamCanCuocCongDan.compact("001 0 80 123456"))
    }

    /** README: 5. Check many values at once */
    @Test
    fun tutorial5() {
        val inputs = listOf("001 0 80 123456", "\u00a701 0 80 123456", "")
        val accepted = inputs.filter { VietNamCanCuocCongDan.isValid(it) }
        assertEquals(listOf("001 0 80 123456"), accepted)

        val problems = inputs.mapNotNull { VietNamCanCuocCongDan.validate(it) }
        assertEquals(2, problems.size)
    }

    /** README: 6. Catch an invalid value */
    @Test
    fun tutorial6() {
        val thrown = assertFailsWith<IdentifierException> { VietNamCanCuocCongDan.parse("\u00a701 0 80 123456") }
        assertEquals(ErrorKind.CHARACTERS, thrown.kind)
        assertNull(VietNamCanCuocCongDan.parseOrNull("\u00a701 0 80 123456"))
    }
}
