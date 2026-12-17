<?php

declare(strict_types=1);

namespace PublicProjects\AzerbaycanVergiOdeyicisininEynilesdirmeNomresi\Tests;

use PHPUnit\Framework\Attributes\DataProvider;
use PHPUnit\Framework\TestCase;
use PublicProjects\AzerbaycanVergiOdeyicisininEynilesdirmeNomresi\ErrorKind;
use PublicProjects\AzerbaycanVergiOdeyicisininEynilesdirmeNomresi\IdentifierException;
use PublicProjects\AzerbaycanVergiOdeyicisininEynilesdirmeNomresi\AzerbaycanVergiOdeyicisininEynilesdirmeNomresi;

final class AzerbaycanVergiOdeyicisininEynilesdirmeNomresiTest extends TestCase
{
    /**
     * Every worked example in spec/index.md, with its documented result (null when valid).
     *
     * @return list<array{string, ?ErrorKind}>
     */
    public static function worked(): array
    {
        return [
            ['1400057421', null],
            ['140005742', ErrorKind::Length],
            ['1400057423', ErrorKind::Structure],
            ['1525855852', null],
            ['§400057421', ErrorKind::Characters],
        ];
    }

    /**
     * Asserts the result of validate for one value; a null expected kind means valid.
     */
    private function expect(string $value, ?ErrorKind $expected): void
    {
        self::assertSame($expected, AzerbaycanVergiOdeyicisininEynilesdirmeNomresi::validate($value), $value);
    }

    public function testExampleIsValidAndEveryConstructorAgrees(): void
    {
        $this->expect('1400057421', null);
        self::assertTrue(AzerbaycanVergiOdeyicisininEynilesdirmeNomresi::isValid('1400057421'));
        $id = AzerbaycanVergiOdeyicisininEynilesdirmeNomresi::parse('1400057421');
        self::assertSame(AzerbaycanVergiOdeyicisininEynilesdirmeNomresi::compact('1400057421'), $id->value());
        self::assertSame('1400057421', $id->value());
        self::assertSame($id->value(), (string) $id);
        $again = AzerbaycanVergiOdeyicisininEynilesdirmeNomresi::tryParse('1400057421');
        self::assertNotNull($again);
        self::assertTrue($id->equals($again));
        self::assertTrue($id->equals(AzerbaycanVergiOdeyicisininEynilesdirmeNomresi::parse(AzerbaycanVergiOdeyicisininEynilesdirmeNomresi::compact('1400057421'))));
        self::assertFalse($id->equals($id->value()));
        self::assertSame('"1400057421"', json_encode($id, JSON_UNESCAPED_UNICODE | JSON_UNESCAPED_SLASHES));
    }

    #[DataProvider('worked')]
    public function testWorkedExamples(string $value, ?ErrorKind $expected): void
    {
        $this->expect($value, $expected);
        self::assertSame($expected === null, AzerbaycanVergiOdeyicisininEynilesdirmeNomresi::isValid($value));
        if ($expected === null) {
            self::assertSame(AzerbaycanVergiOdeyicisininEynilesdirmeNomresi::compact($value), AzerbaycanVergiOdeyicisininEynilesdirmeNomresi::parse($value)->value());
        } else {
            try {
                AzerbaycanVergiOdeyicisininEynilesdirmeNomresi::parse($value);
                self::fail('parse accepted an invalid value');
            } catch (IdentifierException $e) {
                self::assertSame($expected, $e->kind());
            }
            self::assertNull(AzerbaycanVergiOdeyicisininEynilesdirmeNomresi::tryParse($value));
        }
    }

    #[DataProvider('worked')]
    public function testCompactIsIdempotent(string $value, ?ErrorKind $expected): void
    {
        $once = AzerbaycanVergiOdeyicisininEynilesdirmeNomresi::compact($value);
        self::assertSame($once, AzerbaycanVergiOdeyicisininEynilesdirmeNomresi::compact($once));
        $this->expect($once, $expected);
    }

    public function testValidationIsTotal(): void
    {
        $chars = preg_split('//u', '1400057421', -1, PREG_SPLIT_NO_EMPTY);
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
            $result = AzerbaycanVergiOdeyicisininEynilesdirmeNomresi::validate($value);
            self::assertSame($result === null, AzerbaycanVergiOdeyicisininEynilesdirmeNomresi::isValid($value));
            $once = AzerbaycanVergiOdeyicisininEynilesdirmeNomresi::compact($value);
            self::assertSame($once, AzerbaycanVergiOdeyicisininEynilesdirmeNomresi::compact($once));
            self::assertSame($result, AzerbaycanVergiOdeyicisininEynilesdirmeNomresi::validate($once));
        }
    }

    public function testErrorsNameTheRuleAndNeverEchoTheInput(): void
    {
        $this->expect('§400057421', ErrorKind::Characters);
        try {
            AzerbaycanVergiOdeyicisininEynilesdirmeNomresi::parse('§400057421');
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
        $this->expect('140005742', ErrorKind::Length);
        $this->expect('1400057423', ErrorKind::Structure);
        $this->expect('1525855852', null);
    }
}
