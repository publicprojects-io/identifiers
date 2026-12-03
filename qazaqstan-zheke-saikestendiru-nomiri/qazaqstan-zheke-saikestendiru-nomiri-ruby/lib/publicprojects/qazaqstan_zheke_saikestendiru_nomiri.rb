# frozen_string_literal: true

require_relative "qazaqstan_zheke_saikestendiru_nomiri/version"

# The Public Projects family of national-identifier validators. Each gem of the family defines
# one module inside this namespace, so any number of them can be loaded together.
module PublicProjects
  # Validate the Individual Identification Number (IIN) of Kazakhstan (Жеке сәйкестендіру нөмірі,
  # ЖСН (Jeke säikestendıru nömırı)).
  #
  # Twelve digits: the date of birth as YYMMDD, a digit for century and sex, a four-digit serial and
  # a check digit. The check digit is the sum of the first eleven digits times the weights 1 to 11,
  # modulo 11; if that is 10, repeat with the weights 3, 4, 5, 6, 7, 8, 9, 10, 11, 1, 2, and if it
  # is 10 again the number is not issued.
  #
  # Twelve digits: YYMMDD, a century-and-sex digit 1 to 6 (1 and 2 the 1800s, 3 and 4 the 1900s, 5
  # and 6 the 2000s), four more digits, and a check: the first eleven digits times 1 to 11 modulo
  # 11, or when that is 10 times 3 to 11, 1, 2 modulo 11; a check of 10 again is never issued.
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
  #   require "publicprojects/qazaqstan_zheke_saikestendiru_nomiri"
  #
  #   PublicProjects::QazaqstanZhekeSaikestendiruNomiri.validate("950101300016") # => nil
  #   number = PublicProjects::QazaqstanZhekeSaikestendiruNomiri::Identifier.parse("950101300016")
  #   number.value # => "950101300016"
  #
  # This gem is the Ruby twin of the Rust crate qazaqstan-zheke-saikestendiru-nomiri: same rules,
  # same error kinds, same worked examples. The contract is in spec/index.md.
  module QazaqstanZhekeSaikestendiruNomiri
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

    # Raised by Identifier.parse for a value that QazaqstanZhekeSaikestendiruNomiri.validate
    # rejects.
    #
    # Its {#kind} names the rule broken and its message is that kind's description (see
    # {QazaqstanZhekeSaikestendiruNomiri.describe}); neither contains any part of the input, so it
    # is safe to log.
    class Error < ArgumentError
      # @return [Symbol] the rule the value broke, one of {KINDS}.
      attr_reader :kind

      # @param kind [Symbol] one of {KINDS}.
      # @raise [ArgumentError] if +kind+ is not one of {KINDS}.
      def initialize(kind)
        @kind = kind
        super(QazaqstanZhekeSaikestendiruNomiri.describe(kind))
      end
    end

    # A Individual Identification Number (IIN) (Kazakhstan) that has passed
    # QazaqstanZhekeSaikestendiruNomiri.validate, held in its compact form.
    #
    # Twelve digits: YYMMDD, a century-and-sex digit 1 to 6 (1 and 2 the 1800s, 3 and 4 the 1900s, 5
    # and 6 the 2000s), four more digits, and a check: the first eleven digits times 1 to 11 modulo
    # 11, or when that is 10 times 3 to 11, 1, 2 modulo 11; a check of 10 again is never issued.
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
        QazaqstanZhekeSaikestendiruNomiri.valid?(value) ? new(value) : nil
      end

      # Validate +value+ and keep its compact form.
      #
      # @param value [String]
      # @raise [Error] naming the first rule broken.
      # @raise [TypeError] if +value+ is not a String.
      def initialize(value)
        kind = QazaqstanZhekeSaikestendiruNomiri.validate(value)
        raise Error, kind if kind

        @value = QazaqstanZhekeSaikestendiruNomiri.compact(value).freeze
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
      # Validate a Individual Identification Number (IIN) (Kazakhstan). The value is first reduced
      # to its compact form; the rules then run in order and the first one broken is returned.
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
        # An IIN is twelve digits.
        shape = check_digits(s, 12)
        return shape if shape

        d = digits_of(s)
        # Digit 7 encodes century and sex (odd male, even female); only 1 to 6 exist, else
        # Structure.
        return :structure unless d[6].between?(1, 6)

        # Map 1-2 to 1800, 3-4 to 1900 and 5-6 to 2000.
        century = 1800 + ((d[6] - 1) / 2 * 100)
        # Digits 1-6 are YYMMDD (1-2 year, 3-4 month, 5-6 day). With the century known the full
        # date, leap years included, can be checked; an impossible date is Date.
        year = century + field(s[0...2])
        return :date unless is_calendar_date(year, field(s[2...4]), field(s[4...6]))

        # First pass: the first eleven digits weighted 1 to 11, modulo 11.
        check = weighted_sum(d, [1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11]) % 11
        # A result of 10 does not fit one digit, so a second pass uses the weights shifted by two
        # (3 to 11, then 1, 2).
        check = weighted_sum(d, [3, 4, 5, 6, 7, 8, 9, 10, 11, 1, 2]) % 11 if check == 10
        # If the second pass also gives 10 the number is never issued; otherwise digit 12 must equal
        # the check. Either failure is Checksum.
        check != 10 && check == d[11] ? nil : :checksum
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
    end
  end
end
