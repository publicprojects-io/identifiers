# frozen_string_literal: true

require_relative "romania_cod_numeric_personal/version"

# The Public Projects family of national-identifier validators. Each gem of the family defines
# one module inside this namespace, so any number of them can be loaded together.
module PublicProjects
  # Validate the Personal Numerical Code (CNP) of Romania (Cod Numeric Personal (CNP)).
  #
  # Thirteen digits: a leading sex/century digit (1 male 1900–1999, 2 female 1900–1999, 3 male
  # 1800–1899, 4 female 1800–1899, 5 male 2000+, 6 female 2000+, 7 male resident, 8 female resident,
  # 9 foreign citizen); date of birth (YYMMDD); two-digit county code (01–52, or 99 for
  # non-Romanians, or 4 followed by a Bucharest sector number); a three-digit serial number; and a
  # check digit computed by weighted multiplication with the constant 279146358279 modulo 11
  # (remainder 10 maps to 1).
  #
  # Thirteen digits: a sex-and-century digit (1 to 9), YYMMDD, a county code (01 to 46, 51 or 52)
  # and a serial, and a check from weights 2 7 9 1 4 6 3 5 8 2 7 9 modulo 11 (10 gives 1). A
  # resident's century comes from the first digit (1 and 2 the 1900s, 3 and 4 the 1800s, 5 and 6 the
  # 2000s); a foreign resident's (7, 8, 9) is not encoded.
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
  #   require "publicprojects/romania_cod_numeric_personal"
  #
  #   PublicProjects::RomaniaCodNumericPersonal.validate("1800101221144") # => nil
  #   number = PublicProjects::RomaniaCodNumericPersonal::Identifier.parse("1800101221144")
  #   number.value # => "1800101221144"
  #
  # This gem is the Ruby twin of the Rust crate romania-cod-numeric-personal: same rules, same error
  # kinds, same worked examples. The contract is in spec/index.md.
  module RomaniaCodNumericPersonal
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

    # Raised by Identifier.parse for a value that RomaniaCodNumericPersonal.validate rejects.
    #
    # Its {#kind} names the rule broken and its message is that kind's description (see
    # {RomaniaCodNumericPersonal.describe}); neither contains any part of the input, so it is safe
    # to log.
    class Error < ArgumentError
      # @return [Symbol] the rule the value broke, one of {KINDS}.
      attr_reader :kind

      # @param kind [Symbol] one of {KINDS}.
      # @raise [ArgumentError] if +kind+ is not one of {KINDS}.
      def initialize(kind)
        @kind = kind
        super(RomaniaCodNumericPersonal.describe(kind))
      end
    end

    # A Personal Numerical Code (CNP) (Romania) that has passed RomaniaCodNumericPersonal.validate,
    # held in its compact form.
    #
    # Thirteen digits: a sex-and-century digit (1 to 9), YYMMDD, a county code (01 to 46, 51 or 52)
    # and a serial, and a check from weights 2 7 9 1 4 6 3 5 8 2 7 9 modulo 11 (10 gives 1). A
    # resident's century comes from the first digit (1 and 2 the 1900s, 3 and 4 the 1800s, 5 and 6
    # the 2000s); a foreign resident's (7, 8, 9) is not encoded.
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
        RomaniaCodNumericPersonal.valid?(value) ? new(value) : nil
      end

      # Validate +value+ and keep its compact form.
      #
      # @param value [String]
      # @raise [Error] naming the first rule broken.
      # @raise [TypeError] if +value+ is not a String.
      def initialize(value)
        kind = RomaniaCodNumericPersonal.validate(value)
        raise Error, kind if kind

        @value = RomaniaCodNumericPersonal.compact(value).freeze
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
      # Validate a Personal Numerical Code (CNP) (Romania). The value is first reduced to its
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
        # Only digits (else Characters), exactly thirteen (else Length).
        shape = check_digits(s, 13)
        return shape if shape

        # Digit values: d[0] sex and century, d[1..7] YYMMDD, d[7..9] county, d[9..12] serial,
        # d[12] check digit.
        d = digits_of(s)
        # The first digit is 1-9; 0 is never used (Structure).
        return :structure if d[0].zero?

        # Positions 8-9 are the county of registration: 01-46 (the counties and the sectors of
        # Bucharest), plus 51 and 52, which were added later. Anything else is Structure.
        county = field(s[7...9])
        return :structure unless (1..46).cover?(county) || county == 51 || county == 52

        # Positions 4-5 are the month and 6-7 the day of birth.
        month = field(s[3...5])
        day = field(s[5...7])
        # The first digit gives the century for citizens: odd for men, even for women, with
        # 1-2 the 1900s, 3-4 the 1800s and 5-6 the 2000s. For 7-9 (foreign residents and
        # foreigners) the century is not encoded.
        century =
          case d[0]
          when 1, 2 then 1900
          when 3, 4 then 1800
          when 5, 6 then 2000
          end
        # With a known century the full date (year from positions 2-3) must exist; without one
        # the month and day only need to exist in some year, 29 February included.
        date_ok =
          if century
            is_calendar_date(century + field(s[1...3]), month, day)
          else
            is_month_day(month, day)
          end
        # An impossible date is reported as Date.
        return :date unless date_ok

        # The check uses the fixed key 279146358279 as weights over the first twelve digits,
        # modulo 11.
        remainder = weighted_sum(d, [2, 7, 9, 1, 4, 6, 3, 5, 8, 2, 7, 9]) % 11
        # A remainder of 10 is written as 1; otherwise the remainder itself is the check digit,
        # which must match position 13 (else Checksum).
        (remainder == 10 ? 1 : remainder) == d[12] ? nil : :checksum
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

      # The sum of each digit times its weight, over as many digits as both lists have.
      #
      # @param digits [Array<Integer>]
      # @param weights [Array<Integer>]
      # @return [Integer]
      def weighted_sum(digits, weights)
        digits.first(weights.length).each_with_index.sum { |d, i| d * weights[i] }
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
