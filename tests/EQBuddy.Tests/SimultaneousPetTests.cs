using EQBuddy.Core;

using EQBuddy.Companion;
using EQBuddy.UI.Shared;
using System.Text.Json;

namespace EQBuddy.Tests;

public class SimultaneousPetTests
{
    private readonly SessionStats _stats = new() { CharacterName = "Vataro" };

    private void Line(int second, string message)
    {
        var time = new DateTime(2026, 12, 26, 10, 0, 0).AddSeconds(second);
        var e = LogParser.Parse(FormattableString.Invariant($"[{time:ddd MMM dd HH:mm:ss yyyy}] {message}"));
        Assert.NotNull(e);
        _stats.Apply(e);
    }

    // Synthetic replay of supported claim shapes, not a recorded Summoner Arte session.
    [Fact]
    public void ThreePetsShareOneClockAndOneAbilityBreakdown()
    {
        Line(0, "Jibekn told you, 'Attacking orc pawn Master.'");
        Line(0, "Jibekn hits orc pawn for 20 points of damage.");
        Line(1, "Genektik says, 'My leader is Vataro.'");
        Line(2, "Genektik hits orc pawn for 40 points of damage.");
        Line(3, "Lebn told you, 'Attacking orc pawn Master.'");
        Line(4, "Orc pawn has taken 30 damage from Poison Bolt by Lebn.");
        Line(5, "Xykon says, 'My leader is Kaybek.'");
        Line(6, "Xykon hits orc pawn for 999 points of damage.");
        Line(7, "Genektik hit orc pawn for 20 points of magic damage by Lifespike.");
        Line(10, "Jibekn hits orc pawn for 100 points of damage. (Critical)");
        var s = _stats.Snapshot();
        Assert.Equal(210, s.DamageDealt);
        Assert.Equal(210, s.PetAbilities.Sum(a => a.Total));
        Assert.Equal(21, s.PetDps);
        Assert.Equal(10, s.CombatSeconds);
        Assert.Equal(160, Assert.Single(s.PetAbilities, a => a.Hits == 3).Total);
        Assert.Equal(1, Assert.Single(s.DamageBySource, a => a.Name == "Pet (Jibekn)").Crits);
        Assert.Equal(210, s.DamageTimeline.Sum(t => t.Damage));
        Assert.Equal(210, s.LastFight!.DamageOut);
        var start = s.LastFight.Start;
        var journal = _stats.JournalWindow(start, start.AddSeconds(10));
        // Even a later claim on the bystander's name must not rewrite the timeline.
        var timeline = TimelineBuilder.Build(journal, start, 10, "Xykon");
        Assert.Equal(210, timeline.Lanes.Where(l => l.Kind == LaneKind.Pet).Sum(l => l.Total));
        foreach (bool fight in new[] { true, false })
            CheckRows(s, fight, "Jibekn=12 dps,Genektik=6 dps,Lebn=3 dps");
        Line(10, "Orc pawn has been slain by Jibekn!");
        Assert.Equal(1, _stats.Snapshot().YourKillCount);
        CheckRows(_stats.Snapshot(), true, "Jibekn=12 dps,Genektik=6 dps,Lebn=3 dps");

        Line(40, "Lebn hits a ghoul for 45 points of damage.");
        Line(45, "Jibekn hits a ghoul for 15 points of damage.");
        CheckRows(_stats.Snapshot(), true, "Lebn=9 dps,Jibekn=3 dps");
        Line(45, "A ghoul has been slain by Lebn!");
        s = _stats.Snapshot();
        CheckRows(s, true, "Lebn=9 dps,Jibekn=3 dps");
        CheckRows(s, false, "Jibekn=9 dps,Lebn=5 dps,Genektik=4 dps");
        Assert.Equal(18, s.PetDps);
        if (Environment.GetEnvironmentVariable("EQBUDDY_SHOOT") == "1" &&
            Environment.GetEnvironmentVariable("EQBUDDY_PET_SHOOT_OUT") is { } path)
            File.WriteAllText(path, JsonSerializer.Serialize(Phone(s), CompanionSnapshot.JsonOpts));
    }

    private static CompanionSnapshot Phone(StatsSnapshot s) =>
        CompanionProjection.Build(new CompanionInputs
        {
            Stats = s, Character = "Vataro", AppVersion = "2.0.9", Offered = [CompanionSurfaces.Combat],
        }, DateTime.Now);

