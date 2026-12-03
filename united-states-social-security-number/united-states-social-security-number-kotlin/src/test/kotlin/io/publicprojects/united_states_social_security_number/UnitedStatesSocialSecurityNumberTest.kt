package io.publicprojects.united_states_social_security_number

import io.publicprojects.united_states_social_security_number.UnitedStatesSocialSecurityNumber.Companion.compact
import io.publicprojects.united_states_social_security_number.UnitedStatesSocialSecurityNumber.Companion.isValid
import io.publicprojects.united_states_social_security_number.UnitedStatesSocialSecurityNumber.Companion.parse
import io.publicprojects.united_states_social_security_number.UnitedStatesSocialSecurityNumber.Companion.parseOrNull
import io.publicprojects.united_states_social_security_number.UnitedStatesSocialSecurityNumber.Companion.validate
import kotlin.test.Test
import kotlin.test.assertEquals
import kotlin.test.assertFailsWith
import kotlin.test.assertFalse
import kotlin.test.assertNotNull
import kotlin.test.assertNull
import kotlin.test.assertTrue

class UnitedStatesSocialSecurityNumberTest {
    /** Every worked example in spec/index.md, with its documented result (null when valid). */
    private val worked: List<Pair<String, ErrorKind?>> = listOf(
            "123-45-6789" to null,
            "899-99-9999" to null,
            "000-12-3456" to ErrorKind.STRUCTURE,
            "666-12-3456" to ErrorKind.STRUCTURE,
            "900-12-3456" to ErrorKind.STRUCTURE,
            "123-00-6789" to ErrorKind.STRUCTURE,
            "123-45-0000" to ErrorKind.STRUCTURE,
            "123-45-678" to ErrorKind.LENGTH,
            "123-45-678x" to ErrorKind.CHARACTERS,
            "000-45-6789" to ErrorKind.STRUCTURE,
            "666-45-6789" to ErrorKind.STRUCTURE,
            "900-45-6789" to ErrorKind.STRUCTURE,
            "\u00a723-45-6789" to ErrorKind.CHARACTERS,
    )

    /** Asserts the result of validate for one value; a null expected kind means valid. */
    private fun expect(value: String, expected: ErrorKind?) {
        assertEquals(expected, validate(value), value)
    }

    @Test
    fun exampleIsValidAndEveryConstructorAgrees() {
        expect("123-45-6789", null)
        assertTrue(isValid("123-45-6789"))
        val id = parse("123-45-6789")
        assertEquals(compact("123-45-6789"), id.value)
        assertEquals("123456789", id.value)
        assertEquals(id.value, id.toString())
        assertEquals(id, parseOrNull("123-45-6789"))
        assertEquals(id.hashCode(), assertNotNull(parseOrNull("123-45-6789")).hashCode())
        assertEquals(0, id.compareTo(parse("123-45-6789")))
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
        val chars = "123-45-6789".codePoints().toArray().map { String(Character.toChars(it)) }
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
        expect("\u00a723-45-6789", ErrorKind.CHARACTERS)
        val thrown = assertFailsWith<IdentifierException> { parse("\u00a723-45-6789") }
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
    fun checksExcludedAreaGroupAndSerial() {
        expect("123-45-6789", null)
        expect("000-45-6789", ErrorKind.STRUCTURE)
        expect("666-45-6789", ErrorKind.STRUCTURE)
        expect("900-45-6789", ErrorKind.STRUCTURE)
        expect("123-00-6789", ErrorKind.STRUCTURE)
        expect("123-45-0000", ErrorKind.STRUCTURE)
    }
}
