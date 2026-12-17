package io.publicprojects.belgique_numero_de_registre_national

import io.publicprojects.belgique_numero_de_registre_national.BelgiqueNumeroDeRegistreNational.Companion.compact
import io.publicprojects.belgique_numero_de_registre_national.BelgiqueNumeroDeRegistreNational.Companion.isValid
import io.publicprojects.belgique_numero_de_registre_national.BelgiqueNumeroDeRegistreNational.Companion.parse
import io.publicprojects.belgique_numero_de_registre_national.BelgiqueNumeroDeRegistreNational.Companion.parseOrNull
import io.publicprojects.belgique_numero_de_registre_national.BelgiqueNumeroDeRegistreNational.Companion.validate
import kotlin.test.Test
import kotlin.test.assertEquals
import kotlin.test.assertFailsWith
import kotlin.test.assertFalse
import kotlin.test.assertNotNull
import kotlin.test.assertNull
import kotlin.test.assertTrue

class BelgiqueNumeroDeRegistreNationalTest {
    /** Every worked example in spec/index.md, with its documented result (null when valid). */
    private val worked: List<Pair<String, ErrorKind?>> = listOf(
            "85.07.30-033.28" to null,
            "85.07.30-033.29" to ErrorKind.CHECKSUM,
            "85.19.30-033.28" to ErrorKind.DATE,
            "85.07.32-033.28" to ErrorKind.DATE,
            "85.07.30-000.28" to ErrorKind.STRUCTURE,
            "85.07.30-033.2" to ErrorKind.LENGTH,
            "85.07.30-033.2x" to ErrorKind.CHARACTERS,
            "20.01.01-001.37" to null,
            "00.01.01-001.05" to null,
            "85.27.30-033.71" to null,
            "85.47.30-033.17" to null,
            "85.00.00-001.38" to null,
            "85.13.01-001.00" to ErrorKind.DATE,
            "85.07.30-000.61" to ErrorKind.STRUCTURE,
            "\u00a75.07.30-033.28" to ErrorKind.CHARACTERS,
    )

    /** Asserts the result of validate for one value; a null expected kind means valid. */
    private fun expect(value: String, expected: ErrorKind?) {
        assertEquals(expected, validate(value), value)
    }

    @Test
    fun exampleIsValidAndEveryConstructorAgrees() {
        expect("85.07.30-033.28", null)
        assertTrue(isValid("85.07.30-033.28"))
        val id = parse("85.07.30-033.28")
        assertEquals(compact("85.07.30-033.28"), id.value)
        assertEquals("85073003328", id.value)
        assertEquals(id.value, id.toString())
        assertEquals(id, parseOrNull("85.07.30-033.28"))
        assertEquals(id.hashCode(), assertNotNull(parseOrNull("85.07.30-033.28")).hashCode())
        assertEquals(0, id.compareTo(parse("85.07.30-033.28")))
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
        val chars = "85.07.30-033.28".codePoints().toArray().map { String(Character.toChars(it)) }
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
        expect("\u00a75.07.30-033.28", ErrorKind.CHARACTERS)
        val thrown = assertFailsWith<IdentifierException> { parse("\u00a75.07.30-033.28") }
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
        expect("20.01.01-001.37", null)
    }

    @Test
    fun checksCenturyBisMonthsAndSerial() {
        expect("00.01.01-001.05", null)
        expect("85.27.30-033.71", null)
        expect("85.47.30-033.17", null)
        expect("85.00.00-001.38", null)
        expect("85.13.01-001.00", ErrorKind.DATE)
        expect("85.07.30-000.61", ErrorKind.STRUCTURE)
        expect("85.07.30-033.29", ErrorKind.CHECKSUM)
    }
}
