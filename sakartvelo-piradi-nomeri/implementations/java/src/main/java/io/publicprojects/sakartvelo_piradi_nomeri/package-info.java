/**
 * Validate the Personal Number of Georgia (პირადი ნომერი (Piradi nomeri)).
 *
 * <p>Eleven digits assigned by the Public Service Development Agency: an administrative-unit code, a
 * check digit, a territorial-office code and a six-digit serial. It encodes no date of birth or
 * sex, and the check-digit formula is not published, so only the length and digits can be checked.
 * The same number is a citizen's tax identification number.
 *
 * <p>Eleven digits, the personal number: an administrative-unit code, a check digit, a
 * territorial-office code and a six-digit serial. It encodes no date of birth or sex, and the
 * check-digit formula is not published, so only the length and the digits are checked.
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
 * <p>This package is the Java twin of the Rust crate {@code sakartvelo-piradi-nomeri}: same rules, same error
 * kinds, same worked examples. The contract is in {@code spec/index.md}.
 */
package io.publicprojects.sakartvelo_piradi_nomeri;
