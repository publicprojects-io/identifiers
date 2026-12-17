/**
 * Validate the ECOWAS Biometric Identity Card Number of Senegal (Numéro de la carte d'identité biométrique CEDEAO).
 *
 * <p>Seventeen digits under Decree 2016-1536: a sex digit (1 male, 2 female), a two-digit region code,
 * the date of birth as YYYYMMDD, five serial digits and a check digit whose algorithm is not
 * published.
 *
 * <p>Seventeen digits (Decree 2016-1536), the ECOWAS identity card number: a sex digit (1 male, 2
 * female), a two-digit region code, the date of birth as YYYYMMDD, five serial digits and a check
 * digit whose algorithm is not published.
 *
 * <p>The rules are tried in order and the first one broken is reported:
 *
 * <ul>
 *   <li>{@link ErrorKind#CHARACTERS}: a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol.</li>
 *   <li>{@link ErrorKind#LENGTH}: too few or too many characters once separators are removed.</li>
 *   <li>{@link ErrorKind#STRUCTURE}: a rule of the scheme is broken, such as an unassigned prefix, a reserved block, a region code that does not exist, or a serial that is never issued.</li>
 *   <li>{@link ErrorKind#DATE}: the embedded date of birth is not a real calendar date.</li>
 * </ul>
 *
 * <p>Nothing is repaired: a value is never trimmed to length, padded, re-cased or guessed. A
 * value that passes is well formed; it does not prove that the identifier was issued.
 *
 * <p>This package is the Java twin of the Rust crate {@code senegal-carte-d-identite-biometrique-cedeao}: same rules, same error
 * kinds, same worked examples. The contract is in {@code spec/index.md}.
 */
package io.publicprojects.senegal_carte_d_identite_biometrique_cedeao;
