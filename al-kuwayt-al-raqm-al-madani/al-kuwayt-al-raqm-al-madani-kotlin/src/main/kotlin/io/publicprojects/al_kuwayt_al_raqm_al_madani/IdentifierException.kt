package io.publicprojects.al_kuwayt_al_raqm_al_madani

/**
 * Thrown by [AlKuwaytAlRaqmAlMadani.parse] for a value that [AlKuwaytAlRaqmAlMadani.validate] rejects. Its [kind] names the rule
 * broken and its message is that rule's [ErrorKind.description]; neither contains any part of the
 * input, so it is safe to log.
 *
 * @property kind The rule the value broke.
 */
class IdentifierException(val kind: ErrorKind) : IllegalArgumentException(kind.description)
