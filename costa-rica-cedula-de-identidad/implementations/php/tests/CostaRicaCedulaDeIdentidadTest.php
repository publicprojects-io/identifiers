<?php

declare(strict_types=1);

namespace PublicProjects\CostaRicaCedulaDeIdentidad\Tests;

use PHPUnit\Framework\Attributes\DataProvider;
use PHPUnit\Framework\TestCase;
use PublicProjects\CostaRicaCedulaDeIdentidad\ErrorKind;
use PublicProjects\CostaRicaCedulaDeIdentidad\IdentifierException;
use PublicProjects\CostaRicaCedulaDeIdentidad\CostaRicaCedulaDeIdentidad;

final class CostaRicaCedulaDeIdentidadTest extends TestCase
{
    /**
     * Every worked example in spec/index.md, with its documented result (null when valid).
     *
     * @return list<array{string, ?ErrorKind}>
     */
    public static function worked(): array
    {
        return [
            ['1-0613-0584', null],
            ['1-613-584', null],
            ['0106130584', null],
            ['0006130584', ErrorKind::Structure],
            ['10613058', ErrorKind::Length],
            ['§-0613-0584', ErrorKind::Characters],
        ];
    }

    /**
     * Asserts the result of validate for one value; a null expected kind means valid.
     */
    private function expect(string $value, ?ErrorKind $expected): void
    {
        self::assertSame($expected, CostaRicaCedulaDeIdentidad::validate($value), $value);
    }

    public function testExampleIsValidAndEveryConstructorAgrees(): void
    {
        $this->expect('1-0613-0584', null);
        self::assertTrue(CostaRicaCedulaDeIdentidad::isValid('1-0613-0584'));
        $id = CostaRicaCedulaDeIdentidad::parse('1-0613-0584');
        self::assertSame(CostaRicaCedulaDeIdentidad::compact('1-0613-0584'), $id->value());
        self::assertSame('106130584', $id->value());
        self::assertSame($id->value(), (string) $id);
        $again = CostaRicaCedulaDeIdentidad::tryParse('1-0613-0584');
        self::assertNotNull($again);
        self::assertTrue($id->equals($again));
        self::assertTrue($id->equals(CostaRicaCedulaDeIdentidad::parse(CostaRicaCedulaDeIdentidad::compact('1-0613-0584'))));
        self::assertFalse($id->equals($id->value()));
        self::assertSame('"106130584"', json_encode($id, JSON_UNESCAPED_UNICODE | JSON_UNESCAPED_SLASHES));
    }

    #[DataProvider('worked')]
    public function testWorkedExamples(string $value, ?ErrorKind $expected): void
    {
        $this->expect($value, $expected);
        self::assertSame($expected === null, CostaRicaCedulaDeIdentidad::isValid($value));
        if ($expected === null) {
            self::assertSame(CostaRicaCedulaDeIdentidad::compact($value), CostaRicaCedulaDeIdentidad::parse($value)->value());
        } else {
            try {
                CostaRicaCedulaDeIdentidad::parse($value);
                self::fail('parse accepted an invalid value');
            } catch (IdentifierException $e) {
                self::assertSame($expected, $e->kind());
            }
            self::assertNull(CostaRicaCedulaDeIdentidad::tryParse($value));
        }
    }

    #[DataProvider('worked')]
    public function testCompactIsIdempotent(string $value, ?ErrorKind $expected): void
    {
        $once = CostaRicaCedulaDeIdentidad::compact($value);
        self::assertSame($once, CostaRicaCedulaDeIdentidad::compact($once));
        $this->expect($once, $expected);
    }

    public function testValidationIsTotal(): void
    {
        $chars = preg_split('//u', '1-0613-0584', -1, PREG_SPLIT_NO_EMPTY);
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
            $result = CostaRicaCedulaDeIdentidad::validate($value);
            self::assertSame($result === null, CostaRicaCedulaDeIdentidad::isValid($value));
            $once = CostaRicaCedulaDeIdentidad::compact($value);
            self::assertSame($once, CostaRicaCedulaDeIdentidad::compact($once));
            self::assertSame($result, CostaRicaCedulaDeIdentidad::validate($once));
        }
    }

    public function testErrorsNameTheRuleAndNeverEchoTheInput(): void
    {
        $this->expect('§-0613-0584', ErrorKind::Characters);
        try {
            CostaRicaCedulaDeIdentidad::parse('§-0613-0584');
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

    public function testReadsTheDashedForm(): void
    {
        // The dashed form with short parts is zero-padded to nine digits.
        self::assertSame('106130584', CostaRicaCedulaDeIdentidad::compact('1-613-584'));
        // That padded form is then accepted.
        $this->expect('1-613-584', null);
        // Unicode White_Space is trimmed; U+001C and overlong UTF-8 are not.
        self::assertSame('106130584', CostaRicaCedulaDeIdentidad::compact("\u{a0}1-613-584\u{3000}"));
        $this->expect("\u{a0}1-613-584\u{3000}", null);
        $this->expect("\u{1c}1-613-584", ErrorKind::Characters);
        $this->expect("\xc0\xa01-613-584", ErrorKind::Characters);
        // The ten-digit form with a leading zero is accepted.
        $this->expect('0106130584', null);
        // After the leading zero is dropped, province 0 remains, which does not exist.
        $this->expect('0006130584', ErrorKind::Structure);
    }

    public function testCoversWorkedCases(): void
    {
        $this->expect('10613058', ErrorKind::Length);
    }
}
