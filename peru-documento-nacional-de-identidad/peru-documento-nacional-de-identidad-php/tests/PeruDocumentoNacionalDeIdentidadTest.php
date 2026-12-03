<?php

declare(strict_types=1);

namespace PublicProjects\PeruDocumentoNacionalDeIdentidad\Tests;

use PHPUnit\Framework\Attributes\DataProvider;
use PHPUnit\Framework\TestCase;
use PublicProjects\PeruDocumentoNacionalDeIdentidad\ErrorKind;
use PublicProjects\PeruDocumentoNacionalDeIdentidad\IdentifierException;
use PublicProjects\PeruDocumentoNacionalDeIdentidad\PeruDocumentoNacionalDeIdentidad;

final class PeruDocumentoNacionalDeIdentidadTest extends TestCase
{
    /**
     * Every worked example in spec/index.md, with its documented result (null when valid).
     *
     * @return list<array{string, ?ErrorKind}>
     */
    public static function worked(): array
    {
        return [
            ['10117410-2', null],
            ['10117410', null],
            ['10117410-G', null],
            ['10117410-3', ErrorKind::Checksum],
            ['1011741020', ErrorKind::Length],
            ['§0117410-2', ErrorKind::Characters],
        ];
    }

    /**
     * Asserts the result of validate for one value; a null expected kind means valid.
     */
    private function expect(string $value, ?ErrorKind $expected): void
    {
        self::assertSame($expected, PeruDocumentoNacionalDeIdentidad::validate($value), $value);
    }

    public function testExampleIsValidAndEveryConstructorAgrees(): void
    {
        $this->expect('10117410-2', null);
        self::assertTrue(PeruDocumentoNacionalDeIdentidad::isValid('10117410-2'));
        $id = PeruDocumentoNacionalDeIdentidad::parse('10117410-2');
        self::assertSame(PeruDocumentoNacionalDeIdentidad::compact('10117410-2'), $id->value());
        self::assertSame('101174102', $id->value());
        self::assertSame($id->value(), (string) $id);
        $again = PeruDocumentoNacionalDeIdentidad::tryParse('10117410-2');
        self::assertNotNull($again);
        self::assertTrue($id->equals($again));
        self::assertTrue($id->equals(PeruDocumentoNacionalDeIdentidad::parse(PeruDocumentoNacionalDeIdentidad::compact('10117410-2'))));
        self::assertFalse($id->equals($id->value()));
        self::assertSame('"101174102"', json_encode($id, JSON_UNESCAPED_UNICODE | JSON_UNESCAPED_SLASHES));
    }

    #[DataProvider('worked')]
    public function testWorkedExamples(string $value, ?ErrorKind $expected): void
    {
        $this->expect($value, $expected);
        self::assertSame($expected === null, PeruDocumentoNacionalDeIdentidad::isValid($value));
        if ($expected === null) {
            self::assertSame(PeruDocumentoNacionalDeIdentidad::compact($value), PeruDocumentoNacionalDeIdentidad::parse($value)->value());
        } else {
            try {
                PeruDocumentoNacionalDeIdentidad::parse($value);
                self::fail('parse accepted an invalid value');
            } catch (IdentifierException $e) {
                self::assertSame($expected, $e->kind());
            }
            self::assertNull(PeruDocumentoNacionalDeIdentidad::tryParse($value));
        }
    }

    #[DataProvider('worked')]
    public function testCompactIsIdempotent(string $value, ?ErrorKind $expected): void
    {
        $once = PeruDocumentoNacionalDeIdentidad::compact($value);
        self::assertSame($once, PeruDocumentoNacionalDeIdentidad::compact($once));
        $this->expect($once, $expected);
    }

    public function testValidationIsTotal(): void
    {
        $chars = preg_split('//u', '10117410-2', -1, PREG_SPLIT_NO_EMPTY);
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
            $result = PeruDocumentoNacionalDeIdentidad::validate($value);
            self::assertSame($result === null, PeruDocumentoNacionalDeIdentidad::isValid($value));
            $once = PeruDocumentoNacionalDeIdentidad::compact($value);
            self::assertSame($once, PeruDocumentoNacionalDeIdentidad::compact($once));
            self::assertSame($result, PeruDocumentoNacionalDeIdentidad::validate($once));
        }
    }

    public function testErrorsNameTheRuleAndNeverEchoTheInput(): void
    {
        $this->expect('§0117410-2', ErrorKind::Characters);
        try {
            PeruDocumentoNacionalDeIdentidad::parse('§0117410-2');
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

    public function testAcceptsWithOrWithoutTheCheckCharacter(): void
    {
        // The bare eight-digit number has no check to fail.
        $this->expect('10117410', null);
        // The letter form of the check character is accepted (G pairs with digit 2).
        $this->expect('10117410-G', null);
        // A wrong check digit is rejected.
        $this->expect('10117410-3', ErrorKind::Checksum);
    }

    public function testCoversWorkedCases(): void
    {
        $this->expect('1011741020', ErrorKind::Length);
    }
}
