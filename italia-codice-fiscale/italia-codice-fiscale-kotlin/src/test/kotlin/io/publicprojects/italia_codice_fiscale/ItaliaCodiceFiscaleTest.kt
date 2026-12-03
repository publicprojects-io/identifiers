package io.publicprojects.italia_codice_fiscale

import io.publicprojects.italia_codice_fiscale.ItaliaCodiceFiscale.Companion.compact
import io.publicprojects.italia_codice_fiscale.ItaliaCodiceFiscale.Companion.isValid
import io.publicprojects.italia_codice_fiscale.ItaliaCodiceFiscale.Companion.parse
import io.publicprojects.italia_codice_fiscale.ItaliaCodiceFiscale.Companion.parseOrNull
import io.publicprojects.italia_codice_fiscale.ItaliaCodiceFiscale.Companion.validate
import kotlin.test.Test
import kotlin.test.assertEquals
import kotlin.test.assertFailsWith
import kotlin.test.assertFalse
import kotlin.test.assertNotNull
import kotlin.test.assertNull
import kotlin.test.assertTrue

class ItaliaCodiceFiscaleTest {
    /** Every worked example in spec/index.md, with its documented result (null when valid). */
    private val worked: List<Pair<String, ErrorKind?>> = listOf(
            "RSSMRA85T10A562S" to null,
            "RSSMRA85T10A562T" to ErrorKind.CHECKSUM,
            "RSSMRA85F10A562S" to ErrorKind.DATE,
            "RSSMRA85T32A562S" to ErrorKind.DATE,
            "1SSMRA85T10A562S" to ErrorKind.STRUCTURE,
            "RSSMRA85T10A562" to ErrorKind.LENGTH,
            "rssmra85t10a562s" to ErrorKind.CHARACTERS,
            "RSSMRA62B25E205I" to null,
            "RSSMRA62B25E205Y" to ErrorKind.CHECKSUM,
            "RSSMRA85T50A562W" to null,
            "RSSMRA85T10A56NH" to null,
            "RSSMRA85G10A562S" to ErrorKind.DATE,
            "RSSMRA85B70A562S" to ErrorKind.DATE,
            "RSSMRA85T101562S" to ErrorKind.STRUCTURE,
            "\u00a7SSMRA85T10A562S" to ErrorKind.CHARACTERS,
    )

    /** Asserts the result of validate for one value; a null expected kind means valid. */
    private fun expect(value: String, expected: ErrorKind?) {
        assertEquals(expected, validate(value), value)
    }

    @Test
    fun exampleIsValidAndEveryConstructorAgrees() {
        expect("RSSMRA85T10A562S", null)
        assertTrue(isValid("RSSMRA85T10A562S"))
        val id = parse("RSSMRA85T10A562S")
        assertEquals(compact("RSSMRA85T10A562S"), id.value)
        assertEquals("RSSMRA85T10A562S", id.value)
        assertEquals(id.value, id.toString())
        assertEquals(id, parseOrNull("RSSMRA85T10A562S"))
        assertEquals(id.hashCode(), assertNotNull(parseOrNull("RSSMRA85T10A562S")).hashCode())
        assertEquals(0, id.compareTo(parse("RSSMRA85T10A562S")))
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
        val chars = "RSSMRA85T10A562S".codePoints().toArray().map { String(Character.toChars(it)) }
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
        expect("\u00a7SSMRA85T10A562S", ErrorKind.CHARACTERS)
        val thrown = assertFailsWith<IdentifierException> { parse("\u00a7SSMRA85T10A562S") }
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
        expect("RSSMRA62B25E205I", null)
        expect("RSSMRA62B25E205Y", ErrorKind.CHECKSUM)
    }

    @Test
    fun checksFemaleDayAndOmocodia() {
        expect("RSSMRA85T50A562W", null)
        expect("RSSMRA85T10A56NH", null)
        expect("RSSMRA85G10A562S", ErrorKind.DATE)
        expect("RSSMRA85B70A562S", ErrorKind.DATE)
        expect("RSSMRA85T101562S", ErrorKind.STRUCTURE)
    }
}
