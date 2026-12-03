/**
 * Validate the National Registration Identity Card Number (NRIC) / Foreign Identification Number (FIN) of Singapore (National Registration Identity Card Number (NRIC) / Foreign Identification Number (FIN)).
 *
 * <p>One letter (S or T for citizens/permanent residents born before/after 2000; F or G for long-term
 * foreign residents; M for newer FIN series), seven digits, and a trailing check letter. The check
 * letter is computed by multiplying the seven digits by fixed weights (2,7,6,5,4,3,2), summing the
 * products (adding 4 for a G/T prefix or 3 for an M prefix), taking the sum Modulus 11, and mapping
 * (10 - remainder) through a lookup table to a letter.
 *
 * <p>A prefix letter (S or T for citizens and permanent residents, F or G for foreigners), seven
 * digits and a check letter: the weights 2 7 6 5 4 3 2 (plus 4 for T and G) modulo 11, looked up in
 * JZIHGFEDCBA (S, T) or XWUTRQPNMLK (F, G).
 *
 * <p>The rules are tried in order and the first one broken is reported:
 *
 * <ul>
 *   <li>{@link ErrorKind#CHARACTERS}: a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol.</li>
 *   <li>{@link ErrorKind#LENGTH}: too few or too many characters once separators are removed.</li>
 *   <li>{@link ErrorKind#STRUCTURE}: a rule of the scheme is broken, such as an unassigned prefix, a reserved block, a region code that does not exist, or a serial that is never issued.</li>
 *   <li>{@link ErrorKind#CHECKSUM}: the check digit or check letter does not match the rest of the number, which usually means a typing mistake.</li>
 * </ul>
 *
 * <p>Nothing is repaired: a value is never trimmed to length, padded, re-cased or guessed. A
 * value that passes is well formed; it does not prove that the identifier was issued.
 *
 * <p>This package is the Java twin of the Rust crate {@code singapore-national-registration-identity-card}: same rules, same error
 * kinds, same worked examples. The contract is in {@code spec/index.md}.
 */
package io.publicprojects.singapore_national_registration_identity_card;