    private static void CheckRows(StatsSnapshot s, bool fight, string expected)
    {
        var meter = LivePresentation.Meter(BreakoutPresentation.Pet, s, fight, DateTime.Now);
        var board = Phone(s).Combat!.Boards.Single(b => b.Key == "pet");
        var pets = fight ? board.FightPets : board.SessionPets;
        Assert.Equal(expected, string.Join(",", meter.Pets!.Rows.Select(r => $"{r.Name}={r.Rate}")));
        Assert.Equal(meter.Pets.Rows.ToArray(), pets!.Rows.ToArray());
        Assert.Equal(meter.Rows.Sum(r => r.Total), pets.Rows.Sum(r => r.Total));
        Assert.Equal(meter.Subtext, fight ? board.FightHeader : board.SessionHeader);
        Assert.Equal("Pet", board.Label);
        Assert.Equal("Pet damage", meter.Title);
    }

    [Fact]
    public void RepeatedClaimsDoNotSplitNamesOrGuessWhoYourPetWas()
    {
        Line(0, "Jibekn says, 'My leader is Vataro.'");
        Line(0, "Jibekna hits a ghoul for 999 points of damage.");
        Line(0, "Jibekn hits a ghoul for 4 points of damage.");
        Line(0, "Lebn told you, 'Attacking a ghoul Master.'");
        Line(0, "Jibekna says, 'My leader is Other.'");
        Line(0, "Jibekn told you, 'Attacking a ghoul Master.'");
        Line(0, "JIBEKN hits a ghoul for 3 points of damage.");
        Line(0, "Your pet hits a ghoul for 2 points of damage.");
        var s = _stats.Snapshot();
        Assert.Equal(9, s.DamageDealt);
        CheckRows(s, true, "Jibekn=7 dps,Unattributed=2 dps");
        Assert.Contains("9 dps", Phone(s).Combat!.Boards.Single(b => b.Key == "pet").FightHeader);
    }

    [Fact]
    public void RetirementIsPerNameAndNeverRewritesPreviousDamage()
    {
        Line(0, "Jibekn says, 'My leader is Vataro.'");
        Line(0, "Genektik says, 'My leader is Vataro.'");
        Line(0, "Lebn says, 'My leader is Vataro.'");
        Line(1, "Jibekn hits orc pawn for 4 points of damage.");
        Line(2, "Genektik hits orc pawn for 7 points of damage.");
        Line(3, "Jibekn has been slain by orc pawn!");
        Line(4, "Genektik says, 'My leader is Other.'");
        Line(5, "Jibekn hits orc pawn for 999 points of damage.");
        Line(6, "Genektik hits orc pawn for 999 points of damage.");
        Line(7, "Lebn hits orc pawn for 1 point of damage.");
        Assert.Equal(12, _stats.Snapshot().DamageDealt);
        _stats.CharacterName = "Douglas";
        Line(8, "Lebn hits orc pawn for 999 points of damage.");
        Assert.Equal(12, _stats.Snapshot().DamageDealt);
        Line(9, "Lebn says, 'My leader is Douglas.'");
        _stats.Reset();
        Line(10, "Lebn hits orc pawn for 999 points of damage.");
        Assert.Empty(_stats.Snapshot().PetAbilities);
    }

    [Fact]
    public void ProvisionalMergesOnceEvenAfterKillAndDoesNotBecomeASummon()
    {
        Line(0, "Jibekn says, 'My leader is Vataro.'");
        Line(1, "a puma blinks.");
        Line(2, "A puma slashes a ghoul for 11 points of damage. (Critical)");
        Line(3, "A ghoul has been slain by Jibekn!");
        Line(4, "Jibekn told you, 'Attacking orc pawn Master.'");
        var prior = _stats.Snapshot();
        Assert.Equal("Pet? (Puma)", Assert.Single(prior.LastFight!.ByAbility).Name);
        Line(5, "A puma told you, 'Attacking orc pawn Master.'");
        Line(6, "A puma told you, 'Attacking orc pawn Master.'");
        var s = _stats.Snapshot();
        var row = Assert.Single(PetDamage.Contributors(s, true));
        Assert.Equal(("Pet (Puma)", 11L, 1), (row.Name, row.Total, row.Crits));
        Assert.Equal("Pet? (Puma)", Assert.Single(prior.LastFight.ByAbility).Name);
        Line(8, "A puma hits Jibekn for 5 points of damage.");
        Line(9, "A puma hits YOU for 8 points of damage.");
        Line(10, "A puma hits orc pawn for 999 points of damage.");
        Line(11, "Jibekn hits orc pawn for 4 points of damage.");
        Assert.Equal(20, _stats.Snapshot().DamageDealt);
        Line(12, "You begin casting Charm.");
        Line(14, "a puma has been charmed.");
        Line(15, "A puma hits orc pawn for 2 points of damage.");
        Line(16, "Jibekn hits orc pawn for 3 points of damage.");
        Assert.Equal(25, _stats.Snapshot().DamageDealt);
    }

