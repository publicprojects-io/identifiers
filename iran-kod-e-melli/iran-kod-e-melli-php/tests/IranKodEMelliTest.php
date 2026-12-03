<?php

declare(strict_types=1);

namespace PublicProjects\IranKodEMelli\Tests;

use PHPUnit\Framework\Attributes\DataProvider;
use PHPUnit\Framework\TestCase;
use PublicProjects\IranKodEMelli\ErrorKind;
use PublicProjects\IranKodEMelli\IdentifierException;
use PublicProjects\IranKodEMelli\IranKodEMelli;

final class IranKodEMelliTest extends TestCase
{
    /**
     * Every worked example in spec/index.md, with its documented result (null when valid).
     *
     * @return list<array{string, ?ErrorKind}>
     */
    public static function worked(): array
    {
        return [
            ['0499370899', null],
            ['0499370898', ErrorKind::Checksum],
            ['1111111111', ErrorKind::Structure],
            ['049937089', ErrorKind::Length],
            ['049937089x', ErrorKind::Characters],
            ['0499370090', null],
            ['0499370041', null],
            ['0499370890', ErrorKind::Checksum],
            ['§499370899', ErrorKind::Characters],
        ];
    }

    /**
     * Asserts the result of validate for one value; a null expected kind means valid.
     */
    private function expect(string $value, ?ErrorKind $expected): void
    {
        self::assertSame($expected, IranKodEMelli::validate($value), $value);
    }

    public function testExampleIsValidAndEveryConstructorAgrees(): void
    {
        $this->expect('0499370899', null);
        self::assertTrue(IranKodEMelli::isValid('0499370899'));
        $id = IranKodEMelli::parse('0499370899');
        self::assertSame(IranKodEMelli::compact('0499370899'), $id->value());
        self::assertSame('0499370899', $id->value());
        self::assertSame($id->value(), (string) $id);
        $again = IranKodEMelli::tryParse('0499370899');
        self::assertNotNull($again);
        self::assertTrue($id->equals($again));
        self::assertTrue($id->equals(IranKodEMelli::parse(IranKodEMelli::compact('0499370899'))));
        self::assertFalse($id->equals($id->value()));
        self::assertSame('"0499370899"', json_encode($id, JSON_UNESCAPED_UNICODE | JSON_UNESCAPED_SLASHES));
    }

    #[DataProvider('worked')]
    public function testWorkedExamples(string $value, ?ErrorKind $expected): void
    {
        $this->expect($value, $expected);
        self::assertSame($expected === null, IranKodEMelli::isValid($value));
        if ($expected === null) {
            self::assertSame(IranKodEMelli::compact($value), IranKodEMelli::parse($value)->value());
        } else {
            try {
                IranKodEMelli::parse($value);
                self::fail('parse accepted an invalid value');
            } catch (IdentifierException $e) {
                self::assertSame($expected, $e->kind());
            }
            self::assertNull(IranKodEMelli::tryParse($value));
        }
    }

    #[DataProvider('worked')]
    public function testCompactIsIdempotent(string $value, ?ErrorKind $expected): void
    {
        $once = IranKodEMelli::compact($value);
        self::assertSame($once, IranKodEMelli::compact($once));
        $this->expect($once, $expected);
    }

    public function testValidationIsTotal(): void
    {
        $chars = preg_split('//u', '0499370899', -1, PREG_SPLIT_NO_EMPTY);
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
            $result = IranKodEMelli::validate($value);
            self::assertSame($result === null, IranKodEMelli::isValid($value));
            $once = IranKodEMelli::compact($value);
            self::assertSame($once, IranKodEMelli::compact($once));
            self::assertSame($result, IranKodEMelli::validate($once));
        }
    }

    public function testErrorsNameTheRuleAndNeverEchoTheInput(): void
    {
        $this->expect('§499370899', ErrorKind::Characters);
        try {
            IranKodEMelli::parse('§499370899');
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

    public function testChecksRepeatedDigitsAndLowRemainders(): void
    {
        $this->expect('0499370899', null);
        $this->expect('0499370090', null);
        $this->expect('0499370041', null);
        $this->expect('1111111111', ErrorKind::Structure);
        $this->expect('0499370890', ErrorKind::Checksum);
    }
}
