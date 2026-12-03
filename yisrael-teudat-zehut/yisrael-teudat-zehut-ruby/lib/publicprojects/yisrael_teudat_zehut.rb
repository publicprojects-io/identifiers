# frozen_string_literal: true

require_relative "yisrael_teudat_zehut/version"

# The Public Projects family of national-identifier validators. Each gem of the family defines
# one module inside this namespace, so any number of them can be loaded together.
module PublicProjects
  # Validate the Israeli Identity Number of Israel (תעודת זהות (Teudat Zehut)).
  #
  # Nine digits (left-padded with zeros when shorter), with the ninth a Luhn (Modulus-10) check
  # digit: digits alternate between weights of 1 and 2 from the left, any doubled product over 9 has
  # its own two digits summed, and the total must be a multiple of 10. Every resident registers with
  # a Kupat Cholim (statutory health fund) against this number.
  #
  # Nine digits (a shorter number is not padded): the digits times 1 2 1 2 ..., each product's
  # digits added, the total divisible by 10.
  #
  # The rules are tried in order and the first one broken is reported:
  #
  # - +:characters+: a character outside the identifier's alphabet, such as a letter where only
  #   digits belong, a lower-case letter, or a symbol.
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
  #   require "publicprojects/yisrael_teudat_zehut"
  #
  #   PublicProjects::YisraelTeudatZehut.validate("000000018") # => nil
  #   number = PublicProjects::YisraelTeudatZehut::Identifier.parse("000000018")
  #   number.value # => "000000018"
  #
  # This gem is the Ruby twin of the Rust crate yisrael-teudat-zehut: same rules, same error kinds,
  # same worked examples. The contract is in spec/index.md.
  module YisraelTeudatZehut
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
    #   block, an impossible serial). Never reported by this identifier; it exists so that every
    #   identifier package has the same error kinds.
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

    # Raised by Identifier.parse for a value that YisraelTeudatZehut.validate rejects.
    #
    # Its {#kind} names the rule broken and its message is that kind's description (see
    # {YisraelTeudatZehut.describe}); neither contains any part of the input, so it is safe to log.
    class Error < ArgumentError
      # @return [Symbol] the rule the value broke, one of {KINDS}.
      attr_reader :kind

      # @param kind [Symbol] one of {KINDS}.
      # @raise [ArgumentError] if +kind+ is not one of {KINDS}.
      def initialize(kind)
        @kind = kind
        super(YisraelTeudatZehut.describe(kind))
      end
    end

    # A Israeli Identity Number (Israel) that has passed YisraelTeudatZehut.validate, held in its
    # compact form.
    #
    # Nine digits (a shorter number is not padded): the digits times 1 2 1 2 ..., each product's
    # digits added, the total divisible by 10.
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
        YisraelTeudatZehut.valid?(value) ? new(value) : nil
      end

      # Validate +value+ and keep its compact form.
      #
      # @param value [String]
      # @raise [Error] naming the first rule broken.
      # @raise [TypeError] if +value+ is not a String.
      def initialize(value)
        kind = YisraelTeudatZehut.validate(value)
        raise Error, kind if kind

        @value = YisraelTeudatZehut.compact(value).freeze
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
      # Validate a Israeli Identity Number (Israel). The value is first reduced to its compact form;
      # the rules then run in order and the first one broken is returned.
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
        # The full nine-digit form, including leading zeros, is required.
        shape = check_digits(s, 9)
        return shape if shape

        # A Luhn-style sum from the left: odd positions weighted 1, even positions weighted 2.
        total = digits_of(s).each_with_index.sum do |n, i|
          # Weight 1 for the first, third, ... digit and 2 for the second, fourth, ...
          product = n * (i.even? ? 1 : 2)
          # A two-digit product (10 to 18) is replaced by the sum of its digits (minus 9).
          product > 9 ? product - 9 : product
        end
        # The ninth digit is chosen so that the total is a multiple of 10; otherwise Checksum.
        (total % 10).zero? ? nil : :checksum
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

      # The value of each character of an all-digit string.
      #
      # @param s [String]
      # @return [Array<Integer>]
      def digits_of(s)
        s.each_char.map { |c| c.ord - 48 }
      end
    end
  end
end
