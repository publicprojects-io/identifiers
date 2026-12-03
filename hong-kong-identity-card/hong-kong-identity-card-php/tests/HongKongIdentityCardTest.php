<?php

declare(strict_types=1);

namespace PublicProjects\HongKongIdentityCard\Tests;

use PHPUnit\Framework\Attributes\DataProvider;
use PHPUnit\Framework\TestCase;
use PublicProjects\HongKongIdentityCard\ErrorKind;
use PublicProjects\HongKongIdentityCard\IdentifierException;
use PublicProjects\HongKongIdentityCard\HongKongIdentityCard;

final class HongKongIdentityCardTest extends TestCase
{
    /**
     * Every worked example in spec/index.md, with its documented result (null when valid).
     *
     * @return list<array{string, ?ErrorKind}>
     */
    public static function worked(): array
    {
        return [
            ['A123456(3)', null],
            ['A1234563', null],
            ['A123456(4)', ErrorKind::Checksum],
            ['123456AB(3)', ErrorKind::Structure],
            ['A12345(3)', ErrorKind::Length],
            ['a123456(3)', ErrorKind::Characters],
            ['AB123402(A)', null],
            ['A123404(0)', null],
            ['ABC12345(6)', ErrorKind::Structure],
            ['A123456(B)', ErrorKind::Structure],
            ['§123456(3)', ErrorKind::Characters],
        ];
    }

    /**
     * Asserts the result of validate for one value; a null expected kind means valid.
     */
    private function expect(string $value, ?ErrorKind $expected): void
    {
        self::assertSame($expected, HongKongIdentityCard::validate($value), $value);
    }

    public function testExampleIsValidAndEveryConstructorAgrees(): void
    {
        $this->expect('A123456(3)', null);
        self::assertTrue(HongKongIdentityCard::isValid('A123456(3)'));
        $id = HongKongIdentityCard::parse('A123456(3)');
        self::assertSame(HongKongIdentityCard::compact('A123456(3)'), $id->value());
        self::assertSame('A1234563', $id->value());
        self::assertSame($id->value(), (string) $id);
        $again = HongKongIdentityCard::tryParse('A123456(3)');
        self::assertNotNull($again);
        self::assertTrue($id->equals($again));
        self::assertTrue($id->equals(HongKongIdentityCard::parse(HongKongIdentityCard::compact('A123456(3)'))));
        self::assertFalse($id->equals($id->value()));
        self::assertSame('"A1234563"', json_encode($id, JSON_UNESCAPED_UNICODE | JSON_UNESCAPED_SLASHES));
    }

    #[DataProvider('worked')]
    public function testWorkedExamples(string $value, ?ErrorKind $expected): void
    {
        $this->expect($value, $expected);
        self::assertSame($expected === null, HongKongIdentityCard::isValid($value));
        if ($expected === null) {
            self::assertSame(HongKongIdentityCard::compact($value), HongKongIdentityCard::parse($value)->value());
        } else {
            try {
                HongKongIdentityCard::parse($value);
                self::fail('parse accepted an invalid value');
            } catch (IdentifierException $e) {
                self::assertSame($expected, $e->kind());
            }
            self::assertNull(HongKongIdentityCard::tryParse($value));
        }
    }

    #[DataProvider('worked')]
    public function testCompactIsIdempotent(string $value, ?ErrorKind $expected): void
    {
        $once = HongKongIdentityCard::compact($value);
        self::assertSame($once, HongKongIdentityCard::compact($once));
        $this->expect($once, $expected);
    }

    public function testValidationIsTotal(): void
    {
        $chars = preg_split('//u', 'A123456(3)', -1, PREG_SPLIT_NO_EMPTY);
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
            $result = HongKongIdentityCard::validate($value);
            self::assertSame($result === null, HongKongIdentityCard::isValid($value));
            $once = HongKongIdentityCard::compact($value);
            self::assertSame($once, HongKongIdentityCard::compact($once));
            self::assertSame($result, HongKongIdentityCard::validate($once));
        }
    }

    public function testErrorsNameTheRuleAndNeverEchoTheInput(): void
    {
        $this->expect('§123456(3)', ErrorKind::Characters);
        try {
            HongKongIdentityCard::parse('§123456(3)');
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

    public function testChecksOneAndTwoLetterPrefixes(): void
    {
        $this->expect('A123456(3)', null);
        $this->expect('AB123402(A)', null);
        $this->expect('A123404(0)', null);
        $this->expect('ABC12345(6)', ErrorKind::Structure);
        $this->expect('A123456(B)', ErrorKind::Structure);
        $this->expect('A123456(4)', ErrorKind::Checksum);
    }
}
