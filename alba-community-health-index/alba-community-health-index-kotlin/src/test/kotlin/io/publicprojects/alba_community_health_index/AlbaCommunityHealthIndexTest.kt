package io.publicprojects.alba_community_health_index

import io.publicprojects.alba_community_health_index.AlbaCommunityHealthIndex.Companion.compact
import io.publicprojects.alba_community_health_index.AlbaCommunityHealthIndex.Companion.isValid
import io.publicprojects.alba_community_health_index.AlbaCommunityHealthIndex.Companion.parse
import io.publicprojects.alba_community_health_index.AlbaCommunityHealthIndex.Companion.parseOrNull
import io.publicprojects.alba_community_health_index.AlbaCommunityHealthIndex.Companion.validate
import kotlin.test.Test
import kotlin.test.assertEquals
import kotlin.test.assertFailsWith
import kotlin.test.assertFalse
import kotlin.test.assertNotNull
import kotlin.test.assertNull
import kotlin.test.assertTrue

class AlbaCommunityHealthIndexTest {
    /** Every worked example in spec/index.md, with its documented result (null when valid). */
    private val worked: List<Pair<String, ErrorKind?>> = listOf(
            "010180 1238" to null,
            "0101801239" to ErrorKind.CHECKSUM,
            "3201801238" to ErrorKind.DATE,
            "010101001" to ErrorKind.LENGTH,
            "\u00a710180 1238" to ErrorKind.CHARACTERS,
    )

    /** Asserts the result of validate for one value; a null expected kind means valid. */
    private fun expect(value: String, expected: ErrorKind?) {
        assertEquals(expected, validate(value), value)
    }

    @Test
    fun exampleIsValidAndEveryConstructorAgrees() {
        expect("010180 1238", null)
        assertTrue(isValid("010180 1238"))
        val id = parse("010180 1238")
        assertEquals(compact("010180 1238"), id.value)
        assertEquals("0101801238", id.value)
        assertEquals(id.value, id.toString())
        assertEquals(id, parseOrNull("010180 1238"))
        assertEquals(id.hashCode(), assertNotNull(parseOrNull("010180 1238")).hashCode())
        assertEquals(0, id.compareTo(parse("010180 1238")))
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
        val chars = "010180 1238".codePoints().toArray().map { String(Character.toChars(it)) }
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
        expect("\u00a710180 1238", ErrorKind.CHARACTERS)
        val thrown = assertFailsWith<IdentifierException> { parse("\u00a710180 1238") }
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
    fun rejectsWrongCheckAndBadDate() {
        // The example with its check digit changed from 8 to 9 fails the Modulus-11 check.
        expect("0101801239", ErrorKind.CHECKSUM)
        // Day 32 does not exist in any month, so the date rule fires before the checksum.
        expect("3201801238", ErrorKind.DATE)
        // Nine digits is one short of the required ten.
        expect("010101001", ErrorKind.LENGTH)
    }
}
