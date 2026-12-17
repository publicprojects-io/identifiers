// The README's code examples, run as tests so that the README cannot drift from the code.
// Generated from the same snippets as the README.
package io.publicprojects.uganda_national_identification_number

import kotlin.test.Test
import kotlin.test.assertEquals
import kotlin.test.assertFailsWith
import kotlin.test.assertNull
import kotlin.test.assertTrue

class ReadmeTest {
    /** README: 1. Validate what the user typed */
    @Test
    fun tutorial1() {
        val typed = "CM90123456ABCD"
        if (UgandaNationalIdentificationNumber.validate(typed) == null) {
            // Accept the value.
        }
        assertTrue(UgandaNationalIdentificationNumber.isValid(typed))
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

        val error = UgandaNationalIdentificationNumber.validate("\u00a7M90123456ABCD")
        assertEquals("This number contains characters that are not allowed.", error?.let { message(it) })
    }

    /** README: 3. Keep the validated value */
    @Test
    fun tutorial3() {
        val id = UgandaNationalIdentificationNumber.parse("CM90123456ABCD")
        assertEquals("CM90123456ABCD", id.value)
        assertEquals("stored 14 characters", "stored ${id.value.length} characters")
    }

    /** README: 4. Normalize before storing */
    @Test
    fun tutorial4() {
        assertEquals("CM90123456ABCD", UgandaNationalIdentificationNumber.compact("CM90123456ABCD"))
    }

    /** README: 5. Check many values at once */
    @Test
    fun tutorial5() {
        val inputs = listOf("CM90123456ABCD", "\u00a7M90123456ABCD", "")
        val accepted = inputs.filter { UgandaNationalIdentificationNumber.isValid(it) }
        assertEquals(listOf("CM90123456ABCD"), accepted)

        val problems = inputs.mapNotNull { UgandaNationalIdentificationNumber.validate(it) }
        assertEquals(2, problems.size)
    }

    /** README: 6. Catch an invalid value */
    @Test
    fun tutorial6() {
        val thrown = assertFailsWith<IdentifierException> { UgandaNationalIdentificationNumber.parse("\u00a7M90123456ABCD") }
        assertEquals(ErrorKind.CHARACTERS, thrown.kind)
        assertNull(UgandaNationalIdentificationNumber.parseOrNull("\u00a7M90123456ABCD"))
    }
}
