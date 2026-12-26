using System.Windows;
using EQBuddy.Core;
using EQBuddy.UI.Shared;

namespace EQBuddy;

/// <summary>
/// The <c>EQBUDDY_EXPAND</c> debug dump — the WPF widget's only test seam
/// (docs/TestPlan.md §5: this layer has no unit tests, so facts go into the dump and
/// <c>tests/EQBuddy.E2E</c> asserts them from a launched app).
///
/// Lifted out of <c>MainWindow.RefreshUi</c> as the first commit of Inline themes PR 2,
/// exactly as the plan's ratchet amendment prescribed: ~140 lines of pure string-building
/// — a sum, not a pixel — that the hotspot glob was paying for. NOT a partial, because
/// <c>ArchitectureTests</c> sums partials on purpose. It reads MainWindow's internals; if
/// this file starts needing LOGIC rather than formatting, that logic belongs in
/// Core/UI.Shared instead.
/// </summary>
internal static class WidgetDump
{
    /// <summary>The cap in force on whichever theme card currently owns a body, AND the two
    /// inputs it was computed from, or the floor when no card owns one (#250). Only one
    /// theme is ever inline in the review set, and with none open the floor is the honest
    /// answer: nothing is being capped.
    ///
    /// **The inputs travel with the answer, from one selection.** A test that has only the
    /// cap can compare it to a constant, and the constant is a claim about the MONITOR —
    /// the room is clamped to the work area, so a 4000-unit drag on a 1024x768 hosted
    /// runner correctly yields the floor and "the body grew" cannot be asserted there. With
    /// room and chrome in the dump, E2E asserts cap == ThemeBodyCap(room, chrome) against
    /// the control's real MaxHeight, which holds on every screen.</summary>
    private static (double Cap, double Room, double Chrome) ThemeBodyFactsInForce(MainWindow w) =>
        w._progressHost.IsInline ? Facts(w, w._progressCard, w.ProgressSection)
        : w._creatureHost.IsInline ? Facts(w, w._killsCard, w.KillsSection)
        : w._lootHost.IsInline ? Facts(w, w._lootCard, w.LootSection)
        // Quests and World are absent here on purpose: neither has had a card since
        // 2026-09-05 (HUD subtraction cuts 1 and 2), so neither host can be Inline and
        // there is no body to measure. Their window placements are still reported, as
        // questsHostWindowOpen and worldWindowOpen.
        //
        // World was the LAST theme card in the EQBUDDY_EXPAND=1 review set, so a bare
        // EXPAND=1 launch now falls through to the floor here — correctly, since nothing
        // is being capped. The E2E scenarios about a capped body name their card.
        : (EQBuddy.UI.Shared.WidgetMetrics.ThemeBodyMaxHeight, double.NaN, double.NaN);

    private static (double Cap, double Room, double Chrome) Facts<TTab>(
        MainWindow w, ThemeCardView<TTab> card, System.Windows.Controls.Expander section)
        where TTab : struct, Enum =>
        (card.BodyCap, ThemeBodyCapHost.RoomFor(w),
         ThemeBodyCapHost.ChromeFor(w, section, card.BodyChrome));

    /// <summary>
    /// ONE MOMENT PER DUMP: bring every open satellite level with the snapshot this dump
    /// is about to report, before reading a single row count off it.
    ///
    /// **The widget's totals and a window's row counts sit in one dump line and used to
    /// describe two different moments.** Each satellite throttles its follow tick — one
    /// second for Kills &amp; Drops and Gear &amp; Loot, two for Progress and Quests, three
    /// for the wiki pack — so `kills` could be a whole creature behind `killsTotal`, for
    /// seconds, with nothing wrong anywhere.
    ///
    /// That cost the E2E suite four rounds on a hosted runner. A test samples a row count
    /// as its baseline, appends a line and waits for baseline + 1, and `WaitForDump` is an
    /// EQUALITY — so a window still catching up sails PAST the expected number between two
    /// polls and the wait can never be satisfied again (`SessionGoesLive…`: "kills to reach
    /// 14; last seen 13", beside a dump reading `ingestDone=1 logPending=0 killKinds=14` —
    /// the log fully read, the data complete, and the window one row short).
    ///
    /// **The first three rounds guessed at "settled" from stillness; the fourth asked the
    /// app and then waited for an answer the throttles alone were never obliged to give.**
    /// Reporting `surfacesBehind` made the disagreement VISIBLE, which was the right half
    /// of the lesson and only half: a dump that says "these two numbers are a tick apart"
    /// is still a dump carrying two moments. This closes it — trap 56's own general rule,
    /// taken to its second clause: *say which moment each number came from, or MAKE THEM
    /// COME FROM THE SAME ONE.*
    ///
    /// Costs a player nothing: the whole path is behind the <c>EQBUDDY_EXPAND</c> gate,
    /// which already opens every card. It is not free licence either — <c>PaintNow</c> is
    /// the window's own throttled paint with the throttle skipped, never a heavier one
    /// (Gear &amp; Loot stays <c>force: false</c> so the Inventory tab does not re-scan the
    /// game folder, and the wiki pack's lookups are keyed per creature, not per paint).
    /// </summary>
    private static void PaintOneMoment(MainWindow w, long version)
    {
        foreach (var surface in FollowingSurfaces.OpenOn(w))
            if (surface.RenderedVersion != version) surface.PaintNow();
    }

    /// <summary>How many OPEN satellite windows have NOT painted this tick's snapshot —
    /// zero by construction now that <see cref="PaintOneMoment"/> runs first, and kept as
    /// the assertion that it IS. A non-zero here means a window's paint did not record the
    /// version it painted, which is the one way the guarantee above can rot silently.</summary>
    private static int SurfacesBehind(MainWindow w, long version) =>
        FollowingSurfaces.OpenOn(w).Count(s => s.RenderedVersion != version);

    /// <summary>Cards on the widget the player can actually see — the panel's children
    /// minus whatever is hidden in Options → Cards &amp; windows. Read off the SAME panel
    /// ApplySectionLayout fills, so it counts what is on screen rather than re-deriving it
    /// from the catalog, which is the half a subtraction could get wrong (a key can leave
    /// the catalog and stay in the map, and that pair is what throws on startup).</summary>
    private static int CountVisible(MainWindow w) =>
        w.SectionsPanel.Children.OfType<System.Windows.FrameworkElement>()
            .Count(e => e.Visibility == Visibility.Visible);

    /// <summary>A dump value is an integer the suite parses, and -1 is its "absent". A
    /// measurement that has not happened (NaN — never dragged, or a card the layout has not
    /// reached) is exactly that, so it is spelled -1 rather than "NaN".</summary>
    private static double Dumpable(double value) => double.IsFinite(value) ? value : -1;

    /// <summary>The first family a FontFamily names, with the pack path and the spaces taken
    /// out so it is one dump token ("./Fonts/OpenSans/#Open Sans, Segoe UI" → "OpenSans").</summary>
    private static string FirstFace(System.Windows.Media.FontFamily family)
    {
        var first = family.Source.Split(',')[0];
        var hash = first.LastIndexOf('#');
        return (hash >= 0 ? first[(hash + 1)..] : first).Replace(" ", "", StringComparison.Ordinal);
    }

    /// <summary>An offset in whole units, off <see cref="Dumpable"/> so "absent" is spelled
    /// the one way. <c>DumpValue</c> parses integers, so a fractional DIP would read as -1
    /// (its "the key is not there") and a wrong assertion would look like a missing key.
    /// </summary>
    private static double Offset(double value) => Math.Round(Dumpable(value));

