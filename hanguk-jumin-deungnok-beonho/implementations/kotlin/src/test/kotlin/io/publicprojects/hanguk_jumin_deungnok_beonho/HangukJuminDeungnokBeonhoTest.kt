package io.publicprojects.hanguk_jumin_deungnok_beonho

import io.publicprojects.hanguk_jumin_deungnok_beonho.HangukJuminDeungnokBeonho.Companion.compact
import io.publicprojects.hanguk_jumin_deungnok_beonho.HangukJuminDeungnokBeonho.Companion.isValid
import io.publicprojects.hanguk_jumin_deungnok_beonho.HangukJuminDeungnokBeonho.Companion.parse
import io.publicprojects.hanguk_jumin_deungnok_beonho.HangukJuminDeungnokBeonho.Companion.parseOrNull
import io.publicprojects.hanguk_jumin_deungnok_beonho.HangukJuminDeungnokBeonho.Companion.validate
import kotlin.test.Test
import kotlin.test.assertEquals
import kotlin.test.assertFailsWith
import kotlin.test.assertFalse
import kotlin.test.assertNotNull
import kotlin.test.assertNull
import kotlin.test.assertTrue

class HangukJuminDeungnokBeonhoTest {
    /** Every worked example in spec/index.md, with its documented result (null when valid). */
    private val worked: List<Pair<String, ErrorKind?>> = listOf(
            "800101-1234567" to null,
            "000229-3000000" to null,
            "000229-1000000" to ErrorKind.DATE,
            "800101123456" to ErrorKind.LENGTH,
            "\u00a700101-1234567" to ErrorKind.CHARACTERS,
    )

    /** Asserts the result of validate for one value; a null expected kind means valid. */
    private fun expect(value: String, expected: ErrorKind?) {
        assertEquals(expected, validate(value), value)
    }

    @Test
    fun exampleIsValidAndEveryConstructorAgrees() {
        expect("800101-1234567", null)
        assertTrue(isValid("800101-1234567"))
        val id = parse("800101-1234567")
        assertEquals(compact("800101-1234567"), id.value)
        assertEquals("8001011234567", id.value)
        assertEquals(id.value, id.toString())
        assertEquals(id, parseOrNull("800101-1234567"))
        assertEquals(id.hashCode(), assertNotNull(parseOrNull("800101-1234567")).hashCode())
        assertEquals(0, id.compareTo(parse("800101-1234567")))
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
        val chars = "800101-1234567".codePoints().toArray().map { String(Character.toChars(it)) }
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
        expect("\u00a700101-1234567", ErrorKind.CHARACTERS)
        val thrown = assertFailsWith<IdentifierException> { parse("\u00a700101-1234567") }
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
    fun usesTheCenturyDigit() {
        // Century digit 3 means 2000, a leap year, so 29 February exists.
        expect("000229-3000000", null)
        // Century digit 1 means 1900, not a leap year, so 29 February does not exist.
        expect("000229-1000000", ErrorKind.DATE)
    }

    @Test
    fun coversWorkedCases() {
        expect("800101123456", ErrorKind.LENGTH)
    }
}
