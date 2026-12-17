<?php

declare(strict_types=1);

namespace PublicProjects\RomaniaPasaport\Tests;

use PHPUnit\Framework\Attributes\DataProvider;
use PHPUnit\Framework\TestCase;
use PublicProjects\RomaniaPasaport\ErrorKind;
use PublicProjects\RomaniaPasaport\IdentifierException;
use PublicProjects\RomaniaPasaport\RomaniaPasaport;

final class RomaniaPasaportTest extends TestCase
{
    /**
     * Every worked example in spec/index.md, with its documented result (null when valid).
     *
     * @return list<array{string, ?ErrorKind}>
     */
    public static function worked(): array
    {
        return [
            ['AB123456', null],
            ['AB12345', ErrorKind::Length],
            ['0B123456', ErrorKind::Structure],
            ['§B123456', ErrorKind::Characters],
        ];
    }

    /**
     * Asserts the result of validate for one value; a null expected kind means valid.
     */
    private function expect(string $value, ?ErrorKind $expected): void
    {
        self::assertSame($expected, RomaniaPasaport::validate($value), $value);
    }

    public function testExampleIsValidAndEveryConstructorAgrees(): void
    {
        $this->expect('AB123456', null);
        self::assertTrue(RomaniaPasaport::isValid('AB123456'));
        $id = RomaniaPasaport::parse('AB123456');
        self::assertSame(RomaniaPasaport::compact('AB123456'), $id->value());
        self::assertSame('AB123456', $id->value());
        self::assertSame($id->value(), (string) $id);
        $again = RomaniaPasaport::tryParse('AB123456');
        self::assertNotNull($again);
        self::assertTrue($id->equals($again));
        self::assertTrue($id->equals(RomaniaPasaport::parse(RomaniaPasaport::compact('AB123456'))));
        self::assertFalse($id->equals($id->value()));
        self::assertSame('"AB123456"', json_encode($id, JSON_UNESCAPED_UNICODE | JSON_UNESCAPED_SLASHES));
    }

    #[DataProvider('worked')]
    public function testWorkedExamples(string $value, ?ErrorKind $expected): void
    {
        $this->expect($value, $expected);
        self::assertSame($expected === null, RomaniaPasaport::isValid($value));
        if ($expected === null) {
            self::assertSame(RomaniaPasaport::compact($value), RomaniaPasaport::parse($value)->value());
        } else {
            try {
                RomaniaPasaport::parse($value);
                self::fail('parse accepted an invalid value');
            } catch (IdentifierException $e) {
                self::assertSame($expected, $e->kind());
            }
            self::assertNull(RomaniaPasaport::tryParse($value));
        }
    }

    #[DataProvider('worked')]
    public function testCompactIsIdempotent(string $value, ?ErrorKind $expected): void
    {
        $once = RomaniaPasaport::compact($value);
        self::assertSame($once, RomaniaPasaport::compact($once));
        $this->expect($once, $expected);
    }

    public function testValidationIsTotal(): void
    {
        $chars = preg_split('//u', 'AB123456', -1, PREG_SPLIT_NO_EMPTY);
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
            $result = RomaniaPasaport::validate($value);
            self::assertSame($result === null, RomaniaPasaport::isValid($value));
            $once = RomaniaPasaport::compact($value);
            self::assertSame($once, RomaniaPasaport::compact($once));
            self::assertSame($result, RomaniaPasaport::validate($once));
        }
    }

    public function testErrorsNameTheRuleAndNeverEchoTheInput(): void
    {
        $this->expect('§B123456', ErrorKind::Characters);
        try {
            RomaniaPasaport::parse('§B123456');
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
        $this->expect('AB12345', ErrorKind::Length);
        $this->expect('0B123456', ErrorKind::Structure);
    }
}
