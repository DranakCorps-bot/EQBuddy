using EQBuddy.Core;
using Xunit;

namespace EQBuddy.Tests;

/// <summary>
/// **THE CURATED GAME→WIKI SPELLING TABLE** (DRA-149 D2, plan P2; its one row deleted DRA-4737).
///
/// <para>A curated file is only as good as the survey behind it (trap 73), so every row is
/// checked against the SHIPPED catalog in BOTH directions rather than read: the wiki title must
/// be a record, and the game spelling must NOT be. A row whose game spelling already resolves
/// is not a fix, it is a rewrite of a name that was working — and it would be invisible,
/// because the lookup would go on succeeding.</para>
///
/// <para>That second direction is what retired the table's only row: the 2026-12-07 eqlwiki
/// refresh added a page under the game's spelling of the Founder's bow, the row went red here,
/// and it was deleted. The bow resolving with NO alias is now the committed fact.</para>
///
/// <para>The table ships EMPTY, so the lookup is proven to fire on a row this file supplies —
/// the deleted row, as a fixture (trap 78: an empty table matches nothing and reports clean).
/// The committed negative is the one the ruling turns on: an unknown misspelling comes back
/// UNCHANGED, so it stays unread and gets said out loud instead of being guessed at.</para>
/// </summary>
public class ItemNameAliasesTests
{
    private const string BowGame = "Deterioriated Ancient Faydark Longbow";
    private const string BowOldWikiTitle = "Deteriorated Ancient Faydark Longbow";

    /// <summary>The row the table held from DRA-149 D2 until DRA-4737, used only as a FIXTURE
    /// for the lookup — never shipped.</summary>
    private static readonly Dictionary<string, string> RetiredRowIndex = ItemNameAliases.Index(
        [new ItemNameAliases.Alias(BowGame, BowOldWikiTitle, "test fixture: the retired DRA-149 D2 row")]);

    /// <summary>
    /// **The Founder's bow, end to end through the seam every reader uses — with no alias.**
    /// The dump's spelling folds its "+N" and finds a catalog record filed under that same
    /// spelling, because eqlwiki now titles the page the way the game prints it.
    /// </summary>
    [Theory]
    [InlineData("Deterioriated Ancient Faydark Longbow +2")]
    [InlineData("Deterioriated Ancient Faydark Longbow +8")]
    [InlineData("Deterioriated Ancient Faydark Longbow")]
    [InlineData("deterioriated ancient faydark longbow +2")]
    public void TheFoundersBowResolvesToItsOwnCatalogRecordWithNoAlias(string inGame)
    {
        Assert.DoesNotContain(ItemNameAliases.Rows,
            r => r.Game.Equals(BowGame, StringComparison.OrdinalIgnoreCase));

        Assert.Equal(BowGame, EqlWikiItemService.NormalizeTitle(inGame),
            StringComparer.OrdinalIgnoreCase);

        // …and the SHIPPED catalog answers under the game's own spelling.
        var record = ItemCatalog.Default.Find(inGame);
        Assert.NotNull(record);
        Assert.Equal(BowGame, record!.Name);
        Assert.Contains("RANGE", record.Slots);
    }

    /// <summary>
    /// **THE LOOKUP STILL FIRES** on a row that exists — the same code path
    /// <see cref="ItemNameAliases.Resolve(string)"/> runs, over a row this test supplies, so the
    /// empty shipped table cannot hide a seam that no longer rewrites anything.
    /// </summary>
    [Theory]
    [InlineData("Deterioriated Ancient Faydark Longbow")]
    [InlineData("deterioriated ancient faydark longbow")]
    [InlineData("DETERIORIATED ANCIENT FAYDARK LONGBOW")]
    public void ARowThatExistsIsRewrittenWholeStringAndCaseInsensitively(string name)
    {
        Assert.Equal(BowOldWikiTitle, ItemNameAliases.Resolve(name, RetiredRowIndex));
    }

