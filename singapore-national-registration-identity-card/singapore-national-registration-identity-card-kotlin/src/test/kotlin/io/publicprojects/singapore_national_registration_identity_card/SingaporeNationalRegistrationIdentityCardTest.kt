package io.publicprojects.singapore_national_registration_identity_card

import io.publicprojects.singapore_national_registration_identity_card.SingaporeNationalRegistrationIdentityCard.Companion.compact
import io.publicprojects.singapore_national_registration_identity_card.SingaporeNationalRegistrationIdentityCard.Companion.isValid
import io.publicprojects.singapore_national_registration_identity_card.SingaporeNationalRegistrationIdentityCard.Companion.parse
import io.publicprojects.singapore_national_registration_identity_card.SingaporeNationalRegistrationIdentityCard.Companion.parseOrNull
import io.publicprojects.singapore_national_registration_identity_card.SingaporeNationalRegistrationIdentityCard.Companion.validate
import kotlin.test.Test
import kotlin.test.assertEquals
import kotlin.test.assertFailsWith
import kotlin.test.assertFalse
import kotlin.test.assertNotNull
import kotlin.test.assertNull
import kotlin.test.assertTrue

class SingaporeNationalRegistrationIdentityCardTest {
    /** Every worked example in spec/index.md, with its documented result (null when valid). */
    private val worked: List<Pair<String, ErrorKind?>> = listOf(
            "S1234567D" to null,
            "T1234567J" to null,
            "F1234567N" to null,
            "G1234567X" to null,
            "S1234567" to ErrorKind.LENGTH,
            "01234567D" to ErrorKind.STRUCTURE,
            "F1234567D" to ErrorKind.CHECKSUM,
            "\u00a71234567D" to ErrorKind.CHARACTERS,
    )

    /** Asserts the result of validate for one value; a null expected kind means valid. */
    private fun expect(value: String, expected: ErrorKind?) {
        assertEquals(expected, validate(value), value)
    }

    @Test
    fun exampleIsValidAndEveryConstructorAgrees() {
        expect("S1234567D", null)
        assertTrue(isValid("S1234567D"))
        val id = parse("S1234567D")
        assertEquals(compact("S1234567D"), id.value)
        assertEquals("S1234567D", id.value)
        assertEquals(id.value, id.toString())
        assertEquals(id, parseOrNull("S1234567D"))
        assertEquals(id.hashCode(), assertNotNull(parseOrNull("S1234567D")).hashCode())
        assertEquals(0, id.compareTo(parse("S1234567D")))
    }

    @Test
    fun workedExamples() {
        for ((value, expected) in worked) {
            expect(value, expected)
            assertEquals(expected == null, isValid(value), value)
            if (expected == null) {
                assertEquals(compact(value), parse(value).value, value)
            } else {
                val thrown = assertFailsWith<IdentifierException>(value) { parse(value) }
                assertEquals(expected, thrown.kind, value)
                assertNull(parseOrNull(value), value)
            }
        }
    }

    @Test
    fun compactIsIdempotent() {
        for ((value, expected) in worked) {
            val once = compact(value)
            assertEquals(once, compact(once), value)
            expect(once, expected)
        }
    }

    @Test
    fun validationIsTotal() {
        val chars = "S1234567D".codePoints().toArray().map { String(Character.toChars(it)) }
        for (i in chars.indices) {
            for (replacement in listOf("\u00e9", "\u20ac", "\ud835\udfd8", "\u0000", "a", "Z", "-", " ")) {
                val value = chars.toMutableList().also { it[i] = replacement }.joinToString("")
                validate(value)
                compact(value)
            }
        }
        for (i in 0 until chars.size - 1) {
            for (replacement in listOf("\u00e9", "\u00df", "\u00d1", "\ud835\udfd8")) {
                val value = chars.subList(0, i).joinToString("") + replacement +
                    chars.subList(i + 2, chars.size).joinToString("")
                validate(value)
            }
        }
        for (n in 0 until 40) {
            for (c in listOf("0", "9", "A", "\u00e9", "\u20ac", "\u00a7")) {
                validate(c.repeat(n))
            }
        }
    }

    @Test
    fun errorsNameTheRuleAndNeverEchoTheInput() {
        expect("\u00a71234567D", ErrorKind.CHARACTERS)
        val thrown = assertFailsWith<IdentifierException> { parse("\u00a71234567D") }
        assertEquals(ErrorKind.CHARACTERS, thrown.kind)
        assertEquals(ErrorKind.CHARACTERS.description, thrown.message)
        assertFalse(assertNotNull(thrown.message).contains("\u00a7"))
        assertEquals("the check digit or check letter does not match", ErrorKind.CHECKSUM.description)
        assertEquals(
            listOf(ErrorKind.CHARACTERS, ErrorKind.LENGTH, ErrorKind.CHECKSUM, ErrorKind.DATE, ErrorKind.STRUCTURE),
            ErrorKind.entries.toList(),
        )
    }

    // Scheme-specific cases, ported from the Rust crate's tests.

    @Test
    fun coversWorkedCases() {
        expect("S1234567", ErrorKind.LENGTH)
        expect("01234567D", ErrorKind.STRUCTURE)
        expect("F1234567D", ErrorKind.CHECKSUM)
    }
}
