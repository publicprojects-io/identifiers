package io.publicprojects.senegal_carte_d_identite_biometrique_cedeao

import io.publicprojects.senegal_carte_d_identite_biometrique_cedeao.SenegalCarteDIdentiteBiometriqueCedeao.Companion.compact
import io.publicprojects.senegal_carte_d_identite_biometrique_cedeao.SenegalCarteDIdentiteBiometriqueCedeao.Companion.isValid
import io.publicprojects.senegal_carte_d_identite_biometrique_cedeao.SenegalCarteDIdentiteBiometriqueCedeao.Companion.parse
import io.publicprojects.senegal_carte_d_identite_biometrique_cedeao.SenegalCarteDIdentiteBiometriqueCedeao.Companion.parseOrNull
import io.publicprojects.senegal_carte_d_identite_biometrique_cedeao.SenegalCarteDIdentiteBiometriqueCedeao.Companion.validate
import kotlin.test.Test
import kotlin.test.assertEquals
import kotlin.test.assertFailsWith
import kotlin.test.assertFalse
import kotlin.test.assertNotNull
import kotlin.test.assertNull
import kotlin.test.assertTrue

class SenegalCarteDIdentiteBiometriqueCedeaoTest {
    /** Every worked example in spec/index.md, with its documented result (null when valid). */
    private val worked: List<Pair<String, ErrorKind?>> = listOf(
            "1 01 19800115 12345 6" to null,
            "1011980011512345" to ErrorKind.LENGTH,
            "30119800115123456" to ErrorKind.STRUCTURE,
            "10119800230123456" to ErrorKind.DATE,
            "21420000229000011" to null,
            "\u00a7 01 19800115 12345 6" to ErrorKind.CHARACTERS,
    )

    /** Asserts the result of validate for one value; a null expected kind means valid. */
    private fun expect(value: String, expected: ErrorKind?) {
        assertEquals(expected, validate(value), value)
    }

    @Test
    fun exampleIsValidAndEveryConstructorAgrees() {
        expect("1 01 19800115 12345 6", null)
        assertTrue(isValid("1 01 19800115 12345 6"))
        val id = parse("1 01 19800115 12345 6")
        assertEquals(compact("1 01 19800115 12345 6"), id.value)
        assertEquals("10119800115123456", id.value)
        assertEquals(id.value, id.toString())
        assertEquals(id, parseOrNull("1 01 19800115 12345 6"))
        assertEquals(id.hashCode(), assertNotNull(parseOrNull("1 01 19800115 12345 6")).hashCode())
        assertEquals(0, id.compareTo(parse("1 01 19800115 12345 6")))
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
        val chars = "1 01 19800115 12345 6".codePoints().toArray().map { String(Character.toChars(it)) }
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
        expect("\u00a7 01 19800115 12345 6", ErrorKind.CHARACTERS)
        val thrown = assertFailsWith<IdentifierException> { parse("\u00a7 01 19800115 12345 6") }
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
        expect("1011980011512345", ErrorKind.LENGTH)
        expect("30119800115123456", ErrorKind.STRUCTURE)
        expect("10119800230123456", ErrorKind.DATE)
        expect("21420000229000011", null)
    }
}
