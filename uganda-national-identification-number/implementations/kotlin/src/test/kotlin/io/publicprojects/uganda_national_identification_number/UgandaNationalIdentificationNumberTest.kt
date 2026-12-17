package io.publicprojects.uganda_national_identification_number

import io.publicprojects.uganda_national_identification_number.UgandaNationalIdentificationNumber.Companion.compact
import io.publicprojects.uganda_national_identification_number.UgandaNationalIdentificationNumber.Companion.isValid
import io.publicprojects.uganda_national_identification_number.UgandaNationalIdentificationNumber.Companion.parse
import io.publicprojects.uganda_national_identification_number.UgandaNationalIdentificationNumber.Companion.parseOrNull
import io.publicprojects.uganda_national_identification_number.UgandaNationalIdentificationNumber.Companion.validate
import kotlin.test.Test
import kotlin.test.assertEquals
import kotlin.test.assertFailsWith
import kotlin.test.assertFalse
import kotlin.test.assertNotNull
import kotlin.test.assertNull
import kotlin.test.assertTrue

class UgandaNationalIdentificationNumberTest {
    /** Every worked example in spec/index.md, with its documented result (null when valid). */
    private val worked: List<Pair<String, ErrorKind?>> = listOf(
            "CM90123456ABCD" to null,
            "CM90123456ABC" to ErrorKind.LENGTH,
            "C190123456ABCD" to ErrorKind.STRUCTURE,
            "CM9012345AABCD" to ErrorKind.STRUCTURE,
            "CF85012345678X" to null,
            "\u00a7M90123456ABCD" to ErrorKind.CHARACTERS,
    )

    /** Asserts the result of validate for one value; a null expected kind means valid. */
    private fun expect(value: String, expected: ErrorKind?) {
        assertEquals(expected, validate(value), value)
    }

    @Test
    fun exampleIsValidAndEveryConstructorAgrees() {
        expect("CM90123456ABCD", null)
        assertTrue(isValid("CM90123456ABCD"))
        val id = parse("CM90123456ABCD")
        assertEquals(compact("CM90123456ABCD"), id.value)
        assertEquals("CM90123456ABCD", id.value)
        assertEquals(id.value, id.toString())
        assertEquals(id, parseOrNull("CM90123456ABCD"))
        assertEquals(id.hashCode(), assertNotNull(parseOrNull("CM90123456ABCD")).hashCode())
        assertEquals(0, id.compareTo(parse("CM90123456ABCD")))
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
        val chars = "CM90123456ABCD".codePoints().toArray().map { String(Character.toChars(it)) }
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
        expect("\u00a7M90123456ABCD", ErrorKind.CHARACTERS)
        val thrown = assertFailsWith<IdentifierException> { parse("\u00a7M90123456ABCD") }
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
        expect("CM90123456ABC", ErrorKind.LENGTH)
        expect("C190123456ABCD", ErrorKind.STRUCTURE)
        expect("CM9012345AABCD", ErrorKind.STRUCTURE)
        expect("CF85012345678X", null)
    }
}
