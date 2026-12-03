# frozen_string_literal: true

require_relative "singapore_national_registration_identity_card/version"

# The Public Projects family of national-identifier validators. Each gem of the family defines
# one module inside this namespace, so any number of them can be loaded together.
module PublicProjects
  # Validate the National Registration Identity Card Number (NRIC) / Foreign Identification Number
  # (FIN) of Singapore (National Registration Identity Card Number (NRIC) / Foreign Identification
  # Number (FIN)).
  #
  # One letter (S or T for citizens/permanent residents born before/after 2000; F or G for long-term
  # foreign residents; M for newer FIN series), seven digits, and a trailing check letter. The check
  # letter is computed by multiplying the seven digits by fixed weights (2,7,6,5,4,3,2), summing the
  # products (adding 4 for a G/T prefix or 3 for an M prefix), taking the sum Modulus 11, and
  # mapping (10 - remainder) through a lookup table to a letter.
  #
  # A prefix letter (S or T for citizens and permanent residents, F or G for foreigners), seven
  # digits and a check letter: the weights 2 7 6 5 4 3 2 (plus 4 for T and G) modulo 11, looked up
  # in JZIHGFEDCBA (S, T) or XWUTRQPNMLK (F, G).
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
  #   require "publicprojects/singapore_national_registration_identity_card"
  #
  #   PublicProjects::SingaporeNationalRegistrationIdentityCard.validate("S1234567D") # => nil
  #   number = PublicProjects::SingaporeNationalRegistrationIdentityCard::Identifier.parse("S1234567D")
  #   number.value # => "S1234567D"
  #
  # This gem is the Ruby twin of the Rust crate singapore-national-registration-identity-card: same
  # rules, same error kinds, same worked examples. The contract is in spec/index.md.
  module SingaporeNationalRegistrationIdentityCard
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

    # Raised by Identifier.parse for a value that SingaporeNationalRegistrationIdentityCard.validate
    # rejects.
    #
    # Its {#kind} names the rule broken and its message is that kind's description (see
    # {SingaporeNationalRegistrationIdentityCard.describe}); neither contains any part of the input,
    # so it is safe to log.
    class Error < ArgumentError
      # @return [Symbol] the rule the value broke, one of {KINDS}.
      attr_reader :kind

      # @param kind [Symbol] one of {KINDS}.
      # @raise [ArgumentError] if +kind+ is not one of {KINDS}.
      def initialize(kind)
        @kind = kind
        super(SingaporeNationalRegistrationIdentityCard.describe(kind))
      end
    end

    # A National Registration Identity Card Number (NRIC) / Foreign Identification Number (FIN)
    # (Singapore) that has passed SingaporeNationalRegistrationIdentityCard.validate, held in its
    # compact form.
    #
    # A prefix letter (S or T for citizens and permanent residents, F or G for foreigners), seven
    # digits and a check letter: the weights 2 7 6 5 4 3 2 (plus 4 for T and G) modulo 11, looked up
    # in JZIHGFEDCBA (S, T) or XWUTRQPNMLK (F, G).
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
        SingaporeNationalRegistrationIdentityCard.valid?(value) ? new(value) : nil
      end

      # Validate +value+ and keep its compact form.
      #
      # @param value [String]
      # @raise [Error] naming the first rule broken.
      # @raise [TypeError] if +value+ is not a String.
      def initialize(value)
        kind = SingaporeNationalRegistrationIdentityCard.validate(value)
        raise Error, kind if kind

        @value = SingaporeNationalRegistrationIdentityCard.compact(value).freeze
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
      # Validate a National Registration Identity Card Number (NRIC) / Foreign Identification Number
      # (FIN) (Singapore). The value is first reduced to its compact form; the rules then run in
      # order and the first one broken is returned.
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
        # Only upper-case letters and digits occur in an NRIC or FIN; anything else is Characters.
        return :characters unless is_upper_alnum(s)
        # Prefix letter, seven digits and check letter: nine characters.
        return :length unless s.length == 9

        first = s[0]
        # Position 1 is the prefix (S/T: NRIC for citizens and PRs born before / from 2000;
        # F/G: FIN for foreigners issued before / from 2000), positions 2-8 are digits and
        # position 9 is a letter. Characters in the wrong places are Structure.
        if !%w[S T F G].include?(first) || !is_digits(s[1...8]) || !(s[8] >= "A" && s[8] <= "Z")
          return :structure
        end

        # The 2000s series (T and G) adds 4 to the weighted sum so that the check letters differ
        # from the 1900s series (S and F) for the same seven digits.
        offset = %w[T G].include?(first) ? 4 : 0
        # The seven digits are weighted 2 7 6 5 4 3 2 from the left.
        sum = weighted_sum(digits_of(s[1...8]), [2, 7, 6, 5, 4, 3, 2]) + offset
        # The remainder modulo 11 (0 to 10) indexes a check-letter table: JZIHGFEDCBA for NRICs
        # (S, T) and XWUTRQPNMLK for FINs (F, G). Remainder 0 gives J or X, 10 gives A or K.
        table = %w[S T].include?(first) ? "JZIHGFEDCBA" : "XWUTRQPNMLK"
        # The looked-up letter must equal the ninth character, else Checksum.
        table[sum % 11] == s[8] ? nil : :checksum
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

      # True when +s+ is non-empty and every character is an ASCII digit or upper-case letter.
      #
      # @param s [String]
      # @return [Boolean]
      def is_upper_alnum(s)
        s.match?(/\A[0-9A-Z]+\z/)
      end

      # The value of each character of an all-digit string.
      #
      # @param s [String]
      # @return [Array<Integer>]
      def digits_of(s)
        s.each_char.map { |c| c.ord - 48 }
      end

      # The sum of each digit times its weight, over as many digits as both lists have.
      #
      # @param digits [Array<Integer>]
      # @param weights [Array<Integer>]
      # @return [Integer]
      def weighted_sum(digits, weights)
        digits.first(weights.length).each_with_index.sum { |d, i| d * weights[i] }
      end
    end
  end
end
