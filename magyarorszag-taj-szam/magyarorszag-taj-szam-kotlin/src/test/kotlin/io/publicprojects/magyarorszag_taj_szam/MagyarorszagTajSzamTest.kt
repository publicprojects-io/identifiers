package io.publicprojects.magyarorszag_taj_szam

import io.publicprojects.magyarorszag_taj_szam.MagyarorszagTajSzam.Companion.compact
import io.publicprojects.magyarorszag_taj_szam.MagyarorszagTajSzam.Companion.isValid
import io.publicprojects.magyarorszag_taj_szam.MagyarorszagTajSzam.Companion.parse
import io.publicprojects.magyarorszag_taj_szam.MagyarorszagTajSzam.Companion.parseOrNull
import io.publicprojects.magyarorszag_taj_szam.MagyarorszagTajSzam.Companion.validate
import kotlin.test.Test
import kotlin.test.assertEquals
import kotlin.test.assertFailsWith
import kotlin.test.assertFalse
import kotlin.test.assertNotNull
import kotlin.test.assertNull
import kotlin.test.assertTrue

class MagyarorszagTajSzamTest {
    /** Every worked example in spec/index.md, with its documented result (null when valid). */
    private val worked: List<Pair<String, ErrorKind?>> = listOf(
            "111 111 110" to null,
            "123 456 788" to null,
            "123 456 789" to ErrorKind.CHECKSUM,
            "123 456 78" to ErrorKind.LENGTH,
            "123 456 78x" to ErrorKind.CHARACTERS,
            "111 111 111" to ErrorKind.CHECKSUM,
            "\u00a711 111 110" to ErrorKind.CHARACTERS,
    )

    /** Asserts the result of validate for one value; a null expected kind means valid. */
    private fun expect(value: String, expected: ErrorKind?) {
        assertEquals(expected, validate(value), value)
    }

    @Test
    fun exampleIsValidAndEveryConstructorAgrees() {
        expect("111 111 110", null)
        assertTrue(isValid("111 111 110"))
        val id = parse("111 111 110")
        assertEquals(compact("111 111 110"), id.value)
        assertEquals("111111110", id.value)
        assertEquals(id.value, id.toString())
        assertEquals(id, parseOrNull("111 111 110"))
        assertEquals(id.hashCode(), assertNotNull(parseOrNull("111 111 110")).hashCode())
        assertEquals(0, id.compareTo(parse("111 111 110")))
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
        val chars = "111 111 110".codePoints().toArray().map { String(Character.toChars(it)) }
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
        expect("\u00a711 111 110", ErrorKind.CHARACTERS)
        val thrown = assertFailsWith<IdentifierException> { parse("\u00a711 111 110") }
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
    fun checksAlternatingThreeSevenWeights() {
        expect("111 111 110", null)
        expect("123 456 788", null)
        expect("111 111 111", ErrorKind.CHECKSUM)
    }
}
