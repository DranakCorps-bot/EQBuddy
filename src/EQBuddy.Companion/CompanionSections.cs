namespace EQBuddy.Companion;

// The wire shape of every surface. One file so the protocol reads top to bottom;
// each record is pre-chewed for a phone (numbers already formatted where the phone
// can't do better, seconds rather than absolute times so a clock-skewed device still
// counts down correctly, semantic flags rather than colors so the theme decides).

// ---------------- spawns / session (Phase 1) ----------------

public sealed record CompanionSpawnSection(IReadOnlyList<CompanionSpawnTimer> Timers);

/// <summary>One spawn countdown, pre-chewed for a phone: the page ticks
/// <see cref="RemainingSeconds"/> down locally between pushes, so it is the remaining
/// time AT <see cref="CompanionSnapshot.SentAtUtc"/>. Null remaining = the kill was
/// seen but no respawn duration is known ("killed, duration unknown").</summary>
public sealed record CompanionSpawnTimer(
    string Name,
    string Zone,
    double? RemainingSeconds,
    bool Due,
    bool Imminent,
    double? DurationSeconds);

/// <summary>
/// Session basics for the footer strip — and, since E-3 PR 5, what you CLEARED.
///
/// **<see cref="Raids"/> arrived here from <see cref="CompanionProgressSection"/> in the
/// same commit that moved the desktop's Raids tab from the Progress room to the Live
/// room**, which is Bevel's §3 requirement rather than tidiness: the phone's progress
/// screen follows the ROOM, and <c>CompanionSurfaces.PageFor</c>'s own comment had said so
/// since PR 1 (*"it stays Progress until that PR moves it"*). Session is the screen that
/// <c>PageFor</c> routes to <c>ShellPage.Live</c>, so it is where Raids belongs on this
/// surface. Moving one host and not the other would leave the desktop and the phone
/// disagreeing about what "Progress" contains — trap 33's shape, one level up from data
/// into which room a fact lives in.
/// </summary>
public sealed record CompanionSessionSection(
    int Kills,
    double XpPerHour,
    double SessionSeconds,
    double SessionDps,
    CompanionRaidsBlock? Raids = null);

// ---------------- map ----------------

/// <summary>
/// The zone map. Split deliberately: <see cref="Geometry"/> is the STATIC picture
/// (thousands of segments from the map pack) and is sent once per zone per device —
/// the server withholds it while a device already holds that <see cref="GeometryStamp"/> —
/// while the marker and circles ride every push. The page keeps the last geometry it
/// received and re-attaches it whenever the stamp still matches.
/// </summary>
public sealed record CompanionMapSection(
    string Zone,
    /// <summary>The catalog zone the spawn archive lives under — what a curation edit
    /// must name. Not the same string as <see cref="Zone"/> in tiered zones, and
    /// aiming an edit at the wrong one would quietly curate a different archive.</summary>
    string TimerZone,
    string GeometryStamp,
    CompanionMapGeometry? Geometry,
    string? Missing,
    CompanionMapMarker? You,
    IReadOnlyList<CompanionMapCircle> Circles,
    IReadOnlyList<CompanionMapCrumb> Trail,
    IReadOnlyList<CompanionMapNamed> Named,
    /// <summary>Session camp markers (World PR 4) — "Drop camp marker"'s output, at
    /// last. Desktop-dropped and phone-dropped markers land on the same list, since both
    /// write the same <c>SessionStats.AddMarker</c>. Empty (not null) when nothing has
    /// been dropped, or when a marker exists but carries no location (dropped before the
    /// first /loc) — that marker still shows on the Travels list, it just plants no pin
    /// here, exactly as a named with no camp yet gets a row but no dot.</summary>
    IReadOnlyList<CompanionMapPin> Markers,
    /// <summary>What this character is going after, and which of these dots answer it
    /// (DRA-216 D5). <b>Null when nothing is tracked</b> — the desktop map's own rule and the
    /// Helper block's before it: a block with nothing in it is a heading over a control that
    /// is not there, so it draws nothing at all rather than an empty state.</summary>
    CompanionMapTargets? Targets = null,
    /// <summary>The guide steps the player can do in this zone and which dots serve them
    /// (DRA-42 D3). <b>Null when there is none</b>, the target block's rule.</summary>
    CompanionMapGuide? Guide = null);

/// <summary>
/// **THE MAP'S GUIDE-STEP LAYER, AS ALREADY-WORDED SENTENCES** (DRA-42 D3, requirements §20).
/// Every string is one <see cref="EQBuddy.UI.Shared.GuideTargetPresentation"/> built (trap 32);
/// READ-ONLY for <see cref="CompanionMapTargets"/>' reason (trap 35) — tracking and ticking write
/// the profile the PC plays from, and <see cref="EQBuddy.UI.Shared.GuideTargetPresentation.MarkTip"/>
/// says where that is done.
/// </summary>
/// <param name="Heading">The block's heading, which names the zone.</param>
/// <param name="Note">Where a diamond comes from, said once. Empty with <paramref name="Steps"/>.</param>
/// <param name="Steps">One row per open step a dot could serve here, capped by the producer's own
/// number.</param>
/// <param name="More">The cap's sentence, or "".</param>
/// <param name="Points">How many of the zone's archived points serve a step, out of how many.
/// Empty with <paramref name="Steps"/>.</param>
/// <param name="Unmarkable">The steps here no dot can carry, counted, or "".</param>
public sealed record CompanionMapGuide(
    string Heading,
    string Note,
    IReadOnlyList<string> Steps,
    string More,
    string Points,
    string Unmarkable);

