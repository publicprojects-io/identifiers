// The README's code examples, run as tests so that the README cannot drift from the code.
// Generated from the same snippets as the README.
using System.Linq;
using Xunit;

namespace PublicProjects.Tests;

public class IndonesiaNomorIndukKependudukanReadmeTests
{
    /// <summary>README: 1. Validate what the user typed</summary>
    [Fact]
    public void Tutorial1()
    {
        var typed = "3171 0145 0180 0001";
        if (IndonesiaNomorIndukKependudukan.Validate(typed) is null)
        {
            // Accept the value.
        }
        Assert.True(IndonesiaNomorIndukKependudukan.IsValid(typed));
    }

    /// <summary>README: 2. Tell the user what is wrong</summary>
    [Fact]
    public void Tutorial2()
    {
        static string Message(IndonesiaNomorIndukKependudukanError error) => error switch
        {
                IndonesiaNomorIndukKependudukanError.Characters => "This number contains characters that are not allowed.",
                IndonesiaNomorIndukKependudukanError.Length => "This number has the wrong number of characters.",
                IndonesiaNomorIndukKependudukanError.Checksum => "This number looks mistyped: its check digit does not match.",
                IndonesiaNomorIndukKependudukanError.Date => "The date of birth in this number is not a real date.",
                IndonesiaNomorIndukKependudukanError.Structure => "This number does not follow the issuing rules.",
            _ => "This number is not valid.",
        };

        var error = IndonesiaNomorIndukKependudukan.Validate("\u00a7171 0145 0180 0001");
        Assert.Equal("This number contains characters that are not allowed.", error is { } e ? Message(e) : "");
    }

    /// <summary>README: 3. Keep the validated value</summary>
    [Fact]
    public void Tutorial3()
    {
        static string Record(IndonesiaNomorIndukKependudukan id) => $"stored {id.Value.Length} characters";

        var id = IndonesiaNomorIndukKependudukan.Parse("3171 0145 0180 0001");
        Assert.Equal("3171014501800001", id.Value);
        Assert.Equal("stored 16 characters", Record(id));
    }

    /// <summary>README: 4. Normalize before storing</summary>
    [Fact]
    public void Tutorial4()
    {
        Assert.Equal("3171014501800001", IndonesiaNomorIndukKependudukan.Compact("3171 0145 0180 0001"));
    }

    /// <summary>README: 5. Check many values at once</summary>
    [Fact]
    public void Tutorial5()
    {
        string[] inputs = ["3171 0145 0180 0001", "\u00a7171 0145 0180 0001", ""];
        var accepted = inputs.Where(IndonesiaNomorIndukKependudukan.IsValid).ToArray();
        Assert.Equal(new[] { "3171 0145 0180 0001" }, accepted);

        var problems = inputs.Select(IndonesiaNomorIndukKependudukan.Validate).Where(error => error is not null).ToArray();
        Assert.Equal(2, problems.Length);
    }

    /// <summary>README: 6. Catch an invalid value</summary>
    [Fact]
    public void Tutorial6()
    {
        var thrown = Assert.Throws<IndonesiaNomorIndukKependudukanException>(() => IndonesiaNomorIndukKependudukan.Parse("\u00a7171 0145 0180 0001"));
        Assert.Equal(IndonesiaNomorIndukKependudukanError.Characters, thrown.Error);
        Assert.False(IndonesiaNomorIndukKependudukan.TryParse("\u00a7171 0145 0180 0001", out _));
    }
}
