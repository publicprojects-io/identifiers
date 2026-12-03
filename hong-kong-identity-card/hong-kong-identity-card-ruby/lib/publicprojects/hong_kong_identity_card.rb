# frozen_string_literal: true

require_relative "hong_kong_identity_card/version"

# The Public Projects family of national-identifier validators. Each gem of the family defines
# one module inside this namespace, so any number of them can be loaded together.
module PublicProjects
  # Validate the Hong Kong Identity Card Number of Hong Kong (香港身份證號碼).
  #
  # One or two letters, six digits and a check digit in parentheses, such as A123456(3). The check
  # digit is 0 to 9 or A. Each letter counts as A=10 to Z=35, and a single letter is preceded by a
  # space counted as 36; the eight values are multiplied by 9,8,7,6,5,4,3,2 and summed, and the
  # check digit is 11 minus the sum's Modulus-11 remainder (0 when the remainder is 0, and A when
  # the result is 10).
  #
  # One or two letters, six digits and a check digit or A. Each letter is 10 (A) to 35 (Z), a single
  # letter is preceded by a 36, and the weights run 9 down to 2; the check is 11 minus the sum
  # modulo 11 (10 is A, 11 is 0).
  #
  # The rules are tried in order and the first one broken is reported:
  #
  # - +:characters+: a character outside the identifier's alphabet, such as a letter where only
  #   digits belong, a lower-case letter, or a symbol.
  # - +:structure+: a rule of the scheme is broken, such as an unassigned prefix, a reserved
  #   block, a region code that does not exist, or a serial that is never issued.
  # - +:length+: too few or too many characters once separators are removed.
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
  #   require "publicprojects/hong_kong_identity_card"
  #
  #   PublicProjects::HongKongIdentityCard.validate("A123456(3)") # => nil
  #   number = PublicProjects::HongKongIdentityCard::Identifier.parse("A123456(3)")
  #   number.value # => "A1234563"
  #
  # This gem is the Ruby twin of the Rust crate hong-kong-identity-card: same rules, same error
  # kinds, same worked examples. The contract is in spec/index.md.
  module HongKongIdentityCard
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

    # Raised by Identifier.parse for a value that HongKongIdentityCard.validate rejects.
    #
    # Its {#kind} names the rule broken and its message is that kind's description (see
    # {HongKongIdentityCard.describe}); neither contains any part of the input, so it is safe to
    # log.
    class Error < ArgumentError
      # @return [Symbol] the rule the value broke, one of {KINDS}.
      attr_reader :kind

      # @param kind [Symbol] one of {KINDS}.
      # @raise [ArgumentError] if +kind+ is not one of {KINDS}.
      def initialize(kind)
        @kind = kind
        super(HongKongIdentityCard.describe(kind))
      end
    end

    # A Hong Kong Identity Card Number (Hong Kong) that has passed HongKongIdentityCard.validate,
    # held in its compact form.
    #
    # One or two letters, six digits and a check digit or A. Each letter is 10 (A) to 35 (Z), a
    # single letter is preceded by a 36, and the weights run 9 down to 2; the check is 11 minus the
    # sum modulo 11 (10 is A, 11 is 0).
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
        HongKongIdentityCard.valid?(value) ? new(value) : nil
      end

      # Validate +value+ and keep its compact form.
      #
      # @param value [String]
      # @raise [Error] naming the first rule broken.
      # @raise [TypeError] if +value+ is not a String.
      def initialize(value)
        kind = HongKongIdentityCard.validate(value)
        raise Error, kind if kind

        @value = HongKongIdentityCard.compact(value).freeze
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
      # Validate a Hong Kong Identity Card Number (Hong Kong). The value is first reduced to its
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

      # The identifier as the validator reads it: separators removed (also removes the brackets
      # around the check digit); nothing else is touched.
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
        # Only upper-case letters and digits remain once separators and brackets are removed.
        return :characters unless is_upper_alnum(s)

        # The number of leading letters: one for most cards, two for some later series.
        letters = s[/\A[A-Z]*/].length
        # The layout: one or two letters, then six digits, then the check character (a digit or
        # A for the value 10), so the total length is the letter count plus seven.
        shape = letters.between?(1, 2) &&
                s.length == letters + 7 &&
                is_digits(s[letters...(letters + 6)]) &&
                ((s[-1] >= "0" && s[-1] <= "9") || s[-1] == "A")
        # At a valid length (8 or 9) a bad layout is Structure; at any other length it is Length.
        unless shape
          return s.length.between?(8, 9) ? :structure : :length
        end

        # Letter values: A is 10 through Z at 35.
        letter = ->(c) { c.ord - 65 + 10 }
        # The checksum always uses two letter slots. With one letter the empty first slot counts
        # as a space, value 36; with two letters both are converted. s[letters - 1] is the last
        # letter.
        values = [letters == 1 ? 36 : letter.call(s[0]), letter.call(s[letters - 1])]
        # Then the six digits, giving eight values in all.
        values.concat(digits_of(s[letters...(letters + 6)]))
        # The eight values are weighted 9 down to 2 from the left.
        sum = weighted_sum(values, [9, 8, 7, 6, 5, 4, 3, 2])
        # The check is 11 minus the remainder: 11 (remainder 0) is written 0, 10 is written A, and
        # 1 to 9 are written as that digit.
        n = 11 - (sum % 11)
        expected =
          case n
          when 11 then "0"
          when 10 then "A"
          else (48 + n).chr
          end
        # The computed character must equal the last character, else Checksum.
        expected == s[-1] ? nil : :checksum
      end

      # Separators and the brackets around the check digit removed; see compact.
      #
      # @param value [String]
      # @return [String]
      def compact_unchecked(value)
        # Remove the usual separators, then the brackets printed around the check digit, so
        # "A123456(3)" becomes "A1234563".
        strip_separators(value).delete("()")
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
