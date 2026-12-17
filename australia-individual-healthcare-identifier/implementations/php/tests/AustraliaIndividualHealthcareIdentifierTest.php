<?php

declare(strict_types=1);

namespace PublicProjects\AustraliaIndividualHealthcareIdentifier\Tests;

use PHPUnit\Framework\Attributes\DataProvider;
use PHPUnit\Framework\TestCase;
use PublicProjects\AustraliaIndividualHealthcareIdentifier\ErrorKind;
use PublicProjects\AustraliaIndividualHealthcareIdentifier\IdentifierException;
use PublicProjects\AustraliaIndividualHealthcareIdentifier\AustraliaIndividualHealthcareIdentifier;

final class AustraliaIndividualHealthcareIdentifierTest extends TestCase
{
    /**
     * Every worked example in spec/index.md, with its documented result (null when valid).
     *
     * @return list<array{string, ?ErrorKind}>
     */
    public static function worked(): array
    {
        return [
            ['8003 6087 6543 2109', null],
            ['800360876543210', ErrorKind::Length],
            ['0003608765432109', ErrorKind::Structure],
            ['8003600765432109', ErrorKind::Checksum],
            ['§003 6087 6543 2109', ErrorKind::Characters],
        ];
    }

    /**
     * Asserts the result of validate for one value; a null expected kind means valid.
     */
    private function expect(string $value, ?ErrorKind $expected): void
    {
        self::assertSame($expected, AustraliaIndividualHealthcareIdentifier::validate($value), $value);
    }

    public function testExampleIsValidAndEveryConstructorAgrees(): void
    {
        $this->expect('8003 6087 6543 2109', null);
        self::assertTrue(AustraliaIndividualHealthcareIdentifier::isValid('8003 6087 6543 2109'));
        $id = AustraliaIndividualHealthcareIdentifier::parse('8003 6087 6543 2109');
        self::assertSame(AustraliaIndividualHealthcareIdentifier::compact('8003 6087 6543 2109'), $id->value());
        self::assertSame('8003608765432109', $id->value());
        self::assertSame($id->value(), (string) $id);
        $again = AustraliaIndividualHealthcareIdentifier::tryParse('8003 6087 6543 2109');
        self::assertNotNull($again);
        self::assertTrue($id->equals($again));
        self::assertTrue($id->equals(AustraliaIndividualHealthcareIdentifier::parse(AustraliaIndividualHealthcareIdentifier::compact('8003 6087 6543 2109'))));
        self::assertFalse($id->equals($id->value()));
        self::assertSame('"8003608765432109"', json_encode($id, JSON_UNESCAPED_UNICODE | JSON_UNESCAPED_SLASHES));
    }

    #[DataProvider('worked')]
    public function testWorkedExamples(string $value, ?ErrorKind $expected): void
    {
        $this->expect($value, $expected);
        self::assertSame($expected === null, AustraliaIndividualHealthcareIdentifier::isValid($value));
        if ($expected === null) {
            self::assertSame(AustraliaIndividualHealthcareIdentifier::compact($value), AustraliaIndividualHealthcareIdentifier::parse($value)->value());
        } else {
            try {
                AustraliaIndividualHealthcareIdentifier::parse($value);
                self::fail('parse accepted an invalid value');
            } catch (IdentifierException $e) {
                self::assertSame($expected, $e->kind());
            }
            self::assertNull(AustraliaIndividualHealthcareIdentifier::tryParse($value));
        }
    }

    #[DataProvider('worked')]
    public function testCompactIsIdempotent(string $value, ?ErrorKind $expected): void
    {
        $once = AustraliaIndividualHealthcareIdentifier::compact($value);
        self::assertSame($once, AustraliaIndividualHealthcareIdentifier::compact($once));
        $this->expect($once, $expected);
    }

    public function testValidationIsTotal(): void
    {
        $chars = preg_split('//u', '8003 6087 6543 2109', -1, PREG_SPLIT_NO_EMPTY);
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
            $result = AustraliaIndividualHealthcareIdentifier::validate($value);
            self::assertSame($result === null, AustraliaIndividualHealthcareIdentifier::isValid($value));
            $once = AustraliaIndividualHealthcareIdentifier::compact($value);
            self::assertSame($once, AustraliaIndividualHealthcareIdentifier::compact($once));
            self::assertSame($result, AustraliaIndividualHealthcareIdentifier::validate($once));
        }
    }

    public function testErrorsNameTheRuleAndNeverEchoTheInput(): void
    {
        $this->expect('§003 6087 6543 2109', ErrorKind::Characters);
        try {
            AustraliaIndividualHealthcareIdentifier::parse('§003 6087 6543 2109');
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
        $this->expect('800360876543210', ErrorKind::Length);
        $this->expect('0003608765432109', ErrorKind::Structure);
        $this->expect('8003600765432109', ErrorKind::Checksum);
    }
}
