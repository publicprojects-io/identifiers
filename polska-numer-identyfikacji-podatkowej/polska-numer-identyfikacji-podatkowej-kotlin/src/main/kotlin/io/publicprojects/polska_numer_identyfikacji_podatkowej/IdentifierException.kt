package io.publicprojects.polska_numer_identyfikacji_podatkowej

/**
 * Thrown by [PolskaNumerIdentyfikacjiPodatkowej.parse] for a value that [PolskaNumerIdentyfikacjiPodatkowej.validate] rejects. Its [kind] names the rule
 * broken and its message is that rule's [ErrorKind.description]; neither contains any part of the
 * input, so it is safe to log.
 *
 * @property kind The rule the value broke.
 */
class IdentifierException(val kind: ErrorKind) : IllegalArgumentException(kind.description)
