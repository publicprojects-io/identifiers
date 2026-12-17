# frozen_string_literal: true

require_relative "costa_rica_cedula_de_identidad/version"

# The Public Projects family of national-identifier validators. Each gem of the family defines
# one module inside this namespace, so any number of them can be loaded together.
module PublicProjects
  # Validate the Identity Card Number of Costa Rica (Cédula de Identidad (Cédula de Persona
  # Física)).
  #
  # A province digit, a volume (tomo) of up to four digits and an entry (asiento) of up to four
  # digits, written P-TTTT-AAAA (1-0613-0584) and often stored as nine or ten digits with the
  # leading zeroes padded. It has no check digit, so only the parts and their lengths can be
  # checked.
  #
  # A province digit (1 to 9), a volume (tomo) and an entry (asiento) of up to four digits each.
  # Written with dashes, each part is checked; written as one number, nine digits (or ten with a
  # leading zero) are required. There is no check digit.
  #
  # The rules are tried in order and the first one broken is reported:
  #
  # - +:characters+: a character outside the identifier's alphabet, such as a letter where only
  #   digits belong, a lower-case letter, or a symbol.
  # - +:length+: too few or too many characters once separators are removed.
  # - +:structure+: a rule of the scheme is broken, such as an unassigned prefix, a reserved
  #   block, a region code that does not exist, or a serial that is never issued.
  #
  # Nothing is repaired: a value is never trimmed to length, padded, re-cased or guessed. A value
  # that passes is well formed; it does not prove that the identifier was issued.
  #
  # Input is read as UTF-8. A String in another encoding is converted first, and bytes that are
  # not valid in their encoding never raise: they are read as U+FFFD, which no scheme accepts.
  #
  # @example
  #   require "publicprojects/costa_rica_cedula_de_identidad"
  #
  #   PublicProjects::CostaRicaCedulaDeIdentidad.validate("1-0613-0584") # => nil
  #   number = PublicProjects::CostaRicaCedulaDeIdentidad::Identifier.parse("1-0613-0584")
  #   number.value # => "106130584"
  #
  # This gem is the Ruby twin of the Rust crate costa-rica-cedula-de-identidad: same rules, same
  # error kinds, same worked examples. The contract is in spec/index.md.
  module CostaRicaCedulaDeIdentidad
    # The error kinds, in the order of the Rust crate's +Error+ variants. They are the same in
    # every gem of this family; a kind carries no part of the rejected input, so it is safe to
    # log.
    #
    # - +:characters+: Characters that cannot appear in this identifier. For this identifier: a
    #   character outside the identifier's alphabet, such as a letter where only digits belong, a
    #   lower-case letter, or a symbol.
    # - +:length+: The wrong number of characters. For this identifier: too few or too many
    #   characters once separators are removed.
    # - +:checksum+: The check digit or check letter does not match. Never reported by this
    #   identifier; it exists so that every identifier package has the same error kinds.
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

    # Raised by Identifier.parse for a value that CostaRicaCedulaDeIdentidad.validate rejects.
    #
    # Its {#kind} names the rule broken and its message is that kind's description (see
    # {CostaRicaCedulaDeIdentidad.describe}); neither contains any part of the input, so it is safe
    # to log.
    class Error < ArgumentError
      # @return [Symbol] the rule the value broke, one of {KINDS}.
      attr_reader :kind

      # @param kind [Symbol] one of {KINDS}.
      # @raise [ArgumentError] if +kind+ is not one of {KINDS}.
      def initialize(kind)
        @kind = kind
        super(CostaRicaCedulaDeIdentidad.describe(kind))
      end
    end

    # A Identity Card Number (Costa Rica) that has passed CostaRicaCedulaDeIdentidad.validate, held
    # in its compact form.
    #
    # A province digit (1 to 9), a volume (tomo) and an entry (asiento) of up to four digits each.
    # Written with dashes, each part is checked; written as one number, nine digits (or ten with a
    # leading zero) are required. There is no check digit.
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
        CostaRicaCedulaDeIdentidad.valid?(value) ? new(value) : nil
      end

      # Validate +value+ and keep its compact form.
      #
      # @param value [String]
      # @raise [Error] naming the first rule broken.
      # @raise [TypeError] if +value+ is not a String.
      def initialize(value)
        kind = CostaRicaCedulaDeIdentidad.validate(value)
        raise Error, kind if kind

        @value = CostaRicaCedulaDeIdentidad.compact(value).freeze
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
      # Validate a Identity Card Number (Costa Rica). The value is first reduced to its compact
      # form; the rules then run in order and the first one broken is returned.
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

      # The identifier as the validator reads it: separators removed (keeps nothing but digits; the
      # written form P-TTTT-AAAA is checked part by part); nothing else is touched.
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
        # Digits only (else Characters); nine digits P TTTT AAAA, or ten with a leading zero
        # (else Length).
        shape = check_digits(s, 9, 10)
        return shape if shape

        # Drop the optional leading zero of the ten-digit form; a ten-digit number not starting
        # with 0 has no place for its extra digit, so it is a Structure error.
        if s.length == 10
          return :structure unless s.start_with?("0")

          s = s[1..]
        end
        # The province digit (position 0) runs 1 to 9; 0 is not a province, so Structure. There
        # is no check digit to apply.
        s.start_with?("0") ? :structure : nil
      end

      # The written form P-TTTT-AAAA zero-padded to nine digits, or any other form with its
      # separators removed.
      #
      # @param value [String]
      # @return [String]
      def compact_unchecked(value)
        # Trim white space as Rust's str::trim does (the Unicode White_Space set); Ruby's strip
        # removes ASCII white space and NUL only, so the exact set is spelled out.
        white = /[\t\n\v\f\r \u0085\u00a0\u1680\u2000-\u200a\u2028\u2029\u202f\u205f\u3000]/
        trimmed = value.sub(/\A#{white}+/, "").sub(/#{white}+\z/, "")
        # Split the written form P-TTTT-AAAA on dashes to see whether it is the dashed layout
        # (the -1 keeps trailing empty parts, as Rust's split does).
        parts = trimmed.split("-", -1)
        # Dashed layout: three all-digit parts, a one-digit province, and a volume and entry of
        # at most four digits each (the leading zeros are often omitted when written).
        if parts.length == 3 && parts.all? { |p| is_digits(p) } && parts[0].length == 1 &&
           parts[1].length <= 4 && parts[2].length <= 4
          # Zero-pad the volume and entry to four digits so 1-613-584 becomes 106130584.
          return parts[0] + parts[1].rjust(4, "0") + parts[2].rjust(4, "0")
        end

        # Any other written form: just remove separators and let validate_compact judge it.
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

      # Every character a digit (else +:characters+), and one of the allowed lengths (else
      # +:length+); nil when both hold.
      #
      # @param s [String]
      # @param lengths [Array<Integer>]
      # @return [Symbol, nil]
      def check_digits(s, *lengths)
        return :characters unless is_digits(s)
        return :length unless lengths.include?(s.length)

        nil
      end
    end
  end
end
