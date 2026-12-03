package io.publicprojects.liechtenstein_national_identity_card_number

import io.publicprojects.liechtenstein_national_identity_card_number.LiechtensteinNationalIdentityCardNumber.Companion.compact
import io.publicprojects.liechtenstein_national_identity_card_number.LiechtensteinNationalIdentityCardNumber.Companion.isValid
import io.publicprojects.liechtenstein_national_identity_card_number.LiechtensteinNationalIdentityCardNumber.Companion.parse
import io.publicprojects.liechtenstein_national_identity_card_number.LiechtensteinNationalIdentityCardNumber.Companion.parseOrNull
import io.publicprojects.liechtenstein_national_identity_card_number.LiechtensteinNationalIdentityCardNumber.Companion.validate
import kotlin.test.Test
import kotlin.test.assertEquals
import kotlin.test.assertFailsWith
import kotlin.test.assertFalse
import kotlin.test.assertNotNull
import kotlin.test.assertNull
import kotlin.test.assertTrue

class LiechtensteinNationalIdentityCardNumberTest {
    /** Every worked example in spec/index.md, with its documented result (null when valid). */
    private val worked: List<Pair<String, ErrorKind?>> = listOf(
            "ID022143586" to null,
            "ID0221435860" to ErrorKind.LENGTH,
            "0D022143586" to ErrorKind.STRUCTURE,
            "\u00a7D022143586" to ErrorKind.CHARACTERS,
    )

    /** Asserts the result of validate for one value; a null expected kind means valid. */
    private fun expect(value: String, expected: ErrorKind?) {
        assertEquals(expected, validate(value), value)
    }

    @Test
    fun exampleIsValidAndEveryConstructorAgrees() {
        expect("ID022143586", null)
        assertTrue(isValid("ID022143586"))
        val id = parse("ID022143586")
        assertEquals(compact("ID022143586"), id.value)
        assertEquals("ID022143586", id.value)
        assertEquals(id.value, id.toString())
        assertEquals(id, parseOrNull("ID022143586"))
        assertEquals(id.hashCode(), assertNotNull(parseOrNull("ID022143586")).hashCode())
        assertEquals(0, id.compareTo(parse("ID022143586")))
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
        val chars = "ID022143586".codePoints().toArray().map { String(Character.toChars(it)) }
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
        expect("\u00a7D022143586", ErrorKind.CHARACTERS)
        val thrown = assertFailsWith<IdentifierException> { parse("\u00a7D022143586") }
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
        expect("ID0221435860", ErrorKind.LENGTH)
        expect("0D022143586", ErrorKind.STRUCTURE)
    }
}
