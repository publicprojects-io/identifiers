# frozen_string_literal: true

require_relative "belgique_numero_de_registre_national/version"

# The Public Projects family of national-identifier validators. Each gem of the family defines
# one module inside this namespace, so any number of them can be loaded together.
module PublicProjects
  # Validate the National Register Number (NRN) of Belgium (Numéro de Registre National /
  # Rijksregisternummer (NRN)).
  #
  # Eleven digits where the first six are the date of birth (YYMMDD), the next three are a serial
  # ordering number (odd for men, even for women), and the last two are a Modulus-97 check digit.
  #
  # Eleven digits: YYMMDD, a three-digit serial (odd for men, even for women), and a two-digit check
  # equal to 97 minus the first nine digits modulo 97, computed with a leading 2 for someone born in
  # 2000 or later. The century is not written, so both are tried. A month or day of 00 is allowed
  # for an unknown birth date; a month of 20 to 32 or 40 to 52 is a bis number. A serial of 000 is
  # never issued.
  #
  # The rules are tried in order and the first one broken is reported:
  #
  # - +:characters+: a character outside the identifier's alphabet, such as a letter where only
  #   digits belong, a lower-case letter, or a symbol.
  # - +:length+: too few or too many characters once separators are removed.
  # - +:date+: the embedded date of birth is not a real calendar date.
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
  #   require "publicprojects/belgique_numero_de_registre_national"
  #
  #   PublicProjects::BelgiqueNumeroDeRegistreNational.validate("85.07.30-033.28") # => nil
  #   number = PublicProjects::BelgiqueNumeroDeRegistreNational::Identifier.parse("85.07.30-033.28")
  #   number.value # => "85073003328"
  #
  # This gem is the Ruby twin of the Rust crate belgique-numero-de-registre-national: same rules,
  # same error kinds, same worked examples. The contract is in spec/index.md.
  module BelgiqueNumeroDeRegistreNational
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

    # Raised by Identifier.parse for a value that BelgiqueNumeroDeRegistreNational.validate rejects.
    #
    # Its {#kind} names the rule broken and its message is that kind's description (see
    # {BelgiqueNumeroDeRegistreNational.describe}); neither contains any part of the input, so it is
    # safe to log.
    class Error < ArgumentError
      # @return [Symbol] the rule the value broke, one of {KINDS}.
      attr_reader :kind

      # @param kind [Symbol] one of {KINDS}.
      # @raise [ArgumentError] if +kind+ is not one of {KINDS}.
      def initialize(kind)
        @kind = kind
        super(BelgiqueNumeroDeRegistreNational.describe(kind))
      end
    end

    # A National Register Number (NRN) (Belgium) that has passed
    # BelgiqueNumeroDeRegistreNational.validate, held in its compact form.
    #
    # Eleven digits: YYMMDD, a three-digit serial (odd for men, even for women), and a two-digit
    # check equal to 97 minus the first nine digits modulo 97, computed with a leading 2 for someone
    # born in 2000 or later. The century is not written, so both are tried. A month or day of 00 is
    # allowed for an unknown birth date; a month of 20 to 32 or 40 to 52 is a bis number. A serial
    # of 000 is never issued.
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
        BelgiqueNumeroDeRegistreNational.valid?(value) ? new(value) : nil
      end

      # Validate +value+ and keep its compact form.
      #
      # @param value [String]
      # @raise [Error] naming the first rule broken.
      # @raise [TypeError] if +value+ is not a String.
      def initialize(value)
        kind = BelgiqueNumeroDeRegistreNational.validate(value)
        raise Error, kind if kind

        @value = BelgiqueNumeroDeRegistreNational.compact(value).freeze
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
      # Validate a National Register Number (NRN) (Belgium). The value is first reduced to its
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

      # The identifier with its separators (space, dot, dash, slash) removed; nothing else is
      # touched.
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
        # Only digits (else Characters), exactly eleven (else Length).
        shape = check_digits(s, 11)
        return shape if shape

        # Positions 3-4 are the month and 5-6 the day; 1-2 are the two-digit year.
        month = field(s[2...4])
        day = field(s[4...6])
        # Months 00-12 are ordinary (00 when the birth month is unknown). Bis numbers, issued to
        # people not in the national register, add 20 (sex unknown) or 40 (sex known) to the
        # month, giving 20-32 or 40-52. Any other month value is a Date error.
        return :date if month > 12 && !(20..32).cover?(month) && !(40..52).cover?(month)
        # The day may be 00 (unknown) but never above 31. The month/day pair is not checked
        # against a calendar because of these placeholder values.
        return :date if day > 31
        # Positions 7-9 are the daily serial (odd for men, even for women); 000 is never issued,
        # which is a Structure error rather than a date or checksum problem.
        return :structure if field(s[6...9]).zero?

        # Positions 10-11 are the two-digit check; positions 1-9 are the number it protects.
        check = number(s[9..])
        base = number(s[0...9])
        # The check is 97 minus the protected number modulo 97, so it runs from 01 to 97.
        expected = ->(n) { 97 - (n % 97) }
        # For births from 2000 on, a 2 is prefixed to the nine digits before the modulo, which
        # is the same as adding 2,000,000,000. The century is not written anywhere else, so the
        # number is valid if either form matches; neither matching is a Checksum error.
        if check == expected.call(base) || check == expected.call(2_000_000_000 + base)
          nil
        else
          :checksum
        end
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
    end
  end
end
