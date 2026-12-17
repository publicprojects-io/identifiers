package io.publicprojects.mongol_registriin_dugaar

import io.publicprojects.mongol_registriin_dugaar.MongolRegistriinDugaar.Companion.compact
import io.publicprojects.mongol_registriin_dugaar.MongolRegistriinDugaar.Companion.isValid
import io.publicprojects.mongol_registriin_dugaar.MongolRegistriinDugaar.Companion.parse
import io.publicprojects.mongol_registriin_dugaar.MongolRegistriinDugaar.Companion.parseOrNull
import io.publicprojects.mongol_registriin_dugaar.MongolRegistriinDugaar.Companion.validate
import kotlin.test.Test
import kotlin.test.assertEquals
import kotlin.test.assertFailsWith
import kotlin.test.assertFalse
import kotlin.test.assertNotNull
import kotlin.test.assertNull
import kotlin.test.assertTrue

class MongolRegistriinDugaarTest {
    /** Every worked example in spec/index.md, with its documented result (null when valid). */
    private val worked: List<Pair<String, ErrorKind?>> = listOf(
            "\u0423\u041190010112" to null,
            "\u0423\u04119001011" to ErrorKind.LENGTH,
            "\u0423190010112" to ErrorKind.STRUCTURE,
            "\u0423\u041190130112" to ErrorKind.DATE,
            "\u04e8\u04ae02270934" to null,
            "\u0443\u043190010112" to ErrorKind.CHARACTERS,
            "UB90010112" to ErrorKind.CHARACTERS,
            "\u00a7\u041190010112" to ErrorKind.CHARACTERS,
    )

    /** Asserts the result of validate for one value; a null expected kind means valid. */
    private fun expect(value: String, expected: ErrorKind?) {
        assertEquals(expected, validate(value), value)
    }

    @Test
    fun exampleIsValidAndEveryConstructorAgrees() {
        expect("\u0423\u041190010112", null)
        assertTrue(isValid("\u0423\u041190010112"))
        val id = parse("\u0423\u041190010112")
        assertEquals(compact("\u0423\u041190010112"), id.value)
        assertEquals("\u0423\u041190010112", id.value)
        assertEquals(id.value, id.toString())
        assertEquals(id, parseOrNull("\u0423\u041190010112"))
        assertEquals(id.hashCode(), assertNotNull(parseOrNull("\u0423\u041190010112")).hashCode())
        assertEquals(0, id.compareTo(parse("\u0423\u041190010112")))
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
        val chars = "\u0423\u041190010112".codePoints().toArray().map { String(Character.toChars(it)) }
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
        expect("\u00a7\u041190010112", ErrorKind.CHARACTERS)
        val thrown = assertFailsWith<IdentifierException> { parse("\u00a7\u041190010112") }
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
        expect("УБ9001011", ErrorKind.LENGTH)
        expect("У190010112", ErrorKind.STRUCTURE)
        expect("УБ90130112", ErrorKind.DATE)
        expect("ӨҮ02270934", null)
        expect("уб90010112", ErrorKind.CHARACTERS)
        expect("UB90010112", ErrorKind.CHARACTERS)
    }
}
