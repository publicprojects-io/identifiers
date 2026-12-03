package io.publicprojects.taiwan_guomin_shenfenzheng_tongyi_bianhao

import io.publicprojects.taiwan_guomin_shenfenzheng_tongyi_bianhao.TaiwanGuominShenfenzhengTongyiBianhao.Companion.compact
import io.publicprojects.taiwan_guomin_shenfenzheng_tongyi_bianhao.TaiwanGuominShenfenzhengTongyiBianhao.Companion.isValid
import io.publicprojects.taiwan_guomin_shenfenzheng_tongyi_bianhao.TaiwanGuominShenfenzhengTongyiBianhao.Companion.parse
import io.publicprojects.taiwan_guomin_shenfenzheng_tongyi_bianhao.TaiwanGuominShenfenzhengTongyiBianhao.Companion.parseOrNull
import io.publicprojects.taiwan_guomin_shenfenzheng_tongyi_bianhao.TaiwanGuominShenfenzhengTongyiBianhao.Companion.validate
import kotlin.test.Test
import kotlin.test.assertEquals
import kotlin.test.assertFailsWith
import kotlin.test.assertFalse
import kotlin.test.assertNotNull
import kotlin.test.assertNull
import kotlin.test.assertTrue

class TaiwanGuominShenfenzhengTongyiBianhaoTest {
    /** Every worked example in spec/index.md, with its documented result (null when valid). */
    private val worked: List<Pair<String, ErrorKind?>> = listOf(
            "A123456789" to null,
            "A12345678" to ErrorKind.LENGTH,
            "0123456789" to ErrorKind.STRUCTURE,
            "B123456789" to ErrorKind.CHECKSUM,
            "\u00a7123456789" to ErrorKind.CHARACTERS,
    )

    /** Asserts the result of validate for one value; a null expected kind means valid. */
    private fun expect(value: String, expected: ErrorKind?) {
        assertEquals(expected, validate(value), value)
    }

    @Test
    fun exampleIsValidAndEveryConstructorAgrees() {
        expect("A123456789", null)
        assertTrue(isValid("A123456789"))
        val id = parse("A123456789")
        assertEquals(compact("A123456789"), id.value)
        assertEquals("A123456789", id.value)
        assertEquals(id.value, id.toString())
        assertEquals(id, parseOrNull("A123456789"))
        assertEquals(id.hashCode(), assertNotNull(parseOrNull("A123456789")).hashCode())
        assertEquals(0, id.compareTo(parse("A123456789")))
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
        val chars = "A123456789".codePoints().toArray().map { String(Character.toChars(it)) }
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
        expect("\u00a7123456789", ErrorKind.CHARACTERS)
        val thrown = assertFailsWith<IdentifierException> { parse("\u00a7123456789") }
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
        expect("0123456789", ErrorKind.STRUCTURE)
        expect("B123456789", ErrorKind.CHECKSUM)
    }
}