    /// <summary>
    /// **NEVER FUZZY, and this is the assertion that says so.**
    ///
    /// <para>Every one of these is a near-miss of a real row, and every one of them must come
    /// back untouched — through the shipped table AND through an index that holds the row they
    /// nearly match, which is the case that can actually fail: a longer name CONTAINING the
    /// game spelling is a different item, a shorter one is a different item, and a name nobody
    /// has measured is an item EQBuddy has not read about. Answering any of them would let the
    /// room describe stats, drops and camps belonging to something the player is not wearing,
    /// which is the "uniquely wrong" failure this repo refuses to trade for coverage.</para>
    /// </summary>
    [Theory]
    [InlineData("Deterioriated Ancient Faydark Shortbow")]
    [InlineData("Ancient Faydark Longbow")]
    [InlineData("Ornate Deterioriated Ancient Faydark Longbow")]
    [InlineData("Deterioriated Ancient Faydark Longbow of the Sky")]
    [InlineData("Rusty Braod Sword")]
    [InlineData("")]
    public void AnUnknownMisspellingResolvesToItselfAndIsNeverGuessedAt(string name)
    {
        Assert.Equal(name, ItemNameAliases.Resolve(name));
        Assert.Equal(name, ItemNameAliases.Resolve(name, RetiredRowIndex));
    }

    /// <summary>
    /// Every row is REAL, in both directions, against the shipped catalog. The table may be
    /// empty — this is the guard a future row has to pass.
    ///
    /// <para>The second half is the one that would go stale silently: if a later refresh adds a
    /// page under the GAME's spelling, a row stops being a fix and starts being a redirect
    /// away from a record that exists. Then it should be deleted, and this is what says so —
    /// it said so for the Founder's bow on the 2026-12-07 refresh.</para>
    /// </summary>
    [Fact]
    public void EveryCuratedRowNamesAWikiRecordAndAGameSpellingTheCatalogLacks()
    {
        foreach (var row in ItemNameAliases.Rows)
        {
            Assert.NotEqual(row.Game, row.Wiki, StringComparer.OrdinalIgnoreCase);

            // The wiki side is a record. Found by NAME rather than through Find(), which would
            // route back through the alias and pass for a row pointing at nothing.
            Assert.True(
                ItemCatalog.Default.All.Any(r =>
                    r.Name.Equals(row.Wiki, StringComparison.OrdinalIgnoreCase)),
                $"alias target '{row.Wiki}' is not a record in the shipped catalog");

            // The game side is NOT a record — otherwise the row rewrites a working name.
            Assert.False(
                ItemCatalog.Default.All.Any(r =>
                    r.Name.Equals(row.Game, StringComparison.OrdinalIgnoreCase)),
                $"alias source '{row.Game}' IS a record in the shipped catalog — the row is a "
                + "rewrite of a name that already resolved, not a fix; delete it");

            // A curated row with no evidence is a guess wearing a table's clothes (trap 73).
            Assert.NotEmpty(row.Evidence);
            Assert.Contains(row.Wiki, row.Evidence, StringComparison.OrdinalIgnoreCase);
        }

        // One key per game spelling: two rows for one name is a table that answers differently
        // depending on which one the dictionary happened to keep.
        Assert.Equal(
            ItemNameAliases.Rows.Count,
            ItemNameAliases.Rows.Select(r => r.Game)
                .Distinct(StringComparer.OrdinalIgnoreCase).Count());

        // The fact that retired the bow's row, committed: the game's spelling is a record, so
        // a row for it could never pass the loop above again.
        Assert.Contains(ItemCatalog.Default.All, r => r.Name == BowGame);
    }

    /// <summary>The tier suffix comes off FIRST, so one name covers every "+N" — otherwise the
    /// Founder's "+8" would be unread while his fixture's "+2" worked.</summary>
    [Fact]
    public void TheTierSuffixIsFoldedBeforeTheTableIsAsked()
    {
        for (var tier = 1; tier <= 9; tier++)
            Assert.Equal(BowGame, EqlWikiItemService.NormalizeTitle($"{BowGame} +{tier}"));
    }

    /// <summary>
    /// **THE PLAYER'S WIKI DOOR GOES THROUGH THE SAME SEAM**, so the bow opens the page under
    /// the spelling eqlwiki now files it under, with the "+N" folded off.
    ///
    /// <para>And a name the catalog has never heard of searches for the GAME's spelling, which
    /// is the right answer for the door under the unread sentence: that is the string the
    /// player can compare against what the wiki shows them.</para>
    /// </summary>
    [Fact]
    public void TheWikiSearchDoorCarriesTheResolvedSpelling()
    {
        var bowDoor = UI.Shared.WikiLinks.Search($"{BowGame} +2");
        Assert.Contains(Uri.EscapeDataString(BowGame), bowDoor);
        Assert.DoesNotContain(Uri.EscapeDataString("+2"), bowDoor);

        Assert.Contains(
            Uri.EscapeDataString("Mystery Pauldrons"),
            UI.Shared.WikiLinks.Search("Mystery Pauldrons +3"));
    }
}
