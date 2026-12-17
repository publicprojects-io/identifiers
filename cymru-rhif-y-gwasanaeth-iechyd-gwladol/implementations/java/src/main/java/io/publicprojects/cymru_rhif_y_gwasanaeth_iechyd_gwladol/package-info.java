/**
 * Validate the National Health Service (NHS) Number of Wales (Rhif y Gwasanaeth Iechyd Gwladol (Rhif GIG)).
 *
 * <p>Ten-digit identifier in 3-3-4 format with a Modulus-11 check digit, shared with England and the
 * Isle of Man and issued at birth or on first registration with a GP.
 *
 * <p>Ten digits, the tenth a Modulus-11 check digit over the first nine with weights 10 down to 2. A
 * remainder that would give check digit 10 is never issued, so it is invalid.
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
 * <p>This package is the Java twin of the Rust crate {@code cymru-rhif-y-gwasanaeth-iechyd-gwladol}: same rules, same error
 * kinds, same worked examples. The contract is in {@code spec/index.md}.
 */
package io.publicprojects.cymru_rhif_y_gwasanaeth_iechyd_gwladol;
