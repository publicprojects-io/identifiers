package io.publicprojects.pakistan_computerized_national_identity_card

import io.publicprojects.pakistan_computerized_national_identity_card.PakistanComputerizedNationalIdentityCard.Companion.compact
import io.publicprojects.pakistan_computerized_national_identity_card.PakistanComputerizedNationalIdentityCard.Companion.isValid
import io.publicprojects.pakistan_computerized_national_identity_card.PakistanComputerizedNationalIdentityCard.Companion.parse
import io.publicprojects.pakistan_computerized_national_identity_card.PakistanComputerizedNationalIdentityCard.Companion.parseOrNull
import io.publicprojects.pakistan_computerized_national_identity_card.PakistanComputerizedNationalIdentityCard.Companion.validate
import kotlin.test.Test
import kotlin.test.assertEquals
import kotlin.test.assertFailsWith
import kotlin.test.assertFalse
import kotlin.test.assertNotNull
import kotlin.test.assertNull
import kotlin.test.assertTrue

class PakistanComputerizedNationalIdentityCardTest {
    /** Every worked example in spec/index.md, with its documented result (null when valid). */
    private val worked: List<Pair<String, ErrorKind?>> = listOf(
            "35202-1234567-1" to null,
            "352021234567" to ErrorKind.LENGTH,
            "0520212345671" to ErrorKind.STRUCTURE,
            "\u00a75202-1234567-1" to ErrorKind.CHARACTERS,
    )

    /** Asserts the result of validate for one value; a null expected kind means valid. */
    private fun expect(value: String, expected: ErrorKind?) {
        assertEquals(expected, validate(value), value)
    }

    @Test
    fun exampleIsValidAndEveryConstructorAgrees() {
        expect("35202-1234567-1", null)
        assertTrue(isValid("35202-1234567-1"))
        val id = parse("35202-1234567-1")
        assertEquals(compact("35202-1234567-1"), id.value)
        assertEquals("3520212345671", id.value)
        assertEquals(id.value, id.toString())
        assertEquals(id, parseOrNull("35202-1234567-1"))
        assertEquals(id.hashCode(), assertNotNull(parseOrNull("35202-1234567-1")).hashCode())
        assertEquals(0, id.compareTo(parse("35202-1234567-1")))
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
        val chars = "35202-1234567-1".codePoints().toArray().map { String(Character.toChars(it)) }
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
        expect("\u00a75202-1234567-1", ErrorKind.CHARACTERS)
        val thrown = assertFailsWith<IdentifierException> { parse("\u00a75202-1234567-1") }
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
        expect("352021234567", ErrorKind.LENGTH)
        expect("0520212345671", ErrorKind.STRUCTURE)
    }
}
