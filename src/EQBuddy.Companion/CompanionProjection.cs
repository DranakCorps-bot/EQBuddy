using EQBuddy.Core;

using EQBuddy.UI.Shared;

namespace EQBuddy.Companion;

/// <summary>
/// Projects the desktop's already-built state (the per-tick shared StatsSnapshot plus
/// the live trackers) into the wire DTO. Pure functions: the host owns when to call,
/// the server owns when (and to whom) to send.
///
/// Every surface is built ONLY when the desktop gate offers it, so a withheld surface
/// doesn't exist in memory to leak, let alone send. Each also gets a
/// <see cref="SectionFingerprints"/> entry — the per-section change detection that
/// keeps a mez-only phone from being woken by a loot line.
/// </summary>
public static partial class CompanionProjection
{
    /// <summary>A timer with this much or less left counts as "imminent" — the page
    /// pulses those rows. Matches the "get ready to camp" horizon, not a lore number.</summary>
    public const double ImminentSeconds = 120;

    /// <summary>Rows per list. A phone scrolls; a phone does not want 400 rows, and
    /// the desktop's own breakouts cap in the same neighborhood.</summary>
    private const int MaxRows = 20;

    /// <summary>Build the full offered snapshot. The gate (Options → EQBuddy Mobile)
    /// decides which sections are projected at all, so gated data doesn't exist in
    /// memory to leak, let alone send.</summary>
    public static CompanionSnapshot Build(CompanionInputs input, DateTime now)
    {
        var offered = input.Offered ?? CompanionSurfaces.All;
        var stats = input.Stats;
        bool On(string surface) => offered.Contains(surface, StringComparer.OrdinalIgnoreCase);

        return new CompanionSnapshot
        {
            Version = stats?.Version ?? 0,
            SentAtUtc = now.ToUniversalTime(),
            Identity = new CompanionIdentity(input.Character, stats?.CurrentZone ?? "", input.AppVersion),
            Offered = offered,
            Theme = input.Theme,
            Alerts = input.Alerts,
            Map = On(CompanionSurfaces.Map) ? input.Map : null,
            Spawns = On(CompanionSurfaces.Spawns) ? new CompanionSpawnSection(BuildTimers(input.Timers, now)) : null,
            Travel = On(CompanionSurfaces.Travel)
                ? BuildTravel(input.ZoneGraph, stats?.CurrentZone ?? "", input.TravelDestination) : null,
            Mez = On(CompanionSurfaces.Mez) ? BuildMez(input.Mezzes, now) : null,
            Buffs = On(CompanionSurfaces.Buffs) ? BuildBuffs(input.BuffSets, input.BuffLosses, now) : null,
            Combat = On(CompanionSurfaces.Combat) ? BuildCombat(stats, now) : null,
            Session = On(CompanionSurfaces.Session)
                ? new CompanionSessionSection(
                    Kills: stats?.YourKillCount ?? 0,
                    XpPerHour: stats?.XpPerHour ?? 0,
                    SessionSeconds: stats?.Elapsed.TotalSeconds ?? 0,
                    SessionDps: stats?.SessionDps ?? 0,
                    // What you CLEARED, which moved here from Progress with the desktop's
                    // Raids tab (E-3 PR 5). Built even with a null ledger, because the
                    // block's empty state is what carries the achievements-dump prompt —
                    // withholding it would take away the one affordance that fills it.
                    Raids: BuildRaids(input.Raids, RaidTargetCatalog.Default))
                : null,
            Loot = On(CompanionSurfaces.Loot) ? BuildLoot(stats) : null,
            Progress = On(CompanionSurfaces.Progress)
                ? BuildProgress(stats, input.Level, input.Unlocks, input.Raids,
                    input.UnlockClasses, input.NextUnlocks, input.LevelUps)
                : null,
            Quests = On(CompanionSurfaces.Quests)
                ? BuildQuests(input.Settings, input.Quests, input.QuestIndex) : null,
            Gear = On(CompanionSurfaces.Gear) ? BuildGear(input.Settings, input.HopsFromHere) : null,
            // DRA-71 D9. BuildHelper answers null for a null request rather than ranking over
            // an empty bundle — a screen built from HelperInputs.Nothing would claim the
            // player has no history, which is a different sentence from "not gathered".
            Helper = On(CompanionSurfaces.Helper) ? BuildHelper(input.Helper) : null,
        };
    }

