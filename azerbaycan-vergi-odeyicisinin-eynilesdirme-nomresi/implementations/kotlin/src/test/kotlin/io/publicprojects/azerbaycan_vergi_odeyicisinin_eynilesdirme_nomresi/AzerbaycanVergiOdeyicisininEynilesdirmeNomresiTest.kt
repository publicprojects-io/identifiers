package io.publicprojects.azerbaycan_vergi_odeyicisinin_eynilesdirme_nomresi

import io.publicprojects.azerbaycan_vergi_odeyicisinin_eynilesdirme_nomresi.AzerbaycanVergiOdeyicisininEynilesdirmeNomresi.Companion.compact
import io.publicprojects.azerbaycan_vergi_odeyicisinin_eynilesdirme_nomresi.AzerbaycanVergiOdeyicisininEynilesdirmeNomresi.Companion.isValid
import io.publicprojects.azerbaycan_vergi_odeyicisinin_eynilesdirme_nomresi.AzerbaycanVergiOdeyicisininEynilesdirmeNomresi.Companion.parse
import io.publicprojects.azerbaycan_vergi_odeyicisinin_eynilesdirme_nomresi.AzerbaycanVergiOdeyicisininEynilesdirmeNomresi.Companion.parseOrNull
import io.publicprojects.azerbaycan_vergi_odeyicisinin_eynilesdirme_nomresi.AzerbaycanVergiOdeyicisininEynilesdirmeNomresi.Companion.validate
import kotlin.test.Test
import kotlin.test.assertEquals
import kotlin.test.assertFailsWith
import kotlin.test.assertFalse
import kotlin.test.assertNotNull
import kotlin.test.assertNull
import kotlin.test.assertTrue

class AzerbaycanVergiOdeyicisininEynilesdirmeNomresiTest {
    /** Every worked example in spec/index.md, with its documented result (null when valid). */
    private val worked: List<Pair<String, ErrorKind?>> = listOf(
            "1400057421" to null,
            "140005742" to ErrorKind.LENGTH,
            "1400057423" to ErrorKind.STRUCTURE,
            "1525855852" to null,
            "\u00a7400057421" to ErrorKind.CHARACTERS,
    )

    /** Asserts the result of validate for one value; a null expected kind means valid. */
    private fun expect(value: String, expected: ErrorKind?) {
        assertEquals(expected, validate(value), value)
    }

    @Test
    fun exampleIsValidAndEveryConstructorAgrees() {
        expect("1400057421", null)
        assertTrue(isValid("1400057421"))
        val id = parse("1400057421")
        assertEquals(compact("1400057421"), id.value)
        assertEquals("1400057421", id.value)
        assertEquals(id.value, id.toString())
        assertEquals(id, parseOrNull("1400057421"))
        assertEquals(id.hashCode(), assertNotNull(parseOrNull("1400057421")).hashCode())
        assertEquals(0, id.compareTo(parse("1400057421")))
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
        val chars = "1400057421".codePoints().toArray().map { String(Character.toChars(it)) }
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
        expect("\u00a7400057421", ErrorKind.CHARACTERS)
        val thrown = assertFailsWith<IdentifierException> { parse("\u00a7400057421") }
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
        expect("140005742", ErrorKind.LENGTH)
        expect("1400057423", ErrorKind.STRUCTURE)
        expect("1525855852", null)
    }
}
