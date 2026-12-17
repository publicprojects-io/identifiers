/**
 * Validate the Civil ID Number of Kuwait (الرقم المدني (al-Raqm al-Madanī)).
 *
 * <p>Twelve digits issued by the Public Authority for Civil Information (PACI): a century digit (2 for
 * the 1900s, 3 for the 2000s), the date of birth as YYMMDD, a four-digit serial and a Modulus-11
 * check digit with weights 2 1 6 3 7 9 10 5 8 4 2. PACI does not publish the weights; they are the
 * ones community validators agree on. The same number is the individual tax identification number.
 *
 * <p>Twelve digits: a century digit (2 for the 1900s, 3 for the 2000s), the date of birth as YYMMDD, a
 * four-digit serial and a check digit: the first eleven digits times 2 1 6 3 7 9 10 5 8 4 2,
 * summed, modulo 11, subtracted from 11. A result of 10 or 11 is never issued. The Public Authority
 * for Civil Information does not publish the weights; they are the ones community validators agree
 * on, so a checksum failure deserves a second look.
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
 * <p>This package is the Java twin of the Rust crate {@code al-kuwayt-al-raqm-al-madani}: same rules, same error
 * kinds, same worked examples. The contract is in {@code spec/index.md}.
 */
package io.publicprojects.al_kuwayt_al_raqm_al_madani;
