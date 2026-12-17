package io.publicprojects.slovenija_emso

import io.publicprojects.slovenija_emso.SlovenijaEmso.Companion.compact
import io.publicprojects.slovenija_emso.SlovenijaEmso.Companion.isValid
import io.publicprojects.slovenija_emso.SlovenijaEmso.Companion.parse
import io.publicprojects.slovenija_emso.SlovenijaEmso.Companion.parseOrNull
import io.publicprojects.slovenija_emso.SlovenijaEmso.Companion.validate
import kotlin.test.Test
import kotlin.test.assertEquals
import kotlin.test.assertFailsWith
import kotlin.test.assertFalse
import kotlin.test.assertNotNull
import kotlin.test.assertNull
import kotlin.test.assertTrue

class SlovenijaEmsoTest {
    /** Every worked example in spec/index.md, with its documented result (null when valid). */
    private val worked: List<Pair<String, ErrorKind?>> = listOf(
            "0101006500006" to null,
            "0101006500007" to ErrorKind.CHECKSUM,
            "3102006500006" to ErrorKind.DATE,
            "010100650000" to ErrorKind.LENGTH,
            "010100650000x" to ErrorKind.CHARACTERS,
            "2902000500004" to null,
            "0101006500030" to null,
            "0101006500090" to ErrorKind.CHECKSUM,
            "2902900500004" to ErrorKind.DATE,
            "\u00a7101006500006" to ErrorKind.CHARACTERS,
    )

    /** Asserts the result of validate for one value; a null expected kind means valid. */
    private fun expect(value: String, expected: ErrorKind?) {
        assertEquals(expected, validate(value), value)
    }

    @Test
    fun exampleIsValidAndEveryConstructorAgrees() {
        expect("0101006500006", null)
        assertTrue(isValid("0101006500006"))
        val id = parse("0101006500006")
        assertEquals(compact("0101006500006"), id.value)
        assertEquals("0101006500006", id.value)
        assertEquals(id.value, id.toString())
        assertEquals(id, parseOrNull("0101006500006"))
        assertEquals(id.hashCode(), assertNotNull(parseOrNull("0101006500006")).hashCode())
        assertEquals(0, id.compareTo(parse("0101006500006")))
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
        val chars = "0101006500006".codePoints().toArray().map { String(Character.toChars(it)) }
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
        expect("\u00a7101006500006", ErrorKind.CHARACTERS)
        val thrown = assertFailsWith<IdentifierException> { parse("\u00a7101006500006") }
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
    fun checksMillenniumYearAndUnissuedTen() {
        expect("2902000500004", null)
        expect("0101006500030", null)
        expect("0101006500090", ErrorKind.CHECKSUM)
        expect("2902900500004", ErrorKind.DATE)
    }
}
