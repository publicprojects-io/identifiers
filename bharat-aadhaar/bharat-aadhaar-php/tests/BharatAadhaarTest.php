<?php

declare(strict_types=1);

namespace PublicProjects\BharatAadhaar\Tests;

use PHPUnit\Framework\Attributes\DataProvider;
use PHPUnit\Framework\TestCase;
use PublicProjects\BharatAadhaar\ErrorKind;
use PublicProjects\BharatAadhaar\IdentifierException;
use PublicProjects\BharatAadhaar\BharatAadhaar;

final class BharatAadhaarTest extends TestCase
{
    /**
     * Every worked example in spec/index.md, with its documented result (null when valid).
     *
     * @return list<array{string, ?ErrorKind}>
     */
    public static function worked(): array
    {
        return [
            ['2341 2341 2346', null],
            ['2345678901', ErrorKind::Length],
            ['23456789012x', ErrorKind::Characters],
            ['1341 2341 2346', ErrorKind::Structure],
            ['2341 2341 2345', ErrorKind::Checksum],
            ['§341 2341 2346', ErrorKind::Characters],
        ];
    }

    /**
     * Asserts the result of validate for one value; a null expected kind means valid.
     */
    private function expect(string $value, ?ErrorKind $expected): void
    {
        self::assertSame($expected, BharatAadhaar::validate($value), $value);
    }

    public function testExampleIsValidAndEveryConstructorAgrees(): void
    {
        $this->expect('2341 2341 2346', null);
        self::assertTrue(BharatAadhaar::isValid('2341 2341 2346'));
        $id = BharatAadhaar::parse('2341 2341 2346');
        self::assertSame(BharatAadhaar::compact('2341 2341 2346'), $id->value());
        self::assertSame('234123412346', $id->value());
        self::assertSame($id->value(), (string) $id);
        $again = BharatAadhaar::tryParse('2341 2341 2346');
        self::assertNotNull($again);
        self::assertTrue($id->equals($again));
        self::assertTrue($id->equals(BharatAadhaar::parse(BharatAadhaar::compact('2341 2341 2346'))));
        self::assertFalse($id->equals($id->value()));
        self::assertSame('"234123412346"', json_encode($id, JSON_UNESCAPED_UNICODE | JSON_UNESCAPED_SLASHES));
    }

    #[DataProvider('worked')]
    public function testWorkedExamples(string $value, ?ErrorKind $expected): void
    {
        $this->expect($value, $expected);
        self::assertSame($expected === null, BharatAadhaar::isValid($value));
        if ($expected === null) {
            self::assertSame(BharatAadhaar::compact($value), BharatAadhaar::parse($value)->value());
        } else {
            try {
                BharatAadhaar::parse($value);
                self::fail('parse accepted an invalid value');
            } catch (IdentifierException $e) {
                self::assertSame($expected, $e->kind());
            }
            self::assertNull(BharatAadhaar::tryParse($value));
        }
    }

    #[DataProvider('worked')]
    public function testCompactIsIdempotent(string $value, ?ErrorKind $expected): void
    {
        $once = BharatAadhaar::compact($value);
        self::assertSame($once, BharatAadhaar::compact($once));
        $this->expect($once, $expected);
    }

    public function testValidationIsTotal(): void
    {
        $chars = preg_split('//u', '2341 2341 2346', -1, PREG_SPLIT_NO_EMPTY);
        self::assertIsArray($chars);
        $n = count($chars);
        $values = [];
        for ($i = 0; $i < $n; $i++) {
            foreach (['é', '€', '𝟘', "\0", 'a', 'Z', '-', ' '] as $replacement) {
                $copy = $chars;
                $copy[$i] = $replacement;
                $values[] = implode('', $copy);
            }
        }
        for ($i = 0; $i + 1 < $n; $i++) {
            foreach (['é', 'ß', 'Ñ', '𝟘'] as $replacement) {
                $values[] = implode('', array_slice($chars, 0, $i)) . $replacement . implode('', array_slice($chars, $i + 2));
            }
        }
        for ($k = 0; $k < 40; $k++) {
            foreach (['0', '9', 'A', 'é', '€', '§'] as $c) {
                $values[] = str_repeat($c, $k);
            }
        }
        // Invalid UTF-8 is a PHP string too.
        $values[] = "\xff\xfe";
        foreach ($values as $value) {
            $result = BharatAadhaar::validate($value);
            self::assertSame($result === null, BharatAadhaar::isValid($value));
            $once = BharatAadhaar::compact($value);
            self::assertSame($once, BharatAadhaar::compact($once));
            self::assertSame($result, BharatAadhaar::validate($once));
        }
    }

    public function testErrorsNameTheRuleAndNeverEchoTheInput(): void
    {
        $this->expect('§341 2341 2346', ErrorKind::Characters);
        try {
            BharatAadhaar::parse('§341 2341 2346');
            self::fail('parse accepted an invalid value');
        } catch (IdentifierException $e) {
            self::assertSame(ErrorKind::Characters, $e->kind());
            self::assertSame(ErrorKind::Characters->description(), $e->getMessage());
            self::assertStringNotContainsString('§', $e->getMessage());
        }
        self::assertSame('the check digit or check letter does not match', ErrorKind::Checksum->description());
        self::assertSame(
            [ErrorKind::Characters, ErrorKind::Length, ErrorKind::Checksum, ErrorKind::Date, ErrorKind::Structure],
            ErrorKind::cases(),
        );
        foreach (ErrorKind::cases() as $kind) {
            self::assertSame($kind->name, $kind->value);
        }
    }

    // Scheme-specific cases, ported from the Rust crate's tests.

    public function testRejectsALeadingOneAndAWrongCheck(): void
    {
        // A leading 1 is never issued, so the structure rule fires before the checksum is computed.
        $this->expect('1341 2341 2346', ErrorKind::Structure);
        // The example number with its last digit changed fails the Verhoeff check.
        $this->expect('2341 2341 2345', ErrorKind::Checksum);
    }
}