    [Fact]
    public void ADisprovedBlinkCannotBePromotedByALaterPetOfTheSameName()
    {
        Line(0, "a puma blinks.");
        Line(1, "A puma slashes a ghoul for 11 points of damage.");
        Line(2, "A puma says, 'My leader is Other.'");
        Line(3, "a puma blinks.");
        Line(4, "A puma slashes a ghoul for 3 points of damage.");
        Line(5, "A puma told you, 'Attacking a ghoul Master.'");
        var s = _stats.Snapshot();
        foreach (var rows in new[] { s.DamageBySource, s.LastFight!.ByAbility })
        {
            Assert.Equal(3, Assert.Single(rows, r => r.Name == "Pet (Puma)").Total);
            Assert.Equal(11, Assert.Single(rows, r => r.Name.StartsWith("Pet?")).Total);
        }
    }

    [Fact]
    public void ATargetedCharmFadeRetiresEvenATellOnlyClaim()
    {
        Line(0, "A puma told you, 'Attacking a ghoul Master.'");
        Line(1, "Lebn says, 'My leader is Vataro.'");
        Line(2, "Your Charm spell has worn off of a puma.");
        Line(3, "A puma slashes a ghoul for 99 points of damage.");
        Line(4, "Lebn hits a ghoul for 2 points of damage.");
        Assert.Equal(2, _stats.Snapshot().DamageDealt);
    }

    [Theory]
    [InlineData(10)]
    [InlineData(21)]
    public void AnotherPetsFadeNeitherKeepsItsClaimNorBorrowsTheFirstHold(int fade)
    {
        var settings = new AppSettings();
        settings.ApplyDefaultRules();
        Line(0, "Lebn says, 'My leader is Vataro.'");
        Line(1, "You begin casting Charm.");
        Line(3, "a puma has been charmed.");
        Line(8, "Your Charm spell has worn off of a puma.");
        Line(9, "A wolf told you, 'Attacking a ghoul Master.'");
        Line(9, "A wolf hits a ghoul for 3 points of damage.");
        Line(fade, "Your Charm spell has worn off of a wolf.");
        Line(fade + 1, "A wolf hits a ghoul for 99 points of damage.");
        Line(fade + 2, "Lebn hits a ghoul for 2 points of damage.");

        var s = _stats.Snapshot(recentWindow: null, rules: settings.TrackedRules);
        Assert.Equal(5, s.DamageDealt);
        Assert.Equal("Lebn", s.PetName);
        Assert.Equal("Charm (Wolf)", Assert.Single(s.Tracked).LastItem);
    }

    [Theory]
    [InlineData("Vataro", "Other", 1)]
    [InlineData("Other", "Vataro", 0)]
    [InlineData("Vataro", "Vataro", 1)]
    public void SessionRecentAndWatchCountPetKillsByLeaderAtTheKill(string leader, string laterLeader, int expected)
    {
        var rule = new TrackedRule { Name = "Orcs", Pattern = "orc", Kind = WatchKind.Kill, Enabled = true };
        Line(0, $"Jibekn says, 'My leader is {leader}.'");
        Line(1, "Orc pawn has been slain by Jibekn!");
        Line(2, $"Jibekn says, 'My leader is {laterLeader}.'");

        // Both readers must see the kill for the first time after the second claim.
        var s = _stats.Snapshot(recentWindow: TimeSpan.FromMinutes(10), rules: [rule]);
        Assert.Equal(expected, s.YourKillCount);
        Assert.NotNull(s.Recent);
        Assert.Equal(expected, s.Recent.Kills);
        Assert.Equal(expected, Assert.Single(s.Tracked, r => r.Id == rule.Id).TotalQuantity);
    }

