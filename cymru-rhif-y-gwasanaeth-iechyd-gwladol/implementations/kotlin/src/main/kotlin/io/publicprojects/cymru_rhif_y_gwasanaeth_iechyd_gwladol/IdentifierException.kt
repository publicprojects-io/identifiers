package io.publicprojects.cymru_rhif_y_gwasanaeth_iechyd_gwladol

/**
 * Thrown by [CymruRhifYGwasanaethIechydGwladol.parse] for a value that [CymruRhifYGwasanaethIechydGwladol.validate] rejects. Its [kind] names the rule
 * broken and its message is that rule's [ErrorKind.description]; neither contains any part of the
 * input, so it is safe to log.
 *
 * @property kind The rule the value broke.
 */
class IdentifierException(val kind: ErrorKind) : IllegalArgumentException(kind.description)