    /// <summary>Write the dump when the EXPAND gate is up. Same guard, same file, same
    /// keys as the block always had — the E2E suite's assertions are the contract.
    ///
    /// **The catch at the bottom used to be bare, and that is what a frozen debug.txt
    /// beside a living app looks like from outside.** A throw anywhere in the block —
    /// including <see cref="PaintOneMoment"/>'s satellite paints, which run real WPF
    /// layout from inside the dump path — was swallowed silently: the FILE stopped
    /// advancing while <c>_uiTicks</c> went on climbing in memory and the app lived on,
    /// which the E2E harness can only read as "the app STOPPED TICKING". Four CI reds on
    /// `TheGearCardDrawsItsGroupsAndPivotsBetweenSlotAndZone` are frozen-at-tick-4/5/6
    /// dumps with an EMPTY error.log beside them (Fable, RELEASE-GATE item, 2026-09-06),
    /// and nothing in the artifact could tell a swallowed throw here from a dispatcher
    /// that never ran the timer again. That is trap 34's shape at its worst: the WPF
    /// layer's ONLY test seam could not report its own failure, so its failure read as a
    /// dead app.
    ///
    /// So it says which. <c>App.LogError</c> puts the exception in the profile's
    /// error.log, which <c>AppHarness.Artifacts()</c> already folds into every timeout
    /// message — the instrument rides the existing channel rather than adding one. Then a
    /// minimal <c>tick=… dumpError=…</c> fallback replaces the dump, so the artifact of
    /// the next red names the family in one line: an ADVANCING tick beside a
    /// <c>dumpError</c> is a throw in here; a FROZEN tick with no <c>dumpError</c> is the
    /// dispatcher, and the two used to be the same picture. The fallback write is inside
    /// its own try, because a logger that can throw is the bug it reports.
    ///
    /// This claims no fix. It is the instrument that makes the next red readable.</summary>
    public static void MaybeWrite(MainWindow w, StatsSnapshot s)
    {
        if (!string.IsNullOrWhiteSpace(Environment.GetEnvironmentVariable("EQBUDDY_EXPAND")))
        {
            try
            {
                // FIRST, before anything is read: every open satellite paints THIS
                // snapshot, so the row counts below and the totals beside them are one
                // moment. See PaintOneMoment.
                PaintOneMoment(w, s.Version);
                // One selection of the card that owns a body, read once: the cap and the
                // two inputs it came from have to describe the SAME card.
                var body = ThemeBodyFactsInForce(w);
                // Row counts say "a new name appeared"; the snapshot totals say "the
                // session moved" — the E2E suite (tests/EQBuddy.E2E) asserts on both.
                var dump = $"dmgSrc={w.DamageSourceList.Items.Count} dmgTaken={w.DamageTakenList.Items.Count} " +
                    // The KILLS & DROPS launcher card (docs/Themes.md). It replaced the
                    // Kills card, whose row counts used to be asserted here; what a reader
                    // sees now is one line, so that is what this pins. The ROWS moved with
                    // the surface into CreatureWindow.DebugFacts() below, where the same
                    // E2E assertions read them — the point being that they are the SAME
                    // numbers out of a new host.
                    $"killsCard={(w.KillsSection.Visibility == Visibility.Visible ? 1 : 0)} " +
                    $"killsSummaryLen={w.KillsHeader.Text.Length} " +

                    // The PROGRESS THEME's launcher card (docs/Themes.md). It replaced
                    // five cards whose row counts used to be asserted here; what a reader
                    // sees now is one line, so that is what this pins — the card is
                    // present, and folding five cards into it kept their numbers on
                    // screen rather than quietly losing the glance. Exactly the shape
                    // questsCard/questsSummaryLen took when the quest cards folded.
                    //
                    // The ROWS moved with the surfaces, into ProgressWindow.DebugFacts()
                    // below, where the same E2E assertions read them.
                    $"progressCard={(w.ProgressSection.Visibility == Visibility.Visible ? 1 : 0)} " +
                    $"progressSummaryLen={w.ProgressHeader.Text.Length} " +
                    // WHO OWNS THE PROGRESS BODY. Pinned here while the launcher is still
                    // a plain Button, so Inline themes PR 1 has to keep them true rather
                    // than define them: today progressInline can only ever be 0, and the
                    // assertion that it IS 0 is what makes the 1 mean something later.
                    //
                    // The two are never both 1 — that is ThemeHost's one invariant, and
                    // on Avalonia it is what keeps the app from throwing (one control,
                    // one visual parent). progressTab/progressTabs stay the WINDOW's to
                    // report while it is up: DumpValue takes the FIRST match in the file,
                    // so two emitters of one key is not a conflict the suite can see.
                    $"progressInline={(w._progressHost.IsInline ? 1 : 0)} " +
                    $"progressWindowOpen={(w._progressHost.IsWindowOpen ? 1 : 0)} " +
                    // The CARD's strip, and only while the card owns the body. The window
                    // reports the same two keys from its own DebugFacts, and DumpValue
                    // takes the FIRST match in the file — so emitting both at once would
                    // not be a conflict the suite could see. One owner of the body, one
                    // owner of the keys that describe it.
                    (w._progressHost.IsInline
                        ? $"progressTab={ProgressSurface.KeyFor(w._progressCard.SelectedTab)} " +
                          $"progressTabs={w._progressCard.TabCount} "
                        : "") +
                    // #250: the expanded theme body's cap, and the height it is derived
                    // from. 320 on a widget nobody has dragged — which is the assertion
                    // that matters, because "pixel-identical until you touch the grip" is
                    // the whole safety of the change and nothing else can see it. The
                    // WPF layer has no unit tests (docs/TestPlan.md §5), and an absent
                    // control photographs as an unremarkable panel (trap 29), so a
                    // screenshot could never say what number is in force.
                    // Has the startup replay FINISHED? The watcher's own answer, which is
                    // the only honest one: every test samples a baseline and waits for
                    // baseline + 1, and a counter still climbing through the fixture sails
                    // past the expected value between two polls. Quiet is not the same as
                    // done — a slow machine pauses mid-ingest, and the two hosted-runner
                    // flakes this key exists for both read as "settled" to a harness that
                    // was watching for stillness instead of asking.
                    $"ingestDone={(w._watcher.InitialIngestDone ? 1 : 0)} " +
                    // And the OTHER half of "is this dump settled?", which ingestDone
                    // cannot answer: how many open satellite windows have not yet painted
                    // the snapshot the totals below came from. See SurfacesBehind — the
                    // log being read and the windows being drawn are two facts, and the
                    // E2E flake this pair exists for needed both.
                    $"surfacesBehind={SurfacesBehind(w, s.Version)} " +
                    $"themeBodyCap={body.Cap:0} " +
                    // ...and the two numbers it was computed FROM, so a test can assert the
                    // relationship instead of a constant. -1 means "no measurement": the
                    // widget was never dragged, or no card owns a body.
                    $"themeBodyRoom={Dumpable(body.Room):0} " +
                    $"themeBodyChrome={Dumpable(body.Chrome):0} " +
                    // Its own key rather than a sentinel inside contentHeight: DumpValue
                    // answers -1 for "absent", so a NaN spelled as -1 would be a value the
                    // suite cannot tell from a dump that never mentioned it.
                    $"contentHeightAuto={(double.IsNaN(w._settings.ContentHeight) ? 1 : 0)} " +
                    $"contentHeight={(double.IsNaN(w._settings.ContentHeight) ? 0 : w._settings.ContentHeight):0} " +
                    // The other two themes' placement, PR 2 - same contract as the
                    // progress keys above: inline and windowOpen are never both 1, and
                    // the tab keys are emitted only while the CARD owns the body.
                    $"killsInline={(w._creatureHost.IsInline ? 1 : 0)} " +
                    $"killsWindowOpen={(w._creatureHost.IsWindowOpen ? 1 : 0)} " +
                    (w._creatureHost.IsInline
                        ? $"killsTab={CreatureSurface.KeyFor(w._killsCard.SelectedTab)} " +
                          $"killsTabs={w._killsCard.TabCount} "
                        : "") +
                    $"lootInline={(w._lootHost.IsInline ? 1 : 0)} " +
                    $"lootWindowOpen={(w._lootHost.IsWindowOpen ? 1 : 0)} " +
                    (w._lootHost.IsInline
                        ? $"lootTab={LootSurface.KeyFor(w._lootCard.SelectedTab)} " +
                          $"lootTabs={w._lootCard.TabCount} "
                        : "") +
                    // Quests has no card to be inline in since 2026-09-05 (HUD subtraction
                    // cut 1), so questsInline/questsCardTab/questsCardTabs are gone with
                    // it. What is left is the only placement the surface still has, and
                    // the one this cut has to keep true: the WINDOW opens, from the
                    // context-menu row, the hotkey, or EQBUDDY_QUESTS.
                    $"questsHostWindowOpen={(w._questsHost.IsWindowOpen ? 1 : 0)} " +
                    $"raidsDefeated={w._raidLedger.DefeatedCount()} " +
                    // The WORLD theme's placement. `worldInline`, and the `worldTab`/
                    // `worldTabs` pair the CARD emitted, went with the card on 2026-09-05
                    // (HUD subtraction cut 2) — the same shape as Quests above. The window
                    // still reports worldTab/worldTabs from its own DebugFacts(), which is
                    // where WorldOpenersTests reads them; the widget no longer has an
                    // opinion, so the dump can no longer carry two answers to one key
                    // (trap 58, avoided by subtraction rather than by prefixing).
                    $"worldWindowOpen={(w._worldHost.IsWindowOpen ? 1 : 0)} " +
                    // THE WIDGET'S OWN TravelsView DUMPED zones/deaths/travelsMarkers HERE
                    // (World PR 1) and went with the card. Those three keys are still in
                    // the dump — from `WorldWindow.DebugFacts()`, off the window's own
                    // instance — but only while that window is open AND on Travels, since
                    // Refresh paints the visible tab alone (trap 46). `EQBUDDY_WORLD=1` is
                    // the hook that puts it there, and it exists because this cut removed
                    // the last default way to reach that body from a test or a shot
                    // (trap 22: a surface with no fixture state reads as reviewed anyway).
                    $"killsTotal={s.YourKillCount} lootTotal={s.LootTotal} " +
                    // The DATA's distinct-creature count, beside the window's RENDERED
                    // one (`kills`, from CreatureWindow.DebugFacts). Two keys for one
                    // fact on purpose — and since PaintOneMoment they are read off the
                    // SAME snapshot, so they are now an EQUALITY the suite can assert
                    // rather than two moments it has to reconcile. A run where they
                    // disagree is a render bug; a run where they agree and the total is
                    // wrong is a parse bug. One CI failure showed kills=13 against
                    // killKinds=14 and nothing else in the dump could say which was lying.
                    $"killKinds={s.YourKills.Count} lootKinds={s.Loot.Count} " +
                    // How many times RefreshUi has run. Nothing asserts a value; it is
                    // there so the E2E harness can tell "this counter will never move"
                    // from "this APP is no longer moving" — two failures that look
                    // identical from outside and cost a whole round apart.
                    $"tick={w._uiTicks} " +
                    // The Font pick (#1046): the KEY the resolution drew in, and the face a
                    // real widget TextBlock resolved — the second is the one that proves the
                    // resource swap reached a drawn surface rather than just the setting.
                    $"appFont={(AppFont.Current.Drawn.Key is { Length: > 0 } fk ? fk : "default")} " +
                    $"appFontFellBack={(AppFont.Current.FellBack ? 1 : 0)} " +
                    $"widgetFontFace={FirstFace(w.KillsHeader.FontFamily)} " +
                    // THE ONE-TIME EQBuddy 1.x PROFILE IMPORT (TR-1). Three facts, because
                    // the states they separate look identical from out here: whether the
                    // player was asked at all, whether a copy completed, and — when
                    // neither — WHICH rule said no. A single "did it import" bit would make
                    // "no v1 profile on this machine", "this is a test profile" and "1.x is
                    // running" the same number. Decided once at startup, before any window
                    // exists, so these are constant for the life of the process.
                    ProfileImportStartup.DebugFacts() + " " +
                    // THE OPT-IN HEARTBEAT (DRA-362). `telemetry=` is the SETTING and
                    // `sends=` the requests put on the wire, so the E2E OFF fact can say both
                    // "consent is off" and "nothing went"; `telemetrySwitchOn=` is what the
                    // DRA-2010 switch-on did on this launch and `telemetryNote=` the note it drew.
                    TelemetryRuntime.DebugFacts() + " " + TelemetryNoteBanner.DebugFacts() + " " +
                    // THE CHARACTER CARD FILE (DRA-1288 D2): the setting, files published,
                    // and the followed file's path (URI-escaped: the dump is space-separated).
                    CharacterCardRuntime.DebugFacts() + " " +
                    // THE DEV STAMP (DRA-707 D3). `devBuild=` is what the assembly carries
                    // (Options' footer line shows exactly that), `feedbackDev=` whether the
                    // version line a Feedback post appends names a dev build - two facts, so a
                    // stamp that is present but unwired reads apart from one that is absent.
                    // The E2E negative: a Release build says none / 0.
                    $"devBuild={(DevBuildStamp.Current is null ? "none" : "dev")} " +
                    $"feedbackDev={(FeedbackWindow.VersionLine().Contains("· dev", StringComparison.Ordinal) ? 1 : 0)} " +
                    // …and whether the tail has anything left to read. See
                    // LogWatcher.PendingBytes: a total that will not move with bytes
                    // pending is a stalled TAIL; the same total with 0 pending is a line
                    // that parsed and did not count.
                    $"logPending={w._watcher.PendingBytes} " +
                    // …and whether the log was re-SELECTED, which resets the session and
                    // replays the file. 1 is a normal launch.
                    $"logSelects={w._watcher.SelectCount} " +
                    $"tracked={s.Tracked.Sum(t => t.TotalQuantity)} " +
                    // The Watch card's RENDERED shape, not just its total. The total
                    // above proves the data arrived; these prove the card drew it, and
                    // they exist because this surface is about to be lifted into a file
                    // of its own — the WPF layer has no unit tests (docs/TestPlan.md §5),
                    // so an assertion from a launched app is the only thing standing
                    // between that move and a silent regression. Row count, whether the
                    // sort strip is up (it appears only above two or more rules), and
                    // which sort is lit.
                    // The PROGRESS card's rendered shape, for the same reason and in the
                    // same week: it is the next surface being lifted out. "skills" above
                    // proves the data arrived; these prove the card drew the three lists
                    // that are easy to lose in a move — the ding unlocks (shown only when
                    // a level was announced this session), the next-milestone preview
                    // (hidden until a level is known at all, and folded behind a setting)
                    // and the AA split into session-new vs the full ledger.
                    // THE COLLAPSED HUD BAR's rendered cell count, pinned here BEFORE the
                    // surface moves (Surface A / SA-1). No mini-bar fact has ever existed
                    // in this dump, and the WPF layer has no unit tests (docs/TestPlan.md
                    // §5) — so this assertion, green on the pre-move tree, is the only
                    // thing standing between the lift into HudBarView and a silent
                    // regression. Exactly what watchRows/progress*/gear* did for the four
                    // surfaces lifted before it.
                    //
                    // It counts what is ON THE BAR: one cell per starred stat, plus one
                    // per pinned watch rule. Zero while the widget is expanded, because
                    // UpdateMiniChips only runs while MiniRoot is visible.
                    $"hudCells={w._hudBar.CellCount} " +
                    // DRA-700: the bar's one-click Guide button. Its PLACE (index among the
                    // bar's children, -1 when not on screen — the Founder's spot is 1, right
                    // after the name), its accessible name, whether the keyboard can reach
                    // it, and the name slot's and the button's widths. All read off the
                    // drawn controls in this one line (trap 56): "the button never takes the
                    // name's space" is the name slot's width staying the same with a long
                    // name as with a short one while the button keeps a width of its own.
                    $"hudGuide={GuideIndex(w)} " +
                    $"hudGuideName={System.Windows.Automation.AutomationProperties.GetName(w._hudBar.GuideButton)} " +
                    $"hudGuideFocusable={(w._hudBar.GuideButton is { Focusable: true, IsTabStop: true, IsEnabled: true } ? 1 : 0)} " +
                    $"hudNameWidth={(GuideIndex(w) > 0 && w.MiniChips.Children[0] is FrameworkElement nameSlot ? (int)Math.Round(nameSlot.ActualWidth) : -1)} " +
                    $"hudGuideWidth={(GuideIndex(w) >= 0 ? (int)Math.Round(w._hudBar.GuideButton.ActualWidth) : -1)} " +
                    // Times the button's own Click ran the door — the far side of the click
                    // (trap 62), which an automation Invoke only queues.
                    $"hudGuideClicks={w._hudBar.GuideClicks} " +
                    // #942: which edge the minimised bar grows from. Both edges, whole DIPs,
                    // off ONE moment — the assertion is "right stayed, left moved" (or the
                    // reverse with the switch off), and a width alone cannot say which end
                    // travelled. The switch rides beside them so a failing row names it.
                    $"miniGrowsLeft={(w._settings.MiniBarGrowsLeft ? 1 : 0)} " +
                    $"widgetLeft={(int)Math.Round(w.Left)} " +
                    $"widgetRight={(int)Math.Round(w.Left + w.ActualWidth)} " +
                    // The chips that peek, and how many of them still wear a tooltip — which
                    // must be 0: it covered the panel it belongs to (2026-09-29).
                    $"hudPeekChips={w._hudBar.PeekChipCount} " +
                    $"hudPeekChipTips={w._hudBar.PeekChipTooltipCount} " +
                    // …and WHICH chips, in WHAT ORDER (#191 drag-to-reorder). The count
                    // above proves membership; this proves PLACE, and place is the whole
                    // feature — a bar that drew the right chips in the canonical order
                    // while the player's saved order sat unread would satisfy hudCells
                    // exactly.
                    //
                    // Read off what the bar DREW rather than by asking ResolveOrder a
                    // second time (trap 42): "the app would resolve money-first if asked"
                    // and "the bar drew money first" are different claims, and only the
                    // second one is the feature. Comma-joined and "-" for an empty bar,
                    // because the dump is space-separated key=value.
                    $"hudCellOrder={w._hudBar.CellOrderKey} " +
                    // Presses seen, drops written — the instrument, not the assertion. When
                    // a harness reports "a chip drag reordered nothing", these separate the
                    // pointer never reaching a chip (0,0) from the move never crossing the
                    // threshold (1,0) from the whole gesture running with no write (trap 56).
                    $"hudCellGrip={w._hudBar.GripKey} " +
                    // …and WHICH metric slots the always-on row drew, left to right:
                    // "dps,xp" for a melee character, "dps,hps,xp" while healing is on the
                    // row, "dps,pet,hps,xp" with the pet slot inserted. Comma-joined in
                    // `MiniBarPresentation.OrderKey`'s shape, because the dump is
                    // space-separated key=value and a key list on this bar has one spelling
                    // whether it is naming cells or slots.
                    //
                    // **It was ONE WORD until DRA-72 — "xp" or "hps" — and that is the fact
                    // it could not carry.** HPS and the XP rate shared a slot, so the dump
                    // could report which of them the bar had chosen and had no way to say
                    // that BOTH were up. The Founder's video is the two of them alternating
                    // about once a second; the fix is that they are two slots; a fact with
                    // room for only one of them cannot witness either.
                    //
                    // A screenshot cannot settle this: every membership renders correctly
                    // and looks equally right, so only the app can say which rule fired.
                    // HudGlance decides it and is unit-tested with no window; this proves
                    // the decision reaches the control, which is the half a unit test cannot
                    // see (trap 42).
                    $"hudGlance={w._hudBar.GlanceKey} " +
                    // …and whether the always-on row is drawing the OPTIONAL pet slot
                    // (SIGNED #422): 1 or 0, read off what the row DREW rather than off
                    // HudGlancePet (trap 42) — "the profile says so" and "the row drew it"
                    // are different claims and only the second is the feature.
                    //
                    // It is also the same-tick POSITIVE the "pet is not drawn twice"
                    // negative is asserted at (trap 62): `hudCellOrder` losing "pet" means
                    // nothing at a moment when the insert may simply not have happened yet.
                    $"hudGlancePet={w._hudBar.GlancePetKey} " +
                    // Times the pet-drop probe has driven a real DROP through
                    // HudBarReorder.Land — 0 forever unless EQBUDDY_PETDROP=1 armed it.
                    // Raised AFTER the drop returns, so a wait on it is a wait on the far
                    // side of the write rather than on the trigger file being noticed.
                    $"hudPetProbeDrops={DebugHooks.PetProbeDrops} " +
                    // …and the ★ probe's, beside it because they are the same shape: a
                    // positive event raised AFTER the write, so a suite waiting on it is
                    // waiting on the far side of the change rather than on the trigger file
                    // being noticed (trap 62).
                    $"hudStarProbeSets={DebugHooks.StarProbeSets} " +
                    // THE XP CHIP'S HOVER (OE-3). Two keys, because the tooltip carries two
                    // facts that fail independently — the level can be right while the ETA
                    // is missing, and either alone is the whole feature to the player who
                    // asked for it:
                    //
                    //   hudXpLevel  the level the tooltip STATES. 0 = it says none is known
                    //               yet, which is a drawn sentence and not an absence; -1 =
                    //               the row drew no xp slot at all. Three readings, not two
                    //               (trap 20) — and since DRA-72 the -1 is UNREACHABLE: the
                    //               xp slot is unconditional now, where before HPS could take
                    //               its place. It is kept because it is the reading that
                    //               would report that slot going away again, and a fact with
                    //               no way to say "absent" says it with a stale number.
                    //   hudXpEta    whether the forecast sentence is on it. False is real —
                    //               HoursToLevel is null below 0.05%/hr — so this separates
                    //               "too early to say" from "the line got dropped".
                    //
                    // Read off what was DRAWN rather than recomputed here: the numbers have
                    // existed in SessionStats all along and the whole item is that they
                    // never reached a surface, so a dump that asked the session again would
                    // report the feature working on the tree that has it missing (trap 42).
                    $"hudXpLevel={w._hudBar.XpTip?.Level ?? -1} " +
                    $"hudXpEta={(w._hudBar.XpTip?.HasEta == true ? 1 : 0)} " +
                    // THE MINI-BAR EXPANSION (OE-1). Four keys, because the owner's locks
                    // have four separable ways to go wrong and a single "is something
                    // expanded" could tell none of them apart:
                    //
                    //   hudExpand      WHICH tracker (dps/hps/progress), or "none".
                    //   hudExpandMode  collapsed / peek / pinned / window. **This is the one
                    //                  a screenshot can never settle** — a peek and a pin
                    //                  render the identical panel, and the difference IS
                    //                  lock 4. A picture proves one of them drew; only the
                    //                  app can say which rule put it there (trap 42).
                    //   hudExpandPanel The companion window's own visibility, which a mode
                    //                  cannot claim: "in the model" and "on screen" are
                    //                  different claims, and this panel is a second window.
                    //   hudExpandRows  What the body drew, so an empty state and a drawn row
                    //                  are two readings rather than one absence (trap 20).
                    //
                    // Emitted whether or not a panel exists: a key that disappears with its
                    // window is a key a test cannot assert is ZERO, and "the ✕ collapsed it"
                    // is exactly that assertion (trap 62 — every negative needs a moment it
                    // is true at, and these ride the same tick as the totals above).
                    $"hudExpand={w._hudExpandBar.TargetKey} " +
                    $"hudExpandMode={w._hudExpandBar.ModeKey} " +
                    $"hudExpandPanel={(w._hudExpandBar.PanelVisible ? 1 : 0)} " +
                    $"hudExpandRows={w._hudExpandBar.RowCount} " +
                    //   hudExpandBody  WHICH surface's rows are under that header. The
                    //                  header is the target's; the rows are whichever
                    //                  builder Render picked, and OE-7 turned that from a
                    //                  two-way pick into a seven-way one. A panel titled
                    //                  "Pet damage" over the Damage meter is right on
                    //                  screen, right in a screenshot and right on every
                    //                  count — trap 24's "a title is not an identity" one
                    //                  layer in.
                    $"hudExpandBody={w._hudExpandBar.BodyKind} " +
                    //   hudExpandEmpty WHICH empty state, when the body drew one: "none" /
                    //                  "notarget" / "empty". `hudExpandRows=0` cannot tell
                    //                  OE-9 lock 2's two apart — "select a target" and "this
                    //                  creature has no known drops" are different facts, and
                    //                  a Loot peek that fell back to the SESSION would show
                    //                  neither while reporting rows. Trap 20's shape: what is
                    //                  being asserted is the thing that is not there.
                    $"hudExpandEmpty={w._hudExpandBar.EmptyKey} " +
                    //   hudExpandKinds / hudExpandMix  WHICH kind each meter row wears and
                    //                  which kinds the mix strip drew (2026-09-29), read off
                    //                  the drawn squares' and segments' tags — a colour is a
                    //                  claim a screenshot makes and no count can.
                    $"hudExpandKinds={w._hudExpandBar.RowKinds} " +
                    $"hudExpandMix={w._hudExpandBar.MixKinds} " +
                    //   hudExpandKindHex  the colour each drawn square is PAINTED in, read off
                    //                  its resolved brush — so a player's own type colour
                    //                  (Options → Look) is asserted in effect, not in settings.
                    $"hudExpandKindHex={w._hudExpandBar.RowKindHex} " +
                    //   hudExpandSteps Step lines an UNFOLDED tracked quest drew in the
                    //                  panel (2026-09-29). Zero with every fold shut and on
                    //                  every other target, so "the + wrote its setting and
                    //                  nothing repainted" reads as a number, not a picture.
                    $"hudExpandSteps={w._hudExpandBar.StepCount} " +
                    //   questsFloat / questsFloatRows / questsFloatSteps  the Tracked quests
                    //                  FLOAT (its ⧉, 2026-09-29): on screen, rows drawn,
                    //                  step lines drawn — read off the window that drew them.
                    $"questsFloat={(w._breakoutHost.Visible(BreakoutKind.Quests) is null ? 0 : 1)} " +
                    $"questsFloatRows={w._breakoutHost.Visible(BreakoutKind.Quests)?.QuestRows ?? 0} " +
                    $"questsFloatSteps={w._breakoutHost.Visible(BreakoutKind.Quests)?.QuestSteps ?? 0} " +
                    // FREE PLACEMENT (OE-8). FIVE keys, and the pairing is the whole design:
                    //
                    //   hudRowPark   / hudPanelPark        the EFFECT — where the window
                    //                                      actually is ("left,top"), or
                    //                                      "slaved" when it is following
                    //                                      the widget.
                    //   hudRowParkSaved / hudPanelParkSaved  what the PROFILE holds.
                    //   hudPanelWidth                      the width the panel is DRAWING at
                    //                                      (OE-1b lock 3), not the setting.
                    //
                    // **Two keys per window because OE-8's unreachable rule IS a
                    // disagreement between them.** A park on a monitor that is not attached
                    // right now runs SLAVED for the session and the setting survives
                    // untouched (#117) — so the assertion is "hudRowPark=slaved AND
                    // hudRowParkSaved is still the seeded point", read off ONE dump line and
                    // therefore one moment (trap 56). One key could report either half and
                    // never the relationship, and "in the profile" and "on the screen" are
                    // different claims anyway (trap 42).
                    //
                    // Emitted whether or not either companion window exists, for the reason
                    // every other hud* key is: a key that disappears with its window cannot
                    // be asserted as "slaved" (trap 62).
                    $"hudRowPark={w._hudChips?.ParkKey ?? "slaved"} " +
                    $"hudRowParkSaved={HudChipRow.ParkKey(w._settings.HudRowParkLeft, w._settings.HudRowParkTop)} " +
                    $"hudPanelPark={w._hudExpandBar.ParkKey} " +
                    $"hudPanelParkSaved={w._hudExpandBar.ParkSavedKey} " +
                    $"hudPanelWidth={Math.Round(w._hudExpandBar.DrawnWidth)} " +
                    // THE ANCHOR (owner repro, 2026-09-07 ~3:50 PM CT: the panel docked under
                    // the LEFTMOST chip whichever one was hovered). THREE keys, and the third
                    // is the one that makes the other two an assertion rather than a reading:
                    //
                    //   hudChipAnchor       the INPUT — where the hovered target's chip is,
                    //                       measured off the bar.
                    //   hudPanelAnchor      the EFFECT — where the panel actually sits,
                    //                       measured off the window. "The chip is at 312" and
                    //                       "the panel is at 312" are different claims and the
                    //                       monitor clamp sits between them (trap 42).
                    //   hudChipAnchorFirst  the LEFTMOST expansion chip — the answer the bug
                    //                       gave for every target. Without it a test knows
                    //                       where the panel is and cannot say it is not still
                    //                       docking under the first chip, which is trap 20's
                    //                       shape: what is being asserted is what is NOT there.
                    //
                    // All three are offsets from the WIDGET's left edge, so no assertion built
                    // on them is a claim about the desk (a hosted runner is 1024×768). -1 for
                    // "no panel / no chip", a value an anchored panel cannot reach.
                    $"hudChipAnchor={Offset(w._hudExpandBar.ChipAnchor)} " +
                    $"hudPanelAnchor={Offset(w._hudExpandBar.AnchorOffset)} " +
                    $"hudChipAnchorFirst={Offset(w._hudBar.FirstAnchor)} " +
                    // The GRIP's own count of presses seen and drags finished, "P,D" per
                    // window. Three failures look identical from outside the app — the
                    // pointer never reached the window, the press arrived and never became a
                    // drag, and the whole gesture ran and the write did not — and only the
                    // app can tell them apart (trap 56: ship the instrument before the third
                    // theory). `scripts/drag-verify.ps1` reads these when a park phase fails.
                    $"hudRowGrip={w._hudChips?.GripKey ?? "0,0"} " +
                    $"hudPanelGrip={w._hudExpandBar.GripKey} " +
                    // DRA-425: foreground taken at drag start / handed back at drag end.
                    $"hudRowGripFocus={w._hudChips?.GripFocusKey ?? "0,0"} " +
                    $"hudPanelGripFocus={w._hudExpandBar.GripFocusKey} " +
                    // THE TRANSIENT CLOSE (OE-7), and it takes TWO keys because the whole
                    // seat is that one of them stopped moving when the other one does.
                    //
                    //   breakoutsClosed    floats the ✕ has closed THIS RUN. In memory,
                    //                      never persisted.
                    //   breakoutsDisabled  entries in AppSettings.DisabledBreakouts, which
                    //                      the float's own pin is the only writer of
                    //                      (DRA-352 D2; Options' list until then).
                    //
                    // A ✕ that raised the first and left the second alone is the claim, and
                    // it is a claim about what did NOT happen — so it needs a number that is
                    // read on the same tick as the one that DID (trap 62). Counting the
                    // setting rather than naming the kinds is deliberate: the assertion is
                    // "no write reached it", and a count of 1 against a seeded 1 says that in
                    // a way a list a test would have to spell out does not.
                    $"petReadout={w._breakoutHost.Visible(BreakoutKind.Pet)?.PetReadout ?? "-"} " +
                    $"petTitle={w._breakoutHost.Visible(BreakoutKind.Pet)?.PetTitleReadout ?? "-"} " +
                    $"breakoutsClosed={w._breakoutHost.ClosedCount} " +
                    $"breakoutsDisabled={w._settings.DisabledBreakouts.Count} " +
                    // THE ONE CHIP ROW (Surface A / SA-2). Four keys, because the fold has
                    // four separable ways to go wrong and a single "is the row up" could
                    // not tell them apart: the row's presence, each family's contribution,
                    // and how many chicklets are showing a DUE face.
                    //
                    // hudChipsRow is the ROW WINDOW's own visibility, which is the half a
                    // count cannot claim — "present in the build" and "on screen" are
                    // different claims (trap 42), and this row replaced two windows whose
                    // whole job was being on screen at the right moment. The per-family
                    // counts come from the merge rather than off the panel, so a family
                    // that silently stopped contributing is visible as a 0 beside a live
                    // row rather than as an absence nothing names (trap 20's shape).
                    //
                    // Emitted whether or not the row exists: a key that disappears with its
                    // window is a key a test cannot assert is ZERO, and "the spawn family
                    // left the row" is exactly the assertion the Camps hide-rule needs.
                    //
                    // **DRA-352 D1 split the row in two.** hudChipsRow is the FIGHT row's
                    // visibility and spawnChipsRow the SPAWN row's; each family's count is
                    // read off the window that draws it, so a spawn chip that leaked onto the
                    // fight row reads as a 0 here beside a live fight row. hudChipsDue sums
                    // both rows, because a DUE face is a DUE face wherever it is drawn.
                    $"hudChipsRow={(w._hudChips is { IsVisible: true } ? 1 : 0)} " +
                    $"spawnChipsRow={(w._spawnChips is { IsVisible: true } ? 1 : 0)} " +
                    $"hudChipsMez={w._hudChips?.MezChips ?? 0} " +
                    $"hudChipsSpawn={w._spawnChips?.SpawnChips ?? 0} " +
                    // The leak detector for the split: spawn chips drawn on the FIGHT row.
                    // Always 0 on a correct build; the family→row table's negative, on screen.
                    $"hudChipsSpawnOnFight={w._hudChips?.SpawnChips ?? 0} " +
                    // SA-3's two net-new families. Separate keys rather than a total for the
                    // reason above: "the buff family stopped contributing" and "the row is
                    // empty" are different failures and a sum tells them apart never.
                    $"hudChipsWatch={w._hudChips?.WatchChips ?? 0} " +
                    $"hudChipsBuff={w._hudChips?.BuffChips ?? 0} " +
                    $"hudChipsDue={(w._hudChips?.DueChips ?? 0) + (w._spawnChips?.DueChips ?? 0)} " +
                    // PLACE and MUTE (SA-4). hudChipOrder is read off the ROW — the families
                    // in the order they were actually drawn — and not off HudChipOrder,
                    // because "the order is in the profile" and "the order reached the
                    // screen" are different claims and only the second is the feature
                    // (trap 42). hudMuted is the setting, since a muted family has nothing
                    // on screen to read the fact off; the two together let a test say "Buff
                    // is muted AND the row it produced has no buff in it", which is the
                    // whole assertion.
                    $"hudChipOrder={w._hudChips?.RowOrderKey ?? "-"} " +
                    $"spawnChipOrder={w._spawnChips?.RowOrderKey ?? "-"} " +
                    $"hudMuted={MutedKey(w)} " +
                    // THE GROW DIRECTION (#425), and it takes TWO keys for the reason the
                    // park pair above does — "the direction is in the profile" and "the
                    // stack is on the other side of the widget" are different claims and
                    // trap 42 cost two builds to learn it.
                    //
                    //   hudChipGrow   the SETTING as the window read it, "up" / "down".
                    //   hudRowAbove   the EFFECT — the stack's bottom edge is at or above
                    //                 the widget's top. A RELATIONSHIP between two windows,
                    //                 never a coordinate: a hosted runner is 1024×768 and a
                    //                 test that demands a position is asserting the desk it
                    //                 was written on.
                    //
                    // Both are emitted whether or not the row window exists, like every
                    // other hud* key: a key that disappears with its window cannot be
                    // asserted as "down" (trap 62). `hudRowAbove` is 0 when the row is
                    // parked — a parked row is not placed against the widget at all — which
                    // is exactly the pairing that lets a test say "grow up is in force AND
                    // the park is what is placing it".
                    $"hudChipGrow={w._hudChips?.GrowKey ?? HudChipRow.GrowKey(w._settings.HudChipRowGrowUp)} " +
                    $"hudRowAbove={(w._hudChips is { AboveTheWidget: true } ? 1 : 0)} " +
                    // THE SPAWN ROW (DRA-352 D1) — the same four facts about the second
                    // window, from this same line and therefore the same moment (trap 56):
                    // its park EFFECT and SETTING, its grip's presses/drags, and its grow
                    // direction with that direction's effect.
                    $"spawnRowPark={w._spawnChips?.ParkKey ?? "slaved"} " +
                    $"spawnRowParkSaved={HudChipRow.ParkKey(w._settings.SpawnRowParkLeft, w._settings.SpawnRowParkTop)} " +
                    $"spawnRowGrip={w._spawnChips?.GripKey ?? "0,0"} " +
                    $"spawnRowGripFocus={w._spawnChips?.GripFocusKey ?? "0,0"} " +
                    $"spawnRowGrow={w._spawnChips?.GrowKey ?? HudChipRow.GrowKey(w._settings.SpawnRowGrowUp)} " +
                    $"spawnRowAbove={(w._spawnChips is { AboveTheWidget: true } ? 1 : 0)} " +
                    // THE STACKING RULE, as a RELATIONSHIP between the two rows rather than
                    // a coordinate (a hosted runner is 1024×768): 1 when both are up and
                    // slaved and the spawn row's top edge is at or below the fight row's
                    // bottom — it followed beyond the fight row instead of on top of it.
                    $"spawnRowUnderFight={SpawnUnderFight(w)} " +
                    // …and the other half: the two rows' rectangles do not overlap. The
                    // above-case has no "under" to report, so this is what says it stacked.
                    $"chipRowsOverlap={ChipRowsOverlap(w)} " +
                    // The MODE, not the setting behind it: Edit HUD has no setting at all,
                    // it is a live state of the row window.
                    $"hudEdit={(w._hudChips is { Editing: true } ? 1 : 0)} " +
                    // THE MODE'S ADVERTISED EXIT (faces §C, 2026-09-08) — the Done chicklet,
                    // counted off the ROW rather than inferred from `hudEdit`. The hint text
                    // names Done, and a hint naming a control that is not drawn is the exact
                    // shape of the defect §C was fixing, one turn further on. It is 0 when
                    // the mode is off, so it can be asserted in both directions.
                    $"hudEditDone={(w._hudChips is { Editing: true } chips ? chips.DoneChicklets : 0)} " +
                    // THE ≤1-CLICK WAY IN (faces §C) — the expanded title bar's pencil,
                    // present, VISIBLE and enabled. The title-bar Mobile button shipped
                    // `Visibility="Collapsed"` for six days through several releases because
                    // an absent control photographs as an unremarkable title bar (trap 29)
                    // and `IsEnabled=false` renders exactly like a live one (trap 17). This
                    // is the second control on that bar to be worth the same assertion.
                    $"titleEditHud={(w.EditHudBtn is { Visibility: Visibility.Visible, IsEnabled: true } ? 1 : 0)} " +
                    // The DATA behind the buff family, beside the family's rendered count —
                    // so "no chip because nothing is expiring" and "no chip because nothing
                    // landed" are two readings rather than one absence. Without it the
                    // negative assertion (a buff outside its warning window earns no chip)
                    // passes just as well against a tracker that never saw the landing at
                    // all, which is trap 56's lesson about a wait needing a liveness question
                    // as well as a value one.
                    $"buffsActive={w._buffTracker.ActiveCount} " +
                    // The Buffs CARD's rendered shape, pinned for the same reason the watch
                    // and gear numbers below it are: OE-4 lifted the roster into
                    // BuffsCardView and re-shaped it in the same change, and the WPF layer
                    // has no unit tests (docs/TestPlan.md §5), so an assertion from a
                    // launched app is the only thing standing between that move and a silent
                    // regression. buffWrapped is the trap-25 claim itself — the chips are in
                    // a WrapPanel and not a horizontal StackPanel — read off the live tree,
                    // because that is exactly the property a later refactor drops in silence.
                    $"buffChips={w._buffs.ChipCount} " +
                    $"buffRows={w._buffs.RowCount} " +
                    $"buffWrapped={(w._buffs.Wrapped ? 1 : 0)} " +
                    $"watchRows={w._watch.RowCount} " +
                    $"watchStrip={(w._watch.SortStripShown ? 1 : 0)} " +
                    $"watchSort={w._settings.WatchSortMode} " +
                    // The GEAR card's rendered shape, pinned for the same reason and in
                    // the same way as the two above: it is the next surface to be lifted
                    // out (the Gear & Loot theme), and the WPF layer has no unit tests,
                    // so an assertion from a launched app is the only thing standing
                    // between that move and a silent regression.
                    //
                    // The gear numbers themselves moved with the surface, into
                    // GearLootWindow.DebugFacts() below — same keys, new host, which is
                    // exactly what the E2E assertions are for.
                    $"lootCard={(w.LootSection.Visibility == Visibility.Visible ? 1 : 0)} " +
                    $"lootSummaryLen={w.LootHeader.Text.Length} " +
                    $"actualH={w.ActualHeight:0} actualW={w.ActualWidth:0} " +
                    // Geometry, for the E2E wiring check. WidgetMetrics is unit-tested,
                    // but only a launched app can show that its answer actually reaches
                    // the control — which is the half of #144 a unit test cannot see.
                    // uiScale is ×100 because the dump carries integers.
                    $"uiScale100={w._settings.UiScale * 100:0} " +
                    $"sectionCapScreen={w._sectionAutoCap:0} " +
                    $"sectionMaxH={w.SectionScroll.MaxHeight:0} " +
                    // HOW MANY CARDS THE WIDGET IS ACTUALLY DRAWING, and how many of them
                    // the player can see. `cards` is the catalog's length as realised in
                    // the panel — eight since 2026-09-05, when Quests and then World left
                    // (HUD subtraction cuts 1 and 2) — and `cardsVisible` subtracts
                    // whatever is hidden in Options.
                    //
                    // A COUNT rather than a per-card key, deliberately: `questsCard=1` was
                    // the old shape and it could only ever say something about the card it
                    // was named after. A subtraction is a claim about the STACK, and the
                    // next cut wants the same assertion without anyone editing this file.
                    // Cut 2 (the World card, 2026-09-05) is the first to collect on that:
                    // eight cards now, and not a line of CODE here changed to say so —
                    // only the count in the E2E assertion and the sentence above.
                    $"cards={w.SectionsPanel.Children.Count} " +
                    $"cardsVisible={CountVisible(w)} " +
                    // The checklists are still BUILT with no card of their own to render
                    // into — they feed the Quest Tracker, the Evolved shell's Quests room
                    // and EQBuddy Mobile, and the loot auto-checkers tick them whether or
                    // not anything is on screen. That is what these two pin now that the
                    // launcher line is gone.
                    $"questsEpicTotal={w._settings.EpicQuestChecklist.Count} " +
                    $"questsSkyTotal={w._settings.SkyQuestChecklist.Count} " +
                    // The STORE's own count, beside the tab's rendered one. Two numbers
                    // about one thing from the same moment (trap 56): "the box is ticked"
                    // and "the screen shows it ticked" are different claims, and the loot
                    // auto-tick can satisfy the first without the second.
                    $"questsSkyAcquired={w._settings.SkyQuestChecklist.Count(i => i.Acquired)} " +
                    // And the Epic half of the same pair, which Delivery 3 made a question
                    // worth asking: an epic guide row IS a checklist row, so the loot
                    // auto-tick writing this number and the guide row lighting up are two
                    // claims and a repaint gate sits between them (trap 72's shape).
                    $"questsEpicAcquired={w._settings.EpicQuestChecklist.Count(i => i.Acquired)} " +
                    // The Quest Tracker WINDOW, when EQBUDDY_QUESTS opened one. The WPF
                    // layer has no unit tests (docs/TestPlan.md §5), so the Gate 2
                    // rebuild's structure — list rows, a selection, a populated detail
                    // pane — is only assertable from a launched app. The window formats
                    // its own facts; this just carries them.
                    (w._questsWindow is { IsLoaded: true } qwin ? qwin.DebugFacts() + " " : "") +
                    // The Progress WINDOW, when EQBUDDY_PROGRESS opened one. The five
                    // surfaces it hosts were pinned on the widget before the fold; this
                    // is where those same numbers come out now, and the point of the
                    // assertion is that they are the SAME numbers.
                    (w._progressWindow is { IsLoaded: true } pwin ? pwin.DebugFacts() + " " : "") +
                    // The Gear & Loot WINDOW, when EQBUDDY_GEARLOOT opened one. Its gear
                    // numbers are the ones pinned on the widget before the lift; the
                    // point of the assertion is that they are the SAME numbers.
                    (w._gearLootWindow is { IsLoaded: true } glwin ? glwin.DebugFacts() + " " : "") +
                    // The Wiki contribution pack WINDOW, when EQBUDDY_WIKIPACK opened one:
                    // its rows and its re-check button's target count (#226).
                    (w._wikiPackWindow is { IsLoaded: true } wpwin ? wpwin.DebugFacts() + " " : "") +
                    // The Kills & Drops WINDOW, when EQBUDDY_DROPS or EQBUDDY_CREATURE
                    // opened one. Its drops numbers are the ones pinned on the OLD host
                    // before the lift, and its kills numbers the ones pinned on the widget
                    // before the fold; the point of the assertion is that they are the SAME
                    // numbers.
                    (w._creatureWindow is { IsLoaded: true } cwin ? cwin.DebugFacts() + " " : "") +
                    // The WORLD theme's window (World PR 2 — replaces the three
                    // standalone windows the three keys above used to come from). Same
                    // reason as every DebugFacts() above: the WPF layer has no unit
                    // tests, so these numbers are pinned from a launched app and must
                    // read the same after the fold as they did on the old hosts.
                    (w._worldWindow is { IsLoaded: true } wwin ? wwin.DebugFacts() + " " : "") +
                    // The SESSION HISTORY studio, when EQBUDDY_HISTORY opened one. Added in
                    // E-3 S3, when the Evolved Progress room took the career BROWSE and this
                    // window kept the four jobs the browse cannot do (compare, notes, export,
                    // delete/import). It has ONE door — the widget's context menu — and no
                    // unit tests, so this is the only thing that can say it still opens
                    // beside the room rather than being quietly retired by a cleanup.
                    (w._historyWindow is { IsLoaded: true } hwin ? hwin.DebugFacts() + " " : "") +
                    // THE EVOLVED SHELL'S DOOR (OE-2), and it is a fact about the widget
                    // rather than about the shell — which is why it is reported whether or
                    // not one is open. `menuGuide` is 1 only when the row is present,
                    // VISIBLE and enabled: the title-bar Mobile button shipped
                    // `Visibility="Collapsed"` for six days through several releases, a
                    // compile, a test run and a diff, because an absent control photographs
                    // as an unremarkable title bar (trap 29) and `IsEnabled=false` renders
                    // exactly like a live control under this app's styles (trap 17). The
                    // door is the whole point of OE-2, so "it exists on a default profile"
                    // is the assertion that has to survive a later cleanup.
                    //
                    // It was `menuOpenShell` until 2026-09-08, when the row it names became
                    // `Guide…` (Bevel's cog/Options IA faces §D, owner amendment). RENAMED
                    // rather than kept: a dump key that goes on calling a row by a name the
                    // menu no longer uses is the next reader's wrong turn.
                    $"menuGuide={(w.GuideItem is { Visibility: Visibility.Visible, IsEnabled: true } ? 1 : 0)} " +
                    // THE ≤4 LOCK, MEASURED (faces §B). The count of top-level rows the menu
                    // would show RIGHT NOW — read off each item's real `Visibility`, not
                    // recomputed from the policy, because "the list says four" and "four
                    // reached the screen" are different claims and only the second is the
                    // feature (trap 42). Four while minimized, all of them while expanded.
                    $"menuRows={MenuRows(w)} " +
                    // Times the row's handler has been driven by EQBUDDY_DOORPROBE — the
                    // suite's synchronisation point on the far side of the click, and 0 on
                    // every profile that did not ask for the probe.
                    $"doorProbeClicks={DebugHooks.DoorProbeClicks} " +
                    // …and the lens probe's, beside it and reported the same way: whether or
                    // not the Quest Tracker is open, so a suite waiting on it times out
                    // naming the rendezvous rather than on a key that is simply absent.
                    // Raised AFTER the write (trap 62), and 0 on every profile that did not
                    // ask for EQBUDDY_LENSPROBE. It does NOT claim the strip has repainted —
                    // the picks verb forces no refresh, by design; `questsRenders` is what
                    // says a render happened on the far side of it.
                    $"questsLensProbeSets={DebugHooks.LensProbeSets} " +

                    // The EVOLVED SHELL, when one is open. This is the only thing besides a
                    // screenshot that can say the rail drew, the Search affordance exists
                    // and the room painted — and an absent control photographs as an
                    // unremarkable window (trap 29), so a picture alone would not.
                    // Its Progress numbers come out under shellProgress* BESIDE the
                    // window's progress* keys on purpose: two hosts of one room is
                    // exactly where a silent divergence would live.
                    (ShellHost.Window is { IsLoaded: true } shwin ? shwin.DebugFacts() + " " : "") +
                    // The v1 OPTIONS window, when EQBUDDY_OPTIONS opened one. Added at SR-5,
                    // the PR that landed the shell's Settings room, and it exists for exactly
                    // one reason: the room composes the SAME four blocks this window
                    // composes, so `optionsHudPanels` beside `shellSettingsHudPanels` is what
                    // lets the E2E suite ask whether two live hosts of one block describe the
                    // same thing (trap 58). Both sides re-key mechanically off one string, so
                    // neither can report a number the other cannot.
                    (w._optionsWindow is { IsLoaded: true } owin ? owin.DebugFacts() + " " : "") +
                    // EQBuddy Mobile's pump: it should be running, and it should be
                    // doing nothing, because this profile has no paired device.
                    $"companionPumpTicks={w._companionPumpTicks} " +
                    $"companionPushes={w._companionPushes} " +
                    // Alt+Tab (Hateborne, 2026-08-25). Reported as the EFFECT — the ex-style
                    // actually on the HWND — not as the setting, because "present in the
                    // build" and "in effect at runtime" are different claims and trap 42
                    // cost two builds to learn it. The setting is beside it so a
                    // disagreement between the two is visible rather than inferable.
                    // THE TOOLTIP DURATION ACTUALLY IN FORCE (PR-3), read the way WPF's own
                    // PopupControlService reads it — off a control, not off ToolTipPolicy.
                    // A dump that reported the constant would report the fix working on a
                    // tree where the OverrideMetadata call never ran, which is trap 42
                    // exactly: an OverrideMetadata-shaped fix has shipped here before,
                    // been present in the binary, and changed nothing at runtime.
                    //
                    // int.MaxValue here is the pre-fix value and the whole defect: it
                    // overflows DispatcherTimer's int32 due-time arithmetic and steals the
                    // one shared Win32 timer, stopping the tick and the Mobile pump with
                    // the window still painting. ToolTipPolicy carries the arithmetic.
                    $"tooltipShowDurationMs={ToolTipDefaults.InForce()} " +
                    $"altTabWanted={(w._settings.HideFromAltTab ? 1 : 0)} " +
                    $"altTabStyle={(NoActivate.IsToolWindow(w) ? 1 : 0)} " +
                    // The bit that defeated the one above for a week (Hateborne,
                    // 2026-09-03): WPF asserts WS_EX_APPWINDOW for ShowInTaskbar=true,
                    // and APPWINDOW overrides TOOLWINDOW for switcher membership. Hidden
                    // means style=1 AND appWindow=0, and only the HWND can say so.
                    $"altTabAppWindow={(NoActivate.HasAppWindowStyle(w) ? 1 : 0)} " +
                    $"altTabTaskbar={(w.ShowInTaskbar ? 1 : 0)}";
                WriteWholeOrNotAtAll(dump);
            }
            catch (Exception ex)
            {
                // The exception itself, with its stack, through the app's own logger —
                // error.log is what the harness already reads back on a timeout.
                App.LogError(ex);
                // And the one line that survives into the dump the harness parses. Keys
                // the suite knows: `tick` keeps its meaning (RefreshUi's own count, so a
                // reader can see it ADVANCE while the dump is stuck), and `dumpError`
                // names the type. Every other key is absent, which DumpValue already
                // spells -1 — a wait for one of them then times out on its own terms with
                // this line in the artifact, rather than being answered by a stale value.
                try
                {
                    WriteWholeOrNotAtAll($"tick={w._uiTicks} dumpError={ex.GetType().Name}");
                }
                catch { /* a logger that can throw is the bug it reports */ }
            }
        }
    }