    [Theory]
    [InlineData(true)]
    [InlineData(false)]
    public void CombinedDamageKeepsTheRunningCharmClockWithoutASinglePetTitle(bool fight)
    {
        Line(1, "You begin casting Charm.");
        Line(3, "a puma has been charmed.");
        Line(4, "A puma hits a ghoul for 4 points of damage.");
        Line(8, "Your Charm spell has worn off of a puma.");
        Line(20, "You begin casting Charm.");
        Line(22, "a wolf has been charmed.");
        Line(23, "A wolf hits a ghoul for 3 points of damage.");

        var s = _stats.Snapshot();
        var now = new DateTime(2026, 12, 26, 10, 0, 32);
        Assert.Equal("Wolf", s.PetName);
        Assert.Equal(now.AddSeconds(-10), s.CharmedSince);
        var meter = LivePresentation.Meter(BreakoutPresentation.Pet, s, fight, now);
        Assert.Equal("Pet damage · charmed 0:10", meter.Title);
    }

    [Fact]
    public void ReplacementAndTargetlessFadeLeaveTheOtherConfirmedNameAlone()
    {
        Line(0, "Jibekn says, 'My leader is Vataro.'");
        Line(1, "You begin casting Charm.");
        Line(3, "a puma has been charmed.");
        Line(4, "A puma hits orc pawn for 6 points of damage.");
        Line(5, "You begin casting Charm.");
        Line(7, "a wolf has been charmed.");
        Line(8, "A puma hits orc pawn for 999 points of damage.");
        Line(9, "Jibekn told you, 'Attacking orc pawn Master.'");
        Line(10, "A wolf hits orc pawn for 5 points of damage.");
        Line(11, "Your charm spell has worn off.");
        Line(12, "A wolf hits orc pawn for 999 points of damage.");
        Line(13, "Jibekn hits orc pawn for 4 points of damage.");
        var s = _stats.Snapshot();
        Assert.Equal(15, s.DamageDealt);
        Assert.Null(s.CharmedSince);
        Assert.Equal("Jibekn", s.PetName);
        Assert.Equal("Pet damage", LivePresentation.Meter("pet", s, false, DateTime.Now).Title);
    }

    [Fact]
    public void ThePageRendersBothProjectedPetListsAndTheirHeadings()
    {
        var path = Path.Combine(AppContext.BaseDirectory, "..", "..", "..", "..", "..",
            "src", "EQBuddy.Companion", "Web", "index.html");
        var page = File.ReadAllText(path);
        string combat = page[page.IndexOf("function renderCombat(", StringComparison.Ordinal)..
            page.IndexOf("function mixStrip(", StringComparison.Ordinal)];
        foreach (var field in new[] { "b.fightPets", "b.sessionPets", "pets.heading", "pets.abilityHeading",
                     "rowList(pets.rows", "right: r.rate" })
            Assert.Contains(field, combat, StringComparison.Ordinal);
        Assert.DoesNotContain("same names combined", page);
    }

    [Fact]
    public void FixedTotalSplitRepaintsBothSurfacesAndOldSnapshotsStillHaveAbilities()
    {
        StatsSnapshot Split(int a) => new()
        {
            PetAbilities = [new("Bite", 2, 12)],
            DamageBySource = [new("Pet (A)", 1, a) { Kind = OutputKind.Pet },
                new("Pet (B)", 1, 12 - a) { Kind = OutputKind.Pet }],
        };
        LiveMeter Meter(StatsSnapshot s) => LivePresentation.Meter("pet", s, false, DateTime.Now);
        string Desktop(int a) => LivePresentation.MeterSignature("pet", false, "Total", Meter(Split(a)));
        string Mobile(int a) => CompanionProjection.SectionFingerprints(Phone(Split(a)))[CompanionSurfaces.Combat];
        Assert.NotEqual(Desktop(8), Desktop(9));
        Assert.NotEqual(Mobile(8), Mobile(9));
        var old = new StatsSnapshot { PetAbilities = [new("Bite", 2, 12)] };
        Assert.Null(Meter(old).Pets);
        Assert.Single(Meter(old).Rows);
        Assert.Contains("12 dps", Phone(old).Combat!.Boards.Single(b => b.Key == "pet").SessionHeader);
    }
}
