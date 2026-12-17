<?php

declare(strict_types=1);

namespace PublicProjects\SouthAfricaIdentityNumber\Tests;

use PHPUnit\Framework\Attributes\DataProvider;
use PHPUnit\Framework\TestCase;
use PublicProjects\SouthAfricaIdentityNumber\ErrorKind;
use PublicProjects\SouthAfricaIdentityNumber\IdentifierException;
use PublicProjects\SouthAfricaIdentityNumber\SouthAfricaIdentityNumber;

final class SouthAfricaIdentityNumberTest extends TestCase
{
    /**
     * Every worked example in spec/index.md, with its documented result (null when valid).
     *
     * @return list<array{string, ?ErrorKind}>
     */
    public static function worked(): array
    {
        return [
            ['8001015009087', null],
            ['8001015009086', ErrorKind::Checksum],
            ['8013015009087', ErrorKind::Date],
            ['800101500908', ErrorKind::Length],
            ['800101500908x', ErrorKind::Characters],
            ['8001015009287', ErrorKind::Structure],
            ['§001015009087', ErrorKind::Characters],
        ];
    }

    /**
     * Asserts the result of validate for one value; a null expected kind means valid.
     */
    private function expect(string $value, ?ErrorKind $expected): void
    {
        self::assertSame($expected, SouthAfricaIdentityNumber::validate($value), $value);
    }

    public function testExampleIsValidAndEveryConstructorAgrees(): void
    {
        $this->expect('8001015009087', null);
        self::assertTrue(SouthAfricaIdentityNumber::isValid('8001015009087'));
        $id = SouthAfricaIdentityNumber::parse('8001015009087');
        self::assertSame(SouthAfricaIdentityNumber::compact('8001015009087'), $id->value());
        self::assertSame('8001015009087', $id->value());
        self::assertSame($id->value(), (string) $id);
        $again = SouthAfricaIdentityNumber::tryParse('8001015009087');
        self::assertNotNull($again);
        self::assertTrue($id->equals($again));
        self::assertTrue($id->equals(SouthAfricaIdentityNumber::parse(SouthAfricaIdentityNumber::compact('8001015009087'))));
        self::assertFalse($id->equals($id->value()));
        self::assertSame('"8001015009087"', json_encode($id, JSON_UNESCAPED_UNICODE | JSON_UNESCAPED_SLASHES));
    }

    #[DataProvider('worked')]
    public function testWorkedExamples(string $value, ?ErrorKind $expected): void
    {
        $this->expect($value, $expected);
        self::assertSame($expected === null, SouthAfricaIdentityNumber::isValid($value));
        if ($expected === null) {
            self::assertSame(SouthAfricaIdentityNumber::compact($value), SouthAfricaIdentityNumber::parse($value)->value());
        } else {
            try {
                SouthAfricaIdentityNumber::parse($value);
                self::fail('parse accepted an invalid value');
            } catch (IdentifierException $e) {
                self::assertSame($expected, $e->kind());
            }
            self::assertNull(SouthAfricaIdentityNumber::tryParse($value));
        }
    }

    #[DataProvider('worked')]
    public function testCompactIsIdempotent(string $value, ?ErrorKind $expected): void
    {
        $once = SouthAfricaIdentityNumber::compact($value);
        self::assertSame($once, SouthAfricaIdentityNumber::compact($once));
        $this->expect($once, $expected);
    }

    public function testValidationIsTotal(): void
    {
        $chars = preg_split('//u', '8001015009087', -1, PREG_SPLIT_NO_EMPTY);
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
            $result = SouthAfricaIdentityNumber::validate($value);
            self::assertSame($result === null, SouthAfricaIdentityNumber::isValid($value));
            $once = SouthAfricaIdentityNumber::compact($value);
            self::assertSame($once, SouthAfricaIdentityNumber::compact($once));
            self::assertSame($result, SouthAfricaIdentityNumber::validate($once));
        }
    }

    public function testErrorsNameTheRuleAndNeverEchoTheInput(): void
    {
        $this->expect('§001015009087', ErrorKind::Characters);
        try {
            SouthAfricaIdentityNumber::parse('§001015009087');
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

    public function testCoversWorkedCases(): void
    {
        $this->expect('8001015009287', ErrorKind::Structure);
    }
}
