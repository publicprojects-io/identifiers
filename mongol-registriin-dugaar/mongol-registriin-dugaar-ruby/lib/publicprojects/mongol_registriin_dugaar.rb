# frozen_string_literal: true

require_relative "mongol_registriin_dugaar/version"

# The Public Projects family of national-identifier validators. Each gem of the family defines
# one module inside this namespace, so any number of them can be loaded together.
module PublicProjects
  # Validate the Civil Registration Number of Mongolia (Регистрийн дугаар (Registriin dugaar)).
  #
  # Two Mongolian Cyrillic letters for the place of registration, then eight digits: the date of
  # birth as YYMMDD, with 20 added to the month for a birth in 2000 or later, a sex digit (odd male,
  # even female) and a control digit whose algorithm is not published.
  #
  # Two Mongolian Cyrillic upper-case letters for the place of registration, then eight digits: the
  # date of birth as YYMMDD (20 is added to the month for a birth in 2000 or later), a sex digit
  # (odd male, even female) and a control digit whose algorithm is not published.
  #
  # The rules are tried in order and the first one broken is reported:
  #
  # - +:characters+: a character outside the identifier's alphabet, such as a letter where only
  #   digits belong, a lower-case letter, or a symbol.
  # - +:length+: too few or too many characters once separators are removed.
  # - +:structure+: a rule of the scheme is broken, such as an unassigned prefix, a reserved
  #   block, a region code that does not exist, or a serial that is never issued.
  # - +:date+: the embedded date of birth is not a real calendar date.
  #
  # Nothing is repaired: a value is never trimmed to length, padded, re-cased or guessed. A value
  # that passes is well formed; it does not prove that the identifier was issued.
  #
  # Input is read as UTF-8. A String in another encoding is converted first, and bytes that are
  # not valid in their encoding never raise: they are read as U+FFFD, which no scheme accepts.
  #
  # @example
  #   require "publicprojects/mongol_registriin_dugaar"
  #
  #   PublicProjects::MongolRegistriinDugaar.validate("УБ90010112") # => nil
  #   number = PublicProjects::MongolRegistriinDugaar::Identifier.parse("УБ90010112")
  #   number.value # => "УБ90010112"
  #
  # This gem is the Ruby twin of the Rust crate mongol-registriin-dugaar: same rules, same error
  # kinds, same worked examples. The contract is in spec/index.md.
  module MongolRegistriinDugaar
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

    # Raised by Identifier.parse for a value that MongolRegistriinDugaar.validate rejects.
    #
    # Its {#kind} names the rule broken and its message is that kind's description (see
    # {MongolRegistriinDugaar.describe}); neither contains any part of the input, so it is safe to
    # log.
    class Error < ArgumentError
      # @return [Symbol] the rule the value broke, one of {KINDS}.
      attr_reader :kind

      # @param kind [Symbol] one of {KINDS}.
      # @raise [ArgumentError] if +kind+ is not one of {KINDS}.
      def initialize(kind)
        @kind = kind
        super(MongolRegistriinDugaar.describe(kind))
      end
    end

    # A Civil Registration Number (Mongolia) that has passed MongolRegistriinDugaar.validate, held
    # in its compact form.
    #
    # Two Mongolian Cyrillic upper-case letters for the place of registration, then eight digits:
    # the date of birth as YYMMDD (20 is added to the month for a birth in 2000 or later), a sex
    # digit (odd male, even female) and a control digit whose algorithm is not published.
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
        MongolRegistriinDugaar.valid?(value) ? new(value) : nil
      end

      # Validate +value+ and keep its compact form.
      #
      # @param value [String]
      # @raise [Error] naming the first rule broken.
      # @raise [TypeError] if +value+ is not a String.
      def initialize(value)
        kind = MongolRegistriinDugaar.validate(value)
        raise Error, kind if kind

        @value = MongolRegistriinDugaar.compact(value).freeze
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
      # Validate a Civil Registration Number (Mongolia). The value is first reduced to its compact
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
        # The Mongolian Cyrillic upper-case alphabet: the Russian letters plus Ө and Ү
        # (АБВГДЕЁЖЗИЙКЛМНОӨПРСТУҮФХЦЧШЩЪЫЬЭЮЯ).
        letters = "\u0410\u0411\u0412\u0413\u0414\u0415\u0401\u0416\u0417\u0418\u0419\u041A" \
                  "\u041B\u041C\u041D\u041E\u04E8\u041F\u0420\u0421\u0422\u0423\u04AE\u0424" \
                  "\u0425\u0426\u0427\u0428\u0429\u042A\u042B\u042C\u042D\u042E\u042F"
        letter = ->(c) { letters.include?(c) }
        digit = ->(c) { c >= "0" && c <= "9" }
        # A Ruby String indexes characters (code points), as the Rust Vec of chars does.
        chars = s.chars
        # Only ASCII digits and Mongolian Cyrillic upper-case letters may appear (an empty value
        # fails too); anything else is Characters.
        return :characters if chars.empty? || !chars.all? { |c| digit.call(c) || letter.call(c) }
        # Two letters and eight digits: ten characters (not bytes), else Length.
        return :length if chars.length != 10
        # Characters 0-1 are letters and 2-9 digits; anything else is Structure.
        unless letter.call(chars[0]) && letter.call(chars[1]) && chars[2..].all? { |c| digit.call(c) }
          return :structure
        end

        # The eight digits, now ASCII, so positions are those of the Rust bytes.
        d = chars[2..].join
        # A month above 20 marks a birth in 2000 or later; otherwise the 1900s.
        month = field(d[2...4])
        year = month > 20 ? 2000 + field(d[0...2]) : 1900 + field(d[0...2])
        month -= 20 if month > 20
        # The birth date must be a real day, else Date. The control digit is not checked.
        is_calendar_date(year, month, field(d[4...6])) ? nil : :date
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
    end
  end
end
