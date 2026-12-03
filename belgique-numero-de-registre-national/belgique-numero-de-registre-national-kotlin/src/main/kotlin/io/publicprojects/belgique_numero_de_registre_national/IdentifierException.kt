package io.publicprojects.belgique_numero_de_registre_national

/**
 * Thrown by [BelgiqueNumeroDeRegistreNational.parse] for a value that [BelgiqueNumeroDeRegistreNational.validate] rejects. Its [kind] names the rule
 * broken and its message is that rule's [ErrorKind.description]; neither contains any part of the
 * input, so it is safe to log.
 *
 * @property kind The rule the value broke.
 */
class IdentifierException(val kind: ErrorKind) : IllegalArgumentException(kind.description)
