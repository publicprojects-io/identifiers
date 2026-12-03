# frozen_string_literal: true

require_relative "france_numero_d_identification_au_repertoire/version"

# The Public Projects family of national-identifier validators. Each gem of the family defines
# one module inside this namespace, so any number of them can be loaded together.
module PublicProjects
  # Validate the French Social Security Number (NIR) of France (Numéro d'Identification au
  # Répertoire (NIR)).
  #
  # Thirteen-digit "meaningful" code plus a two-digit check key, managed by INSEE in the Répertoire
  # National d'Identification des Personnes Physiques (RNIPP). It encodes sex (1 male, 2 female),
  # year and month of birth, INSEE département and commune of birth, and a serial number; commonly
  # called the French social security number.
  #
  # Fifteen characters: a thirteen-character body (sex, birth year and month, department, commune,
  # order; Corsica's department is 2A or 2B) and a two-digit key equal to 97 minus the body modulo
  # 97, with 2A read as 19 and 2B as 18.
  #
  # The rules are tried in order and the first one broken is reported:
  #
  # - +:characters+: a character outside the identifier's alphabet, such as a letter where only
  #   digits belong, a lower-case letter, or a symbol.
  # - +:length+: too few or too many characters once separators are removed.
  # - +:structure+: a rule of the scheme is broken, such as an unassigned prefix, a reserved
  #   block, a region code that does not exist, or a serial that is never issued.
  # - +:checksum+: the check digit or check letter does not match the rest of the number, which
  #   usually means a typing mistake.
  #
  # Nothing is repaired: a value is never trimmed to length, padded, re-cased or guessed. A value
  # that passes is well formed; it does not prove that the identifier was issued.
  #
  # Input is read as UTF-8. A String in another encoding is converted first, and bytes that are
  # not valid in their encoding never raise: they are read as U+FFFD, which no scheme accepts.
  #
  # @example
  #   require "publicprojects/france_numero_d_identification_au_repertoire"
  #
  #   PublicProjects::FranceNumeroDIdentificationAuRepertoire.validate("2 55 08 14 168 025 38") # => nil
  #   number = PublicProjects::FranceNumeroDIdentificationAuRepertoire::Identifier.parse("2 55 08 14 168 025 38")
  #   number.value # => "255081416802538"
  #
  # This gem is the Ruby twin of the Rust crate france-numero-d-identification-au-repertoire: same
  # rules, same error kinds, same worked examples. The contract is in spec/index.md.
  module FranceNumeroDIdentificationAuRepertoire
    # The error kinds, in the order of the Rust crate's +Error+ variants. They are the same in
    # every gem of this family; a kind carries no part of the rejected input, so it is safe to
    # log.
    #
    # - +:characters+: Characters that cannot appear in this identifier. For this identifier: a
    #   character outside the identifier's alphabet, such as a letter where only digits belong, a
    #   lower-case letter, or a symbol.
    # - +:length+: The wrong number of characters. For this identifier: too few or too many
    #   characters once separators are removed.
    # - +:checksum+: The check digit or check letter does not match. For this identifier: the
    #   check digit or check letter does not match the rest of the number, which usually means a
    #   typing mistake.
    # - +:date+: An embedded date of birth that is not a real calendar date. Never reported by
    #   this identifier; it exists so that every identifier package has the same error kinds.
    # - +:structure+: Another structural rule of the scheme (an unassigned prefix, a reserved
    #   block, an impossible serial). For this identifier: a rule of the scheme is broken, such as
    #   an unassigned prefix, a reserved block, a region code that does not exist, or a serial that
    #   is never issued.
    KINDS = %i[characters length checksum date structure].freeze

    # A short lower-case description of each error kind, the same text as the Rust crate's
    # +Display+. It never contains any part of the input.
    DESCRIPTIONS = {
      characters: "characters that cannot appear in this identifier",
      length: "the wrong number of characters",
      checksum: "the check digit or check letter does not match",
      date: "an embedded date that is not a real calendar date",
      structure: "a structural rule of the scheme is broken"
    }.freeze
    private_constant :DESCRIPTIONS

    # Raised by Identifier.parse for a value that FranceNumeroDIdentificationAuRepertoire.validate
    # rejects.
    #
    # Its {#kind} names the rule broken and its message is that kind's description (see
    # {FranceNumeroDIdentificationAuRepertoire.describe}); neither contains any part of the input,
    # so it is safe to log.
    class Error < ArgumentError
      # @return [Symbol] the rule the value broke, one of {KINDS}.
      attr_reader :kind

      # @param kind [Symbol] one of {KINDS}.
      # @raise [ArgumentError] if +kind+ is not one of {KINDS}.
      def initialize(kind)
        @kind = kind
        super(FranceNumeroDIdentificationAuRepertoire.describe(kind))
      end
    end

    # A French Social Security Number (NIR) (France) that has passed
    # FranceNumeroDIdentificationAuRepertoire.validate, held in its compact form.
    #
    # Fifteen characters: a thirteen-character body (sex, birth year and month, department, commune,
    # order; Corsica's department is 2A or 2B) and a two-digit key equal to 97 minus the body modulo
    # 97, with 2A read as 19 and 2B as 18.
    #
    # Constructing one validates first (+new+ and {.parse} raise {Error}; {.try_parse} returns
    # nil), so holding one proves the value is well formed. Instances are frozen. Equality,
    # hashing and ordering use the compact form, so two spellings of the same identifier are
    # equal.
    class Identifier
      include Comparable

      # @return [String] the identifier in its compact form.
      attr_reader :value

      # Validate the identifier and keep its compact form.
      #
      # @param value [String]
      # @return [Identifier]
      # @raise [Error] naming the first rule broken.
      # @raise [TypeError] if +value+ is not a String.
      def self.parse(value)
        new(value)
      end

      # Like {.parse}, but return nil instead of raising for an invalid value.
      #
      # @param value [String]
      # @return [Identifier, nil]
      # @raise [TypeError] if +value+ is not a String.
      def self.try_parse(value)
        FranceNumeroDIdentificationAuRepertoire.valid?(value) ? new(value) : nil
      end

      # Validate +value+ and keep its compact form.
      #
      # @param value [String]
      # @raise [Error] naming the first rule broken.
      # @raise [TypeError] if +value+ is not a String.
      def initialize(value)
        kind = FranceNumeroDIdentificationAuRepertoire.validate(value)
        raise Error, kind if kind

        @value = FranceNumeroDIdentificationAuRepertoire.compact(value).freeze
        freeze
      end

      # @return [String] the compact form, without separators.
      def to_s
        @value
      end

      # @return [String]
      def inspect
        "#<#{self.class.name} #{@value.inspect}>"
      end

      # Orders by the compact form.
      #
      # @param other [Object]
      # @return [Integer, nil] nil when +other+ is not an Identifier.
      def <=>(other)
        other.is_a?(Identifier) ? @value <=> other.value : nil
      end

      # True when both hold the same compact form.
      #
      # @param other [Object]
      # @return [Boolean]
      def ==(other)
        other.is_a?(Identifier) && @value == other.value
      end
      alias eql? ==

      # @return [Integer] a hash of the compact form.
      def hash
        [Identifier, @value].hash
      end
    end

    class << self
      # Validate a French Social Security Number (NIR) (France). The value is first reduced to its
      # compact form; the rules then run in order and the first one broken is returned.
      #
      # A passing value is well formed; it is not proof that the identifier was issued.
      #
      # @param value [String]
      # @return [Symbol, nil] nil when every rule passes, otherwise the first rule broken, one of
      #   {KINDS}.
      # @raise [TypeError] if +value+ is not a String.
      def validate(value)
        # Separators are removed first, then the identifier's own rules run on what remains.
        validate_compact(compact_unchecked(utf8(value)))
      end

      # True when {.validate} accepts the identifier.
      #
      # @param value [String]
      # @return [Boolean]
      # @raise [TypeError] if +value+ is not a String.
      def valid?(value)
        validate(value).nil?
      end

      # The identifier as the validator reads it: separators removed (also upper-cases nothing;
      # Corsica's 2A and 2B must be upper case); nothing else is touched.
      #
      # .validate calls this first, and Identifier stores its result. It never fails on a String:
      # validation, not normalization, decides whether a value is acceptable. Applying it twice
      # gives the same result as applying it once. The result is a UTF-8 String.
      #
      # @param value [String]
      # @return [String]
      # @raise [TypeError] if +value+ is not a String.
      def compact(value)
        compact_unchecked(utf8(value)).dup
      end

      # A short lower-case description of an error kind, the same text as the Rust crate's
      # +Display+. It never contains any part of the input.
      #
      # @param kind [Symbol] one of {KINDS}.
      # @return [String]
      # @raise [ArgumentError] if +kind+ is not one of {KINDS}.
      def describe(kind)
        DESCRIPTIONS.fetch(kind) { raise ArgumentError, "unknown error kind" }
      end

      private

      # The value as a valid UTF-8 String. A String in another encoding is converted; bytes that
      # are not valid in their encoding become U+FFFD. Raises TypeError, without echoing the
      # value, for anything that is not a String.
      #
      # @param value [String]
      # @return [String]
      def utf8(value)
        raise TypeError, "expected String, got #{value.class}" unless value.is_a?(String)

        s =
          if value.encoding == Encoding::UTF_8
            value
          elsif value.encoding == Encoding::BINARY || value.encoding == Encoding::US_ASCII
            value.dup.force_encoding(Encoding::UTF_8)
          else
            begin
              value.encode(Encoding::UTF_8, invalid: :replace, undef: :replace)
            rescue EncodingError
              value.dup.force_encoding(Encoding::UTF_8)
            end
          end
        s.valid_encoding? ? s : s.scrub
      end

      # -----------------------------------------------------------------------------------------
      # The validator. It receives the compact form and applies the scheme's rules in order,
      # returning the first rule broken, or nil when every rule passes. It returns exactly what
      # the Rust crate's validator returns for the same input.

      def validate_compact(s)
        # The only letters ever used are A and B (Corsica's departments 2A and 2B); anything else,
        # including lower case, or an empty string, is a Characters error.
        return :characters unless s.match?(/\A[0-9AB]+\z/)
        # Thirteen-character body plus a two-digit key.
        return :length if s.length != 15

        # Layout: position 1 sex, 2-3 birth year, 4-5 birth month, 6-7 department of birth,
        # 8-10 commune, 11-13 order number, 14-15 key. The department is the only field that
        # may hold a letter.
        department = s[5...7]
        # Everything before and after the department must be digits, and the department itself
        # either two digits or 2A / 2B; a letter anywhere else is a Structure error.
        if !is_digits(s[0...5]) ||
           !(is_digits(department) || department == "2A" || department == "2B") ||
           !is_digits(s[7..])
          return :structure
        end

        # For the key, Corsica's 2A is read as 19 and 2B as 18 (the key was defined when the
        # whole island was department 20), turning the body into a plain 13-digit number.
        body = s[0...13].gsub("2A", "19").gsub("2B", "18")
        # The key (positions 14-15) is 97 minus the body modulo 97, so 01 to 97; the modulo is
        # taken digit by digit so no 13-digit arithmetic is needed. A mismatch is Checksum.
        97 - modulo(body, 97) == number(s[13..]) ? nil : :checksum
      end

      # Separators removed; see compact.
      #
      # @param value [String]
      # @return [String]
      def compact_unchecked(value)
        strip_separators(value)
      end

      # -----------------------------------------------------------------------------------------
      # Private helpers. Each identifier gem carries its own copy of the helpers it uses, so the
      # gems share no code and have no dependencies.

      # The identifier with its separators (space, dot, dash, slash) removed; nothing else is
      # touched.
      #
      # @param value [String]
      # @return [String]
      def strip_separators(value)
        value.delete(" ./-")
      end

      # True when +s+ is non-empty and every character is an ASCII digit.
      #
      # @param s [String]
      # @return [Boolean]
      def is_digits(s)
        s.match?(/\A[0-9]+\z/)
      end

      # The decimal value of an all-digit string; a value too large for a Rust u64 saturates, as the
      # Rust twin's does.
      #
      # @param s [String]
      # @return [Integer]
      def number(s)
        s.each_char.reduce(0) { |n, c| [(n * 10) + (c.ord - 48), 18_446_744_073_709_551_615].min }
      end

      # +digits+ (an all-digit string) modulo +n+, digit by digit, as the Rust twin computes it.
      #
      # @param digits [String]
      # @param n [Integer]
      # @return [Integer]
      def modulo(digits, n)
        digits.each_char.reduce(0) { |r, c| ((r * 10) + (c.ord - 48)) % n }
      end
    end
  end
end
