<?php

declare(strict_types=1);

namespace PublicProjects\BharatAyushmanBharatHealthAccountNumber\Tests;

use PHPUnit\Framework\Attributes\DataProvider;
use PHPUnit\Framework\TestCase;
use PublicProjects\BharatAyushmanBharatHealthAccountNumber\ErrorKind;
use PublicProjects\BharatAyushmanBharatHealthAccountNumber\IdentifierException;
use PublicProjects\BharatAyushmanBharatHealthAccountNumber\BharatAyushmanBharatHealthAccountNumber;

final class BharatAyushmanBharatHealthAccountNumberTest extends TestCase
{
    /**
     * Every worked example in spec/index.md, with its documented result (null when valid).
     *
     * @return list<array{string, ?ErrorKind}>
     */
    public static function worked(): array
    {
        return [
            ['12-3456-7890-1234', null],
            ['1234567890123', ErrorKind::Length],
            ['§2-3456-7890-1234', ErrorKind::Characters],
        ];
    }

    /**
     * Asserts the result of validate for one value; a null expected kind means valid.
     */
    private function expect(string $value, ?ErrorKind $expected): void
    {
        self::assertSame($expected, BharatAyushmanBharatHealthAccountNumber::validate($value), $value);
    }

    public function testExampleIsValidAndEveryConstructorAgrees(): void
    {
        $this->expect('12-3456-7890-1234', null);
        self::assertTrue(BharatAyushmanBharatHealthAccountNumber::isValid('12-3456-7890-1234'));
        $id = BharatAyushmanBharatHealthAccountNumber::parse('12-3456-7890-1234');
        self::assertSame(BharatAyushmanBharatHealthAccountNumber::compact('12-3456-7890-1234'), $id->value());
        self::assertSame('12345678901234', $id->value());
        self::assertSame($id->value(), (string) $id);
        $again = BharatAyushmanBharatHealthAccountNumber::tryParse('12-3456-7890-1234');
        self::assertNotNull($again);
        self::assertTrue($id->equals($again));
        self::assertTrue($id->equals(BharatAyushmanBharatHealthAccountNumber::parse(BharatAyushmanBharatHealthAccountNumber::compact('12-3456-7890-1234'))));
        self::assertFalse($id->equals($id->value()));
        self::assertSame('"12345678901234"', json_encode($id, JSON_UNESCAPED_UNICODE | JSON_UNESCAPED_SLASHES));
    }

    #[DataProvider('worked')]
    public function testWorkedExamples(string $value, ?ErrorKind $expected): void
    {
        $this->expect($value, $expected);
        self::assertSame($expected === null, BharatAyushmanBharatHealthAccountNumber::isValid($value));
        if ($expected === null) {
            self::assertSame(BharatAyushmanBharatHealthAccountNumber::compact($value), BharatAyushmanBharatHealthAccountNumber::parse($value)->value());
        } else {
            try {
                BharatAyushmanBharatHealthAccountNumber::parse($value);
                self::fail('parse accepted an invalid value');
            } catch (IdentifierException $e) {
                self::assertSame($expected, $e->kind());
            }
            self::assertNull(BharatAyushmanBharatHealthAccountNumber::tryParse($value));
        }
    }

    #[DataProvider('worked')]
    public function testCompactIsIdempotent(string $value, ?ErrorKind $expected): void
    {
        $once = BharatAyushmanBharatHealthAccountNumber::compact($value);
        self::assertSame($once, BharatAyushmanBharatHealthAccountNumber::compact($once));
        $this->expect($once, $expected);
    }

    public function testValidationIsTotal(): void
    {
        $chars = preg_split('//u', '12-3456-7890-1234', -1, PREG_SPLIT_NO_EMPTY);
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
            $result = BharatAyushmanBharatHealthAccountNumber::validate($value);
            self::assertSame($result === null, BharatAyushmanBharatHealthAccountNumber::isValid($value));
            $once = BharatAyushmanBharatHealthAccountNumber::compact($value);
            self::assertSame($once, BharatAyushmanBharatHealthAccountNumber::compact($once));
            self::assertSame($result, BharatAyushmanBharatHealthAccountNumber::validate($once));
        }
    }

    public function testErrorsNameTheRuleAndNeverEchoTheInput(): void
    {
        $this->expect('§2-3456-7890-1234', ErrorKind::Characters);
        try {
            BharatAyushmanBharatHealthAccountNumber::parse('§2-3456-7890-1234');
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
        $this->expect('1234567890123', ErrorKind::Length);
    }
}
