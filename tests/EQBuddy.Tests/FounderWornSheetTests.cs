using EQBuddy.Core;
using EQBuddy.UI.Shared;
using Xunit;

namespace EQBuddy.Tests;

/// <summary>
/// **THE FOUNDER'S OWN DUMP, AGAINST THE SHIPPED CATALOG** (DRA-149 D2, plan P2; the FAIL's
/// item 1, *"worn bow missing"* — re-pinned DRA-4737 when eqlwiki gained the game's spelling).
///
/// <para>Everything here runs over <c>tests/fixtures/inventory/dranak.txt</c> and
/// <see cref="ItemCatalog.Default"/>: his real twenty-one worn rows and the ~11k records that
/// actually ship. That is the whole point — the unit tests beside this one prove the RULES with
/// two-row fixtures, and none of them could have caught a spelling that only exists in the real
/// pair. A reduction of the situation is not the situation (trap 23).</para>
///
/// <para><b>History.</b> In DRA-149 the game's spelling of his bow (<c>Deterioriated</c>)
/// matched no catalog record, the Range row was dropped silently, and a curated alias joined it
/// to the wiki's <c>Deteriorated</c> page. The 2026-12-07 refresh added a page under the
/// game's own spelling, the alias was deleted (DRA-4737), and the bow now resolves with no
/// alias at all. What D2 added that still matters is the NAMING of a dropped row, and that is
/// still run here against his real dump, with a page taken away on purpose.</para>
/// </summary>
public class FounderWornSheetTests
{
    private const string BowInDump = "Deterioriated Ancient Faydark Longbow +2";
    private const string BowBaseName = "Deterioriated Ancient Faydark Longbow";

    private static List<InventoryFile.Entry> Dump() =>
        InventoryFile.ParseEntries(File.ReadAllLines(Path.Combine(
            AppContext.BaseDirectory, "..", "..", "..", "..",
            "fixtures", "inventory", "dranak.txt")));

    /// <summary>The catalog-first arm of <c>EqlWikiItemService.StatsFor</c>, which is the only
    /// arm that answers in a test run: the wiki disk cache is empty, and nothing here
    /// fetches.</summary>
    private static ItemStatsBlock? CatalogStats(string baseName) =>
        ItemCatalog.Default.Find(baseName) is { } rec
        && (rec.Slots.Count > 0 || rec.StatsText.Length > 0)
            ? rec.ToStatsBlock()
            : null;

    /// <summary>
    /// The shipped catalog with the bow's page taken away ON PURPOSE — a stand-in for "the
    /// catalog has no page for this worn row", which is what the Founder hit in DRA-149. It is
    /// a simulation, said as one: the shipped catalog DOES read the bow today.
    /// </summary>
    private static ItemStatsBlock? StatsWithoutTheBowsPage(string baseName) =>
        baseName.Equals(BowBaseName, StringComparison.OrdinalIgnoreCase)
            ? null
            : CatalogStats(baseName);

    /// <summary>
    /// **A WORN ROW THE CATALOG CANNOT READ IS DROPPED AND NAMED** — D2's half that survives
    /// the alias. Twenty-one worn rows go in, twenty anchors come out, and the missing one is
    /// counted and named under the spelling the game printed, which is the string the player
    /// is looking at.
    /// </summary>
    [Fact]
    public void AWornRowWithNoPageIsDroppedAndTheSheetSaysSo()
    {
        var sheet = GearUpgrades.WornFrom(Dump(), StatsWithoutTheBowsPage);

        Assert.Equal(20, sheet.Worn.Count);
        Assert.DoesNotContain("RANGE", sheet.Worn.Select(w => w.Slot));
        Assert.Equal([BowInDump], sheet.Unread);
        Assert.Contains(BowInDump, HelperPresentation.UnreadWorn(sheet.Unread));
    }

