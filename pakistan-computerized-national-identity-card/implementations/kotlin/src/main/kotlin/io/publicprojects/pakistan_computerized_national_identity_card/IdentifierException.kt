package io.publicprojects.pakistan_computerized_national_identity_card

/**
 * Thrown by [PakistanComputerizedNationalIdentityCard.parse] for a value that [PakistanComputerizedNationalIdentityCard.validate] rejects. Its [kind] names the rule
 * broken and its message is that rule's [ErrorKind.description]; neither contains any part of the
 * input, so it is safe to log.
 *
 * @property kind The rule the value broke.
 */
class IdentifierException(val kind: ErrorKind) : IllegalArgumentException(kind.description)
