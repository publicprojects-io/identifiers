/**
 * Validate the Dematerialised Securities System (DSS) Investor Share Code of Greece (Σύστημα Άυλων Τίτλων (ΣΑΤ)).
 *
 * <p>Ten-digit investor identifier linked to personal details (name, identity-card number, passport
 * number, tax registration number); the investor share is the account record held in the DSS
 * operated by the Hellenic Central Securities Depository (ATHEXCSD).
 *
 * <p>Ten digits. No check digit is published.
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
 * <p>This package is the Java twin of the Rust crate {@code ellada-dematerialised-securities-system}: same rules, same error
 * kinds, same worked examples. The contract is in {@code spec/index.md}.
 */
package io.publicprojects.ellada_dematerialised_securities_system;