    /// <summary>The Phase 1 call shape, kept so spawn/session callers and their tests
    /// don't have to know about the bundle.</summary>
    public static CompanionSnapshot Build(
        StatsSnapshot? stats,
        IReadOnlyList<SpawnTimerState> timers,
        string character,
        string appVersion,
        DateTime now,
        IReadOnlyList<string>? offered = null) =>
        Build(new CompanionInputs
        {
            Stats = stats,
            Timers = timers,
            Character = character,
            AppVersion = appVersion,
            Offered = offered ?? [CompanionSurfaces.Spawns, CompanionSurfaces.Session],
        }, now);

    /// <summary>The Path tab (World PR 4) — the SAME <see cref="TravelPlan"/> module the
    /// desktop Path tab reads, so the phone cannot compute a different route (#210's
    /// rule). No zone graph (a test host, or the surface built before one is wired)
    /// still answers, with an empty zone list and "noroute".</summary>
    private static CompanionTravelSection BuildTravel(ZoneGraph? graph, string from, string? destination)
    {
        if (graph is null)
            return new CompanionTravelSection(from, destination, [], "noroute", 0, [],
                "This copy of EQBuddy has no zone graph loaded.");
        if (string.IsNullOrWhiteSpace(destination))
            return new CompanionTravelSection(from, null, graph.Zones.ToList(), "noroute", 0, [],
                "Pick a destination.");

        var result = TravelPlan.Plan(graph, from, destination);
        return new CompanionTravelSection(
            from, destination, graph.Zones.ToList(),
            result.Outcome.ToString().ToLowerInvariant(),
            result.Hops, result.Path, result.Note);
    }

    private static List<CompanionSpawnTimer> BuildTimers(IReadOnlyList<SpawnTimerState> timers, DateTime now)
    {
        var rows = new List<CompanionSpawnTimer>(timers.Count);
        foreach (var t in timers)
        {
            double? remaining = t.DueAt is { } due ? Math.Max(0, (due - now).TotalSeconds) : null;
            var isDue = t.IsDue(now);
            rows.Add(new CompanionSpawnTimer(
                t.Name, t.Zone, remaining,
                Due: isDue,
                Imminent: !isDue && remaining is { } r && r <= ImminentSeconds,
                DurationSeconds: t.DurationSeconds));
        }
        // Soonest first; due rows (remaining 0) naturally float to the top; unknown
        // durations sink to the bottom — the page renders in this order as-is.
        rows.Sort((a, b) => (a.RemainingSeconds ?? double.MaxValue)
            .CompareTo(b.RemainingSeconds ?? double.MaxValue));
        return rows;
    }

