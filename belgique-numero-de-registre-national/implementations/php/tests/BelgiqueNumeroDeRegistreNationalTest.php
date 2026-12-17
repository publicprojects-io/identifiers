<?php

declare(strict_types=1);

namespace PublicProjects\BelgiqueNumeroDeRegistreNational\Tests;

use PHPUnit\Framework\Attributes\DataProvider;
use PHPUnit\Framework\TestCase;
use PublicProjects\BelgiqueNumeroDeRegistreNational\ErrorKind;
use PublicProjects\BelgiqueNumeroDeRegistreNational\IdentifierException;
use PublicProjects\BelgiqueNumeroDeRegistreNational\BelgiqueNumeroDeRegistreNational;

final class BelgiqueNumeroDeRegistreNationalTest extends TestCase
{
    /**
     * Every worked example in spec/index.md, with its documented result (null when valid).
     *
     * @return list<array{string, ?ErrorKind}>
     */
    public static function worked(): array
    {
        return [
            ['85.07.30-033.28', null],
            ['85.07.30-033.29', ErrorKind::Checksum],
            ['85.19.30-033.28', ErrorKind::Date],
            ['85.07.32-033.28', ErrorKind::Date],
            ['85.07.30-000.28', ErrorKind::Structure],
            ['85.07.30-033.2', ErrorKind::Length],
            ['85.07.30-033.2x', ErrorKind::Characters],
            ['20.01.01-001.37', null],
            ['00.01.01-001.05', null],
            ['85.27.30-033.71', null],
            ['85.47.30-033.17', null],
            ['85.00.00-001.38', null],
            ['85.13.01-001.00', ErrorKind::Date],
            ['85.07.30-000.61', ErrorKind::Structure],
            ['§5.07.30-033.28', ErrorKind::Characters],
        ];
    }

    /**
     * Asserts the result of validate for one value; a null expected kind means valid.
     */
    private function expect(string $value, ?ErrorKind $expected): void
    {
        self::assertSame($expected, BelgiqueNumeroDeRegistreNational::validate($value), $value);
    }

    public function testExampleIsValidAndEveryConstructorAgrees(): void
    {
        $this->expect('85.07.30-033.28', null);
        self::assertTrue(BelgiqueNumeroDeRegistreNational::isValid('85.07.30-033.28'));
        $id = BelgiqueNumeroDeRegistreNational::parse('85.07.30-033.28');
        self::assertSame(BelgiqueNumeroDeRegistreNational::compact('85.07.30-033.28'), $id->value());
        self::assertSame('85073003328', $id->value());
        self::assertSame($id->value(), (string) $id);
        $again = BelgiqueNumeroDeRegistreNational::tryParse('85.07.30-033.28');
        self::assertNotNull($again);
        self::assertTrue($id->equals($again));
        self::assertTrue($id->equals(BelgiqueNumeroDeRegistreNational::parse(BelgiqueNumeroDeRegistreNational::compact('85.07.30-033.28'))));
        self::assertFalse($id->equals($id->value()));
        self::assertSame('"85073003328"', json_encode($id, JSON_UNESCAPED_UNICODE | JSON_UNESCAPED_SLASHES));
    }

    #[DataProvider('worked')]
    public function testWorkedExamples(string $value, ?ErrorKind $expected): void
    {
        $this->expect($value, $expected);
        self::assertSame($expected === null, BelgiqueNumeroDeRegistreNational::isValid($value));
        if ($expected === null) {
            self::assertSame(BelgiqueNumeroDeRegistreNational::compact($value), BelgiqueNumeroDeRegistreNational::parse($value)->value());
        } else {
            try {
                BelgiqueNumeroDeRegistreNational::parse($value);
                self::fail('parse accepted an invalid value');
            } catch (IdentifierException $e) {
                self::assertSame($expected, $e->kind());
            }
            self::assertNull(BelgiqueNumeroDeRegistreNational::tryParse($value));
        }
    }

    #[DataProvider('worked')]
    public function testCompactIsIdempotent(string $value, ?ErrorKind $expected): void
    {
        $once = BelgiqueNumeroDeRegistreNational::compact($value);
        self::assertSame($once, BelgiqueNumeroDeRegistreNational::compact($once));
        $this->expect($once, $expected);
    }

    public function testValidationIsTotal(): void
    {
        $chars = preg_split('//u', '85.07.30-033.28', -1, PREG_SPLIT_NO_EMPTY);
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
            $result = BelgiqueNumeroDeRegistreNational::validate($value);
            self::assertSame($result === null, BelgiqueNumeroDeRegistreNational::isValid($value));
            $once = BelgiqueNumeroDeRegistreNational::compact($value);
            self::assertSame($once, BelgiqueNumeroDeRegistreNational::compact($once));
            self::assertSame($result, BelgiqueNumeroDeRegistreNational::validate($once));
        }
    }

    public function testErrorsNameTheRuleAndNeverEchoTheInput(): void
    {
        $this->expect('§5.07.30-033.28', ErrorKind::Characters);
        try {
            BelgiqueNumeroDeRegistreNational::parse('§5.07.30-033.28');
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
        $this->expect('20.01.01-001.37', null);
    }

    public function testChecksCenturyBisMonthsAndSerial(): void
    {
        $this->expect('00.01.01-001.05', null);
        $this->expect('85.27.30-033.71', null);
        $this->expect('85.47.30-033.17', null);
        $this->expect('85.00.00-001.38', null);
        $this->expect('85.13.01-001.00', ErrorKind::Date);
        $this->expect('85.07.30-000.61', ErrorKind::Structure);
        $this->expect('85.07.30-033.29', ErrorKind::Checksum);
    }
}
