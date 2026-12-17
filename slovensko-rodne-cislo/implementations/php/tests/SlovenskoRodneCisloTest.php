<?php

declare(strict_types=1);

namespace PublicProjects\SlovenskoRodneCislo\Tests;

use PHPUnit\Framework\Attributes\DataProvider;
use PHPUnit\Framework\TestCase;
use PublicProjects\SlovenskoRodneCislo\ErrorKind;
use PublicProjects\SlovenskoRodneCislo\IdentifierException;
use PublicProjects\SlovenskoRodneCislo\SlovenskoRodneCislo;

final class SlovenskoRodneCisloTest extends TestCase
{
    /**
     * Every worked example in spec/index.md, with its documented result (null when valid).
     *
     * @return list<array{string, ?ErrorKind}>
     */
    public static function worked(): array
    {
        return [
            ['736028/5163', null],
            ['710319/2745', null],
            ['535319/123', null],
            ['710319/2746', ErrorKind::Checksum],
            ['711319/2745', ErrorKind::Date],
            ['710319/123', ErrorKind::Structure],
            ['71031927', ErrorKind::Length],
            ['530101/123', null],
            ['540101/123', ErrorKind::Structure],
            ['047101/0012', null],
            ['800101/0040', null],
            ['010229/0016', ErrorKind::Date],
            ['736028/5164', ErrorKind::Checksum],
            ['§36028/5163', ErrorKind::Characters],
        ];
    }

    /**
     * Asserts the result of validate for one value; a null expected kind means valid.
     */
    private function expect(string $value, ?ErrorKind $expected): void
    {
        self::assertSame($expected, SlovenskoRodneCislo::validate($value), $value);
    }

    public function testExampleIsValidAndEveryConstructorAgrees(): void
    {
        $this->expect('736028/5163', null);
        self::assertTrue(SlovenskoRodneCislo::isValid('736028/5163'));
        $id = SlovenskoRodneCislo::parse('736028/5163');
        self::assertSame(SlovenskoRodneCislo::compact('736028/5163'), $id->value());
        self::assertSame('7360285163', $id->value());
        self::assertSame($id->value(), (string) $id);
        $again = SlovenskoRodneCislo::tryParse('736028/5163');
        self::assertNotNull($again);
        self::assertTrue($id->equals($again));
        self::assertTrue($id->equals(SlovenskoRodneCislo::parse(SlovenskoRodneCislo::compact('736028/5163'))));
        self::assertFalse($id->equals($id->value()));
        self::assertSame('"7360285163"', json_encode($id, JSON_UNESCAPED_UNICODE | JSON_UNESCAPED_SLASHES));
    }

    #[DataProvider('worked')]
    public function testWorkedExamples(string $value, ?ErrorKind $expected): void
    {
        $this->expect($value, $expected);
        self::assertSame($expected === null, SlovenskoRodneCislo::isValid($value));
        if ($expected === null) {
            self::assertSame(SlovenskoRodneCislo::compact($value), SlovenskoRodneCislo::parse($value)->value());
        } else {
            try {
                SlovenskoRodneCislo::parse($value);
                self::fail('parse accepted an invalid value');
            } catch (IdentifierException $e) {
                self::assertSame($expected, $e->kind());
            }
            self::assertNull(SlovenskoRodneCislo::tryParse($value));
        }
    }

    #[DataProvider('worked')]
    public function testCompactIsIdempotent(string $value, ?ErrorKind $expected): void
    {
        $once = SlovenskoRodneCislo::compact($value);
        self::assertSame($once, SlovenskoRodneCislo::compact($once));
        $this->expect($once, $expected);
    }

    public function testValidationIsTotal(): void
    {
        $chars = preg_split('//u', '736028/5163', -1, PREG_SPLIT_NO_EMPTY);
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
            $result = SlovenskoRodneCislo::validate($value);
            self::assertSame($result === null, SlovenskoRodneCislo::isValid($value));
            $once = SlovenskoRodneCislo::compact($value);
            self::assertSame($once, SlovenskoRodneCislo::compact($once));
            self::assertSame($result, SlovenskoRodneCislo::validate($once));
        }
    }

    public function testErrorsNameTheRuleAndNeverEchoTheInput(): void
    {
        $this->expect('§36028/5163', ErrorKind::Characters);
        try {
            SlovenskoRodneCislo::parse('§36028/5163');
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

    public function testChecksNineDigitOverflowMonthAndMod11(): void
    {
        $this->expect('530101/123', null);
        $this->expect('540101/123', ErrorKind::Structure);
        $this->expect('047101/0012', null);
        $this->expect('800101/0040', null);
        $this->expect('010229/0016', ErrorKind::Date);
        $this->expect('736028/5164', ErrorKind::Checksum);
    }
}