/// <summary>
/// **THE MAP'S TARGET LAYER, AS ALREADY-WORDED SENTENCES** (DRA-216 D5, S13/S14).
///
/// <para>Every string here is one <see cref="EQBuddy.UI.Shared.GearTargetPresentation"/> built
/// and the wire carried (trap 32: the page never words anything). The projection picks no word,
/// no order and no cap — the caps are inside those producers, which is where they can say how
/// much they held back.</para>
///
/// <para><b>READ-ONLY, like the Helper room's tracked block it belongs to</b> (trap 35).
/// Tracking writes the profile the PC is playing from, so the phone gets the rings and the
/// sentences and no control; <see cref="EQBuddy.UI.Shared.GearTargetPresentation.RingTip"/>
/// carries where it IS changed.</para>
/// </summary>
/// <param name="Heading">The block's heading, which names the zone.</param>
/// <param name="Note">Where a ring comes from, said once — the sentence that keeps this layer
/// from reading as a claim about where the game spawns things.</param>
/// <param name="Goals">One row per tracked goal that drops in THIS zone: the item and who
/// drops it here.</param>
/// <param name="Points">How many of the zone's archived points are marked, out of how many
/// there are.</param>
/// <param name="ElsewhereHeading">The heading over <paramref name="Elsewhere"/>. Empty with the
/// list, so a phone cannot draw a heading over nothing.</param>
/// <param name="Elsewhere">One row per tracked goal that drops somewhere the player is not —
/// the "so where do I go" half, capped and counted by its own producer.</param>
/// <param name="Unreadable">The goals EQBuddy ships no item page for, named and counted, or
/// "".</param>
/// <param name="NoDropZone">The goals whose page names no drop zone at all, or "".</param>
public sealed record CompanionMapTargets(
    string Heading,
    string Note,
    IReadOnlyList<string> Goals,
    string Points,
    string ElsewhereHeading,
    IReadOnlyList<string> Elsewhere,
    string Unreadable,
    string NoDropZone);

/// <summary>One dropped camp marker, plotted. <see cref="AgeSeconds"/> rides the wire
/// rather than a label already worded ("3m ago") for the same reason
/// <see cref="CompanionMapMarker.AgeSeconds"/> does — the page ticks it locally, so a
/// marker sitting on screen for an hour does not need an hourly re-push to stay honest.</summary>
public sealed record CompanionMapPin(double X, double Y, string Text, double AgeSeconds);

/// <summary>Map-space geometry. Coordinates are rounded to whole map units (roughly
/// game feet) — the pack's sub-unit precision is invisible on a phone and doubles the
/// payload.</summary>
public sealed record CompanionMapGeometry(
    string Stamp,
    int MinX, int MinY, int MaxX, int MaxY,
    IReadOnlyList<CompanionMapStroke> Strokes,
    IReadOnlyList<CompanionMapPoi> Pois,
    bool Truncated);

/// <summary>All segments of one color, flattened to x1,y1,x2,y2,… — the page turns
/// each stroke into a single SVG path, exactly as the desktop makes one Path per color.</summary>
public sealed record CompanionMapStroke(string Color, IReadOnlyList<int> Segments);

public sealed record CompanionMapPoi(int X, int Y, string Color, string Label);

/// <summary>Where the player's last /loc put them, in map space.</summary>
public sealed record CompanionMapMarker(double X, double Y, double AgeSeconds);

/// <summary>One breadcrumb of the /loc trail, in map space, oldest first — the same
/// list the desktop map draws its comet tail from (thinned to 25 map units apart by
/// SessionStats, so the tail spans real ground rather than one corridor).
///
/// The AGE rides the wire, not an alpha: the page fades locally against
/// <see cref="EQBuddy.UI.Shared.TrailFade"/>'s curve every second, so the tail keeps
/// burning down smoothly between pushes exactly as it does on the desktop — and a
/// crumb merely fading never counts as a change worth waking a device for.</summary>
public sealed record CompanionMapCrumb(double X, double Y, double AgeSeconds);

/// <summary>One running spawn timer in the shown zone — the row the desktop map's named
/// panel draws, and the camp pin it plants, from a single answer. They are the same
/// question asked twice on the desktop too (UpdateNamedPanel builds both from one
/// resolved list), and splitting them here would let a pin and its row disagree.
///
/// <see cref="X"/>/<see cref="Y"/> are the camp in map space, null when no camp is known
/// yet — those named still get a ROW (with the desktop's "/loc during the fight" nudge),
/// they just get no pin. <see cref="FromWiki"/> is the desktop's "~": approximate,
/// and said out loud rather than passed off as your own observation.
///
/// <see cref="DueSeconds"/> is the countdown at send time; the page ticks it locally like
/// every other clock, so a running timer doesn't wake a device once a second.</summary>
public sealed record CompanionMapNamed(
    string Name,
    double? DueSeconds,
    bool Due,
    double? DurationSeconds,
    double? X, double? Y,
    bool FromWiki);

/// <summary>An archived spawn point. <see cref="Named"/> points wear the accent and
/// carry a <see cref="Label"/>; ordinary ones sit dim. <see cref="DueSeconds"/> is the
/// countdown at send time (negative = already due), <see cref="Projected"/> marks the
/// ordinary-point estimate the desktop prints with a "~".
///
/// <see cref="LocY"/>/<see cref="LocX"/> are the point's own game coordinates, carried
/// so a device curating this circle echoes them back verbatim. The page must never
/// derive them from <see cref="X"/>/<see cref="Y"/>: getting that inversion subtly
/// wrong would aim a removal at the wrong dot, and nothing on screen would say so.</summary>
public sealed record CompanionMapCircle(
    double X, double Y,
    bool Named,
    string? Label,
    bool Confirmed,
    double? DueSeconds,
    bool Imminent,
    bool Projected,
    int Kills,
    string Mobs,
    double LocY, double LocX,
    /// <summary>This point has seen something killed at it that drops an item the character is
    /// tracking (DRA-216 D5). It rides BESIDE <see cref="Named"/> rather than replacing it —
    /// the two are different facts about one dot, and a target that stopped wearing the accent
    /// because it is also a named would be the map forgetting which question it answered.</summary>
    bool Target = false,
    /// <summary>Which goals and which of their creatures, already worded — the line the desktop
    /// adds to the circle's hover. Empty when <see cref="Target"/> is false.</summary>
    string TargetText = "",
    /// <summary>This point has seen a dropper of an open guide step killed at it (DRA-42 D3) —
    /// beside <see cref="Target"/>, never instead of it: two meanings, two marks.</summary>
    bool Guide = false,
    /// <summary>Which steps and which droppers, already worded. Empty when
    /// <see cref="Guide"/> is false.</summary>
    string GuideText = "");

