/**
 * Validate the National Identity Document (DNI) of Peru (Documento Nacional de Identidad (DNI)).
 *
 * <p>Eight digits, the Código Único de Identificación (CUI), often followed by a hyphen and a check
 * character (10117410-2). The check character is a digit or a letter: multiply the eight digits by
 * the weights 3, 2, 7, 6, 5, 4, 3, 2, sum them and take the remainder modulo 11, r; the digit is
 * "65432110987"[r] and the letter "KJIHGFEDCBA"[r], and either is accepted.
 *
 * <p>Eight digits, optionally followed by a check character. With weights 3 2 7 6 5 4 3 2 and r the
 * sum modulo 11, the check is the digit at position r of `65432110987` or the letter at position r
 * of `KJIHGFEDCBA`; either is accepted.
 *
 * <p>The rules are tried in order and the first one broken is reported:
 *
 * <ul>
 *   <li>{@link ErrorKind#CHARACTERS}: a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol.</li>
 *   <li>{@link ErrorKind#LENGTH}: too few or too many characters once separators are removed.</li>
 *   <li>{@link ErrorKind#CHECKSUM}: the check digit or check letter does not match the rest of the number, which usually means a typing mistake.</li>
 * </ul>
 *
 * <p>Nothing is repaired: a value is never trimmed to length, padded, re-cased or guessed. A
 * value that passes is well formed; it does not prove that the identifier was issued.
 *
 * <p>This package is the Java twin of the Rust crate {@code peru-documento-nacional-de-identidad}: same rules, same error
 * kinds, same worked examples. The contract is in {@code spec/index.md}.
 */
package io.publicprojects.peru_documento_nacional_de_identidad;
