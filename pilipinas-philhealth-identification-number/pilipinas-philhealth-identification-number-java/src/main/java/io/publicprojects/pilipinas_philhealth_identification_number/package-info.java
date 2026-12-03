/**
 * Validate the PhilHealth Identification Number (PIN) of Philippines (PhilHealth Identification Number (PIN)).
 *
 * <p>Twelve-digit number assigned by the Philippine Health Insurance Corporation (PhilHealth) to every
 * enrolled member, commonly displayed grouped as NN-NNNNNNNNN-N. No published check-digit
 * algorithm; correctness is confirmed against PhilHealth's own membership records.
 *
 * <p>Twelve digits. PhilHealth publishes no check-digit algorithm; a number is confirmed only against
 * its membership records.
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
 * <p>This package is the Java twin of the Rust crate {@code pilipinas-philhealth-identification-number}: same rules, same error
 * kinds, same worked examples. The contract is in {@code spec/index.md}.
 */
package io.publicprojects.pilipinas_philhealth_identification_number;
