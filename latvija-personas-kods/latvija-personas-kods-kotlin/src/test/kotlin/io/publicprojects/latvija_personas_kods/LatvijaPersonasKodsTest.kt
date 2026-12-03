package io.publicprojects.latvija_personas_kods

import io.publicprojects.latvija_personas_kods.LatvijaPersonasKods.Companion.compact
import io.publicprojects.latvija_personas_kods.LatvijaPersonasKods.Companion.isValid
import io.publicprojects.latvija_personas_kods.LatvijaPersonasKods.Companion.parse
import io.publicprojects.latvija_personas_kods.LatvijaPersonasKods.Companion.parseOrNull
import io.publicprojects.latvija_personas_kods.LatvijaPersonasKods.Companion.validate
import kotlin.test.Test
import kotlin.test.assertEquals
import kotlin.test.assertFailsWith
import kotlin.test.assertFalse
import kotlin.test.assertNotNull
import kotlin.test.assertNull
import kotlin.test.assertTrue

class LatvijaPersonasKodsTest {
    /** Every worked example in spec/index.md, with its documented result (null when valid). */
    private val worked: List<Pair<String, ErrorKind?>> = listOf(
            "161175-19997" to null,
            "32123456789" to null,
            "161175-19998" to ErrorKind.CHECKSUM,
            "311175-19997" to ErrorKind.DATE,
            "161175-39997" to ErrorKind.STRUCTURE,
            "161175-1999" to ErrorKind.LENGTH,
            "161175-1999x" to ErrorKind.CHARACTERS,
            "32009999999" to null,
            "290200-20017" to null,
            "290200-00017" to ErrorKind.DATE,
            "\u00a761175-19997" to ErrorKind.CHARACTERS,
    )

    /** Asserts the result of validate for one value; a null expected kind means valid. */
    private fun expect(value: String, expected: ErrorKind?) {
        assertEquals(expected, validate(value), value)
    }

    @Test
    fun exampleIsValidAndEveryConstructorAgrees() {
        expect("161175-19997", null)
        assertTrue(isValid("161175-19997"))
        val id = parse("161175-19997")
        assertEquals(compact("161175-19997"), id.value)
        assertEquals("16117519997", id.value)
        assertEquals(id.value, id.toString())
        assertEquals(id, parseOrNull("161175-19997"))
        assertEquals(id.hashCode(), assertNotNull(parseOrNull("161175-19997")).hashCode())
        assertEquals(0, id.compareTo(parse("161175-19997")))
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
        val chars = "161175-19997".codePoints().toArray().map { String(Character.toChars(it)) }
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
        expect("\u00a761175-19997", ErrorKind.CHARACTERS)
        val thrown = assertFailsWith<IdentifierException> { parse("\u00a761175-19997") }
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
    fun checksModernPrefixAndLegacyCentury() {
        expect("32009999999", null)
        expect("290200-20017", null)
        expect("290200-00017", ErrorKind.DATE)
        expect("161175-39997", ErrorKind.STRUCTURE)
        expect("161175-19998", ErrorKind.CHECKSUM)
    }
}
