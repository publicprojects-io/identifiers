/**
 * Validate the Citizenship Card Number of Colombia (Cédula de Ciudadanía).
 *
 * <p>Six to ten digits, usually written with dots as thousands separators (1.020.304.050). Newer cards
 * carry the ten-digit Número Único de Identificación Personal (NUIP). There is no check digit.
 *
 * <p>Six to ten digits, usually written with dots as thousands separators. There is no check digit.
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
 * <p>This package is the Java twin of the Rust crate {@code colombia-cedula-de-ciudadania}: same rules, same error
 * kinds, same worked examples. The contract is in {@code spec/index.md}.
 */
package io.publicprojects.colombia_cedula_de_ciudadania;
