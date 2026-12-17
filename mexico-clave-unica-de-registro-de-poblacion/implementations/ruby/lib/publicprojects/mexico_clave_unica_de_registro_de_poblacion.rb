# frozen_string_literal: true

require_relative "mexico_clave_unica_de_registro_de_poblacion/version"

# The Public Projects family of national-identifier validators. Each gem of the family defines
# one module inside this namespace, so any number of them can be loaded together.
module PublicProjects
  # Validate the Unique Population Registry Code (CURP) of Mexico (Clave Única de Registro de
  # Población (CURP)).
  #
  # Eighteen-character alphanumeric code built from name, date of birth, sex, and state of birth:
  # first letter of the first surname plus its first internal vowel; first letter of the second
  # surname (or X if none); first letter of the given name; six-digit date of birth (YYMMDD); H or M
  # for sex (X for non-binary); a two-letter state code (NE for those born abroad); a consonant from
  # each of the first surname, second surname, and given name; then a disambiguating character and a
  # trailing check digit. Required to register with IMSS, ISSSTE, and other public health
  # institutions.
  #
  # Eighteen characters: four letters, YYMMDD, a sex letter (H, M or X), a five-letter state and
  # consonant block, a disambiguating character, and a check digit from the position-weighted (18
  # down to 2) values in 0123456789ABCDEFGHIJKLMNÑOPQRSTUVWXYZ, 10 minus the sum modulo 10.
  #
  # The rules are tried in order and the first one broken is reported:
  #
  # - +:characters+: a character outside the identifier's alphabet, such as a letter where only
  #   digits belong, a lower-case letter, or a symbol.
  # - +:length+: too few or too many characters once separators are removed.
  # - +:structure+: a rule of the scheme is broken, such as an unassigned prefix, a reserved
  #   block, a region code that does not exist, or a serial that is never issued.
  # - +:date+: the embedded date of birth is not a real calendar date.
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
  #   require "publicprojects/mexico_clave_unica_de_registro_de_poblacion"
  #
  #   PublicProjects::MexicoClaveUnicaDeRegistroDePoblacion.validate("GODE561231HDFRRN00") # => nil
  #   number = PublicProjects::MexicoClaveUnicaDeRegistroDePoblacion::Identifier.parse("GODE561231HDFRRN00")
  #   number.value # => "GODE561231HDFRRN00"
  #
  # This gem is the Ruby twin of the Rust crate mexico-clave-unica-de-registro-de-poblacion: same
  # rules, same error kinds, same worked examples. The contract is in spec/index.md.
  module MexicoClaveUnicaDeRegistroDePoblacion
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
    # - +:date+: An embedded date of birth that is not a real calendar date. For this identifier:
    #   the embedded date of birth is not a real calendar date.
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

    # Raised by Identifier.parse for a value that MexicoClaveUnicaDeRegistroDePoblacion.validate
    # rejects.
    #
    # Its {#kind} names the rule broken and its message is that kind's description (see
    # {MexicoClaveUnicaDeRegistroDePoblacion.describe}); neither contains any part of the input, so
    # it is safe to log.
    class Error < ArgumentError
      # @return [Symbol] the rule the value broke, one of {KINDS}.
      attr_reader :kind

      # @param kind [Symbol] one of {KINDS}.
      # @raise [ArgumentError] if +kind+ is not one of {KINDS}.
      def initialize(kind)
        @kind = kind
        super(MexicoClaveUnicaDeRegistroDePoblacion.describe(kind))
      end
    end

    # A Unique Population Registry Code (CURP) (Mexico) that has passed
    # MexicoClaveUnicaDeRegistroDePoblacion.validate, held in its compact form.
    #
    # Eighteen characters: four letters, YYMMDD, a sex letter (H, M or X), a five-letter state and
    # consonant block, a disambiguating character, and a check digit from the position-weighted (18
    # down to 2) values in 0123456789ABCDEFGHIJKLMNÑOPQRSTUVWXYZ, 10 minus the sum modulo 10.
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
        MexicoClaveUnicaDeRegistroDePoblacion.valid?(value) ? new(value) : nil
      end

      # Validate +value+ and keep its compact form.
      #
      # @param value [String]
      # @raise [Error] naming the first rule broken.
      # @raise [TypeError] if +value+ is not a String.
      def initialize(value)
        kind = MexicoClaveUnicaDeRegistroDePoblacion.validate(value)
        raise Error, kind if kind

        @value = MexicoClaveUnicaDeRegistroDePoblacion.compact(value).freeze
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
      # Validate a Unique Population Registry Code (CURP) (Mexico). The value is first reduced to
      # its compact form; the rules then run in order and the first one broken is returned.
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

      # The identifier as the validator reads it: separators removed (none; the value is taken
      # exactly as given); nothing else is touched.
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
        # Character set: digits, upper-case ASCII letters and Ñ, the full CURP alphabet. Anything
        # else (lower case, spaces, punctuation) is Characters.
        return :characters unless s.match?(/\A[0-9A-Z\u00D1]+\z/)
        # Count characters, not bytes, since Ñ takes two bytes in UTF-8. A CURP is 18 characters;
        # a Ruby String counts characters (code points), so s.length is the Rust chars().count().
        return :length unless s.length == 18
        # RENAPO replaces Ñ with X when building a CURP, so although Ñ is in the checksum alphabet a
        # real CURP is plain ASCII; a Ñ is reported as Structure. This also makes indexing safe.
        return :structure unless s.ascii_only?

        # Positions: 1-4 letters from the surnames and given name, 5-10 the birth date YYMMDD,
        # 11 the sex (H hombre, M mujer, X non-binary), 12-13 the state of birth and 14-16 internal
        # consonants of the names (five letters together), 17 a digit or letter that tells apart
        # people with the same data (and marks the century), 18 the check digit.
        shape = is_upper(s[0...4]) &&
                is_digits(s[4...10]) &&
                %w[H M X].include?(s[10]) &&
                is_upper(s[11...16]) &&
                is_upper_alnum(s[16...17]) &&
                s[17] >= "0" && s[17] <= "9"
        # A character of the right kind in the wrong place is Structure.
        return :structure unless shape
        # Positions 7-8 are the month and 9-10 the day of birth. The year has no encoded century
        # here, so 29 February is accepted for any year; an impossible day is Date.
        return :date unless is_month_day(field(s[6...8]), field(s[8...10]))

        # Each character's value is its index in 0123456789ABCDEFGHIJKLMNÑOPQRSTUVWXYZ: digits are
        # 0-9, A to N are 10-23, Ñ would be 24, so O to Z are shifted by one to 25-36.
        value = lambda do |c|
          if c >= "0" && c <= "9"
            c.ord - 48
          elsif c >= "A" && c <= "N"
            c.ord - 65 + 10
          else
            c.ord - 65 + 11
          end
        end
        # The first 17 characters are weighted 18 for the first down to 2 for the seventeenth.
        sum = s[0...17].each_char.each_with_index.sum { |c, i| value.call(c) * (18 - i) }
        # The check digit is 10 minus the sum modulo 10, with 10 written as 0; mismatch is Checksum.
        (10 - (sum % 10)) % 10 == s[17].ord - 48 ? nil : :checksum
      end

      # The value exactly as given.
      #
      # @param value [String]
      # @return [String]
      def compact_unchecked(value)
        # A CURP has no separators to strip, so the value is used exactly as given.
        value
      end

      # -----------------------------------------------------------------------------------------
      # Private helpers. Each identifier gem carries its own copy of the helpers it uses, so the
      # gems share no code and have no dependencies.

      # True when +s+ is non-empty and every character is an ASCII digit.
      #
      # @param s [String]
      # @return [Boolean]
      def is_digits(s)
        s.match?(/\A[0-9]+\z/)
      end

      # True when +s+ is non-empty and every character is an ASCII upper-case letter.
      #
      # @param s [String]
      # @return [Boolean]
      def is_upper(s)
        s.match?(/\A[A-Z]+\z/)
      end

      # True when +s+ is non-empty and every character is an ASCII digit or upper-case letter.
      #
      # @param s [String]
      # @return [Boolean]
      def is_upper_alnum(s)
        s.match?(/\A[0-9A-Z]+\z/)
      end

      # The decimal value of an all-digit string; a value too large for a Rust u64 saturates, as the
      # Rust twin's does.
      #
      # @param s [String]
      # @return [Integer]
      def number(s)
        s.each_char.reduce(0) { |n, c| [(n * 10) + (c.ord - 48), 18_446_744_073_709_551_615].min }
      end

      # The decimal value of a short all-digit field (a day, a month, a year); saturates at the
      # largest Rust u32, as the Rust twin's does.
      #
      # @param s [String]
      # @return [Integer]
      def field(s)
        [number(s), 4_294_967_295].min
      end

      # True when year, month (1 to 12) and day name a real calendar day; the year is a full year.
      #
      # @param year [Integer]
      # @param month [Integer]
      # @param day [Integer]
      # @return [Boolean]
      def is_calendar_date(year, month, day)
        leap = ((year % 4).zero? && !(year % 100).zero?) || (year % 400).zero?
        last =
          case month
          when 1, 3, 5, 7, 8, 10, 12 then 31
          when 4, 6, 9, 11 then 30
          when 2 then leap ? 29 : 28
          else return false
          end
        day >= 1 && day <= last
      end

      # True when month and day could be a real day in some year: February allows 29, because the
      # century of a two-digit year is not always known.
      #
      # @param month [Integer]
      # @param day [Integer]
      # @return [Boolean]
      def is_month_day(month, day)
        is_calendar_date(2000, month, day)
      end
    end
  end
end
