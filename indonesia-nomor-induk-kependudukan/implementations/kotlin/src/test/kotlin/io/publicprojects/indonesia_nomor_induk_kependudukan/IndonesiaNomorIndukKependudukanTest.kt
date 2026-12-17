package io.publicprojects.indonesia_nomor_induk_kependudukan

import io.publicprojects.indonesia_nomor_induk_kependudukan.IndonesiaNomorIndukKependudukan.Companion.compact
import io.publicprojects.indonesia_nomor_induk_kependudukan.IndonesiaNomorIndukKependudukan.Companion.isValid
import io.publicprojects.indonesia_nomor_induk_kependudukan.IndonesiaNomorIndukKependudukan.Companion.parse
import io.publicprojects.indonesia_nomor_induk_kependudukan.IndonesiaNomorIndukKependudukan.Companion.parseOrNull
import io.publicprojects.indonesia_nomor_induk_kependudukan.IndonesiaNomorIndukKependudukan.Companion.validate
import kotlin.test.Test
import kotlin.test.assertEquals
import kotlin.test.assertFailsWith
import kotlin.test.assertFalse
import kotlin.test.assertNotNull
import kotlin.test.assertNull
import kotlin.test.assertTrue

class IndonesiaNomorIndukKependudukanTest {
    /** Every worked example in spec/index.md, with its documented result (null when valid). */
    private val worked: List<Pair<String, ErrorKind?>> = listOf(
            "3171 0145 0180 0001" to null,
            "3171010110800001" to null,
            "3171015110800001" to null,
            "3171013110800001" to null,
            "3171011113800001" to ErrorKind.DATE,
            "317101011080000" to ErrorKind.LENGTH,
            "0071014501800001" to ErrorKind.STRUCTURE,
            "\u00a7171 0145 0180 0001" to ErrorKind.CHARACTERS,
    )

    /** Asserts the result of validate for one value; a null expected kind means valid. */
    private fun expect(value: String, expected: ErrorKind?) {
        assertEquals(expected, validate(value), value)
    }

    @Test
    fun exampleIsValidAndEveryConstructorAgrees() {
        expect("3171 0145 0180 0001", null)
        assertTrue(isValid("3171 0145 0180 0001"))
        val id = parse("3171 0145 0180 0001")
        assertEquals(compact("3171 0145 0180 0001"), id.value)
        assertEquals("3171014501800001", id.value)
        assertEquals(id.value, id.toString())
        assertEquals(id, parseOrNull("3171 0145 0180 0001"))
        assertEquals(id.hashCode(), assertNotNull(parseOrNull("3171 0145 0180 0001")).hashCode())
        assertEquals(0, id.compareTo(parse("3171 0145 0180 0001")))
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
        val chars = "3171 0145 0180 0001".codePoints().toArray().map { String(Character.toChars(it)) }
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
        expect("\u00a7171 0145 0180 0001", ErrorKind.CHARACTERS)
        val thrown = assertFailsWith<IdentifierException> { parse("\u00a7171 0145 0180 0001") }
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
        expect("0071014501800001", ErrorKind.STRUCTURE)
    }
}
