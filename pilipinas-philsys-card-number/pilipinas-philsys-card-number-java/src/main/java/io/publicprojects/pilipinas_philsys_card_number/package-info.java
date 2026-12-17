/**
 * Validate the PhilSys Card Number (PCN) of Philippines (PhilSys Card Number (PCN)).
 *
 * <p>Sixteen digits, written NNNN-NNNN-NNNN-NNNN, issued by the Philippine Statistics Authority: the
 * public token of the confidential PhilSys Number (PSN). It encodes nothing about the holder and no
 * check digit is published. Republic Act 11055 forbids collecting the twelve-digit PSN; use the
 * PCN.
 *
 * <p>Sixteen digits, written NNNN-NNNN-NNNN-NNNN: the PhilSys Card Number (PCN) printed on the front
 * of the PhilID, the public token of the confidential twelve-digit PhilSys Number (PSN). It encodes
 * nothing about the holder and no check digit is published. Do not collect the PSN.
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
 * <p>This package is the Java twin of the Rust crate {@code pilipinas-philsys-card-number}: same rules, same error
 * kinds, same worked examples. The contract is in {@code spec/index.md}.
 */
package io.publicprojects.pilipinas_philsys_card_number;