    /// <summary>The dump, published so a reader sees ALL of it or NONE of it — never half.
    /// The arithmetic and the reasoning live in <see cref="UI.Shared.WholeFilePublish"/>,
    /// which is in UI.Shared rather than here so that it is unit-testable in
    /// `build-and-test` (docs/TestPlan.md §5 — the WPF layer has no test project).</summary>
    private static void WriteWholeOrNotAtAll(string dump) =>
        UI.Shared.WholeFilePublish.Write(Core.AppPaths.File("debug.txt"), dump);

    /// <summary>The muted chip families as one space-free token, through the SAME reader the
    /// row itself uses (SA-4). Not a re-read of <c>MutedChipFamilies</c>: a dump that parsed
    /// the setting its own way could report a mute the row never applied, which is one fact
    /// with two sources (trap 4).</summary>
    private static string MutedKey(MainWindow w) => UI.Shared.HudChipRow.OrderKey(
        UI.Shared.HudChipRow.ResolveOrder(w._settings)
            .Where(family => UI.Shared.HudChipRow.IsMuted(w._settings, family)));

    /// <summary>Both chip rows on screen, measured, slaved — the only state the stacking
    /// rule governs (DRA-352 D1). A parked row is where the player put it.</summary>
    private static bool BothRowsSlavedAndUp(MainWindow w,
        out HudChipRowWindow fight, out HudChipRowWindow spawn)
    {
        fight = w._hudChips!;
        spawn = w._spawnChips!;
        return w._hudChips is { IsVisible: true, IsParked: false, ActualHeight: > 0 }
            && w._spawnChips is { IsVisible: true, IsParked: false, ActualHeight: > 0 };
    }

