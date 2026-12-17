package io.publicprojects.espana_tarjeta_sanitaria_individual

/**
 * Thrown by [EspanaTarjetaSanitariaIndividual.parse] for a value that [EspanaTarjetaSanitariaIndividual.validate] rejects. Its [kind] names the rule
 * broken and its message is that rule's [ErrorKind.description]; neither contains any part of the
 * input, so it is safe to log.
 *
 * @property kind The rule the value broke.
 */
class IdentifierException(val kind: ErrorKind) : IllegalArgumentException(kind.description)
