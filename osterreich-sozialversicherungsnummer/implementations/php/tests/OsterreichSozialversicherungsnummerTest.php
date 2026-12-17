<?php

declare(strict_types=1);

namespace PublicProjects\OsterreichSozialversicherungsnummer\Tests;

use PHPUnit\Framework\Attributes\DataProvider;
use PHPUnit\Framework\TestCase;
use PublicProjects\OsterreichSozialversicherungsnummer\ErrorKind;
use PublicProjects\OsterreichSozialversicherungsnummer\IdentifierException;
use PublicProjects\OsterreichSozialversicherungsnummer\OsterreichSozialversicherungsnummer;

final class OsterreichSozialversicherungsnummerTest extends TestCase
{
    /**
     * Every worked example in spec/index.md, with its documented result (null when valid).
     *
     * @return list<array{string, ?ErrorKind}>
     */
    public static function worked(): array
    {
        return [
            ['1237 010180', null],
            ['1238 010180', ErrorKind::Checksum],
            ['1237 320180', ErrorKind::Date],
            ['1237 01018', ErrorKind::Length],
            ['0237010180', ErrorKind::Structure],
            ['§237 010180', ErrorKind::Characters],
        ];
    }

    /**
     * Asserts the result of validate for one value; a null expected kind means valid.
     */
    private function expect(string $value, ?ErrorKind $expected): void
    {
        self::assertSame($expected, OsterreichSozialversicherungsnummer::validate($value), $value);
    }

    public function testExampleIsValidAndEveryConstructorAgrees(): void
    {
        $this->expect('1237 010180', null);
        self::assertTrue(OsterreichSozialversicherungsnummer::isValid('1237 010180'));
        $id = OsterreichSozialversicherungsnummer::parse('1237 010180');
        self::assertSame(OsterreichSozialversicherungsnummer::compact('1237 010180'), $id->value());
        self::assertSame('1237010180', $id->value());
        self::assertSame($id->value(), (string) $id);
        $again = OsterreichSozialversicherungsnummer::tryParse('1237 010180');
        self::assertNotNull($again);
        self::assertTrue($id->equals($again));
        self::assertTrue($id->equals(OsterreichSozialversicherungsnummer::parse(OsterreichSozialversicherungsnummer::compact('1237 010180'))));
        self::assertFalse($id->equals($id->value()));
        self::assertSame('"1237010180"', json_encode($id, JSON_UNESCAPED_UNICODE | JSON_UNESCAPED_SLASHES));
    }

    #[DataProvider('worked')]
    public function testWorkedExamples(string $value, ?ErrorKind $expected): void
    {
        $this->expect($value, $expected);
        self::assertSame($expected === null, OsterreichSozialversicherungsnummer::isValid($value));
        if ($expected === null) {
            self::assertSame(OsterreichSozialversicherungsnummer::compact($value), OsterreichSozialversicherungsnummer::parse($value)->value());
        } else {
            try {
                OsterreichSozialversicherungsnummer::parse($value);
                self::fail('parse accepted an invalid value');
            } catch (IdentifierException $e) {
                self::assertSame($expected, $e->kind());
            }
            self::assertNull(OsterreichSozialversicherungsnummer::tryParse($value));
        }
    }

    #[DataProvider('worked')]
    public function testCompactIsIdempotent(string $value, ?ErrorKind $expected): void
    {
        $once = OsterreichSozialversicherungsnummer::compact($value);
        self::assertSame($once, OsterreichSozialversicherungsnummer::compact($once));
        $this->expect($once, $expected);
    }

    public function testValidationIsTotal(): void
    {
        $chars = preg_split('//u', '1237 010180', -1, PREG_SPLIT_NO_EMPTY);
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
            $result = OsterreichSozialversicherungsnummer::validate($value);
            self::assertSame($result === null, OsterreichSozialversicherungsnummer::isValid($value));
            $once = OsterreichSozialversicherungsnummer::compact($value);
            self::assertSame($once, OsterreichSozialversicherungsnummer::compact($once));
            self::assertSame($result, OsterreichSozialversicherungsnummer::validate($once));
        }
    }

    public function testErrorsNameTheRuleAndNeverEchoTheInput(): void
    {
        $this->expect('§237 010180', ErrorKind::Characters);
        try {
            OsterreichSozialversicherungsnummer::parse('§237 010180');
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
        $this->expect('0237010180', ErrorKind::Structure);
    }
}