// ---------------- travel ----------------

/// <summary>
/// The Path tab on a phone (World PR 4) — the SAME <see cref="EQBuddy.Core.TravelPlan"/>
/// module the desktop's Path tab reads, so the two cannot compute different routes for
/// one destination (#210's rule). Resent in full every tick rather than riding the map's
/// sticky-payload machinery (trap 38): a route is a few dozen zone names at most, and it
/// must never go stale the way a withheld map geometry silently can.
/// </summary>
public sealed record CompanionTravelSection(
    string From,
    string? Destination,
    /// <summary>Every zone the embedded ZoneGraph knows, for the destination picker.</summary>
    IReadOnlyList<string> Zones,
    /// <summary><see cref="EQBuddy.Core.TravelOutcome"/> lowercased — "route" /
    /// "alreadythere" / "noroute" — the same semantic-flag convention
    /// <see cref="CompanionBuffRow.Status"/> uses, so the page colors it rather than the
    /// server inventing a color here.</summary>
    string Outcome,
    int Hops,
    IReadOnlyList<string> Path,
    string Note);

// ---------------- mez ----------------

public sealed record CompanionMezSection(IReadOnlyList<CompanionMezChip> Chips);

/// <summary>One mez chip, numbered and warned exactly as MezChipsWindow does.
/// <see cref="Fraction"/> is the ELAPSED share (the page draws 1 - fraction, a
/// draining gauge); null when the duration is unknown.</summary>
public sealed record CompanionMezChip(
    string Name,
    double? RemainingSeconds,
    bool Warning,
    double? Fraction,
    string Detail);

// ---------------- buffs ----------------

public sealed record CompanionBuffsSection(
    IReadOnlyList<CompanionBuffGroup> Groups,
    IReadOnlyList<CompanionBuffLoss> Lost);

public sealed record CompanionBuffGroup(string Class, IReadOnlyList<CompanionBuffRow> Rows);

/// <summary><see cref="Status"/> is the BuffSetEvaluator state lowercased
/// ("active"/"expiring"/"missing"/"notSeen") — a semantic the page colors itself, so
/// the desktop's theme decides what "expiring" looks like on the phone too.</summary>
public sealed record CompanionBuffRow(
    string Spell,
    string Status,
    double? RemainingSeconds,
    bool Estimated);

public sealed record CompanionBuffLoss(string Spell, string Cause, double AgoSeconds);

// ---------------- combat ----------------

/// <summary>The three breakout boards in one section; each carries BOTH scopes so the
/// page's fight/session toggle is instant and needs no round trip.</summary>
public sealed record CompanionCombatSection(IReadOnlyList<CompanionCombatBoard> Boards);

public sealed record CompanionCombatBoard(
    string Key,
    string Label,
    string FightHeader,
    string SessionHeader,
    IReadOnlyList<CompanionAbilityRow> Fight,
    IReadOnlyList<CompanionAbilityRow> Session)
{
    /// <summary>The fight scope's mix strip + legend (2026-09-29), from
    /// <c>OutputKindPresentation.Mix</c> — empty when there is nothing to explain.</summary>
    public IReadOnlyList<CompanionKindSegment> FightMix { get; init; } = [];
    public EQBuddy.UI.Shared.PetMeter? FightPets { get; init; }
    public EQBuddy.UI.Shared.PetMeter? SessionPets { get; init; }
    /// <summary>The session scope's mix strip + legend.</summary>
    public IReadOnlyList<CompanionKindSegment> SessionMix { get; init; } = [];
}

/// <summary>One mix-strip segment. <see cref="Kind"/> is a TOKEN (<c>kindDot</c>) — the
/// page's CSS class and the theme colour that paints it — and <see cref="Label"/> is the
/// legend's own words ("DoT 18%"), sent rather than composed on the page (trap 32).</summary>
public sealed record CompanionKindSegment(string Kind, string Label, double Share);

/// <summary>One ability row. <see cref="Value"/> is the desktop's own line (total ·
/// ×hits · avg · rate), <see cref="Fraction"/> the bar width against the top row, and
/// <see cref="Percent"/> the share of the board's total.</summary>
public sealed record CompanionAbilityRow(
    string Name,
    string Value,
    double Fraction,
    double Percent,
    long Total,
    int Hits)
{
    /// <summary>The row's kind as a token (<c>kindMelee</c>, <c>kindDot</c>, …) — its colour
    /// square and bar on the page. <c>kindOther</c> for a row nothing classified.</summary>
    public string Kind { get; init; } = "kindOther";
}

// ---------------- loot ----------------

public sealed record CompanionLootSection(
    int Total,
    int CraftedTotal,
    IReadOnlyList<CompanionCountRow> Items,
    IReadOnlyList<CompanionCountRow> Crafted,
    IReadOnlyList<CompanionWatchRow> Watch);

public sealed record CompanionCountRow(string Name, int Count);

/// <summary>A watch rule's running count — the same three numbers the desktop's watch
/// card shows (total · /hr · /active hr).</summary>
public sealed record CompanionWatchRow(
    string Name,
    int Total,
    double PerHour,
    double PerActiveHour,
    string? LastItem);

