<?php

declare(strict_types=1);

namespace PublicProjects\SingaporeNationalRegistrationIdentityCard\Tests;

use PHPUnit\Framework\Attributes\DataProvider;
use PHPUnit\Framework\TestCase;
use PublicProjects\SingaporeNationalRegistrationIdentityCard\ErrorKind;
use PublicProjects\SingaporeNationalRegistrationIdentityCard\IdentifierException;
use PublicProjects\SingaporeNationalRegistrationIdentityCard\SingaporeNationalRegistrationIdentityCard;

final class SingaporeNationalRegistrationIdentityCardTest extends TestCase
{
    /**
     * Every worked example in spec/index.md, with its documented result (null when valid).
     *
     * @return list<array{string, ?ErrorKind}>
     */
    public static function worked(): array
    {
        return [
            ['S1234567D', null],
            ['T1234567J', null],
            ['F1234567N', null],
            ['G1234567X', null],
            ['S1234567', ErrorKind::Length],
            ['01234567D', ErrorKind::Structure],
            ['F1234567D', ErrorKind::Checksum],
            ['§1234567D', ErrorKind::Characters],
        ];
    }

    /**
     * Asserts the result of validate for one value; a null expected kind means valid.
     */
    private function expect(string $value, ?ErrorKind $expected): void
    {
        self::assertSame($expected, SingaporeNationalRegistrationIdentityCard::validate($value), $value);
    }

    public function testExampleIsValidAndEveryConstructorAgrees(): void
    {
        $this->expect('S1234567D', null);
        self::assertTrue(SingaporeNationalRegistrationIdentityCard::isValid('S1234567D'));
        $id = SingaporeNationalRegistrationIdentityCard::parse('S1234567D');
        self::assertSame(SingaporeNationalRegistrationIdentityCard::compact('S1234567D'), $id->value());
        self::assertSame('S1234567D', $id->value());
        self::assertSame($id->value(), (string) $id);
        $again = SingaporeNationalRegistrationIdentityCard::tryParse('S1234567D');
        self::assertNotNull($again);
        self::assertTrue($id->equals($again));
        self::assertTrue($id->equals(SingaporeNationalRegistrationIdentityCard::parse(SingaporeNationalRegistrationIdentityCard::compact('S1234567D'))));
        self::assertFalse($id->equals($id->value()));
        self::assertSame('"S1234567D"', json_encode($id, JSON_UNESCAPED_UNICODE | JSON_UNESCAPED_SLASHES));
    }

    #[DataProvider('worked')]
    public function testWorkedExamples(string $value, ?ErrorKind $expected): void
    {
        $this->expect($value, $expected);
        self::assertSame($expected === null, SingaporeNationalRegistrationIdentityCard::isValid($value));
        if ($expected === null) {
            self::assertSame(SingaporeNationalRegistrationIdentityCard::compact($value), SingaporeNationalRegistrationIdentityCard::parse($value)->value());
        } else {
            try {
                SingaporeNationalRegistrationIdentityCard::parse($value);
                self::fail('parse accepted an invalid value');
            } catch (IdentifierException $e) {
                self::assertSame($expected, $e->kind());
            }
            self::assertNull(SingaporeNationalRegistrationIdentityCard::tryParse($value));
        }
    }

    #[DataProvider('worked')]
    public function testCompactIsIdempotent(string $value, ?ErrorKind $expected): void
    {
        $once = SingaporeNationalRegistrationIdentityCard::compact($value);
        self::assertSame($once, SingaporeNationalRegistrationIdentityCard::compact($once));
        $this->expect($once, $expected);
    }

    public function testValidationIsTotal(): void
    {
        $chars = preg_split('//u', 'S1234567D', -1, PREG_SPLIT_NO_EMPTY);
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
            $result = SingaporeNationalRegistrationIdentityCard::validate($value);
            self::assertSame($result === null, SingaporeNationalRegistrationIdentityCard::isValid($value));
            $once = SingaporeNationalRegistrationIdentityCard::compact($value);
            self::assertSame($once, SingaporeNationalRegistrationIdentityCard::compact($once));
            self::assertSame($result, SingaporeNationalRegistrationIdentityCard::validate($once));
        }
    }

    public function testErrorsNameTheRuleAndNeverEchoTheInput(): void
    {
        $this->expect('§1234567D', ErrorKind::Characters);
        try {
            SingaporeNationalRegistrationIdentityCard::parse('§1234567D');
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
        $this->expect('S1234567', ErrorKind::Length);
        $this->expect('01234567D', ErrorKind::Structure);
        $this->expect('F1234567D', ErrorKind::Checksum);
    }
}
