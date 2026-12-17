/**
 * Validate the Taxpayer Identification Number (VOEN) of Azerbaijan (Vergi ödəyicisinin eyniləşdirmə nömrəsi (VÖEN)).
 *
 * <p>Ten digits issued by the State Tax Service: two digits for the territorial unit, a six-digit
 * serial, a check digit whose algorithm is not published, and a last digit that is 1 for a legal
 * person and 2 for a natural person. Individuals who are not registered taxpayers use their FIN
 * instead.
 *
 * <p>Ten digits, the taxpayer identification number (VOEN): two digits for the territorial unit, a
 * six-digit serial, a check digit whose algorithm is not published, and a last digit that is 1 for
 * a legal person and 2 for a natural person.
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
 * <p>This package is the Java twin of the Rust crate {@code azerbaycan-vergi-odeyicisinin-eynilesdirme-nomresi}: same rules, same error
 * kinds, same worked examples. The contract is in {@code spec/index.md}.
 */
package io.publicprojects.azerbaycan_vergi_odeyicisinin_eynilesdirme_nomresi;