    private static int SpawnUnderFight(MainWindow w) =>
        BothRowsSlavedAndUp(w, out var fight, out var spawn)
            && spawn.Top >= fight.Top + fight.ActualHeight ? 1 : 0;

    /// <summary>1 when the two rows' rectangles intersect — the defect the stacking rule
    /// exists to prevent. 0 whenever either is not up (nothing to overlap).</summary>
    private static int ChipRowsOverlap(MainWindow w)
    {
        if (w._hudChips is not { IsVisible: true, ActualHeight: > 0 } f
            || w._spawnChips is not { IsVisible: true, ActualHeight: > 0 } s) return 0;
        var a = new Rect(f.Left, f.Top, f.ActualWidth, f.ActualHeight);
        var b = new Rect(s.Left, s.Top, s.ActualWidth, s.ActualHeight);
        a.Intersect(b);
        return a.IsEmpty || a.Width <= 0.5 || a.Height <= 0.5 ? 0 : 1;
    }

    /// <summary>
    /// Top-level rows the context menu would show right now — the ≤4 lock, measured
    /// (Bevel's cog/Options IA faces §B).
    ///
    /// **It counts <c>Visibility</c> on the real items** rather than asking
    /// <c>WidgetMenuPolicy</c> how many there should be. A count derived from the policy
    /// would agree with the policy by construction and say nothing at all about the app —
    /// trap 42, "present in the build" and "in effect at runtime" being different claims.
    /// Separators are excluded because a rule is not a row a player can choose; they carry
    /// the same tag and are hidden by the same pass.
    /// </summary>
    private static int MenuRows(MainWindow w) =>
        w.RootBorder().ContextMenu is not { } menu ? -1
            : menu.Items.OfType<System.Windows.Controls.MenuItem>()
                .Count(item => item.Visibility == Visibility.Visible);

    /// <summary>Where the bar's Guide button sits among the bar's children, or -1 when it is
    /// not ON SCREEN (DRA-700) — <c>IsVisible</c>, so an expanded widget, whose bar is
    /// collapsed, reads -1 rather than the index the panel still holds it at.</summary>
    private static int GuideIndex(MainWindow w) =>
        w._hudBar.GuideButton.IsVisible ? w.MiniChips.Children.IndexOf(w._hudBar.GuideButton) : -1;
}
