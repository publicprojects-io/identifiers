package io.publicprojects.mexico_clave_unica_de_registro_de_poblacion

/**
 * Thrown by [MexicoClaveUnicaDeRegistroDePoblacion.parse] for a value that [MexicoClaveUnicaDeRegistroDePoblacion.validate] rejects. Its [kind] names the rule
 * broken and its message is that rule's [ErrorKind.description]; neither contains any part of the
 * input, so it is safe to log.
 *
 * @property kind The rule the value broke.
 */
class IdentifierException(val kind: ErrorKind) : IllegalArgumentException(kind.description)
