package io.publicprojects.united_kingdom_national_insurance_number

import io.publicprojects.united_kingdom_national_insurance_number.UnitedKingdomNationalInsuranceNumber.Companion.compact
import io.publicprojects.united_kingdom_national_insurance_number.UnitedKingdomNationalInsuranceNumber.Companion.isValid
import io.publicprojects.united_kingdom_national_insurance_number.UnitedKingdomNationalInsuranceNumber.Companion.parse
import io.publicprojects.united_kingdom_national_insurance_number.UnitedKingdomNationalInsuranceNumber.Companion.parseOrNull
import io.publicprojects.united_kingdom_national_insurance_number.UnitedKingdomNationalInsuranceNumber.Companion.validate
import kotlin.test.Test
import kotlin.test.assertEquals
import kotlin.test.assertFailsWith
import kotlin.test.assertFalse
import kotlin.test.assertNotNull
import kotlin.test.assertNull
import kotlin.test.assertTrue

class UnitedKingdomNationalInsuranceNumberTest {
    /** Every worked example in spec/index.md, with its documented result (null when valid). */
    private val worked: List<Pair<String, ErrorKind?>> = listOf(
            "AB 12 34 56 C" to null,
            "JG103759A" to null,
            "DA123456C" to ErrorKind.STRUCTURE,
            "AO123456C" to ErrorKind.STRUCTURE,
            "BG123456C" to ErrorKind.STRUCTURE,
            "ZZ123456C" to ErrorKind.STRUCTURE,
            "AB123456E" to ErrorKind.STRUCTURE,
            "AB12345C" to ErrorKind.LENGTH,
            "AB123456A" to null,
            "\u00a7B 12 34 56 C" to ErrorKind.CHARACTERS,
    )

    /** Asserts the result of validate for one value; a null expected kind means valid. */
    private fun expect(value: String, expected: ErrorKind?) {
        assertEquals(expected, validate(value), value)
    }

    @Test
    fun exampleIsValidAndEveryConstructorAgrees() {
        expect("AB 12 34 56 C", null)
        assertTrue(isValid("AB 12 34 56 C"))
        val id = parse("AB 12 34 56 C")
        assertEquals(compact("AB 12 34 56 C"), id.value)
        assertEquals("AB123456C", id.value)
        assertEquals(id.value, id.toString())
        assertEquals(id, parseOrNull("AB 12 34 56 C"))
        assertEquals(id.hashCode(), assertNotNull(parseOrNull("AB 12 34 56 C")).hashCode())
        assertEquals(0, id.compareTo(parse("AB 12 34 56 C")))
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
        val chars = "AB 12 34 56 C".codePoints().toArray().map { String(Character.toChars(it)) }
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
        expect("\u00a7B 12 34 56 C", ErrorKind.CHARACTERS)
        val thrown = assertFailsWith<IdentifierException> { parse("\u00a7B 12 34 56 C") }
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
    fun coversProseExample() {
        expect("AB123456A", null)
    }
}
