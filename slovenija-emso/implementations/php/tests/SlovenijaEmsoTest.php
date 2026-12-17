<?php

declare(strict_types=1);

namespace PublicProjects\SlovenijaEmso\Tests;

use PHPUnit\Framework\Attributes\DataProvider;
use PHPUnit\Framework\TestCase;
use PublicProjects\SlovenijaEmso\ErrorKind;
use PublicProjects\SlovenijaEmso\IdentifierException;
use PublicProjects\SlovenijaEmso\SlovenijaEmso;

final class SlovenijaEmsoTest extends TestCase
{
    /**
     * Every worked example in spec/index.md, with its documented result (null when valid).
     *
     * @return list<array{string, ?ErrorKind}>
     */
    public static function worked(): array
    {
        return [
            ['0101006500006', null],
            ['0101006500007', ErrorKind::Checksum],
            ['3102006500006', ErrorKind::Date],
            ['010100650000', ErrorKind::Length],
            ['010100650000x', ErrorKind::Characters],
            ['2902000500004', null],
            ['0101006500030', null],
            ['0101006500090', ErrorKind::Checksum],
            ['2902900500004', ErrorKind::Date],
            ['§101006500006', ErrorKind::Characters],
        ];
    }

    /**
     * Asserts the result of validate for one value; a null expected kind means valid.
     */
    private function expect(string $value, ?ErrorKind $expected): void
    {
        self::assertSame($expected, SlovenijaEmso::validate($value), $value);
    }

    public function testExampleIsValidAndEveryConstructorAgrees(): void
    {
        $this->expect('0101006500006', null);
        self::assertTrue(SlovenijaEmso::isValid('0101006500006'));
        $id = SlovenijaEmso::parse('0101006500006');
        self::assertSame(SlovenijaEmso::compact('0101006500006'), $id->value());
        self::assertSame('0101006500006', $id->value());
        self::assertSame($id->value(), (string) $id);
        $again = SlovenijaEmso::tryParse('0101006500006');
        self::assertNotNull($again);
        self::assertTrue($id->equals($again));
        self::assertTrue($id->equals(SlovenijaEmso::parse(SlovenijaEmso::compact('0101006500006'))));
        self::assertFalse($id->equals($id->value()));
        self::assertSame('"0101006500006"', json_encode($id, JSON_UNESCAPED_UNICODE | JSON_UNESCAPED_SLASHES));
    }

    #[DataProvider('worked')]
    public function testWorkedExamples(string $value, ?ErrorKind $expected): void
    {
        $this->expect($value, $expected);
        self::assertSame($expected === null, SlovenijaEmso::isValid($value));
        if ($expected === null) {
            self::assertSame(SlovenijaEmso::compact($value), SlovenijaEmso::parse($value)->value());
        } else {
            try {
                SlovenijaEmso::parse($value);
                self::fail('parse accepted an invalid value');
            } catch (IdentifierException $e) {
                self::assertSame($expected, $e->kind());
            }
            self::assertNull(SlovenijaEmso::tryParse($value));
        }
    }

    #[DataProvider('worked')]
    public function testCompactIsIdempotent(string $value, ?ErrorKind $expected): void
    {
        $once = SlovenijaEmso::compact($value);
        self::assertSame($once, SlovenijaEmso::compact($once));
        $this->expect($once, $expected);
    }

    public function testValidationIsTotal(): void
    {
        $chars = preg_split('//u', '0101006500006', -1, PREG_SPLIT_NO_EMPTY);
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
            $result = SlovenijaEmso::validate($value);
            self::assertSame($result === null, SlovenijaEmso::isValid($value));
            $once = SlovenijaEmso::compact($value);
            self::assertSame($once, SlovenijaEmso::compact($once));
            self::assertSame($result, SlovenijaEmso::validate($once));
        }
    }

    public function testErrorsNameTheRuleAndNeverEchoTheInput(): void
    {
        $this->expect('§101006500006', ErrorKind::Characters);
        try {
            SlovenijaEmso::parse('§101006500006');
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

    public function testChecksMillenniumYearAndUnissuedTen(): void
    {
        $this->expect('2902000500004', null);
        $this->expect('0101006500030', null);
        $this->expect('0101006500090', ErrorKind::Checksum);
        $this->expect('2902900500004', ErrorKind::Date);
    }
}
