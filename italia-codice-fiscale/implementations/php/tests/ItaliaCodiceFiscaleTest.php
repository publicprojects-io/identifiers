<?php

declare(strict_types=1);

namespace PublicProjects\ItaliaCodiceFiscale\Tests;

use PHPUnit\Framework\Attributes\DataProvider;
use PHPUnit\Framework\TestCase;
use PublicProjects\ItaliaCodiceFiscale\ErrorKind;
use PublicProjects\ItaliaCodiceFiscale\IdentifierException;
use PublicProjects\ItaliaCodiceFiscale\ItaliaCodiceFiscale;

final class ItaliaCodiceFiscaleTest extends TestCase
{
    /**
     * Every worked example in spec/index.md, with its documented result (null when valid).
     *
     * @return list<array{string, ?ErrorKind}>
     */
    public static function worked(): array
    {
        return [
            ['RSSMRA85T10A562S', null],
            ['RSSMRA85T10A562T', ErrorKind::Checksum],
            ['RSSMRA85F10A562S', ErrorKind::Date],
            ['RSSMRA85T32A562S', ErrorKind::Date],
            ['1SSMRA85T10A562S', ErrorKind::Structure],
            ['RSSMRA85T10A562', ErrorKind::Length],
            ['rssmra85t10a562s', ErrorKind::Characters],
            ['RSSMRA62B25E205I', null],
            ['RSSMRA62B25E205Y', ErrorKind::Checksum],
            ['RSSMRA85T50A562W', null],
            ['RSSMRA85T10A56NH', null],
            ['RSSMRA85G10A562S', ErrorKind::Date],
            ['RSSMRA85B70A562S', ErrorKind::Date],
            ['RSSMRA85T101562S', ErrorKind::Structure],
            ['§SSMRA85T10A562S', ErrorKind::Characters],
        ];
    }

    /**
     * Asserts the result of validate for one value; a null expected kind means valid.
     */
    private function expect(string $value, ?ErrorKind $expected): void
    {
        self::assertSame($expected, ItaliaCodiceFiscale::validate($value), $value);
    }

    public function testExampleIsValidAndEveryConstructorAgrees(): void
    {
        $this->expect('RSSMRA85T10A562S', null);
        self::assertTrue(ItaliaCodiceFiscale::isValid('RSSMRA85T10A562S'));
        $id = ItaliaCodiceFiscale::parse('RSSMRA85T10A562S');
        self::assertSame(ItaliaCodiceFiscale::compact('RSSMRA85T10A562S'), $id->value());
        self::assertSame('RSSMRA85T10A562S', $id->value());
        self::assertSame($id->value(), (string) $id);
        $again = ItaliaCodiceFiscale::tryParse('RSSMRA85T10A562S');
        self::assertNotNull($again);
        self::assertTrue($id->equals($again));
        self::assertTrue($id->equals(ItaliaCodiceFiscale::parse(ItaliaCodiceFiscale::compact('RSSMRA85T10A562S'))));
        self::assertFalse($id->equals($id->value()));
        self::assertSame('"RSSMRA85T10A562S"', json_encode($id, JSON_UNESCAPED_UNICODE | JSON_UNESCAPED_SLASHES));
    }

    #[DataProvider('worked')]
    public function testWorkedExamples(string $value, ?ErrorKind $expected): void
    {
        $this->expect($value, $expected);
        self::assertSame($expected === null, ItaliaCodiceFiscale::isValid($value));
        if ($expected === null) {
            self::assertSame(ItaliaCodiceFiscale::compact($value), ItaliaCodiceFiscale::parse($value)->value());
        } else {
            try {
                ItaliaCodiceFiscale::parse($value);
                self::fail('parse accepted an invalid value');
            } catch (IdentifierException $e) {
                self::assertSame($expected, $e->kind());
            }
            self::assertNull(ItaliaCodiceFiscale::tryParse($value));
        }
    }

    #[DataProvider('worked')]
    public function testCompactIsIdempotent(string $value, ?ErrorKind $expected): void
    {
        $once = ItaliaCodiceFiscale::compact($value);
        self::assertSame($once, ItaliaCodiceFiscale::compact($once));
        $this->expect($once, $expected);
    }

    public function testValidationIsTotal(): void
    {
        $chars = preg_split('//u', 'RSSMRA85T10A562S', -1, PREG_SPLIT_NO_EMPTY);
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
            $result = ItaliaCodiceFiscale::validate($value);
            self::assertSame($result === null, ItaliaCodiceFiscale::isValid($value));
            $once = ItaliaCodiceFiscale::compact($value);
            self::assertSame($once, ItaliaCodiceFiscale::compact($once));
            self::assertSame($result, ItaliaCodiceFiscale::validate($once));
        }
    }

    public function testErrorsNameTheRuleAndNeverEchoTheInput(): void
    {
        $this->expect('§SSMRA85T10A562S', ErrorKind::Characters);
        try {
            ItaliaCodiceFiscale::parse('§SSMRA85T10A562S');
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
        $this->expect('RSSMRA62B25E205I', null);
        $this->expect('RSSMRA62B25E205Y', ErrorKind::Checksum);
    }

    public function testChecksFemaleDayAndOmocodia(): void
    {
        $this->expect('RSSMRA85T50A562W', null);
        $this->expect('RSSMRA85T10A56NH', null);
        $this->expect('RSSMRA85G10A562S', ErrorKind::Date);
        $this->expect('RSSMRA85B70A562S', ErrorKind::Date);
        $this->expect('RSSMRA85T101562S', ErrorKind::Structure);
    }
}
