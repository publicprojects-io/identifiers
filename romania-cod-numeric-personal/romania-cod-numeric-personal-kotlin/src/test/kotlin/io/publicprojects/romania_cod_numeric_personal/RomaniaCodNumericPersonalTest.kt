package io.publicprojects.romania_cod_numeric_personal

import io.publicprojects.romania_cod_numeric_personal.RomaniaCodNumericPersonal.Companion.compact
import io.publicprojects.romania_cod_numeric_personal.RomaniaCodNumericPersonal.Companion.isValid
import io.publicprojects.romania_cod_numeric_personal.RomaniaCodNumericPersonal.Companion.parse
import io.publicprojects.romania_cod_numeric_personal.RomaniaCodNumericPersonal.Companion.parseOrNull
import io.publicprojects.romania_cod_numeric_personal.RomaniaCodNumericPersonal.Companion.validate
import kotlin.test.Test
import kotlin.test.assertEquals
import kotlin.test.assertFailsWith
import kotlin.test.assertFalse
import kotlin.test.assertNotNull
import kotlin.test.assertNull
import kotlin.test.assertTrue

class RomaniaCodNumericPersonalTest {
    /** Every worked example in spec/index.md, with its documented result (null when valid). */
    private val worked: List<Pair<String, ErrorKind?>> = listOf(
            "1800101221144" to null,
            "1800101221145" to ErrorKind.CHECKSUM,
            "1800101991144" to ErrorKind.STRUCTURE,
            "1800231221144" to ErrorKind.DATE,
            "180010122114" to ErrorKind.LENGTH,
            "180010122114x" to ErrorKind.CHARACTERS,
            "5000229510010" to null,
            "7990229010012" to null,
            "1800101010041" to null,
            "0800101221144" to ErrorKind.STRUCTURE,
            "1800101471144" to ErrorKind.STRUCTURE,
            "3000229010010" to ErrorKind.DATE,
            "\u00a7800101221144" to ErrorKind.CHARACTERS,
    )

    /** Asserts the result of validate for one value; a null expected kind means valid. */
    private fun expect(value: String, expected: ErrorKind?) {
        assertEquals(expected, validate(value), value)
    }

    @Test
    fun exampleIsValidAndEveryConstructorAgrees() {
        expect("1800101221144", null)
        assertTrue(isValid("1800101221144"))
        val id = parse("1800101221144")
        assertEquals(compact("1800101221144"), id.value)
        assertEquals("1800101221144", id.value)
        assertEquals(id.value, id.toString())
        assertEquals(id, parseOrNull("1800101221144"))
        assertEquals(id.hashCode(), assertNotNull(parseOrNull("1800101221144")).hashCode())
        assertEquals(0, id.compareTo(parse("1800101221144")))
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
        val chars = "1800101221144".codePoints().toArray().map { String(Character.toChars(it)) }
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
        expect("\u00a7800101221144", ErrorKind.CHARACTERS)
        val thrown = assertFailsWith<IdentifierException> { parse("\u00a7800101221144") }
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
    fun checksCountiesForeignersAndRemainderTen() {
        expect("5000229510010", null)
        expect("7990229010012", null)
        expect("1800101010041", null)
        expect("0800101221144", ErrorKind.STRUCTURE)
        expect("1800101471144", ErrorKind.STRUCTURE)
        expect("3000229010010", ErrorKind.DATE)
        expect("1800101221145", ErrorKind.CHECKSUM)
    }
}