// ---------------- checklists (epics / sky / gear) ----------------

/// <summary>One checklist, shaped the same for Epics, Sky and Gear so the page has a
/// single renderer and the tick path has a single action.</summary>
public sealed record CompanionChecklistSection(
    int Done,
    int Total,
    IReadOnlyList<CompanionChecklistGroup> Groups,
    /// <summary>The in-game command this checklist depends on, when it depends on one —
    /// Gear auto-ticks from the inventory dump; Epics and Sky don't and send null.
    /// Null is omitted from the JSON, so a checklist with no command costs nothing.</summary>
    CompanionCommandPrompt? Prompt = null,
    /// <summary>This checklist's own empty-state sentence, when the page's generic
    /// "set it up on the PC" would name a task with no route — Gear's list is a website
    /// export behind a particular Options page, and saying so is the other half of the
    /// same defect the ⧉ buttons fix (David, 2026-08-20). Null keeps the generic line.</summary>
    string? Empty = null,
    /// <summary>
    /// What this checklist is NOT showing, above the groups — the island view's two
    /// exclusions and the fact that it crosses every class (DRA-164 D3).
    ///
    /// <para><b>It could not ride a group.</b> The page drops a group with no rows
    /// (<c>if (!rows.length) continue;</c>), so a sentence about the LIST as a whole has
    /// nowhere to sit among the groups, and hanging it on the first island would make it
    /// read as a fact about that island.</para>
    ///
    /// <para>Every word is Core's — <c>QuestChecklistLayout.SkyIslandLayout</c> and
    /// <c>SkyIslandCrossClassNote</c> — and the page draws it and spells none of it (trap 32).
    /// Null in every other mode and on every other checklist, so it costs nothing: null is
    /// omitted from the JSON.</para>
    ///
    /// <para><b>Additive, and the envelope does not move.</b> A nullable field on an existing
    /// section is not a shape change, so <c>CurrentProtocol</c> stays where it is.</para></summary>
    string? Note = null);

/// <summary>An in-game command shown as SELECTABLE TEXT rather than offered as a ⧉ copy
/// (David, 2026-08-20): the phone's clipboard cannot paste into the game on the PC, so a
/// button there would be a silent no-op wearing a working control's clothes. Comes over
/// the wire rather than being spelled in index.html, for the same reason the desktops
/// read <c>GameCommands</c> — the page holding its own copy of a command is exactly the
/// drift the constant exists to prevent, and trap 32 means a page-side literal can sit on
/// an open phone for weeks after the PC has moved on.</summary>
public sealed record CompanionCommandPrompt(string Lead, string Command, string Note);

/// <summary><see cref="Class"/> is the group's class when it has exactly one (Epic and
/// Sky groups do; Gear's and Sky's cross-class ★ Ready group don't) — the quest
/// surface's class lens filters on it rather than parsing headings.</summary>
/// <param name="Tickable">False for a SUMMARY group whose rows are not items — the Sky
/// ★ Ready band names rewards, and its row ids are reward keys that no tick action
/// accepts. It rendered checkboxes anyway, so every one of them was a silent no-op, and
/// "silent no-ops are broken" is a house rule (#212, bjstrange).</param>
/// <param name="Title">The reward (Sky) or section (Epic) WITHOUT the class — the same
/// split <see cref="EQBuddy.Core.QuestChecklistGroup.Title"/> carries, and for the same
/// reason: the page's item-grouped search (#108) needs the reward on its own, and
/// recovering it by splitting <paramref name="Heading"/> on the separator is one fact
/// stored in one place and read out of another (trap 4) — it breaks on the first reward
/// whose name contains the separator.</param>
public sealed record CompanionChecklistGroup(
    string Heading,
    string? Note,
    IReadOnlyList<CompanionChecklistRow> Rows,
    string? Class = null,
    bool Tickable = true,
    string? Title = null,
    /// <summary>The active-step card for a guided group, already worded by
    /// <c>GuidePresentation</c>. The page decides layout and nothing else — the desktop and
    /// the phone must not run the "what is next" rule separately (parity by shared module).</summary>
    CompanionGuideCard? Card = null,
    /// <summary>Folded away — the page draws the heading, its note and the reward line, and
    /// a tap opens it. Guided quests start folded so a class fits on one screen.</summary>
    bool Collapsed = false,
    /// <summary>What this quest pays. The desktop puts it on the heading's hover; a phone has
    /// no hover, so it is drawn (trap 35) — and on a folded row it is the only thing that
    /// answers "what do I get".</summary>
    string? Reward = null,
    /// <summary>The reward item's own stats block — what the desktop hangs on the heading's
    /// hover.
    ///
    /// <para><b>The page decides when to show it, and it starts hidden.</b> A phone cannot
    /// hover (David, 2026-09-10: "mouse over on mobile won't work well"), and eight lines of
    /// item stats under every heading would bury exactly the folded list folding exists to
    /// give — so the reward LINE is the control and a tap opens the block in place, whether
    /// or not the quest's steps are open. Sent whenever we have one, because which blocks a
    /// reader has opened is a fact about that device and not about the character: it lives in
    /// the page, not in the profile the way <c>GuideExpanded</c> does.</para></summary>
    string? RewardCard = null,
    /// <summary>
    /// The key this group's fold is remembered under <b>on this device</b>, and the page's
    /// signal that the heading is a control at all. Non-null exactly for a guided group.
    ///
    /// <para><b>Why the fold needed a key of its own to work at all.</b>
    /// <see cref="Collapsed"/> has promised "a tap opens it" since guides shipped and the page
    /// had no tap — so every guided quest on the phone showed its heading, its caption and its
    /// reward line, and no route to the steps. On Sky that hid six quests behind a control
    /// nobody had built; Delivery 3 would have hidden all fourteen epics the same way, which
    /// is the whole tab. A capability the DATA carries and no surface reaches is trap 20 with
    /// the sides swapped.</para>
    ///
    /// <para><b>Page-local, and deliberately not a write back to the PC.</b> The house ruling
    /// on a fold is already made twice over — the level-ups fold ("a tap on a phone must not
    /// reach across the LAN to fold something on the PC while somebody is playing at it") and
    /// <see cref="RewardCard"/>'s own note. So the PC's <c>GuideExpanded</c> is the state the
    /// phone ARRIVES in, and a reader's taps live in the page for as long as it is open.</para>
    ///
    /// <para>It is <c>GuideChecklistProjection.FoldKey</c> — the same string the desktop's "+"
    /// writes — so the two surfaces are folding the same thing by the same name even though
    /// only one of them persists it.</para></summary>
    string? Fold = null,
    /// <summary>Why this quest will not finish — a prerequisite the player struck out, named
    /// (DRA-218, S23 AC 8). Already worded by <c>QuestChecklistLayout.BlockedNote</c>; null
    /// on every group that is not blocked, which is nearly all of them.
    ///
    /// <para><b>Its own field rather than a clause on <see cref="Note"/>.</b> That line is
    /// the one-word state ("ready", "blocked") beside the guide caption, and it is drawn on a
    /// FOLDED heading where it has to stay one line. This is a sentence naming another step,
    /// and it earns a line: a folded group is often the only thing on screen for a quest, and
    /// the count on that heading is exactly what it is correcting.</para>
    ///
    /// <para>Drawn on the phone rather than hovered, for <see cref="Reward"/>'s reason
    /// (trap 35) — and a sentence the page is SENT but never DRAWS passes every projection
    /// test there is, which is why <c>SurfaceParityTests</c> carries a page-side row for
    /// it.</para></summary>
    string? Blocked = null);

