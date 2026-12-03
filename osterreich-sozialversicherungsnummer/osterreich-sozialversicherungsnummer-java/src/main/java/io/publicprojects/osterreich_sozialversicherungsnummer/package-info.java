/**
 * Validate the Social Insurance Number (SVNR) of Austria (Sozialversicherungsnummer (SVNR)).
 *
 * <p>Ten digits, displayed as NNNN DDMMYY. The first three digits are a serial number (the first not
 * zero) followed by a Modulus-11 check digit as the fourth digit; the remaining six digits encode
 * date of birth (DDMMYY). If the Modulus-11 remainder is 10, the serial number is incremented by
 * one and the check digit recalculated.
 *
 * <p>Ten digits: a three-digit serial (the first not zero), a check digit, and the date of birth
 * DDMMYY. The check is the sum of the other nine digits times 3 7 9 5 8 4 2 1 6 modulo 11; a
 * remainder of 10 is never issued.
 *
 * <p>The rules are tried in order and the first one broken is reported:
 *
 * <ul>
 *   <li>{@link ErrorKind#CHARACTERS}: a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol.</li>
 *   <li>{@link ErrorKind#LENGTH}: too few or too many characters once separators are removed.</li>
 *   <li>{@link ErrorKind#STRUCTURE}: a rule of the scheme is broken, such as an unassigned prefix, a reserved block, a region code that does not exist, or a serial that is never issued.</li>
 *   <li>{@link ErrorKind#DATE}: the embedded date of birth is not a real calendar date.</li>
 *   <li>{@link ErrorKind#CHECKSUM}: the check digit or check letter does not match the rest of the number, which usually means a typing mistake.</li>
 * </ul>
 *
 * <p>Nothing is repaired: a value is never trimmed to length, padded, re-cased or guessed. A
 * value that passes is well formed; it does not prove that the identifier was issued.
 *
 * <p>This package is the Java twin of the Rust crate {@code osterreich-sozialversicherungsnummer}: same rules, same error
 * kinds, same worked examples. The contract is in {@code spec/index.md}.
 */
package io.publicprojects.osterreich_sozialversicherungsnummer;
