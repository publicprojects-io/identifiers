/**
 * Validate the Individual Health Card (TSI) of Spain (Tarjeta Sanitaria Individual (TSI)).
 *
 * <p>Individual health card issued by the autonomous regional health administrations and INGESA,
 * linked to the unique CIP-SNS code (Código de Identificación Personal del Sistema Nacional de
 * Salud) and valid throughout Spain's National Health System.
 *
 * <p>Upper-case letters and digits. Each regional health service issues its own layout (the national
 * CIP-SNS code is sixteen characters; regional codes are shorter), and no common check is
 * published, so only the characters and a length of 8 to 16 are checked.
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
 * <p>This package is the Java twin of the Rust crate {@code espana-tarjeta-sanitaria-individual}: same rules, same error
 * kinds, same worked examples. The contract is in {@code spec/index.md}.
 */
package io.publicprojects.espana_tarjeta_sanitaria_individual;
