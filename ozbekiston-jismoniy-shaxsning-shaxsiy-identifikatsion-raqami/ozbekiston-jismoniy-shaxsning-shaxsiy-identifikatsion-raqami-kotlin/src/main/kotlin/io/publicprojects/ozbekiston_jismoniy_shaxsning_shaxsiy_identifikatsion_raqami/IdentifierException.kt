package io.publicprojects.ozbekiston_jismoniy_shaxsning_shaxsiy_identifikatsion_raqami

/**
 * Thrown by [OzbekistonJismoniyShaxsningShaxsiyIdentifikatsionRaqami.parse] for a value that [OzbekistonJismoniyShaxsningShaxsiyIdentifikatsionRaqami.validate] rejects. Its [kind] names the rule
 * broken and its message is that rule's [ErrorKind.description]; neither contains any part of the
 * input, so it is safe to log.
 *
 * @property kind The rule the value broke.
 */
class IdentifierException(val kind: ErrorKind) : IllegalArgumentException(kind.description)