/// <summary>The phone's half of the active-step card. Every field arrives worded; a null or
/// empty one simply is not drawn, so a step that answers three of the six questions shows
/// three lines rather than three empty labels.</summary>
/// <param name="RowId">The step the two verbs act on, or "" when the guide has none left —
/// which is how the page knows to draw the finished sentence and no buttons.</param>
public sealed record CompanionGuideCard(
    string RowId,
    string Lead,
    string Instruction,
    string? Directions = null,
    string? Detail = null,
    string? Why = null,
    string? BeforeLeaving = null,
    string? Stub = null,
    string? Improve = null,
    string DoneLabel = "",
    string SkipLabel = "",
    /// <summary>Set when this step's "done" is the character's OWNED COUNT rather than a
    /// button — the words are the count itself. The page draws the line and NO Done verb,
    /// because the PC's router refuses that tick and a button that does nothing is a silent
    /// no-op on the guide's most prominent control (DRA-46). Skip still works.</summary>
    string? Held = null);

/// <summary><see cref="Id"/> is what a tap sends back to tick the row — the stored
/// item's own id for Epics/Sky, slot|item for Gear (which has no id of its own).</summary>
public sealed record CompanionChecklistRow(
    string Id,
    string Text,
    string? Detail,
    bool Done,
    /// <summary>On a guide step we could not fully write down: what the wiki does not say.
    /// The page draws it as the same dim second caption the desktop draws, led by the same
    /// words. Null everywhere else, so it costs nothing on the wire —
    /// <c>JsonIgnoreCondition.WhenWritingNull</c> — which matters because a first pairing
    /// ships every row (trap 67).</summary>
    string? Stub = null,
    /// <summary>On an authored guide step: the six questions, labelled. The desktop hangs
    /// these on the row's hover; a phone has no hover, so they ride the row and the page
    /// draws them as a small block — porting the INTENT rather than an affordance the phone
    /// cannot honour (trap 35).</summary>
    string? Facts = null,
    /// <summary>On a guide step: the prefilled discussion draft the desktop's pencil opens.
    /// A URL and nothing else — the body is composed from the CATALOG, carries nothing from
    /// the log or the character, and is on screen in the player's own browser before
    /// anything is posted.</summary>
    string? Improve = null,
    /// <summary>The player struck this step out. The page strikes it through, the same way
    /// the desktop does.</summary>
    bool Skipped = false,
    /// <summary>False on a row whose "done" the player cannot move from here — today exactly a
    /// harvested guide's turn-in piece, whose answer is the character's own owned count
    /// (<c>GuideProgressHome.LedgerItem</c>) and whose tick the router REFUSES (DRA-46).
    ///
    /// <para><b>Per ROW, where <see cref="CompanionChecklistGroup.Tickable"/> is per group.</b>
    /// Those two are not the same question: the Sky ready band is a whole group of summaries,
    /// but a guided quest's rows are mostly real steps with one or two counts among them. A
    /// group-level flag would have to choose between a checklist you cannot tick at all and a
    /// checkbox that silently ignores every tap on the piece rows — and a control that ignores
    /// a tap is the broken kind of no-op (#212, bjstrange, on the ready band).</para>
    ///
    /// <para>The row's <see cref="Detail"/> carries the count instead, so the row still answers
    /// "where am I with this" without offering a door that goes nowhere.</para></summary>
    bool Tickable = true,
    /// <summary>What the HELPER says about the subject this step points at, already worded
    /// (DRA-83) — <c>QuestChecklistRow.HelperAnswer</c>, straight through.
    ///
    /// <para>Null on nearly every row, and <c>JsonIgnoreCondition.WhenWritingNull</c> is why that
    /// matters: a first pairing ships every row (trap 67), and a reference the Helper cannot
    /// answer must cost nothing on the wire.</para>
    ///
    /// <para><b>Every sentence in it rides the wire</b> and none is spelled in
    /// <c>index.html</c> (trap 32): the page cannot re-fetch itself, so a phone running last
    /// month's page still shows this month's answer. The sentence naming the Helper room is
    /// deliberately not a link — the phone's own Helper screen is READ-ONLY and the pickers
    /// behind an answer live on the PC (trap 35).</para></summary>
    string? Helper = null);

