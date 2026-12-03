package io.publicprojects.england_national_health_service_number

/**
 * Thrown by [EnglandNationalHealthServiceNumber.parse] for a value that [EnglandNationalHealthServiceNumber.validate] rejects. Its [kind] names the rule
 * broken and its message is that rule's [ErrorKind.description]; neither contains any part of the
 * input, so it is safe to log.
 *
 * @property kind The rule the value broke.
 */
class IdentifierException(val kind: ErrorKind) : IllegalArgumentException(kind.description)
