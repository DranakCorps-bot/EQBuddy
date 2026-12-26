namespace EQBuddy.E2E;

[Collection("e2e")]
public class PetBreakoutTests
{
    [Theory]
    [InlineData("fight")]
    [InlineData("session")]
    public void PetFloatShowsEachNamesDps(string scope)
    {
        using var app = new AppHarness(settings =>
        {
            settings.Minimized = true;
            settings.MiniStats = ["pet"];
            settings.DisabledBreakouts = ["Damage", "Healing", "Watch", "Loot", "Buffs", "Quests"];
            settings.BreakoutPetScope = scope;
        });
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