    /// <summary>
    /// **WHAT HE SEES NOW, WITH NO ALIAS.** The same dump against the shipped catalog: the
    /// Range anchor EXISTS, it is the bow, its stats are the record eqlwiki files under the
    /// game's own spelling, and there is nothing left to report as unread.
    /// </summary>
    [Fact]
    public void TheRangeAnchorIsTheBowWithNoAliasAndNothingIsUnread()
    {
        Assert.DoesNotContain(ItemNameAliases.Rows,
            r => r.Game.Equals(BowBaseName, StringComparison.OrdinalIgnoreCase));

        var sheet = GearUpgrades.WornFrom(Dump(), CatalogStats);

        Assert.Equal(21, sheet.Worn.Count);
        Assert.Empty(sheet.Unread);
        Assert.Empty(HelperPresentation.UnreadWorn(sheet.Unread));

        var bow = Assert.Single(sheet.Worn, w => w.Slot == "RANGE");
        // The LABEL stays the dump's, "+2" and all (DRA-81 KEEP) — the picker's rows and the
        // stored worn picks are keyed on it.
        Assert.Equal(BowInDump, bow.Name);
        // …and the KEY is the catalog's — since the 2026-12-07 refresh, the game's own
        // spelling, because that is the title eqlwiki files the page under.
        Assert.Equal(BowBaseName, bow.BaseName);
        Assert.Equal(BowBaseName, ItemCatalog.Default.Find(BowInDump)!.Name);
        Assert.Equal(14, bow.Stats.Dmg);
        Assert.Equal(55, bow.Stats.Delay);
    }

    /// <summary>
    /// **THE ANCHOR'S KEY AND THE CATALOG'S KEY CANNOT DISAGREE ANY MORE**, which is the seam
    /// the sweep's same-name refusal rests on.
    ///
    /// <para><c>GearUpgrades.Sweep</c> skips a record whose name equals the anchor's
    /// <c>BaseName</c> — "the catalog holds the item the player is wearing too". While
    /// <c>BaseName</c> was built by a second "+N" stripper that had never heard of a spelling,
    /// that refusal missed for exactly the items an alias covers, and the bow was free to be
    /// offered as an upgrade over itself the moment anything else about the comparison
    /// changed.</para>
    /// </summary>
    [Fact]
    public void EveryAnchorsBaseNameIsTheNameTheCatalogFiledItUnder()
    {
        foreach (var worn in GearUpgrades.WornFrom(Dump(), CatalogStats).Worn)
        {
            var record = ItemCatalog.Default.Find(worn.Name);
            Assert.NotNull(record);
            // Case-insensitively, which is the catalog's OWN key and the refusal's own
            // comparison: the dump prints "Raw-Hide Skullcap" where the wiki titles it
            // "Raw-hide Skullcap", and neither `ItemCatalog.Find` nor the same-name skip in
            // `Sweep` has ever cared. Demanding exact case here would be this test inventing a
            // stricter rule than the code it is about, and the alias table would then be asked
            // to carry a row for every capital letter in the game.
            Assert.Equal(record!.Name, worn.BaseName, StringComparer.OrdinalIgnoreCase);
        }
    }

    /// <summary>
    /// The fixture's own survey, pinned as numbers (trap 23: a shot whose figures you did not
    /// predict has not been reviewed, and the same goes for a fixture).
    ///
    /// <para>Twenty-one worn rows, and the shipped catalog reads every one of them with an
    /// EMPTY alias table. If a refresh drops a page any of them resolves to, this count moves
    /// and says so here — and the fix is a page or a measured alias row, never a fuzzy
    /// match.</para>
    /// </summary>
    [Fact]
    public void TheFixtureHasTwentyOneWornRowsAndTheCatalogReadsEveryOne()
    {
        var wornRows = Dump().Where(e => e.Worn && e.WornSlot.Length > 0).ToList();
        Assert.Equal(21, wornRows.Count);
        Assert.Single(wornRows, e => e.Name == BowInDump);

        Assert.All(wornRows, e => Assert.NotNull(CatalogStats(e.Name)));
        Assert.Empty(GearUpgrades.WornFrom(Dump(), CatalogStats).Unread);
    }
}