// ---------------- quests (General · Epic 1.0 · Plane of Sky) ----------------

/// <summary>
/// The quest surface: the same three tabs as the desktop quest window — the strip is
/// built from Core's QuestSurface, so the two UIs cannot disagree about which tabs
/// exist — plus the general tracker's state and the two checklists the Epic and Sky
/// tabs render.
///
/// The CATALOG is the sticky payload: ~1,200 quests compact to a few hundred KB of
/// search index, shipped once per device and withheld while the device already holds
/// <see cref="CatalogStamp"/> (exactly the map-geometry contract in
/// <see cref="CompanionSnapshot.ForClient"/>). Search then runs on the device —
/// instant, no round trip per keystroke, and identical to the desktop's because the
/// index rows carry the same fields its search reads.
///
/// <see cref="Mine"/> is the desktop's "mine" view by NAME only — membership and
/// order come from Core's QuestMatcher, and the device joins everything else (giver,
/// zone, rewards, items) from the catalog it holds, with progress recomputed from
/// <see cref="Owned"/>. One list on the wire, not two copies of every field.
/// </summary>
public sealed record CompanionQuestsSection(
    IReadOnlyList<CompanionQuestTab> Tabs,
    string CatalogStamp,
    CompanionQuestCatalog? Catalog,
    IReadOnlyList<string> Mine,
    /// <summary>Matches beyond the shipped cap — never a silent cap; the page prints
    /// "+N more".</summary>
    int MineMore,
    /// <summary>Item → owned count (looted + manual − consumed), quest-relevant items
    /// only — what the page computes have/need and "ready" from, for searched cards
    /// exactly as for <see cref="Mine"/> ones.</summary>
    IReadOnlyDictionary<string, int> Owned,
    IReadOnlyList<string> Tracked,
    IReadOnlyList<string> Hidden,
    IReadOnlyDictionary<string, int> Completed,
    /// <summary>The character's picked classes (the ⚙ picker's state, from the
    /// ledger) — the page's chip row narrows within these.</summary>
    IReadOnlyList<CompanionQuestClass> Classes,
    /// <summary>Set only when nothing is picked and the log's evidence suggests a
    /// class — always labeled inferred on screen, exactly as the desktop labels it.</summary>
    string? InferredClass,
    /// <summary>Every class this character has, and the WORDS for where that came from
    /// ("from your achievements" / "inferred from your log" / "your picks") — decided once
    /// desktop-side. Empty when nothing knows yet.</summary>
    IReadOnlyList<string>? CharacterClasses,
    string? ClassSourceLabel,
    CompanionChecklistSection Epics,
    CompanionChecklistSection Sky,
    /// <summary>
    /// The guided walkthrough for a General-tab quest, keyed by QUEST NAME — the same
    /// <c>QuestChecklistGroup</c> the desktop's detail pane draws, through the same
    /// <c>GuideChecklistProjection.ApplyQuest</c> (DRA-46, Fable §3 N2). Folded by default,
    /// like Sky.
    ///
    /// <para><b>Scoped to the quests the player has PINNED, and that is a measurement rather
    /// than a preference.</b> A guide serialises to ~6 KB, 84% of it the per-row share-back
    /// URLs, and the merged catalog holds 1,132 of them — 7 MB if this carried the set, and
    /// ~370 KB for the 60 cards the page draws. Trap 67's rule is that a payload meaning
    /// "everything" is only safe if the client always narrows, and a first pairing is the
    /// client that does not. The pin is the narrowing that already exists and is the
    /// second-screen contract in the player's own words: keep this one in front of me.</para>
    ///
    /// <para>Capped, and never silently — <see cref="GuidesMore"/> is what the page prints.</para>
    /// </summary>
    IReadOnlyList<CompanionQuestGuide> Guides,
    /// <summary>Pinned quests with a guide beyond the shipped cap. The page says how many and
    /// where to see them, because a walkthrough that is simply absent reads as a quest we have
    /// nothing for.</summary>
    int GuidesMore,
    /// <summary>WHILE YOU'RE HERE (DRA-42 D1) — the Guide room's block, every sentence already
    /// worded desktop-side (trap 32). Null when the host sent no answer; the page draws
    /// nothing then.</summary>
    CompanionWhileHere? WhileHere = null);

/// <summary>
/// The "while you're here" block on the wire: the SAME answer the Guide room draws
/// (<c>WhileHere.For</c> via <c>MainWindow.WhileHereNow</c>), with every word decided by
/// <c>WhileHerePresentation</c> before it leaves the PC. READ-ONLY on the phone, as on the
/// desktop — a step is ticked on its tab.
/// </summary>
/// <param name="Heading">"While you're in Crushbone", or the no-zone heading.</param>
/// <param name="Note">Where the answer comes from, said once.</param>
/// <param name="Empty">The empty state's sentence, per reason; null when something is listed.</param>
/// <param name="Groups">§18's groups that have something in them, in order.</param>
/// <param name="Unplaced">The tracked-but-unplaceable sentence, or null.</param>
public sealed record CompanionWhileHere(
    string Heading,
    string Note,
    string? Empty,
    IReadOnlyList<CompanionWhileHereGroup> Groups,
    string? Unplaced,
    string? Filtered = null,
    string? LeaveHeading = null,
    string? LeaveLine = null,
    CompanionWhileHereDeparture? Departed = null);