    /// <summary>
    /// What "the version moved" means for push decisions, PER SECTION: a stable string
    /// over each surface's DATA identity, deliberately excluding the values that drift
    /// every single tick (remaining seconds, session length, xp rate) — the page ticks
    /// those locally. A section absent from the result is a section not offered.
    ///
    /// The host diffs this against the previous tick's map and hands the changed names
    /// to the server, which wakes only the devices subscribed to one of them: a phone
    /// showing mez chips is not woken by a loot line, and a phone showing loot is not
    /// woken by a mez landing. The envelope's own identity (character, zone, the offer
    /// list, the theme) rides <see cref="EnvelopeSection"/>, which wakes everyone.
    /// </summary>
    public static Dictionary<string, string> SectionFingerprints(CompanionSnapshot snap)
    {
        var map = new Dictionary<string, string>(StringComparer.Ordinal)
        {
            // The alert cue rides the ENVELOPE, which wakes every connected device
            // whatever it subscribed to — and that is the point: a tablet showing only
            // the map is exactly the device that needs to hear a camp pop. Both members
            // are step changes (a switch flipped, an alert fired), so nothing here drifts
            // on the clock (trap 8); a timestamp in this slot would wake every paired
            // phone once a second forever.
            [EnvelopeSection] =
                $"{snap.Identity.Character}|{snap.Identity.Zone}|{string.Join(',', snap.Offered)}|{snap.Theme?.Stamp}" +
                $"|{(snap.Alerts is { } al ? $"{(al.SoundEnabled ? 1 : 0)}:{al.Seq}" : "-")}",
        };

        if (snap.Map is { } m)
            map[CompanionSurfaces.Map] = Fold(m.Zone, m.GeometryStamp, m.Missing,
                m.You is { } you ? $"{you.X:0.#},{you.Y:0.#}" : "-",
                // DRA-216 D5: the target flag rides the circle key. A goal tracked or untracked
                // moves no coordinate, no label and no kill count, so without it a paired phone
                // would keep drawing yesterday's rings for the whole time the player stayed in
                // the zone (trap 72, the same store-nobody-watches shape).
                Join(m.Circles, c => $"{c.X:0}:{c.Y:0}:{c.Label}:{c.Imminent}:{c.Confirmed}:{c.Kills}:{(c.Target ? 'T' : '-')}:{(c.Guide ? 'G' : '-')}"),
                // DRA-42 D3, the same rule for the guide block: a step ticked or tracked moves
                // nothing else on this surface, so its sentences ride the key as lines.
                m.Guide is { } gd ? Fold(gd.Heading, Join(gd.Steps, s => s), gd.More, gd.Points, gd.Unmarkable) : "-",
                // The block's own sentences, folded as LINES rather than as a count: one goal
                // untracked and another tracked in one pass leaves every count unmoved. Nothing
                // here carries a clock (trap 8) — the rows name items, creatures and zones.
                m.Targets is { } tg
                    ? Fold(tg.Heading, Join(tg.Goals, g => g), tg.Points,
                        Join(tg.Elsewhere, e => e), tg.Unreadable, tg.NoDropZone)
                    : "-",
                // Crumb POSITIONS only. A trail that is merely fading is not news — the
                // page burns it down locally on the same curve, and shipping ages here
                // would wake every map device every single second.
                Join(m.Trail, c => $"{c.X:0}:{c.Y:0}"),
                // Named countdowns tick on the page like every other clock; a named is
                // news when it appears, its camp resolves or moves, or it flips to DUE.
                Join(m.Named, n => $"{n.Name}:{n.X:0}:{n.Y:0}:{n.Due}:{n.FromWiki}"),
                // Dropped camp markers: position and text only. AgeSeconds ticks on the
                // page like every other clock (CompanionMapPin's own doc comment) and
                // would wake every map device once a second if it rode this key.
                Join(m.Markers, p => $"{p.X:0}:{p.Y:0}:{p.Text}"));

        if (snap.Spawns is { } sp)
            map[CompanionSurfaces.Spawns] = Join(sp.Timers,
                t => $"{t.Zone}/{t.Name}:{(t.Due ? 'D' : t.Imminent ? 'I' : '-')}:{t.DurationSeconds ?? -1}");

        // Trap 8: no clock rides this key. The route recomputes from the CURRENT zone
        // every tick (trap 38 says this surface must not go sticky), but its identity —
        // whether it is worth re-sending to a subscribed device — is the from/destination/
        // outcome/path, not "did a second pass". A zone change with the same destination
        // legitimately changes this key, which is exactly the point.
        if (snap.Travel is { } tr)
            map[CompanionSurfaces.Travel] =
                Fold(tr.From, tr.Destination ?? "", tr.Outcome, Join(tr.Path, p => p));

        if (snap.Mez is { } mz)
            map[CompanionSurfaces.Mez] = Join(mz.Chips, c => $"{c.Name}:{c.Warning}");

        if (snap.Buffs is { } bf)
            map[CompanionSurfaces.Buffs] = Fold(
                Join(bf.Groups, g => g.Class + "=" + Join(g.Rows, r => $"{r.Spell}:{r.Status}")),
                Join(bf.Lost, l => $"{l.Spell}:{l.Cause}"));

        if (snap.Combat is { } cb)
            // The row's KIND rides the key beside its total (2026-09-29, trap 72): it is the
            // row's colour, and although a kind only changes on a hit today (which moves the
            // total too), the gate should not rest on that. The mix strip is folded from
            // exactly these three fields, so it needs no key of its own.
            map[CompanionSurfaces.Combat] = Join(cb.Boards,
                b => $"{b.Key}:{b.Label}:{b.SessionHeader}:{PetMeter.Signature(b.SessionPets)}:" +
                     $"{PetMeter.Signature(b.FightPets)}:{b.FightHeader}:{Join(b.Fight, r => $"{r.Name}={r.Total}/{r.Kind}")}" +
                     $":{Join(b.Session, r => $"{r.Name}={r.Total}/{r.Kind}")}");

        // Session's numbers all drift every tick; its identity is the kill count (the
        // one step change), and the forced refresh carries the rest.
        //
        // **The raid clear count joined it in E-3 PR 5**, arriving with the block from
        // Progress. It is a step change too — a boss dies, or a dump lands — so it belongs
        // in a key rather than riding the forced refresh, which is exactly the argument the
        // Progress fold made for it before the move.
        if (snap.Session is { } se)
            map[CompanionSurfaces.Session] = Fold(
                se.Kills.ToString(), (se.Raids?.Defeated ?? 0).ToString());

        if (snap.Loot is { } lt)
            map[CompanionSurfaces.Loot] = Fold($"{lt.Total}/{lt.CraftedTotal}",
                Join(lt.Items, i => $"{i.Name}={i.Count}"),
                Join(lt.Watch, w => $"{w.Name}={w.Total}"));

        // The theme's four tabs in one fingerprint. Coin, motes, faction and raid clears
        // all move in STEPS (a drop, a sale, a kill), so they belong here — but the
        // per-hour rates and the xp fraction drift every tick, and including one would
        // wake every paired device once a second (trap 8). XpPercent is truncated to a
        // whole number for exactly that reason and stays that way.
        // The next-level preview joins on the same terms: its identity is the LEVEL, the
        // class split and which rows are in each group — all step changes (a ding, a class
        // pick). Its `MoteLine` deliberately does NOT, for the reason the block below
        // states: the rate drifts on the clock with the total standing still, and one
        // drifting value in a key wakes every paired device for nothing.
        if (snap.Progress is { } pr)
            map[CompanionSurfaces.Progress] = Fold(
                // The Level-ups LABEL rather than its rows: it is "Level-ups (17) · last
                // Aug 23", so it moves on exactly the two things that can change the list
                // — a new ding, or a switch to a character with a different history — and
                // it is one short fixed string rather than a join over every level a
                // veteran has ever gained, rebuilt every tick a phone is paired. Nothing
                // in it drifts on the clock (trap 8), which is the property that matters.
                $"{pr.Level}|{pr.AaTotal}|{pr.Unlocks.Count}|{(int)pr.XpPercent}|{pr.LevelUpsLabel}",
                pr.NextLabel + "|" + (pr.NextGrouped ? "g" : "-") + "|" +
                    Join(pr.NextGroups ?? [], g => g.Class + "=" +
                        Join(g.Rows, r => r.Name) + (g.Empty is null ? "" : "!")),
                // Coin, then the mote LADDER. It was `Wealth.MotesSummary` until
                // 2026-08-23, which is the rate — the one value in this record that moves
                // on the clock while nothing is happening, so it both woke paired devices
                // for nothing AND was the only thing standing in for "a mote dropped".
                // The tiers are the step change; the rate rides the forced refresh with
                // xp/hr and the rest (trap 8).
                pr.Wealth.Total + "/" + Join(pr.Wealth.Motes, m => $"{m.Name}={m.Count}"),
                Join(pr.Wealth.Sold, i => $"{i.Name}={i.Count}"),
                // `pr.Raids.Defeated` was the last part of this fold until E-3 PR 5. It
                // moved to Session's key with the block itself — a fingerprint that went on
                // naming a field this section no longer has would have kept waking devices
                // for a change on a different screen.
                Join(pr.Faction, f => $"{f.Name}={f.Count}"));

        // Quests: everything here is a step change (a loot, a pin, a tick) — no clock
        // drifts through it, so nothing needs excluding. The catalog itself rides only
        // as its stamp: the payload is sticky and its identity IS the stamp.
        if (snap.Quests is { } qs)
            map[CompanionSurfaces.Quests] = Fold(
                qs.CatalogStamp,
                Join(qs.Tabs, t => $"{t.Key}:{t.Badge}"),
                Join(qs.Mine, n => n) + "+" + qs.MineMore,
                Join(qs.Owned.OrderBy(kv => kv.Key, StringComparer.OrdinalIgnoreCase),
                    kv => $"{kv.Key}={kv.Value}"),
                Join(qs.Tracked, t => t),
                Join(qs.Hidden, h => h),
                Join(qs.Completed.OrderBy(kv => kv.Key, StringComparer.OrdinalIgnoreCase),
                    kv => $"{kv.Key}={kv.Value}"),
                Join(qs.Classes, c => c.Abbrev),
                qs.InferredClass,
                // The resolved list and its source: step changes (a dump read, a pick, a
                // class clearing its evidence floor), never a per-tick drift.
                Join(qs.CharacterClasses ?? [], c => c) + "|" + qs.ClassSourceLabel,
                ChecklistPrint(qs.Epics),
                ChecklistPrint(qs.Sky),
                // The quest guides (DRA-46). `Tracked`, `Owned` and `Completed` above already
                // move when a pin, a piece or a hand-in does — but a guide's rows also carry
                // two facts nothing else in this print holds: the player's SKIP (the guide
                // ledger) and the FOLD. Without them, striking a step out on the PC would
                // leave the phone drawing it live until an unrelated term moved, which is
                // trap 72's exact shape one surface over. Not a bare count — a swap of one
                // skip for another leaves a count where it was.
                Join(qs.Guides, g => $"{g.Quest}:{(g.Group.Collapsed ? 'F' : 'O')}="
                    + Join(g.Group.Rows, r =>
                        // The Helper's line too (DRA-83) — see ChecklistPrint for why in full.
                        $"{r.Id}:{(r.Done ? '1' : '0')}{(r.Skipped ? 's' : '-')}:{r.Helper}"))
                    + "+" + qs.GuidesMore,
                // WHILE YOU'RE HERE (DRA-42 D1): every LINE it draws, never a count — a step
                // done and another placed in one pass leaves every count where it was
                // (trap 72). No clock rides it (trap 8): the rows name steps, quests and who.
                qs.WhileHere is { } wh
                    ? Fold(wh.Heading, wh.Empty ?? "-", wh.Unplaced ?? "-", wh.Filtered ?? "-",
                        Join(wh.Groups, g => $"{g.Label}={Join(g.Rows, r => $"{r.Title}/{r.Detail}")}+{g.More}"),
                        // D2: the standing line and the departure — a step ticked in the zone
                        // just left moves only the notice, and a dismissal only removes it.
                        wh.LeaveLine ?? "-",
                        wh.Departed is { } left
                            ? $"{left.Notice}~{left.Quests}~"
                              + Join(left.Groups, g => $"{g.Label}={Join(g.Rows, r => $"{r.Title}/{r.Detail}")}+{g.More}")
                            : "-")
                    : "-");

        AddChecklist(map, CompanionSurfaces.Gear, snap.Gear);

        // DRA-71 D9. Every SENTENCE, because every one of them is an engine's output and can
        // move without any other field moving — a re-rank that swaps two answers leaves both
        // counts unmoved (trap 72). Nothing here ticks on a clock (trap 8): the Helper carries
        // no countdown, no age and no "x ago", which is what makes a full string safe here.
        if (snap.Helper is { } helper) map[CompanionSurfaces.Helper] = HelperPrint(helper);
        return map;

        static void AddChecklist(Dictionary<string, string> into, string surface, CompanionChecklistSection? section)
        {
            if (section is null) return;
            into[surface] = ChecklistPrint(section);
        }

        // The NOTE joins the heading and the rows, because the page draws it and it is the
        // one thing on a checklist a change can move without moving a row: the Sky leftover
        // bands' held-back note names the items another quest vetoed (#243), and those are
        // deliberately not rows. Nothing here drifts on a clock — every note is a state word
        // ("ready", "in progress") or a list of item and quest names (trap 8).
        // AND THE HELPER'S LINE, in full (DRA-83). It is an engine's output, so it moves when an
        // archived session, a fresh inventory dump or tonight's kills move it — and NOTHING else
        // in this print does: a tick, a fold and a note are all somewhere else. Trap 72 on the
        // wire, which is worse than on a window: a phone would keep drawing last week's rate with
        // no repaint to blame. Safe as a full string for the same reason the Helper section's own
        // sentences are (trap 8): there is no countdown, no age and no "x ago" in any of them.
        static string ChecklistPrint(CompanionChecklistSection section) =>
            Fold($"{section.Done}/{section.Total}",
                Join(section.Groups, g => g.Heading + "~" + g.Note
                    + "=" + Join(g.Rows, r => $"{r.Id}:{(r.Done ? '1' : '0')}:{r.Helper}")));
    }

    /// <summary>The pseudo-section for envelope-level change (who/where/the gate/the
    /// theme): every connected device is woken by it, whatever it subscribed to. The
    /// leading space keeps it out of the surface namespace.</summary>
    public const string EnvelopeSection = " envelope";

    /// <summary>The Phase 1 whole-snapshot fingerprint, now the section map flattened —
    /// still the answer to "did anything at all move".</summary>
    public static string Fingerprint(CompanionSnapshot snap)
    {
        var sections = SectionFingerprints(snap);
        return $"{snap.Version}|" + string.Join('|',
            sections.OrderBy(kv => kv.Key, StringComparer.Ordinal).Select(kv => kv.Key + "=" + kv.Value));
    }

    private static string Fold(params string?[] parts) => string.Join('|', parts);

    private static string Join<T>(IEnumerable<T> items, Func<T, string> of) =>
        string.Join(';', items.Select(of));
}
