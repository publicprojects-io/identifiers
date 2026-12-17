package io.publicprojects.bharat_permanent_account_number

import io.publicprojects.bharat_permanent_account_number.BharatPermanentAccountNumber.Companion.compact
import io.publicprojects.bharat_permanent_account_number.BharatPermanentAccountNumber.Companion.isValid
import io.publicprojects.bharat_permanent_account_number.BharatPermanentAccountNumber.Companion.parse
import io.publicprojects.bharat_permanent_account_number.BharatPermanentAccountNumber.Companion.parseOrNull
import io.publicprojects.bharat_permanent_account_number.BharatPermanentAccountNumber.Companion.validate
import kotlin.test.Test
import kotlin.test.assertEquals
import kotlin.test.assertFailsWith
import kotlin.test.assertFalse
import kotlin.test.assertNotNull
import kotlin.test.assertNull
import kotlin.test.assertTrue

class BharatPermanentAccountNumberTest {
    /** Every worked example in spec/index.md, with its documented result (null when valid). */
    private val worked: List<Pair<String, ErrorKind?>> = listOf(
            "ABCPE1234F" to null,
            "ABCPE1234" to ErrorKind.LENGTH,
            "ABCPE12345" to ErrorKind.STRUCTURE,
            "ABCXE1234F" to ErrorKind.STRUCTURE,
            "ABCPE0000F" to ErrorKind.STRUCTURE,
            "ABCCE1234F" to null,
            "\u00a7BCPE1234F" to ErrorKind.CHARACTERS,
    )

    /** Asserts the result of validate for one value; a null expected kind means valid. */
    private fun expect(value: String, expected: ErrorKind?) {
        assertEquals(expected, validate(value), value)
    }

    @Test
    fun exampleIsValidAndEveryConstructorAgrees() {
        expect("ABCPE1234F", null)
        assertTrue(isValid("ABCPE1234F"))
        val id = parse("ABCPE1234F")
        assertEquals(compact("ABCPE1234F"), id.value)
        assertEquals("ABCPE1234F", id.value)
        assertEquals(id.value, id.toString())
        assertEquals(id, parseOrNull("ABCPE1234F"))
        assertEquals(id.hashCode(), assertNotNull(parseOrNull("ABCPE1234F")).hashCode())
        assertEquals(0, id.compareTo(parse("ABCPE1234F")))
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
        val chars = "ABCPE1234F".codePoints().toArray().map { String(Character.toChars(it)) }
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
        expect("\u00a7BCPE1234F", ErrorKind.CHARACTERS)
        val thrown = assertFailsWith<IdentifierException> { parse("\u00a7BCPE1234F") }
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
        expect("ABCPE1234", ErrorKind.LENGTH)
        expect("ABCPE12345", ErrorKind.STRUCTURE)
        expect("ABCXE1234F", ErrorKind.STRUCTURE)
        expect("ABCPE0000F", ErrorKind.STRUCTURE)
        expect("ABCCE1234F", null)
    }
}
