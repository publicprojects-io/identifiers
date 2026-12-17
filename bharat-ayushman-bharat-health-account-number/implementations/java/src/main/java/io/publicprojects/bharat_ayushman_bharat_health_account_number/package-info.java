/**
 * Validate the Ayushman Bharat Health Account (ABHA) Number of India (आयुष्मान भारत स्वास्थ्य खाता संख्या (ABHA Number)).
 *
 * <p>Fourteen digits, written NN-NNNN-NNNN-NNNN, issued by the National Health Authority under the
 * Ayushman Bharat Digital Mission. No check-digit algorithm is published, so only the length and
 * digits can be checked. Do not confuse it with the ABHA address, a handle such as name@abdm.
 *
 * <p>Fourteen digits, written NN-NNNN-NNNN-NNNN: the Ayushman Bharat Health Account (ABHA) number
 * issued by the National Health Authority. No check-digit algorithm is published, so only the
 * length and the digits are checked. Not the ABHA address (name@abdm).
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
 * <p>This package is the Java twin of the Rust crate {@code bharat-ayushman-bharat-health-account-number}: same rules, same error
 * kinds, same worked examples. The contract is in {@code spec/index.md}.
 */
package io.publicprojects.bharat_ayushman_bharat_health_account_number;
