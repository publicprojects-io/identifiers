// The README's code examples, run as tests so that the README cannot drift from the code.
// Generated from the same snippets as the README.
package io.publicprojects.senegal_carte_d_identite_biometrique_cedeao

import kotlin.test.Test
import kotlin.test.assertEquals
import kotlin.test.assertFailsWith
import kotlin.test.assertNull
import kotlin.test.assertTrue

class ReadmeTest {
    /** README: 1. Validate what the user typed */
    @Test
    fun tutorial1() {
        val typed = "1 01 19800115 12345 6"
        if (SenegalCarteDIdentiteBiometriqueCedeao.validate(typed) == null) {
            // Accept the value.
        }
        assertTrue(SenegalCarteDIdentiteBiometriqueCedeao.isValid(typed))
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

        val error = SenegalCarteDIdentiteBiometriqueCedeao.validate("\u00a7 01 19800115 12345 6")
        assertEquals("This number contains characters that are not allowed.", error?.let { message(it) })
    }

    /** README: 3. Keep the validated value */
    @Test
    fun tutorial3() {
        val id = SenegalCarteDIdentiteBiometriqueCedeao.parse("1 01 19800115 12345 6")
        assertEquals("10119800115123456", id.value)
        assertEquals("stored 17 characters", "stored ${id.value.length} characters")
    }

    /** README: 4. Normalize before storing */
    @Test
    fun tutorial4() {
        assertEquals("10119800115123456", SenegalCarteDIdentiteBiometriqueCedeao.compact("1 01 19800115 12345 6"))
    }

    /** README: 5. Check many values at once */
    @Test
    fun tutorial5() {
        val inputs = listOf("1 01 19800115 12345 6", "\u00a7 01 19800115 12345 6", "")
        val accepted = inputs.filter { SenegalCarteDIdentiteBiometriqueCedeao.isValid(it) }
        assertEquals(listOf("1 01 19800115 12345 6"), accepted)

        val problems = inputs.mapNotNull { SenegalCarteDIdentiteBiometriqueCedeao.validate(it) }
        assertEquals(2, problems.size)
    }

    /** README: 6. Catch an invalid value */
    @Test
    fun tutorial6() {
        val thrown = assertFailsWith<IdentifierException> { SenegalCarteDIdentiteBiometriqueCedeao.parse("\u00a7 01 19800115 12345 6") }
        assertEquals(ErrorKind.CHARACTERS, thrown.kind)
        assertNull(SenegalCarteDIdentiteBiometriqueCedeao.parseOrNull("\u00a7 01 19800115 12345 6"))
    }
}