/// <summary>
/// The notice after an observed zone change (DRA-42 D2): what was left open in the zone just
/// departed. The phone cannot dismiss it (the dismissal is the PC's, trap 35), so its rows are
/// drawn outright — the door the room opens with a click — and <paramref name="OnPc"/> says
/// where the notice is dismissed.
/// </summary>
public sealed record CompanionWhileHereDeparture(
    string Notice,
    string Quests,
    IReadOnlyList<CompanionWhileHereGroup> Groups,
    string OnPc);

/// <summary>One of §18's groups: its label, its rows (capped), and the cap's own sentence.</summary>
public sealed record CompanionWhileHereGroup(
    string Label, IReadOnlyList<CompanionWhileHereRow> Rows, string? More);

/// <summary>One row: the step (or, in the Optional group, the quest's name) and the line
/// under it — "Quest · who", or empty.</summary>
public sealed record CompanionWhileHereRow(string Title, string Detail);

/// <summary>One quest's walkthrough on the wire: the quest it belongs to, and the checklist
/// group shape the page's generic renderer already draws. Keyed by NAME because that is what
/// the General tab's cards are keyed by — the device joins it the way it joins everything
/// else about a quest (see <see cref="CompanionQuestsSection.Mine"/>).</summary>
public sealed record CompanionQuestGuide(string Quest, CompanionChecklistGroup Group);

/// <summary>One tab tile: key/label straight from Core's QuestSurface, and the
/// "done / total" badge — null on General, which is a catalog you search rather than
/// a checklist you finish.</summary>
public sealed record CompanionQuestTab(string Key, string Label, string? Badge);

public sealed record CompanionQuestClass(string Name, string Abbrev);

/// <summary>The searchable index of the whole shipped catalog. Single-letter members
/// keep ~1,200 entries small on the wire; <see cref="AllClasses"/> rides here so the
/// page's class picker lists exactly Core's classes (Berserker was once missed by a
/// hand-kept copy — never again).</summary>
public sealed record CompanionQuestCatalog(
    string Stamp,
    IReadOnlyList<CompanionQuestClass> AllClasses,
    IReadOnlyList<CompanionQuestIndexEntry> Quests);

/// <summary>One quest, pre-chewed for search and cards: name, url, giver, start zone,
/// min level, the wiki's class text (displayed as written, never parsed on the page),
/// the abbrevs of classes that can do it (null = any — computed by Core's
/// QuestClassFilter at build, so the page checks membership instead of re-implementing
/// the text rules), turn-in items, rewards, era, repeatable, collection-page.</summary>
public sealed record CompanionQuestIndexEntry(
    string N,
    string U,
    string G,
    string Z,
    int L,
    string C,
    IReadOnlyList<string>? A,
    IReadOnlyList<CompanionQuestNeed> I,
    IReadOnlyList<string> R,
    string E,
    bool P,
    bool O);

public sealed record CompanionQuestNeed(string N, int Q);

// ---------------- progress ----------------

/// <summary>
/// The PROGRESS THEME on a phone (docs/Themes.md): the same tabs the desktop ROOM shows —
/// Experience, Wealth and Faction — from the same
/// <see cref="EQBuddy.Core.ProgressSurface"/> definition and the same
/// <see cref="EQBuddy.UI.Shared.ProgressTheme"/> badges.
///
/// **RAIDS LEFT THIS SECTION IN E-3 PR 5**, in the same commit that moved the desktop's
/// Raids tab out of the shell's Progress room, and it is on
/// <see cref="CompanionSessionSection"/> now — the phone screen
/// <c>CompanionSurfaces.PageFor</c> routes to the Live room. The tab strip loses its fourth
/// chip through <see cref="EQBuddy.Core.ProgressSurface.MovedToLive"/> rather than through
/// a filter typed here, which is what stops the two hosts drifting (trap 55).
///
/// **The v1 desktop <c>ProgressWindow</c> still shows four**, and that is not a
/// disagreement: retiring a tab from a v1 window is a subtraction, gated per item on a
/// screenshot and a later PR, while this section mirrors the room the phone's picker names.
///
/// It grew the three new blocks in the SAME change as the desktop fold, which is the whole
/// lesson of #210: EQBuddy Mobile went on building the cross-class ready list for two days
/// after the desktop had lost it, and restoring the desktop immediately created the mirror
/// risk. Parity by feature list drifts; parity by shared module does not.
///
/// <see cref="Tabs"/> rides the wire rather than being rebuilt on the page, so the phone
/// cannot end up naming different tabs, ordering them differently, or computing a
/// different badge than the window it mirrors.
/// </summary>
public sealed record CompanionProgressSection(
    double XpPercent,
    double XpPerHour,
    double XpPerActiveHour,
    double? HoursToLevel,
    int AaGained,
    int AaTotal,
    double AaPerHour,
    int? Level,
    string? UnlocksLabel,
    IReadOnlyList<CompanionUnlockRow> Unlocks,
    IReadOnlyList<CompanionProgressTab> Tabs,
    CompanionWealthBlock Wealth,
    IReadOnlyList<CompanionCountRow> Faction,
    /// <summary>The NEXT level's preview — "At level 34: 2 new AA abilities, 3 new
    /// spells" — and its per-class groups. Null when no level is known, no class is in
    /// play, or the catalogs have nothing further (Bevel's three empty rules,
    /// Helm-signed 2026-08-23). **Its own heading, never the ding's**: Bevel, on finding
    /// the phone painting only the ding under "New at level" — *"do not steal that
    /// heading."*</summary>
    string? NextLabel = null,
    IReadOnlyList<CompanionUnlockGroup>? NextGroups = null,
    /// <summary>Whether to draw the groups as expanders. **The decision rides the wire.**
    /// It is <c>LevelUnlockGroups.WorthGrouping</c>'s answer, and a page recomputing it
    /// from <c>NextGroups.length</c> would be a fourth copy of a rule that exists to have
    /// one — the #210 shape, and the reason the tab strip rides the wire too.</summary>
    bool NextGrouped = false,
    /// <summary>Which group starts open, by index — <c>LevelUnlockGroups.DefaultOpenIndex</c>,
    /// decided desktop-side like everything else about this split. The first group with
    /// something to SHOW, which is only the first group when the first group is not empty:
    /// a Warrior whose next milestone is an Archetype AA would otherwise open an empty
    /// group above the collapsed one holding the single row.</summary>
    int NextOpenIndex = 0,
    /// <summary>Motes per hour as one summary line, for the Experience tab (David,
    /// 2026-08-23). Null when nothing has dropped. The same string the desktop shows,
    /// from <c>MotesPresentation.RateLine</c> — the phone's Wealth tab carries the Motes
    /// card's own summary and this is the Experience room's line, both off one
    /// formatter.</summary>
    string? MoteLine = null,
    /// <summary>The Level-ups fold's label — "Level-ups (17) · last Aug 23" — or null when
    /// this character has never dinged while EQBuddy watched, which is the phone's "no
    /// heading over nothing" (#240). It is <c>LevelHistory.FoldLabel</c>'s answer rather
    /// than a count the page formats: the count and the last date are the glance the fold
    /// is closed over, and a second formatter is how the phone and the window start
    /// disagreeing about a string a player reads on both.</summary>
    string? LevelUpsLabel = null,
    /// <summary>Every level-up, newest first — the SAME rows the two windows draw, from
    /// <c>LevelHistory</c> (<c>SurfaceParityTests</c> holds them to it).
    ///
    /// **Deliberately not capped at <c>MaxRows</c> like the lists above it.** This one is
    /// bounded by the level cap rather than by how long you played, and it is ordered
    /// newest-first — so a cap would drop the EARLIEST dings, which are the rarest rows and
    /// the ones a player goes looking for (trap 50, #234). The desktop draws all of them;
    /// a phone that quietly showed twenty would be a different answer to the same
    /// question.</summary>
    IReadOnlyList<CompanionLevelUpRow>? LevelUps = null);

