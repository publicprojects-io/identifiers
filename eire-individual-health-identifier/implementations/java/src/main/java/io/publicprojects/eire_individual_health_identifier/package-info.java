/**
 * Validate the Individual Health Identifier (IHI) of Eire (Individual Health Identifier (IHI)).
 *
 * <p>Ten-digit lifelong identifier created under the 2014 Health Identifiers Act and operated by the
 * Health Service Executive (HSE) to uniquely identify every person using a health or social care
 * service in Eire.
 *
 * <p>Ten digits. The Health Service Executive does not publish a check algorithm.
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
 * <p>This package is the Java twin of the Rust crate {@code eire-individual-health-identifier}: same rules, same error
 * kinds, same worked examples. The contract is in {@code spec/index.md}.
 */
package io.publicprojects.eire_individual_health_identifier;
