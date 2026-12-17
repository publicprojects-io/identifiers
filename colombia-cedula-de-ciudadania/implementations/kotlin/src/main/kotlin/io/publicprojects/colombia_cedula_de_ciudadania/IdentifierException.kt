package io.publicprojects.colombia_cedula_de_ciudadania

/**
 * Thrown by [ColombiaCedulaDeCiudadania.parse] for a value that [ColombiaCedulaDeCiudadania.validate] rejects. Its [kind] names the rule
 * broken and its message is that rule's [ErrorKind.description]; neither contains any part of the
 * input, so it is safe to log.
 *
 * @property kind The rule the value broke.
 */
class IdentifierException(val kind: ErrorKind) : IllegalArgumentException(kind.description)
