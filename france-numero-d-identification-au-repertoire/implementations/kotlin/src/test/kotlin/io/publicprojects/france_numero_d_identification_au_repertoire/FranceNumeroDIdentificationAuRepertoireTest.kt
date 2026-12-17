package io.publicprojects.france_numero_d_identification_au_repertoire

import io.publicprojects.france_numero_d_identification_au_repertoire.FranceNumeroDIdentificationAuRepertoire.Companion.compact
import io.publicprojects.france_numero_d_identification_au_repertoire.FranceNumeroDIdentificationAuRepertoire.Companion.isValid
import io.publicprojects.france_numero_d_identification_au_repertoire.FranceNumeroDIdentificationAuRepertoire.Companion.parse
import io.publicprojects.france_numero_d_identification_au_repertoire.FranceNumeroDIdentificationAuRepertoire.Companion.parseOrNull
import io.publicprojects.france_numero_d_identification_au_repertoire.FranceNumeroDIdentificationAuRepertoire.Companion.validate
import kotlin.test.Test
import kotlin.test.assertEquals
import kotlin.test.assertFailsWith
import kotlin.test.assertFalse
import kotlin.test.assertNotNull
import kotlin.test.assertNull
import kotlin.test.assertTrue

class FranceNumeroDIdentificationAuRepertoireTest {
    /** Every worked example in spec/index.md, with its documented result (null when valid). */
    private val worked: List<Pair<String, ErrorKind?>> = listOf(
            "2 55 08 14 168 025 38" to null,
            "185072C12345600" to ErrorKind.CHARACTERS,
            "1850775123456" to ErrorKind.LENGTH,
            "1850775123456x1" to ErrorKind.CHARACTERS,
            "A55081416802538" to ErrorKind.STRUCTURE,
            "055081416802538" to ErrorKind.CHECKSUM,
            "\u00a7 55 08 14 168 025 38" to ErrorKind.CHARACTERS,
    )

    /** Asserts the result of validate for one value; a null expected kind means valid. */
    private fun expect(value: String, expected: ErrorKind?) {
        assertEquals(expected, validate(value), value)
    }

    @Test
    fun exampleIsValidAndEveryConstructorAgrees() {
        expect("2 55 08 14 168 025 38", null)
        assertTrue(isValid("2 55 08 14 168 025 38"))
        val id = parse("2 55 08 14 168 025 38")
        assertEquals(compact("2 55 08 14 168 025 38"), id.value)
        assertEquals("255081416802538", id.value)
        assertEquals(id.value, id.toString())
        assertEquals(id, parseOrNull("2 55 08 14 168 025 38"))
        assertEquals(id.hashCode(), assertNotNull(parseOrNull("2 55 08 14 168 025 38")).hashCode())
        assertEquals(0, id.compareTo(parse("2 55 08 14 168 025 38")))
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
        val chars = "2 55 08 14 168 025 38".codePoints().toArray().map { String(Character.toChars(it)) }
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
        expect("\u00a7 55 08 14 168 025 38", ErrorKind.CHARACTERS)
        val thrown = assertFailsWith<IdentifierException> { parse("\u00a7 55 08 14 168 025 38") }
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
        expect("A55081416802538", ErrorKind.STRUCTURE)
        expect("055081416802538", ErrorKind.CHECKSUM)
    }
}
