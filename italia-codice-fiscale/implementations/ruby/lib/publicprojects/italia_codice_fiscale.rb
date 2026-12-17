# frozen_string_literal: true

require_relative "italia_codice_fiscale/version"

# The Public Projects family of national-identifier validators. Each gem of the family defines
# one module inside this namespace, so any number of them can be loaded together.
module PublicProjects
  # Validate the Italian Fiscal Code (CF) of Italy (Codice Fiscale (CF)).
  #
  # Sixteen-character alphanumeric code issued by the Agenzia delle Entrate, derived from surname (3
  # letters), given name (3 letters), date of birth and sex (5 alphanumeric characters with day +40
  # for women), place of birth (4-character Belfiore code), and a final check letter. Example:
  # RSSMRA62B25E205I.
  #
  # Sixteen upper-case characters: surname and name letters, year, a month letter (ABCDEHLMPRST),
  # the day (plus 40 for a woman), the place code, and a check letter from the odd and even position
  # tables modulo 26. In a case of omocodia a digit is replaced by one of LMNPQRSTUV; it is read
  # back before the date is checked.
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
  #   require "publicprojects/italia_codice_fiscale"
  #
  #   PublicProjects::ItaliaCodiceFiscale.validate("RSSMRA85T10A562S") # => nil
  #   number = PublicProjects::ItaliaCodiceFiscale::Identifier.parse("RSSMRA85T10A562S")
  #   number.value # => "RSSMRA85T10A562S"
  #
  # This gem is the Ruby twin of the Rust crate italia-codice-fiscale: same rules, same error kinds,
  # same worked examples. The contract is in spec/index.md.
  module ItaliaCodiceFiscale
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

    # Raised by Identifier.parse for a value that ItaliaCodiceFiscale.validate rejects.
    #
    # Its {#kind} names the rule broken and its message is that kind's description (see
    # {ItaliaCodiceFiscale.describe}); neither contains any part of the input, so it is safe to log.
    class Error < ArgumentError
      # @return [Symbol] the rule the value broke, one of {KINDS}.
      attr_reader :kind

      # @param kind [Symbol] one of {KINDS}.
      # @raise [ArgumentError] if +kind+ is not one of {KINDS}.
      def initialize(kind)
        @kind = kind
        super(ItaliaCodiceFiscale.describe(kind))
      end
    end

    # A Italian Fiscal Code (CF) (Italy) that has passed ItaliaCodiceFiscale.validate, held in its
    # compact form.
    #
    # Sixteen upper-case characters: surname and name letters, year, a month letter (ABCDEHLMPRST),
    # the day (plus 40 for a woman), the place code, and a check letter from the odd and even
    # position tables modulo 26. In a case of omocodia a digit is replaced by one of LMNPQRSTUV; it
    # is read back before the date is checked.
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
        ItaliaCodiceFiscale.valid?(value) ? new(value) : nil
      end

      # Validate +value+ and keep its compact form.
      #
      # @param value [String]
      # @raise [Error] naming the first rule broken.
      # @raise [TypeError] if +value+ is not a String.
      def initialize(value)
        kind = ItaliaCodiceFiscale.validate(value)
        raise Error, kind if kind

        @value = ItaliaCodiceFiscale.compact(value).freeze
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
      # Validate a Italian Fiscal Code (CF) (Italy). The value is first reduced to its compact form;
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

      # The identifier as the validator reads it: separators removed (removes spaces only); nothing
      # else is touched.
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
        # Omocodia: when two people would get the same code, digits are replaced (from the right)
        # by these letters, L standing for 0, M for 1, ... V for 9.
        omocodia = "LMNPQRSTUV"
        # Month letters: A January, B February, C March, D April, E May, H June, L July,
        # M August, P September, R October, S November, T December.
        months = "ABCDEHLMPRST"
        # Values for characters in odd positions (1st, 3rd, ... 15th), indexed by the character's
        # value: 0-9 for the digits 0-9, and 0-25 for the letters A-Z (so the digit 0 and the
        # letter A share the value 1, the digit 1 and B the value 0, and so on). The table is
        # fixed by the decree that defines the code. Even positions use the plain value.
        odd = [
          1, 0, 5, 7, 9, 13, 15, 17, 19, 21, 2, 4, 18,
          20, 11, 3, 6, 8, 12, 14, 16, 10, 22, 25, 24, 23
        ]
        # Only digits and upper-case letters may appear (else Characters).
        return :characters unless is_upper_alnum(s)
        # Always sixteen characters (else Length).
        return :length if s.length != 16

        # A "numeric" position holds a digit or, after omocodia, its replacement letter.
        numeric = ->(c) { (c >= "0" && c <= "9") || omocodia.include?(c) }
        upper = ->(c) { c >= "A" && c <= "Z" }
        # Layout: positions 1-3 surname letters, 4-6 name letters, 7-8 year, 9 month letter,
        # 10-11 day, 12 the letter of the place code, 13-15 its digits, 16 the check letter.
        # A letter where a number belongs, or vice versa, is a Structure error.
        shape = s[0...6].each_char.all?(upper) &&
                numeric.call(s[6]) &&
                numeric.call(s[7]) &&
                upper.call(s[8]) &&
                numeric.call(s[9]) &&
                numeric.call(s[10]) &&
                upper.call(s[11]) &&
                s[12...15].each_char.all?(numeric) &&
                upper.call(s[15])
        return :structure unless shape

        # Read a numeric position back as its digit, undoing any omocodia replacement.
        digit = ->(c) { omocodia.index(c) || (c.ord - 48) }
        # Position 9 must be one of the twelve month letters; any other letter is Date.
        month = months.index(s[8])
        return :date if month.nil?

        # Positions 10-11 are the day of birth.
        day = (digit.call(s[9]) * 10) + digit.call(s[10])
        # Women have 40 added to the day (41-71); remove it to get the real day.
        day -= 40 if day > 40
        # The year in positions 7-8 has no century, so the month (index + 1) and day only need
        # to exist in some year, 29 February included (else Date).
        return :date unless is_month_day(month + 1, day)

        # Check character: sum the first fifteen characters, odd positions (index 0, 2, ...)
        # through the odd table and even positions (index 1, 3, ...) at their plain value. The
        # check is computed on the characters as written, omocodia letters included.
        sum = s[0...15].each_char.each_with_index.sum do |c, i|
          # A digit's value is 0-9, a letter's is its place in the alphabet from 0 (A).
          value = c >= "0" && c <= "9" ? c.ord - 48 : c.ord - 65
          i.even? ? odd[value] : value
        end
        # The sum modulo 26 names the check letter (0 is A, 25 is Z); position 16 must be it.
        s[15].ord - 65 == sum % 26 ? nil : :checksum
      end

      def compact_unchecked(value)
        # Only spaces are removed; letters are not re-cased, so lower case is reported later.
        value.delete(" ")
      end

      # -----------------------------------------------------------------------------------------
      # Private helpers. Each identifier gem carries its own copy of the helpers it uses, so the
      # gems share no code and have no dependencies.

      # True when +s+ is non-empty and every character is an ASCII digit or upper-case letter.
      #
      # @param s [String]
      # @return [Boolean]
      def is_upper_alnum(s)
        s.match?(/\A[0-9A-Z]+\z/)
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
