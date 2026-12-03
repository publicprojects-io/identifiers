package io.publicprojects.bharat_aadhaar

import io.publicprojects.bharat_aadhaar.BharatAadhaar.Companion.compact
import io.publicprojects.bharat_aadhaar.BharatAadhaar.Companion.isValid
import io.publicprojects.bharat_aadhaar.BharatAadhaar.Companion.parse
import io.publicprojects.bharat_aadhaar.BharatAadhaar.Companion.parseOrNull
import io.publicprojects.bharat_aadhaar.BharatAadhaar.Companion.validate
import kotlin.test.Test
import kotlin.test.assertEquals
import kotlin.test.assertFailsWith
import kotlin.test.assertFalse
import kotlin.test.assertNotNull
import kotlin.test.assertNull
import kotlin.test.assertTrue

class BharatAadhaarTest {
    /** Every worked example in spec/index.md, with its documented result (null when valid). */
    private val worked: List<Pair<String, ErrorKind?>> = listOf(
            "2341 2341 2346" to null,
            "2345678901" to ErrorKind.LENGTH,
            "23456789012x" to ErrorKind.CHARACTERS,
            "1341 2341 2346" to ErrorKind.STRUCTURE,
            "2341 2341 2345" to ErrorKind.CHECKSUM,
            "\u00a7341 2341 2346" to ErrorKind.CHARACTERS,
    )

    /** Asserts the result of validate for one value; a null expected kind means valid. */
    private fun expect(value: String, expected: ErrorKind?) {
        assertEquals(expected, validate(value), value)
    }

    @Test
    fun exampleIsValidAndEveryConstructorAgrees() {
        expect("2341 2341 2346", null)
        assertTrue(isValid("2341 2341 2346"))
        val id = parse("2341 2341 2346")
        assertEquals(compact("2341 2341 2346"), id.value)
        assertEquals("234123412346", id.value)
        assertEquals(id.value, id.toString())
        assertEquals(id, parseOrNull("2341 2341 2346"))
        assertEquals(id.hashCode(), assertNotNull(parseOrNull("2341 2341 2346")).hashCode())
        assertEquals(0, id.compareTo(parse("2341 2341 2346")))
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
        val chars = "2341 2341 2346".codePoints().toArray().map { String(Character.toChars(it)) }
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
        expect("\u00a7341 2341 2346", ErrorKind.CHARACTERS)
        val thrown = assertFailsWith<IdentifierException> { parse("\u00a7341 2341 2346") }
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
    fun rejectsALeadingOneAndAWrongCheck() {
        // A leading 1 is never issued, so the structure rule fires before the checksum is computed.
        expect("1341 2341 2346", ErrorKind.STRUCTURE)
        // The example number with its last digit changed fails the Verhoeff check.
        expect("2341 2341 2345", ErrorKind.CHECKSUM)
    }
}
