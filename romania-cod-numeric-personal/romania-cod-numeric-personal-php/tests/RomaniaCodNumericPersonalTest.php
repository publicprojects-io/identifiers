<?php

declare(strict_types=1);

namespace PublicProjects\RomaniaCodNumericPersonal\Tests;

use PHPUnit\Framework\Attributes\DataProvider;
use PHPUnit\Framework\TestCase;
use PublicProjects\RomaniaCodNumericPersonal\ErrorKind;
use PublicProjects\RomaniaCodNumericPersonal\IdentifierException;
use PublicProjects\RomaniaCodNumericPersonal\RomaniaCodNumericPersonal;

final class RomaniaCodNumericPersonalTest extends TestCase
{
    /**
     * Every worked example in spec/index.md, with its documented result (null when valid).
     *
     * @return list<array{string, ?ErrorKind}>
     */
    public static function worked(): array
    {
        return [
            ['1800101221144', null],
            ['1800101221145', ErrorKind::Checksum],
            ['1800101991144', ErrorKind::Structure],
            ['1800231221144', ErrorKind::Date],
            ['180010122114', ErrorKind::Length],
            ['180010122114x', ErrorKind::Characters],
            ['5000229510010', null],
            ['7990229010012', null],
            ['1800101010041', null],
            ['0800101221144', ErrorKind::Structure],
            ['1800101471144', ErrorKind::Structure],
            ['3000229010010', ErrorKind::Date],
            ['§800101221144', ErrorKind::Characters],
        ];
    }

    /**
     * Asserts the result of validate for one value; a null expected kind means valid.
     */
    private function expect(string $value, ?ErrorKind $expected): void
    {
        self::assertSame($expected, RomaniaCodNumericPersonal::validate($value), $value);
    }

    public function testExampleIsValidAndEveryConstructorAgrees(): void
    {
        $this->expect('1800101221144', null);
        self::assertTrue(RomaniaCodNumericPersonal::isValid('1800101221144'));
        $id = RomaniaCodNumericPersonal::parse('1800101221144');
        self::assertSame(RomaniaCodNumericPersonal::compact('1800101221144'), $id->value());
        self::assertSame('1800101221144', $id->value());
        self::assertSame($id->value(), (string) $id);
        $again = RomaniaCodNumericPersonal::tryParse('1800101221144');
        self::assertNotNull($again);
        self::assertTrue($id->equals($again));
        self::assertTrue($id->equals(RomaniaCodNumericPersonal::parse(RomaniaCodNumericPersonal::compact('1800101221144'))));
        self::assertFalse($id->equals($id->value()));
        self::assertSame('"1800101221144"', json_encode($id, JSON_UNESCAPED_UNICODE | JSON_UNESCAPED_SLASHES));
    }

    #[DataProvider('worked')]
    public function testWorkedExamples(string $value, ?ErrorKind $expected): void
    {
        $this->expect($value, $expected);
        self::assertSame($expected === null, RomaniaCodNumericPersonal::isValid($value));
        if ($expected === null) {
            self::assertSame(RomaniaCodNumericPersonal::compact($value), RomaniaCodNumericPersonal::parse($value)->value());
        } else {
            try {
                RomaniaCodNumericPersonal::parse($value);
                self::fail('parse accepted an invalid value');
            } catch (IdentifierException $e) {
                self::assertSame($expected, $e->kind());
            }
            self::assertNull(RomaniaCodNumericPersonal::tryParse($value));
        }
    }

    #[DataProvider('worked')]
    public function testCompactIsIdempotent(string $value, ?ErrorKind $expected): void
    {
        $once = RomaniaCodNumericPersonal::compact($value);
        self::assertSame($once, RomaniaCodNumericPersonal::compact($once));
        $this->expect($once, $expected);
    }

    public function testValidationIsTotal(): void
    {
        $chars = preg_split('//u', '1800101221144', -1, PREG_SPLIT_NO_EMPTY);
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
            $result = RomaniaCodNumericPersonal::validate($value);
            self::assertSame($result === null, RomaniaCodNumericPersonal::isValid($value));
            $once = RomaniaCodNumericPersonal::compact($value);
            self::assertSame($once, RomaniaCodNumericPersonal::compact($once));
            self::assertSame($result, RomaniaCodNumericPersonal::validate($once));
        }
    }

    public function testErrorsNameTheRuleAndNeverEchoTheInput(): void
    {
        $this->expect('§800101221144', ErrorKind::Characters);
        try {
            RomaniaCodNumericPersonal::parse('§800101221144');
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

    public function testChecksCountiesForeignersAndRemainderTen(): void
    {
        $this->expect('5000229510010', null);
        $this->expect('7990229010012', null);
        $this->expect('1800101010041', null);
        $this->expect('0800101221144', ErrorKind::Structure);
        $this->expect('1800101471144', ErrorKind::Structure);
        $this->expect('3000229010010', ErrorKind::Date);
        $this->expect('1800101221145', ErrorKind::Checksum);
    }
}
