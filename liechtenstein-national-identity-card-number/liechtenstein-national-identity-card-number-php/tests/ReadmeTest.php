<?php

// The README's code examples, run as tests (with checked output) so that the README cannot drift
// from the code. Generated from the same snippets as the README.

declare(strict_types=1);

namespace PublicProjects\LiechtensteinNationalIdentityCardNumber\Tests;

use PHPUnit\Framework\TestCase;
use PublicProjects\LiechtensteinNationalIdentityCardNumber\ErrorKind;
use PublicProjects\LiechtensteinNationalIdentityCardNumber\IdentifierException;
use PublicProjects\LiechtensteinNationalIdentityCardNumber\LiechtensteinNationalIdentityCardNumber;

final class ReadmeTest extends TestCase
{
    /**
     * README: 1. Validate what the user typed
     */
    public function testTutorial1(): void
    {
        $this->expectOutputString("accepted\u{a}");

        $typed = 'ID022143586';
        if (LiechtensteinNationalIdentityCardNumber::validate($typed) === null) {
            // Accept the value.
            echo "accepted\n";
        }
    }

    /**
     * README: 2. Tell the user what is wrong
     */
    public function testTutorial2(): void
    {
        $this->expectOutputString("This number contains characters that are not allowed.\u{a}");

        $message = fn (ErrorKind $error): string => match ($error) {
            ErrorKind::Characters => 'This number contains characters that are not allowed.',
            ErrorKind::Length => 'This number has the wrong number of characters.',
            ErrorKind::Checksum => 'This number looks mistyped: its check digit does not match.',
            ErrorKind::Date => 'The date of birth in this number is not a real date.',
            ErrorKind::Structure => 'This number does not follow the issuing rules.',
        };

        $error = LiechtensteinNationalIdentityCardNumber::validate('§D022143586');
        if ($error !== null) {
            echo $message($error), "\n";
        }
    }

    /**
     * README: 3. Keep the validated value
     */
    public function testTutorial3(): void
    {
        $this->expectOutputString("ID022143586\u{a}stored 11 characters\u{a}");

        $id = LiechtensteinNationalIdentityCardNumber::parse('ID022143586');
        echo $id, "\n";
        echo 'stored ', strlen($id->value()), " characters\n";
    }

    /**
     * README: 4. Normalize before storing
     */
    public function testTutorial4(): void
    {
        $this->expectOutputString("ID022143586\u{a}");

        echo LiechtensteinNationalIdentityCardNumber::compact('ID022143586'), "\n";
    }

    /**
     * README: 5. Check many values at once
     */
    public function testTutorial5(): void
    {
        $this->expectOutputString("1 2\u{a}");

        $inputs = ['ID022143586', '§D022143586', ''];
        $accepted = array_values(array_filter($inputs, LiechtensteinNationalIdentityCardNumber::isValid(...)));
        $problems = count($inputs) - count($accepted);
        echo count($accepted), ' ', $problems, "\n";
    }

    /**
     * README: 6. Catch an invalid value
     */
    public function testTutorial6(): void
    {
        $this->expectOutputString("Characters\u{a}characters that cannot appear in this identifier\u{a}null\u{a}");

        try {
            LiechtensteinNationalIdentityCardNumber::parse('§D022143586');
        } catch (IdentifierException $e) {
            echo $e->kind()->name, "\n";
            echo $e->getMessage(), "\n";
        }
        echo LiechtensteinNationalIdentityCardNumber::tryParse('§D022143586') === null ? 'null' : 'parsed', "\n";
    }
}
