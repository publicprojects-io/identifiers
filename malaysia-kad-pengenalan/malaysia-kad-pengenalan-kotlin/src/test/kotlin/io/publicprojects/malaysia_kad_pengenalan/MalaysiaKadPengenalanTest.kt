package io.publicprojects.malaysia_kad_pengenalan

import io.publicprojects.malaysia_kad_pengenalan.MalaysiaKadPengenalan.Companion.compact
import io.publicprojects.malaysia_kad_pengenalan.MalaysiaKadPengenalan.Companion.isValid
import io.publicprojects.malaysia_kad_pengenalan.MalaysiaKadPengenalan.Companion.parse
import io.publicprojects.malaysia_kad_pengenalan.MalaysiaKadPengenalan.Companion.parseOrNull
import io.publicprojects.malaysia_kad_pengenalan.MalaysiaKadPengenalan.Companion.validate
import kotlin.test.Test
import kotlin.test.assertEquals
import kotlin.test.assertFailsWith
import kotlin.test.assertFalse
import kotlin.test.assertNotNull
import kotlin.test.assertNull
import kotlin.test.assertTrue

class MalaysiaKadPengenalanTest {
    /** Every worked example in spec/index.md, with its documented result (null when valid). */
    private val worked: List<Pair<String, ErrorKind?>> = listOf(
            "800101-14-5678" to null,
            "801301-14-5678" to ErrorKind.DATE,
            "800431-14-5678" to ErrorKind.DATE,
            "800101-14-567" to ErrorKind.LENGTH,
            "800101-14-567x" to ErrorKind.CHARACTERS,
            "990229-14-5678" to null,
            "800230-14-5678" to ErrorKind.DATE,
            "\u00a700101-14-5678" to ErrorKind.CHARACTERS,
    )

    /** Asserts the result of validate for one value; a null expected kind means valid. */
    private fun expect(value: String, expected: ErrorKind?) {
        assertEquals(expected, validate(value), value)
    }

    @Test
    fun exampleIsValidAndEveryConstructorAgrees() {
        expect("800101-14-5678", null)
        assertTrue(isValid("800101-14-5678"))
        val id = parse("800101-14-5678")
        assertEquals(compact("800101-14-5678"), id.value)
        assertEquals("800101145678", id.value)
        assertEquals(id.value, id.toString())
        assertEquals(id, parseOrNull("800101-14-5678"))
        assertEquals(id.hashCode(), assertNotNull(parseOrNull("800101-14-5678")).hashCode())
        assertEquals(0, id.compareTo(parse("800101-14-5678")))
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
        val chars = "800101-14-5678".codePoints().toArray().map { String(Character.toChars(it)) }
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
        expect("\u00a700101-14-5678", ErrorKind.CHARACTERS)
        val thrown = assertFailsWith<IdentifierException> { parse("\u00a700101-14-5678") }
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
    fun checksMonthDayAndLeapDay() {
        expect("800101-14-5678", null)
        expect("990229-14-5678", null)
        expect("800230-14-5678", ErrorKind.DATE)
    }
}
