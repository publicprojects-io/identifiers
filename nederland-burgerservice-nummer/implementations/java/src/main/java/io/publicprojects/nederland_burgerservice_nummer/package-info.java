/**
 * Validate the Citizen Service Number (BSN) of Netherlands (Burgerservicenummer (BSN)).
 *
 * <p>Nine-digit citizen service number issued through the Personal Records Database (Basisregistratie
 * Personen, BRP); introduced in 2007, validated with a variant of the eleven-test (Luhn-style)
 * algorithm, and required for all dealings with the Dutch government.
 *
 * <p>Nine digits satisfying the 11-proof (weights 9 to 2 and then -1), and not all zeros.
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
 * <p>This package is the Java twin of the Rust crate {@code nederland-burgerservice-nummer}: same rules, same error
 * kinds, same worked examples. The contract is in {@code spec/index.md}.
 */
package io.publicprojects.nederland_burgerservice_nummer;
