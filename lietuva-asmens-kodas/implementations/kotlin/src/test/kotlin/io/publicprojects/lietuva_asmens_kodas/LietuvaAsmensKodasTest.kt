package io.publicprojects.lietuva_asmens_kodas

import io.publicprojects.lietuva_asmens_kodas.LietuvaAsmensKodas.Companion.compact
import io.publicprojects.lietuva_asmens_kodas.LietuvaAsmensKodas.Companion.isValid
import io.publicprojects.lietuva_asmens_kodas.LietuvaAsmensKodas.Companion.parse
import io.publicprojects.lietuva_asmens_kodas.LietuvaAsmensKodas.Companion.parseOrNull
import io.publicprojects.lietuva_asmens_kodas.LietuvaAsmensKodas.Companion.validate
import kotlin.test.Test
import kotlin.test.assertEquals
import kotlin.test.assertFailsWith
import kotlin.test.assertFalse
import kotlin.test.assertNotNull
import kotlin.test.assertNull
import kotlin.test.assertTrue

class LietuvaAsmensKodasTest {
    /** Every worked example in spec/index.md, with its documented result (null when valid). */
    private val worked: List<Pair<String, ErrorKind?>> = listOf(
            "33309240064" to null,
            "39001010841" to null,
            "39001010590" to null,
            "3900101000" to ErrorKind.LENGTH,
            "3900101000x" to ErrorKind.CHARACTERS,
            "03309240064" to ErrorKind.STRUCTURE,
            "33319240064" to ErrorKind.DATE,
            "13309240064" to ErrorKind.CHECKSUM,
            "\u00a73309240064" to ErrorKind.CHARACTERS,
    )

    /** Asserts the result of validate for one value; a null expected kind means valid. */
    private fun expect(value: String, expected: ErrorKind?) {
        assertEquals(expected, validate(value), value)
    }

    @Test
    fun exampleIsValidAndEveryConstructorAgrees() {
        expect("33309240064", null)
        assertTrue(isValid("33309240064"))
        val id = parse("33309240064")
        assertEquals(compact("33309240064"), id.value)
        assertEquals("33309240064", id.value)
        assertEquals(id.value, id.toString())
        assertEquals(id, parseOrNull("33309240064"))
        assertEquals(id.hashCode(), assertNotNull(parseOrNull("33309240064")).hashCode())
        assertEquals(0, id.compareTo(parse("33309240064")))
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
        val chars = "33309240064".codePoints().toArray().map { String(Character.toChars(it)) }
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
        expect("\u00a73309240064", ErrorKind.CHARACTERS)
        val thrown = assertFailsWith<IdentifierException> { parse("\u00a73309240064") }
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
        expect("03309240064", ErrorKind.STRUCTURE)
        expect("33319240064", ErrorKind.DATE)
        expect("13309240064", ErrorKind.CHECKSUM)
    }
}
