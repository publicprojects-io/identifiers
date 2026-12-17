package io.publicprojects.prathet_thai_lek_prajam_tua_prachachon

/**
 * Thrown by [PrathetThaiLekPrajamTuaPrachachon.parse] for a value that [PrathetThaiLekPrajamTuaPrachachon.validate] rejects. Its [kind] names the rule
 * broken and its message is that rule's [ErrorKind.description]; neither contains any part of the
 * input, so it is safe to log.
 *
 * @property kind The rule the value broke.
 */
class IdentifierException(val kind: ErrorKind) : IllegalArgumentException(kind.description)
