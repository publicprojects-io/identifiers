package io.publicprojects.bharat_aadhaar

/**
 * Thrown by [BharatAadhaar.parse] for a value that [BharatAadhaar.validate] rejects. Its [kind] names the rule
 * broken and its message is that rule's [ErrorKind.description]; neither contains any part of the
 * input, so it is safe to log.
 *
 * @property kind The rule the value broke.
 */
class IdentifierException(val kind: ErrorKind) : IllegalArgumentException(kind.description)
