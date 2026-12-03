/**
 * Validate the Lithuanian Passport Number of Lithuania (Pasas).
 *
 * <p>Eight-digit passport-document number printed on the Lithuanian passport (the same document number
 * form is also used on the national ID card).
 *
 * <p>Eight digits, for a passport or an identity card. No check digit is published.
 *
 * <p>The rules are tried in order and the first one broken is reported:
 *
 * <ul>
 *   <li>{@link ErrorKind#CHARACTERS}: a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol.</li>
 *   <li>{@link ErrorKind#LENGTH}: too few or too many characters once separators are removed.</li>
 * </ul>
 *
 * <p>Nothing is repaired: a value is never trimmed to length, padded, re-cased or guessed. A
 * value that passes is well formed; it does not prove that the identifier was issued.
 *
 * <p>This package is the Java twin of the Rust crate {@code lietuva-pasas}: same rules, same error
 * kinds, same worked examples. The contract is in {@code spec/index.md}.
 */
package io.publicprojects.lietuva_pasas;
