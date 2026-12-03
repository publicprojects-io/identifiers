// The README's code examples, run as tests so that the README cannot drift from the code.
// Generated from the same snippets as the README.
using System.Linq;
using Xunit;

namespace PublicProjects.Tests;

public class LiechtensteinNationalIdentityCardNumberReadmeTests
{
    /// <summary>README: 1. Validate what the user typed</summary>
    [Fact]
    public void Tutorial1()
    {
        var typed = "ID022143586";
        if (LiechtensteinNationalIdentityCardNumber.Validate(typed) is null)
        {
            // Accept the value.
        }
        Assert.True(LiechtensteinNationalIdentityCardNumber.IsValid(typed));
    }

    /// <summary>README: 2. Tell the user what is wrong</summary>
    [Fact]
    public void Tutorial2()
    {
        static string Message(LiechtensteinNationalIdentityCardNumberError error) => error switch
        {
                LiechtensteinNationalIdentityCardNumberError.Characters => "This number contains characters that are not allowed.",
                LiechtensteinNationalIdentityCardNumberError.Length => "This number has the wrong number of characters.",
                LiechtensteinNationalIdentityCardNumberError.Checksum => "This number looks mistyped: its check digit does not match.",
                LiechtensteinNationalIdentityCardNumberError.Date => "The date of birth in this number is not a real date.",
                LiechtensteinNationalIdentityCardNumberError.Structure => "This number does not follow the issuing rules.",
            _ => "This number is not valid.",
        };

        var error = LiechtensteinNationalIdentityCardNumber.Validate("\u00a7D022143586");
        Assert.Equal("This number contains characters that are not allowed.", error is { } e ? Message(e) : "");
    }

    /// <summary>README: 3. Keep the validated value</summary>
    [Fact]
    public void Tutorial3()
    {
        static string Record(LiechtensteinNationalIdentityCardNumber id) => $"stored {id.Value.Length} characters";

        var id = LiechtensteinNationalIdentityCardNumber.Parse("ID022143586");
        Assert.Equal("ID022143586", id.Value);
        Assert.Equal("stored 11 characters", Record(id));
    }

    /// <summary>README: 4. Normalize before storing</summary>
    [Fact]
    public void Tutorial4()
    {
        Assert.Equal("ID022143586", LiechtensteinNationalIdentityCardNumber.Compact("ID022143586"));
    }

    /// <summary>README: 5. Check many values at once</summary>
    [Fact]
    public void Tutorial5()
    {
        string[] inputs = ["ID022143586", "\u00a7D022143586", ""];
        var accepted = inputs.Where(LiechtensteinNationalIdentityCardNumber.IsValid).ToArray();
        Assert.Equal(new[] { "ID022143586" }, accepted);

        var problems = inputs.Select(LiechtensteinNationalIdentityCardNumber.Validate).Where(error => error is not null).ToArray();
        Assert.Equal(2, problems.Length);
    }

    /// <summary>README: 6. Catch an invalid value</summary>
    [Fact]
    public void Tutorial6()
    {
        var thrown = Assert.Throws<LiechtensteinNationalIdentityCardNumberException>(() => LiechtensteinNationalIdentityCardNumber.Parse("\u00a7D022143586"));
        Assert.Equal(LiechtensteinNationalIdentityCardNumberError.Characters, thrown.Error);
        Assert.False(LiechtensteinNationalIdentityCardNumber.TryParse("\u00a7D022143586", out _));
    }
}
