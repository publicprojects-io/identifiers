<?php

declare(strict_types=1);

namespace PublicProjects\MagyarorszagTajSzam\Tests;

use PHPUnit\Framework\Attributes\DataProvider;
use PHPUnit\Framework\TestCase;
use PublicProjects\MagyarorszagTajSzam\ErrorKind;
use PublicProjects\MagyarorszagTajSzam\IdentifierException;
use PublicProjects\MagyarorszagTajSzam\MagyarorszagTajSzam;

final class MagyarorszagTajSzamTest extends TestCase
{
    /**
     * Every worked example in spec/index.md, with its documented result (null when valid).
     *
     * @return list<array{string, ?ErrorKind}>
     */
    public static function worked(): array
    {
        return [
            ['111 111 110', null],
            ['123 456 788', null],
            ['123 456 789', ErrorKind::Checksum],
            ['123 456 78', ErrorKind::Length],
            ['123 456 78x', ErrorKind::Characters],
            ['111 111 111', ErrorKind::Checksum],
            ['§11 111 110', ErrorKind::Characters],
        ];
    }

    /**
     * Asserts the result of validate for one value; a null expected kind means valid.
     */
    private function expect(string $value, ?ErrorKind $expected): void
    {
        self::assertSame($expected, MagyarorszagTajSzam::validate($value), $value);
    }

    public function testExampleIsValidAndEveryConstructorAgrees(): void
    {
        $this->expect('111 111 110', null);
        self::assertTrue(MagyarorszagTajSzam::isValid('111 111 110'));
        $id = MagyarorszagTajSzam::parse('111 111 110');
        self::assertSame(MagyarorszagTajSzam::compact('111 111 110'), $id->value());
        self::assertSame('111111110', $id->value());
        self::assertSame($id->value(), (string) $id);
        $again = MagyarorszagTajSzam::tryParse('111 111 110');
        self::assertNotNull($again);
        self::assertTrue($id->equals($again));
        self::assertTrue($id->equals(MagyarorszagTajSzam::parse(MagyarorszagTajSzam::compact('111 111 110'))));
        self::assertFalse($id->equals($id->value()));
        self::assertSame('"111111110"', json_encode($id, JSON_UNESCAPED_UNICODE | JSON_UNESCAPED_SLASHES));
    }

    #[DataProvider('worked')]
    public function testWorkedExamples(string $value, ?ErrorKind $expected): void
    {
        $this->expect($value, $expected);
        self::assertSame($expected === null, MagyarorszagTajSzam::isValid($value));
        if ($expected === null) {
            self::assertSame(MagyarorszagTajSzam::compact($value), MagyarorszagTajSzam::parse($value)->value());
        } else {
            try {
                MagyarorszagTajSzam::parse($value);
                self::fail('parse accepted an invalid value');
            } catch (IdentifierException $e) {
                self::assertSame($expected, $e->kind());
            }
            self::assertNull(MagyarorszagTajSzam::tryParse($value));
        }
    }

    #[DataProvider('worked')]
    public function testCompactIsIdempotent(string $value, ?ErrorKind $expected): void
    {
        $once = MagyarorszagTajSzam::compact($value);
        self::assertSame($once, MagyarorszagTajSzam::compact($once));
        $this->expect($once, $expected);
    }

    public function testValidationIsTotal(): void
    {
        $chars = preg_split('//u', '111 111 110', -1, PREG_SPLIT_NO_EMPTY);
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
            $result = MagyarorszagTajSzam::validate($value);
            self::assertSame($result === null, MagyarorszagTajSzam::isValid($value));
            $once = MagyarorszagTajSzam::compact($value);
            self::assertSame($once, MagyarorszagTajSzam::compact($once));
            self::assertSame($result, MagyarorszagTajSzam::validate($once));
        }
    }

    public function testErrorsNameTheRuleAndNeverEchoTheInput(): void
    {
        $this->expect('§11 111 110', ErrorKind::Characters);
        try {
            MagyarorszagTajSzam::parse('§11 111 110');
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

    public function testChecksAlternatingThreeSevenWeights(): void
    {
        $this->expect('111 111 110', null);
        $this->expect('123 456 788', null);
        $this->expect('111 111 111', ErrorKind::Checksum);
    }
}
