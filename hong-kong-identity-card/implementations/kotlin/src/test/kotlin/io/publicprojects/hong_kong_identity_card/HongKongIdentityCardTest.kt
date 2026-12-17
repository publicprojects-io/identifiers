package io.publicprojects.hong_kong_identity_card

import io.publicprojects.hong_kong_identity_card.HongKongIdentityCard.Companion.compact
import io.publicprojects.hong_kong_identity_card.HongKongIdentityCard.Companion.isValid
import io.publicprojects.hong_kong_identity_card.HongKongIdentityCard.Companion.parse
import io.publicprojects.hong_kong_identity_card.HongKongIdentityCard.Companion.parseOrNull
import io.publicprojects.hong_kong_identity_card.HongKongIdentityCard.Companion.validate
import kotlin.test.Test
import kotlin.test.assertEquals
import kotlin.test.assertFailsWith
import kotlin.test.assertFalse
import kotlin.test.assertNotNull
import kotlin.test.assertNull
import kotlin.test.assertTrue

class HongKongIdentityCardTest {
    /** Every worked example in spec/index.md, with its documented result (null when valid). */
    private val worked: List<Pair<String, ErrorKind?>> = listOf(
            "A123456(3)" to null,
            "A1234563" to null,
            "A123456(4)" to ErrorKind.CHECKSUM,
            "123456AB(3)" to ErrorKind.STRUCTURE,
            "A12345(3)" to ErrorKind.LENGTH,
            "a123456(3)" to ErrorKind.CHARACTERS,
            "AB123402(A)" to null,
            "A123404(0)" to null,
            "ABC12345(6)" to ErrorKind.STRUCTURE,
            "A123456(B)" to ErrorKind.STRUCTURE,
            "\u00a7123456(3)" to ErrorKind.CHARACTERS,
    )

    /** Asserts the result of validate for one value; a null expected kind means valid. */
    private fun expect(value: String, expected: ErrorKind?) {
        assertEquals(expected, validate(value), value)
    }

    @Test
    fun exampleIsValidAndEveryConstructorAgrees() {
        expect("A123456(3)", null)
        assertTrue(isValid("A123456(3)"))
        val id = parse("A123456(3)")
        assertEquals(compact("A123456(3)"), id.value)
        assertEquals("A1234563", id.value)
        assertEquals(id.value, id.toString())
        assertEquals(id, parseOrNull("A123456(3)"))
        assertEquals(id.hashCode(), assertNotNull(parseOrNull("A123456(3)")).hashCode())
        assertEquals(0, id.compareTo(parse("A123456(3)")))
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
        val chars = "A123456(3)".codePoints().toArray().map { String(Character.toChars(it)) }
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
        expect("\u00a7123456(3)", ErrorKind.CHARACTERS)
        val thrown = assertFailsWith<IdentifierException> { parse("\u00a7123456(3)") }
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
    fun checksOneAndTwoLetterPrefixes() {
        expect("A123456(3)", null)
        expect("AB123402(A)", null)
        expect("A123404(0)", null)
        expect("ABC12345(6)", ErrorKind.STRUCTURE)
        expect("A123456(B)", ErrorKind.STRUCTURE)
        expect("A123456(4)", ErrorKind.CHECKSUM)
    }
}
