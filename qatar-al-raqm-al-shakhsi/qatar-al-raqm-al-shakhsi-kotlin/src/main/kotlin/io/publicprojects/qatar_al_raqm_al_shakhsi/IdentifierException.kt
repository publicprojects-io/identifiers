package io.publicprojects.qatar_al_raqm_al_shakhsi

/**
 * Thrown by [QatarAlRaqmAlShakhsi.parse] for a value that [QatarAlRaqmAlShakhsi.validate] rejects. Its [kind] names the rule
 * broken and its message is that rule's [ErrorKind.description]; neither contains any part of the
 * input, so it is safe to log.
 *
 * @property kind The rule the value broke.
 */
class IdentifierException(val kind: ErrorKind) : IllegalArgumentException(kind.description)
