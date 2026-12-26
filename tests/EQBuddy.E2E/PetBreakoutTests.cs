namespace EQBuddy.E2E;

[Collection("e2e")]
public class PetBreakoutTests
{
    private static AppHarness PetFloat(string scope) =>
        new(settings =>
        {
            settings.Minimized = true;
            settings.MiniStats = ["pet"];
            settings.DisabledBreakouts = ["Damage", "Healing", "Watch", "Loot", "Buffs", "Quests"];
            settings.BreakoutPetScope = scope;
        });

    [Fact]
    public void PetFloatWrapsTheActiveClockAfterChangingPets()
    {
        using var app = PetFloat("session");
        FixtureLog.WriteShifted(Path.Combine(AppHarness.RepoRoot, "tests", "fixtures",
            "eqlog_Testchar_petclock.txt"), app.LogsDir);
        app.Launch();
        app.WaitForDump("petReadout", "Puma,20_dps,Wolf,15_dps", "both pets in the session");
        // The default float clips the elapsed time if the header stays on one line.
        Assert.Matches(@"^Wrap,Pet_damage_·_charmed_\d+:\d{2}$", app.DumpText("petTitle"));
    }

    [Theory]
    [InlineData("fight")]
    [InlineData("session")]
    public void PetFloatShowsEachNamesDps(string scope)
    {
        using var app = PetFloat(scope);
        FixtureLog.WriteShifted(Path.Combine(AppHarness.RepoRoot, "tests", "fixtures",
            "eqlog_Testchar_pets.txt"), app.LogsDir);
        app.Launch();
        app.WaitForDump("petReadout", "Jibekn,12_dps,Genektik,6_dps,Lebn,3_dps",
            $"the {scope} pet float to draw the three names with their own rates");

        // The shifted fixture ended a minute ago. These three hits share one
        // second, so the pull has a different order and divisor from Session.
        app.AppendLogLines("Jibekn hits a ghoul for 1 point of damage.",
            "Genektik hits a ghoul for 6 points of damage.",
            "Lebn hits a ghoul for 3 points of damage.",
            "A ghoul has been slain by Lebn!");
        app.WaitForDump("petReadout", scope == "fight"
            ? "Genektik,6_dps,Lebn,3_dps,Jibekn,1_dps"
            : "Jibekn,11_dps,Genektik,6_dps,Lebn,3_dps",
            $"a new pull to repaint the {scope} list with the right clock and order");
    }
}
