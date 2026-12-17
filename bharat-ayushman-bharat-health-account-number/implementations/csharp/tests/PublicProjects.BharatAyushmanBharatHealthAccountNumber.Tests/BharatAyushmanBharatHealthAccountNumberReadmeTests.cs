// The README's code examples, run as tests so that the README cannot drift from the code.
// Generated from the same snippets as the README.
using System.Linq;
using Xunit;

namespace PublicProjects.Tests;

public class BharatAyushmanBharatHealthAccountNumberReadmeTests
{
    /// <summary>README: 1. Validate what the user typed</summary>
    [Fact]
    public void Tutorial1()
    {
        var typed = "12-3456-7890-1234";
        if (BharatAyushmanBharatHealthAccountNumber.Validate(typed) is null)
        {
            // Accept the value.
        }
        Assert.True(BharatAyushmanBharatHealthAccountNumber.IsValid(typed));
    }

    /// <summary>README: 2. Tell the user what is wrong</summary>
    [Fact]
    public void Tutorial2()
    {
        static string Message(BharatAyushmanBharatHealthAccountNumberError error) => error switch
        {
                BharatAyushmanBharatHealthAccountNumberError.Characters => "This number contains characters that are not allowed.",
                BharatAyushmanBharatHealthAccountNumberError.Length => "This number has the wrong number of characters.",
                BharatAyushmanBharatHealthAccountNumberError.Checksum => "This number looks mistyped: its check digit does not match.",
                BharatAyushmanBharatHealthAccountNumberError.Date => "The date of birth in this number is not a real date.",
                BharatAyushmanBharatHealthAccountNumberError.Structure => "This number does not follow the issuing rules.",
            _ => "This number is not valid.",
        };

        var error = BharatAyushmanBharatHealthAccountNumber.Validate("\u00a72-3456-7890-1234");
        Assert.Equal("This number contains characters that are not allowed.", error is { } e ? Message(e) : "");
    }

    /// <summary>README: 3. Keep the validated value</summary>
    [Fact]
    public void Tutorial3()
    {
        static string Record(BharatAyushmanBharatHealthAccountNumber id) => $"stored {id.Value.Length} characters";

        var id = BharatAyushmanBharatHealthAccountNumber.Parse("12-3456-7890-1234");
        Assert.Equal("12345678901234", id.Value);
        Assert.Equal("stored 14 characters", Record(id));
    }

    /// <summary>README: 4. Normalize before storing</summary>
    [Fact]
    public void Tutorial4()
    {
        Assert.Equal("12345678901234", BharatAyushmanBharatHealthAccountNumber.Compact("12-3456-7890-1234"));
    }

    /// <summary>README: 5. Check many values at once</summary>
    [Fact]
    public void Tutorial5()
    {
        string[] inputs = ["12-3456-7890-1234", "\u00a72-3456-7890-1234", ""];
        var accepted = inputs.Where(BharatAyushmanBharatHealthAccountNumber.IsValid).ToArray();
        Assert.Equal(new[] { "12-3456-7890-1234" }, accepted);

        var problems = inputs.Select(BharatAyushmanBharatHealthAccountNumber.Validate).Where(error => error is not null).ToArray();
        Assert.Equal(2, problems.Length);
    }

    /// <summary>README: 6. Catch an invalid value</summary>
    [Fact]
    public void Tutorial6()
    {
        var thrown = Assert.Throws<BharatAyushmanBharatHealthAccountNumberException>(() => BharatAyushmanBharatHealthAccountNumber.Parse("\u00a72-3456-7890-1234"));
        Assert.Equal(BharatAyushmanBharatHealthAccountNumberError.Characters, thrown.Error);
        Assert.False(BharatAyushmanBharatHealthAccountNumber.TryParse("\u00a72-3456-7890-1234", out _));
    }
}
