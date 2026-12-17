package io.publicprojects.tuaisceart_eireann_health_and_care_number

/**
 * Thrown by [TuaisceartEireannHealthAndCareNumber.parse] for a value that [TuaisceartEireannHealthAndCareNumber.validate] rejects. Its [kind] names the rule
 * broken and its message is that rule's [ErrorKind.description]; neither contains any part of the
 * input, so it is safe to log.
 *
 * @property kind The rule the value broke.
 */
class IdentifierException(val kind: ErrorKind) : IllegalArgumentException(kind.description)
