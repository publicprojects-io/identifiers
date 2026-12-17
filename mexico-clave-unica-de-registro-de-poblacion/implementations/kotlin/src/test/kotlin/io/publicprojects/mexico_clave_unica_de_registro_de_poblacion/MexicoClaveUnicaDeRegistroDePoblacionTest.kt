package io.publicprojects.mexico_clave_unica_de_registro_de_poblacion

import io.publicprojects.mexico_clave_unica_de_registro_de_poblacion.MexicoClaveUnicaDeRegistroDePoblacion.Companion.compact
import io.publicprojects.mexico_clave_unica_de_registro_de_poblacion.MexicoClaveUnicaDeRegistroDePoblacion.Companion.isValid
import io.publicprojects.mexico_clave_unica_de_registro_de_poblacion.MexicoClaveUnicaDeRegistroDePoblacion.Companion.parse
import io.publicprojects.mexico_clave_unica_de_registro_de_poblacion.MexicoClaveUnicaDeRegistroDePoblacion.Companion.parseOrNull
import io.publicprojects.mexico_clave_unica_de_registro_de_poblacion.MexicoClaveUnicaDeRegistroDePoblacion.Companion.validate
import kotlin.test.Test
import kotlin.test.assertEquals
import kotlin.test.assertFailsWith
import kotlin.test.assertFalse
import kotlin.test.assertNotNull
import kotlin.test.assertNull
import kotlin.test.assertTrue

class MexicoClaveUnicaDeRegistroDePoblacionTest {
    /** Every worked example in spec/index.md, with its documented result (null when valid). */
    private val worked: List<Pair<String, ErrorKind?>> = listOf(
            "GODE561231HDFRRN00" to null,
            "HEGG560427MVZRRL04" to null,
            "GODE561231HDFRRN0" to ErrorKind.LENGTH,
            "0ODE561231HDFRRN00" to ErrorKind.STRUCTURE,
            "GODE560231HDFRRN00" to ErrorKind.DATE,
            "AODE561231HDFRRN00" to ErrorKind.CHECKSUM,
            "GODE560229XDFRRN04" to null,
            "GODE561231\u00d1DFRRN00" to ErrorKind.STRUCTURE,
            "GODE561231ZDFRRN00" to ErrorKind.STRUCTURE,
            "\u00a7ODE561231HDFRRN00" to ErrorKind.CHARACTERS,
    )

    /** Asserts the result of validate for one value; a null expected kind means valid. */
    private fun expect(value: String, expected: ErrorKind?) {
        assertEquals(expected, validate(value), value)
    }

    @Test
    fun exampleIsValidAndEveryConstructorAgrees() {
        expect("GODE561231HDFRRN00", null)
        assertTrue(isValid("GODE561231HDFRRN00"))
        val id = parse("GODE561231HDFRRN00")
        assertEquals(compact("GODE561231HDFRRN00"), id.value)
        assertEquals("GODE561231HDFRRN00", id.value)
        assertEquals(id.value, id.toString())
        assertEquals(id, parseOrNull("GODE561231HDFRRN00"))
        assertEquals(id.hashCode(), assertNotNull(parseOrNull("GODE561231HDFRRN00")).hashCode())
        assertEquals(0, id.compareTo(parse("GODE561231HDFRRN00")))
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
        val chars = "GODE561231HDFRRN00".codePoints().toArray().map { String(Character.toChars(it)) }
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
        expect("\u00a7ODE561231HDFRRN00", ErrorKind.CHARACTERS)
        val thrown = assertFailsWith<IdentifierException> { parse("\u00a7ODE561231HDFRRN00") }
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
        expect("GODE561231HDFRRN0", ErrorKind.LENGTH)
        expect("0ODE561231HDFRRN00", ErrorKind.STRUCTURE)
        expect("GODE560231HDFRRN00", ErrorKind.DATE)
        expect("AODE561231HDFRRN00", ErrorKind.CHECKSUM)
    }

    @Test
    fun checksSexLetterAndEnye() {
        expect("GODE560229XDFRRN04", null)
        expect("GODE561231\u00d1DFRRN00", ErrorKind.STRUCTURE)
        expect("GODE561231ZDFRRN00", ErrorKind.STRUCTURE)
    }
}