/// <summary>One level-up on the phone: "Level 24" · "Aug 23, 8:14 PM", plus the hover.
///
/// A record of its own rather than <see cref="CompanionUnlockRow"/> because of
/// <see cref="Tip"/>, and the tip is Bevel's call (2026-09-02, Helm-signed): the gap since
/// the previous level-up is HOVER text on all three surfaces, never a dim third token and
/// never "x ago" — an age ticks, and a ticking string wakes every paired device on the
/// section fingerprint (trap 8).</summary>
/// <param name="Tip">Null for the oldest row, which has no previous ding to measure from.
/// Carried per ROW rather than looked up by name: dying back a level and re-dinging it
/// writes "Level 24" twice with a different gap each time, so a name-keyed lookup would
/// answer the same thing for both — the same fact the desktop's <c>CardRow.Tip</c>
/// exists for.</param>
public sealed record CompanionLevelUpRow(string Name, string Value, string? Tip);

/// <summary>One class's share of a level's unlocks. <see cref="Empty"/> is the words a
/// class that gains nothing shows — a class row is KEPT rather than dropped (Bevel,
/// Helm-signed), because on screen a missing group is indistinguishable from that class
/// not being one of yours.</summary>
/// <param name="Class">Named <c>Class</c>, not <c>ClassName</c>, and that is load-bearing:
/// <see cref="CompanionSnapshot.JsonOpts"/> is camelCase, so the property name IS the wire
/// key. It shipped once as <c>ClassName</c> — reaching the page as <c>className</c> while
/// every other group record on this wire (<see cref="CompanionBuffGroup"/>, the quest group)
/// says <c>class</c> — so the page's <c>g.class</c> was <c>undefined</c> on a real phone: a
/// heading reading "▾ undefined", and one open/shut state shared by every group because they
/// were all keyed on the same <c>undefined</c>. `CompanionWireKeyTests` is the guard.</param>
public sealed record CompanionUnlockGroup(
    string Class, IReadOnlyList<CompanionUnlockRow> Rows, string? Empty);

/// <summary>One tab, already labelled and badged by Core + UI.Shared. <see cref="Key"/> is
/// the stable wire key, so a device's saved tab survives a rename of the label.</summary>
public sealed record CompanionProgressTab(string Key, string Label, string? Badge);

/// <summary>Coin and motes — the tab that merges two cards, because motes are currency in
/// Legends and "what was the trip worth" should not require knowing which card held which
/// half. Coin values are pre-formatted: the phone cannot do better than the app's own
/// FormatCoin, and two formatters for one number is how they drift.</summary>
public sealed record CompanionWealthBlock(
    string Total,
    string Corpses,
    string Sales,
    string PerHour,
    int CoinDrops,
    int SalesCount,
    IReadOnlyList<CompanionCountRow> Sold,
    string MotesSummary,
    IReadOnlyList<CompanionCountRow> Motes);

/// <summary>Raid targets, per zone. <see cref="CompanionRaidZone.Done"/> over its boss
/// count is the desktop's own zone heading; <see cref="CompanionRaidBoss.Detail"/> is its
/// row text, built desktop-side so a difficulty badge cannot be invented here.</summary>
public sealed record CompanionRaidsBlock(
    int Defeated, int Total, IReadOnlyList<CompanionRaidZone> Zones,
    /// <summary>The achievements dump, for the same reason the desktop Raids card carries
    /// a ⧉ button in both its states — the page named the command in prose and offered
    /// nothing.</summary>
    CompanionCommandPrompt? Prompt = null);

public sealed record CompanionRaidZone(string Zone, int Done, int Total, IReadOnlyList<CompanionRaidBoss> Bosses);

public sealed record CompanionRaidBoss(string Name, bool Cleared, string Detail);

public sealed record CompanionUnlockRow(string Name, string Value);
