package io.publicprojects.luxembourg_matricule

import io.publicprojects.luxembourg_matricule.LuxembourgMatricule.Companion.compact
import io.publicprojects.luxembourg_matricule.LuxembourgMatricule.Companion.isValid
import io.publicprojects.luxembourg_matricule.LuxembourgMatricule.Companion.parse
import io.publicprojects.luxembourg_matricule.LuxembourgMatricule.Companion.parseOrNull
import io.publicprojects.luxembourg_matricule.LuxembourgMatricule.Companion.validate
import kotlin.test.Test
import kotlin.test.assertEquals
import kotlin.test.assertFailsWith
import kotlin.test.assertFalse
import kotlin.test.assertNotNull
import kotlin.test.assertNull
import kotlin.test.assertTrue

class LuxembourgMatriculeTest {
    /** Every worked example in spec/index.md, with its documented result (null when valid). */
    private val worked: List<Pair<String, ErrorKind?>> = listOf(
            "1893 1201 05732" to null,
            "1893120105742" to ErrorKind.CHECKSUM,
            "1893120105733" to ErrorKind.CHECKSUM,
            "1893130105732" to ErrorKind.DATE,
            "189312010573" to ErrorKind.LENGTH,
            "\u00a7893 1201 05732" to ErrorKind.CHARACTERS,
    )

    /** Asserts the result of validate for one value; a null expected kind means valid. */
    private fun expect(value: String, expected: ErrorKind?) {
        assertEquals(expected, validate(value), value)
    }

    @Test
    fun exampleIsValidAndEveryConstructorAgrees() {
        expect("1893 1201 05732", null)
        assertTrue(isValid("1893 1201 05732"))
        val id = parse("1893 1201 05732")
        assertEquals(compact("1893 1201 05732"), id.value)
        assertEquals("1893120105732", id.value)
        assertEquals(id.value, id.toString())
        assertEquals(id, parseOrNull("1893 1201 05732"))
        assertEquals(id.hashCode(), assertNotNull(parseOrNull("1893 1201 05732")).hashCode())
        assertEquals(0, id.compareTo(parse("1893 1201 05732")))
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
        val chars = "1893 1201 05732".codePoints().toArray().map { String(Character.toChars(it)) }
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
        expect("\u00a7893 1201 05732", ErrorKind.CHARACTERS)
        val thrown = assertFailsWith<IdentifierException> { parse("\u00a7893 1201 05732") }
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
    fun rejectsEachCheckDigit() {
        // The example with its Luhn digit (position 12) changed from 3 to 4.
        expect("1893120105742", ErrorKind.CHECKSUM)
        // The example with its Verhoeff digit (position 13) changed from 2 to 3.
        expect("1893120105733", ErrorKind.CHECKSUM)
        // Month 13 does not exist, so the date rule fires before either check digit.
        expect("1893130105732", ErrorKind.DATE)
    }

    @Test
    fun coversWorkedCases() {
        expect("189312010573", ErrorKind.LENGTH)
    }
}
