package io.publicprojects.united_kingdom_national_health_service_number

import io.publicprojects.united_kingdom_national_health_service_number.UnitedKingdomNationalHealthServiceNumber.Companion.compact
import io.publicprojects.united_kingdom_national_health_service_number.UnitedKingdomNationalHealthServiceNumber.Companion.isValid
import io.publicprojects.united_kingdom_national_health_service_number.UnitedKingdomNationalHealthServiceNumber.Companion.parse
import io.publicprojects.united_kingdom_national_health_service_number.UnitedKingdomNationalHealthServiceNumber.Companion.parseOrNull
import io.publicprojects.united_kingdom_national_health_service_number.UnitedKingdomNationalHealthServiceNumber.Companion.validate
import kotlin.test.Test
import kotlin.test.assertEquals
import kotlin.test.assertFailsWith
import kotlin.test.assertFalse
import kotlin.test.assertNotNull
import kotlin.test.assertNull
import kotlin.test.assertTrue

class UnitedKingdomNationalHealthServiceNumberTest {
    /** Every worked example in spec/index.md, with its documented result (null when valid). */
    private val worked: List<Pair<String, ErrorKind?>> = listOf(
            "943 476 5919" to null,
            "9434765919" to null,
            "943 476 5900" to null,
            "999 999 9999" to null,
            "943 476 5918" to ErrorKind.CHECKSUM,
            "943 476 5960" to ErrorKind.CHECKSUM,
            "943 476 591" to ErrorKind.LENGTH,
            "943 476 59190" to ErrorKind.LENGTH,
            "943 476 591X" to ErrorKind.CHARACTERS,
            "" to ErrorKind.CHARACTERS,
            "9434765080" to null,
            "9434765030" to ErrorKind.CHECKSUM,
            "9434765918" to ErrorKind.CHECKSUM,
            "\u00a743 476 5919" to ErrorKind.CHARACTERS,
    )

    /** Asserts the result of validate for one value; a null expected kind means valid. */
    private fun expect(value: String, expected: ErrorKind?) {
        assertEquals(expected, validate(value), value)
    }

    @Test
    fun exampleIsValidAndEveryConstructorAgrees() {
        expect("943 476 5919", null)
        assertTrue(isValid("943 476 5919"))
        val id = parse("943 476 5919")
        assertEquals(compact("943 476 5919"), id.value)
        assertEquals("9434765919", id.value)
        assertEquals(id.value, id.toString())
        assertEquals(id, parseOrNull("943 476 5919"))
        assertEquals(id.hashCode(), assertNotNull(parseOrNull("943 476 5919")).hashCode())
        assertEquals(0, id.compareTo(parse("943 476 5919")))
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
        val chars = "943 476 5919".codePoints().toArray().map { String(Character.toChars(it)) }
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
        expect("\u00a743 476 5919", ErrorKind.CHARACTERS)
        val thrown = assertFailsWith<IdentifierException> { parse("\u00a743 476 5919") }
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
    fun checksModulus11AndUnissuedTen() {
        expect("9434765080", null)
        expect("9434765030", ErrorKind.CHECKSUM)
        expect("9434765918", ErrorKind.CHECKSUM)
    }
}
