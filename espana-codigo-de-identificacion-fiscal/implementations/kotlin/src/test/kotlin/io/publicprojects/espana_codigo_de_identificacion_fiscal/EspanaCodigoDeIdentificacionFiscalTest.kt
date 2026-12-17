package io.publicprojects.espana_codigo_de_identificacion_fiscal

import io.publicprojects.espana_codigo_de_identificacion_fiscal.EspanaCodigoDeIdentificacionFiscal.Companion.compact
import io.publicprojects.espana_codigo_de_identificacion_fiscal.EspanaCodigoDeIdentificacionFiscal.Companion.isValid
import io.publicprojects.espana_codigo_de_identificacion_fiscal.EspanaCodigoDeIdentificacionFiscal.Companion.parse
import io.publicprojects.espana_codigo_de_identificacion_fiscal.EspanaCodigoDeIdentificacionFiscal.Companion.parseOrNull
import io.publicprojects.espana_codigo_de_identificacion_fiscal.EspanaCodigoDeIdentificacionFiscal.Companion.validate
import kotlin.test.Test
import kotlin.test.assertEquals
import kotlin.test.assertFailsWith
import kotlin.test.assertFalse
import kotlin.test.assertNotNull
import kotlin.test.assertNull
import kotlin.test.assertTrue

class EspanaCodigoDeIdentificacionFiscalTest {
    /** Every worked example in spec/index.md, with its documented result (null when valid). */
    private val worked: List<Pair<String, ErrorKind?>> = listOf(
            "12345678Z" to null,
            "00000000T" to null,
            "00000022E" to null,
            "12345678A" to ErrorKind.CHECKSUM,
            "12345678U" to ErrorKind.CHECKSUM,
            "1234567Z" to ErrorKind.LENGTH,
            "12345678z" to ErrorKind.CHARACTERS,
            "X2345678Z" to ErrorKind.STRUCTURE,
            "99111222J" to null,
            "99111222M" to ErrorKind.CHECKSUM,
            "\u00a72345678Z" to ErrorKind.CHARACTERS,
    )

    /** Asserts the result of validate for one value; a null expected kind means valid. */
    private fun expect(value: String, expected: ErrorKind?) {
        assertEquals(expected, validate(value), value)
    }

    @Test
    fun exampleIsValidAndEveryConstructorAgrees() {
        expect("12345678Z", null)
        assertTrue(isValid("12345678Z"))
        val id = parse("12345678Z")
        assertEquals(compact("12345678Z"), id.value)
        assertEquals("12345678Z", id.value)
        assertEquals(id.value, id.toString())
        assertEquals(id, parseOrNull("12345678Z"))
        assertEquals(id.hashCode(), assertNotNull(parseOrNull("12345678Z")).hashCode())
        assertEquals(0, id.compareTo(parse("12345678Z")))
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
        val chars = "12345678Z".codePoints().toArray().map { String(Character.toChars(it)) }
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
        expect("\u00a72345678Z", ErrorKind.CHARACTERS)
        val thrown = assertFailsWith<IdentifierException> { parse("\u00a72345678Z") }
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
        expect("99111222J", null)
        expect("99111222M", ErrorKind.CHECKSUM)
    }
}
