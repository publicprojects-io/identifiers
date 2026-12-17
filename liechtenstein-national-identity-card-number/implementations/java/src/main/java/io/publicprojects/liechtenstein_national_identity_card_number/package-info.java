/**
 * Validate the National Identity Card Number of Liechtenstein (Identitätskarten-Nummer).
 *
 * <p>Combination of 2 letters and 8 numbers, for example ID022143586. The number is regenerated on
 * each renewal of the identity card.
 *
 * <p>Two upper-case letters followed by digits: eight by the published format, nine in the published
 * example (ID022143586), so both are accepted. No check digit is published.
 *
 * <p>The rules are tried in order and the first one broken is reported:
 *
 * <ul>
 *   <li>{@link ErrorKind#CHARACTERS}: a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol.</li>
 *   <li>{@link ErrorKind#LENGTH}: too few or too many characters once separators are removed.</li>
 *   <li>{@link ErrorKind#STRUCTURE}: a rule of the scheme is broken, such as an unassigned prefix, a reserved block, a region code that does not exist, or a serial that is never issued.</li>
 * </ul>
 *
 * <p>Nothing is repaired: a value is never trimmed to length, padded, re-cased or guessed. A
 * value that passes is well formed; it does not prove that the identifier was issued.
 *
 * <p>This package is the Java twin of the Rust crate {@code liechtenstein-national-identity-card-number}: same rules, same error
 * kinds, same worked examples. The contract is in {@code spec/index.md}.
 */
package io.publicprojects.liechtenstein_national_identity_card_number;
