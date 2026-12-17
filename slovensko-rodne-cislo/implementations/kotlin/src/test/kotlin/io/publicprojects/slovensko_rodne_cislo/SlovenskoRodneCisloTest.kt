package io.publicprojects.slovensko_rodne_cislo

import io.publicprojects.slovensko_rodne_cislo.SlovenskoRodneCislo.Companion.compact
import io.publicprojects.slovensko_rodne_cislo.SlovenskoRodneCislo.Companion.isValid
import io.publicprojects.slovensko_rodne_cislo.SlovenskoRodneCislo.Companion.parse
import io.publicprojects.slovensko_rodne_cislo.SlovenskoRodneCislo.Companion.parseOrNull
import io.publicprojects.slovensko_rodne_cislo.SlovenskoRodneCislo.Companion.validate
import kotlin.test.Test
import kotlin.test.assertEquals
import kotlin.test.assertFailsWith
import kotlin.test.assertFalse
import kotlin.test.assertNotNull
import kotlin.test.assertNull
import kotlin.test.assertTrue

class SlovenskoRodneCisloTest {
    /** Every worked example in spec/index.md, with its documented result (null when valid). */
    private val worked: List<Pair<String, ErrorKind?>> = listOf(
            "736028/5163" to null,
            "710319/2745" to null,
            "535319/123" to null,
            "710319/2746" to ErrorKind.CHECKSUM,
            "711319/2745" to ErrorKind.DATE,
            "710319/123" to ErrorKind.STRUCTURE,
            "71031927" to ErrorKind.LENGTH,
            "530101/123" to null,
            "540101/123" to ErrorKind.STRUCTURE,
            "047101/0012" to null,
            "800101/0040" to null,
            "010229/0016" to ErrorKind.DATE,
            "736028/5164" to ErrorKind.CHECKSUM,
            "\u00a736028/5163" to ErrorKind.CHARACTERS,
    )

    /** Asserts the result of validate for one value; a null expected kind means valid. */
    private fun expect(value: String, expected: ErrorKind?) {
        assertEquals(expected, validate(value), value)
    }

    @Test
    fun exampleIsValidAndEveryConstructorAgrees() {
        expect("736028/5163", null)
        assertTrue(isValid("736028/5163"))
        val id = parse("736028/5163")
        assertEquals(compact("736028/5163"), id.value)
        assertEquals("7360285163", id.value)
        assertEquals(id.value, id.toString())
        assertEquals(id, parseOrNull("736028/5163"))
        assertEquals(id.hashCode(), assertNotNull(parseOrNull("736028/5163")).hashCode())
        assertEquals(0, id.compareTo(parse("736028/5163")))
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
        val chars = "736028/5163".codePoints().toArray().map { String(Character.toChars(it)) }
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
        expect("\u00a736028/5163", ErrorKind.CHARACTERS)
        val thrown = assertFailsWith<IdentifierException> { parse("\u00a736028/5163") }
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
    fun checksNineDigitOverflowMonthAndMod11() {
        expect("530101/123", null)
        expect("540101/123", ErrorKind.STRUCTURE)
        expect("047101/0012", null)
        expect("800101/0040", null)
        expect("010229/0016", ErrorKind.DATE)
        expect("736028/5164", ErrorKind.CHECKSUM)
    }
}
