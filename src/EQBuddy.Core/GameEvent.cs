namespace EQBuddy.Core;

public enum DamageKind { Melee, Spell }

public abstract record GameEvent(DateTime Time);

// Null only on raw (unjournaled) events. Later claims must never rewrite a fight.
public abstract record PetAction(DateTime Time) : GameEvent(Time)
{
    public bool? OwnPet { get; init; }
}

/// <summary><paramref name="ProperName"/> is decided HERE, at parse time, because
/// <see cref="LogParser.Normalize"/> strips the leading article that decides it — a
/// downstream reader holding "Skeleton" can no longer tell it was "a skeleton"
/// (discussion #185). See <see cref="NamedMobHeuristic"/>.</summary>
public record KillEvent(DateTime Time, string Target, string Killer, bool ProperName = false)
    : PetAction(Time);
public record DeathEvent(DateTime Time, string Killer) : GameEvent(Time);
/// <summary>IsAux marks automatic damage (damage shields) excluded from hit/accuracy counters.
/// Note is the raw trailing annotation ("Riposte", "Double Bow Shot", …) when present.
/// OverTime marks a damage-over-time tick, which the log distinguishes by line shape
/// ("X has taken N damage from your Y.") rather than by spell name.</summary>
public record DamageDealtEvent(DateTime Time, string Target, int Amount, DamageKind Kind, string Source, bool Critical, bool IsAux = false, string? Note = null, bool OverTime = false) : GameEvent(Time);
/// <param name="Self">"You hurt yourself for N points." — HP-cost spellcasting (a
/// necromancer's bread and butter), falls, drowning. Counts as damage taken, but must not
/// open a combat window or an encounter: hurting yourself is not a fight, and a swim
/// across a lake shouldn't dilute DPS with minutes of "combat".</param>
/// <param name="Ability">What the hit was: the attack verb mapped to the shared skill
/// labels ("Hit", "Slash") for melee, the spell name for nukes/DoTs, "" when the line
/// names neither (the non-melee "YOU are burned…" form).</param>
/// <param name="OverTime">"You have taken N damage from X by Y" — a DoT tick. Ticks from
/// a spell cast BEFORE a mez keep landing while the mob sleeps, so they must not be
/// read as "the attacker is awake" (issue #32: chips vanishing mid-mez).</param>
public record DamageTakenEvent(DateTime Time, string Attacker, int Amount, bool Melee, bool Self = false, string Ability = "", bool OverTime = false) : GameEvent(Time);
/// <summary>Ability is the attack skill the miss line names ("You try to crush …" →
/// Crush), so the fight timeline can hollow-mark the right lane; Reason keeps the
/// log's own words ("miss", "orc pawn dodges") for the tooltip. Both "" on lines
/// parsed before these fields existed and on incoming misses (the mob's skill lane
/// is not a thing we draw).</summary>
public record MissEvent(DateTime Time, bool Outgoing, string Ability = "", string Reason = "",
    string Target = "") : GameEvent(Time);
public record HealEvent(DateTime Time, string Target, int Amount, string Spell, bool Outgoing, string Healer = "", bool OverTime = false) : GameEvent(Time);
/// <summary>"X tries to hit YOU, but YOUR magical skin absorbs the blow!" — an incoming
/// melee attack fully absorbed by the player's own rune (not the generic dodge/parry
/// text a plain <see cref="MissEvent"/> carries, and not a mob's OWN rune blocking the
/// player's outgoing attack, which names the mob's skin instead of "YOUR").</summary>
public record RuneBlockEvent(DateTime Time, string Attacker) : GameEvent(Time);
/// <summary>"Your wounds begin to heal." — a regen/hymn tick; the log gives no amount, so we can only count them.</summary>
public record RegenTickEvent(DateTime Time) : GameEvent(Time);
/// <summary>A /consider line — deliberate targeting, so it can drive the target-drops
/// surfaces without a swing being landed first (David, 2026-08-06).</summary>
/// <summary>Rare: the line carried the game's own " - a rare creature - " insert
/// (#185, bjstrange's log lines) — the one place EQ Legends SAYS a mob is named-class,
/// which is stronger evidence than the article convention the discovery heuristic
/// otherwise has to lean on.</summary>
public record ConsiderEvent(DateTime Time, string Name, int Level, bool Rare = false) : GameEvent(Time);
/// <summary>"Outputfile Complete: Dranak_freeport-Inventory.txt" — the game announcing,
/// in the log EQBuddy already tails, that it has just written a dump AND naming the file.
///
/// David, 2026-08-20: <i>"We automatically read the logs, we should automatically read the
/// other files we generate. I shouldn't have to do a bunch of menu navigation and then
/// folder searching around for something that can just be lifted directly."</i> He was
/// right, and the line had been sitting in the log the whole time — unparsed, while three
/// surfaces told players to go and find the file by hand.
///
/// <see cref="FileName"/> is the bare name the game prints, never a path: the dump is
/// written beside the game's own folders (the Logs folder's parent), which is exactly
/// where <see cref="InventoryFile.FindLatest"/> already looks.</summary>
public record OutputfileEvent(DateTime Time, string FileName) : GameEvent(Time);
/// <param name="Count">Stack size — auto-storage lines ("stored it in your tradeskill
/// depot", issue #39) can carry counts like the auto-sell lines do.</param>
/// <param name="StoredIn">Where an auto-storage line routed the item ("currency",
/// "tradeskill depot"), or null for loot that went to your bags. An inventory dump has no
/// currency or depot section, so the quest ledger must not read such an item's absence
/// from a dump as "none held" (Hateborne, 2026-09-18: Wind Runes store to currency since
/// 2026-09-16).</param>
public record LootEvent(DateTime Time, string Item, string Source, string? UpgradeResult, int Count = 1,
    string? StoredIn = null) : GameEvent(Time);

/// <summary>"You offered 1 Wind Rune Meda to Cilin Spellsinger." - one item placed in a
/// trade window. Nothing has left your hands yet: an offer with no
/// <see cref="TradeCompleteEvent"/> after it is a cancelled trade.</summary>
public record TradeOfferEvent(DateTime Time, string Item, int Count, string Target) : GameEvent(Time);

/// <summary>"You complete the trade with Cilin Spellsinger." - the offers to that target
/// were handed over. The hand-in the log was long believed not to record (Hateborne,
/// 2026-09-18, verbatim from eqlog_Hateborne_neriak).</summary>
public record TradeCompleteEvent(DateTime Time, string Target) : GameEvent(Time);

/// <summary>"Wizard Schrock says, 'I have no need for this, Hateborne. You can have it
/// back.'" - an NPC returning something just handed in, one line per item returned. The
/// line never names the item, so a trade it follows is treated as not having
/// happened.</summary>
public record TradeRefusedEvent(DateTime Time, string Npc) : GameEvent(Time);
/// <summary>Vendor=true means a merchant sale (Item = what was sold); otherwise corpse coin or split.</summary>
public record MoneyEvent(DateTime Time, long Copper, bool Vendor = false, string? Item = null) : GameEvent(Time);
public record XpEvent(DateTime Time, double Percent, bool Party) : GameEvent(Time);
/// <summary>"You have gained an ability point!  You now have N ability points."</summary>
/// <param name="Points">Points in THIS gain — AA potions grant 2 per level
/// ("You have gained 2 ability point(s)!", issue #37); counting events instead
/// of points undercounted potioned sessions.</param>
public record AaEvent(DateTime Time, int TotalPoints, int Points = 1) : GameEvent(Time);

/// <summary>An AA ability bought or improved: rank 1 arrives as "gained the ability
/// \"X\"", later ranks as "improved X <rank>". Cost 0 = innate grant or free toggle.
/// The ledger of these is what explains duration modifiers (Mez Mastery etc.).</summary>
public record AaPurchaseEvent(DateTime Time, string Ability, int Rank, int Cost) : GameEvent(Time);
/// <summary>Loot auto-sold on pickup: counts as loot AND vendor income.</summary>
public record AutoSellEvent(DateTime Time, string Item, int Count, string Source, long Copper) : GameEvent(Time);
/// <summary>"You successfully destroyed N X." — the advanced loot window's sell/destroy
/// action; when a "received … from that item" money line follows, this names the item.</summary>
public record ItemDestroyedEvent(DateTime Time, string Item, int Count) : GameEvent(Time);
/// <summary>"Your X spell has worn off (of target)." — mez/charm/buff expiry, seen by
/// the caster. Fires whether the spell timed out or broke early.
/// Pet=true is the "Your pet's X spell has worn off." form: the pet's spell, not yours,
/// so it is excluded from spell-fade watch rules.</summary>
/// <summary>"X has been charmed." — the direct charm-success line; a definitive pet
/// claim, unlike the circumstantial blink.</summary>
public record CharmedEvent(DateTime Time, string Name) : GameEvent(Time);
public record SpellWornOffEvent(DateTime Time, string Spell, string Target, bool Pet = false) : GameEvent(Time);
/// <summary>A buff/HoT wear-off flavor line ("The echo of healing fades away.") mapped
/// through <see cref="FadeMessageCatalog"/>: the log names no spell, so the event
/// carries every candidate that shares the message plus a display label.</summary>
public record BuffFadeEvent(DateTime Time, string Label, string[] Spells, string Category = "") : GameEvent(Time);
/// <summary>An attack-speed debuff's cast-on-you line ("You feel lethargic.") mapped
/// through <see cref="SlowDebuffCatalog"/> (#94). Self-targeted by construction — these
/// lines only print when the slow lands on YOU. Carries the message rather than the
/// candidates; <see cref="SlowTracker"/> resolves it against its own catalog.</summary>
public record SlowLandedEvent(DateTime Time, string Message) : GameEvent(Time);

/// <summary>A detrimental spell's cast-on-you flavor line ("You feel somewhat
/// vulnerable."). Carries the raw message; DebuffLandingCatalog names the spell. Its
/// only consumer is BuffLossLog, which uses it to say what displaced a buff (#120) —
/// a pure debuff deals no damage and is not a slow, so nothing else in the log
/// records that it happened at all.</summary>
public record DebuffLandedEvent(DateTime Time, string Message) : GameEvent(Time);
/// <summary>"You forget Selo's Accelerando." — a bard song leaving the twist. Parsed
/// for one purpose (#116): a song's wear-off line can collide with a slow landing
/// line ("You slow down."), and a recent forget of the named song is the signal that
/// the line was the haste ending, not a slow arriving.</summary>
public record SongForgottenEvent(DateTime Time, string Song) : GameEvent(Time);
/// <summary>"Your feet move faster." — Selo's landing on YOU (every pulse, ~12–18s
/// apart while a bard twists). The clean witness for the group-member Selo's case
/// (David, 2026-08-13): a "You slow down." following one of these is the song
/// lapsing, never an incoming slow — 29/29 in the diagnosing two-bard log arrived
/// 12–44s after a landing.</summary>
public record HasteSongLandedEvent(DateTime Time) : GameEvent(Time);
/// <summary>A raid-channel chat line — the only signal in the log that you are in a
/// raid, used by the slow alert's raid-only mode. Carries nothing: the content is chat.</summary>
public record RaidChatterEvent(DateTime Time) : GameEvent(Time);
/// <summary>A beneficial buff's cast-on-you line ("You feel the favor of the gods upon
/// you.") mapped through <see cref="BuffDurationCatalog"/> — starts a buff countdown.
/// Carries the message; <see cref="BuffTracker"/> resolves candidates and duration.</summary>
public record BuffLandedEvent(DateTime Time, string Message) : GameEvent(Time);
/// <summary>A /loc line. EQ prints "Y, X, Z" — the famous axis order — and the
/// values here keep the log's naming so nothing downstream has to remember which
/// was first. Map plotting goes through <see cref="ZoneMap.FromLoc"/>.</summary>
public record LocationEvent(DateTime Time, double LocY, double LocX, double LocZ) : GameEvent(Time);
public record LevelEvent(DateTime Time, int Level) : GameEvent(Time);
public record SkillUpEvent(DateTime Time, string Skill, int Value) : GameEvent(Time);
/// <summary>"You will now use Round Kick instead of Kick while attacking." — an ability that
/// takes over a basic attack. The damage still logs under the old verb ("You kick …"), so
/// this line is the only thing that says the hits are now Round Kick rather than Kick.</summary>
public record SkillSubstitutionEvent(DateTime Time, string Ability, string Replaced) : GameEvent(Time);
/// <param name="Capped">"Your faction standing with X could not possibly get any
/// better/worse." — the standing is pinned at the cap, so the kill changed nothing. Delta
/// is 0, but the event still shows WHY a farmed faction isn't moving.</param>
/// <param name="CappedDown">The "any worse" form: pinned at the BOTTOM, not the top —
/// elderbit (#86): calling the floor "maxed" reads backwards on the card.</param>
public record FactionEvent(DateTime Time, string Faction, int Delta, bool Capped = false,
    bool CappedDown = false) : GameEvent(Time);
public record ZoneEvent(DateTime Time, string Zone) : GameEvent(Time);

/// <summary>"Player X creating instance The Plane of Sky 13931." — printed one step
/// BEFORE the zone-enter line when a personal instance is created (Frankthetankk's
/// verbatim log, #109, 2026-08-21). It matters because Sky's own enter line is
/// byte-identical to the open-world one — no tier, no "- Solo", nothing — so this is the
/// only statement in the log that the zone about to be entered is an instance.</summary>
public record InstanceCreatedEvent(DateTime Time, string Zone, string InstanceId) : GameEvent(Time);
/// <summary>"You have successfully merged two items together to create a new item: X" —
/// the item-merge/augment. Named CraftEvent for history; it is the "(Merged)" provenance.</summary>
public record CraftEvent(DateTime Time, string Item) : GameEvent(Time);
/// <summary>"You have fashioned the items together to create something new: X." — a
/// tradeskill combine (potions, elixirs). The "(Crafted)" provenance, kept apart from the
/// merge above so the two read as different things on the loot card.</summary>
public record FashionEvent(DateTime Time, string Item) : GameEvent(Time);
/// <summary>"Your Polished Mithril Mask (Exaltation) feels alive with power." — an item
/// (or invocation vehicle) proc firing; the proc's damage line follows within a beat
/// (Kerdude's spellblade snippet, #85).</summary>
public record ItemProcEvent(DateTime Time, string Item) : GameEvent(Time);
public record FizzleEvent(DateTime Time, string Spell = "") : GameEvent(Time);
/// <summary>"You begin casting X." / "You begin singing X." — the player started a cast.
/// Only the player's own casts are parsed; other entities' casts are deliberately ignored.</summary>
/// <param name="Song">"You begin to sing X." — a bard song start. Counts as a cast for
/// charm/mez correlation (bard charms and mezzes are songs; issue #29's missing half:
/// song starts were never parsed, so a bard's _pendingCast never existed and no
/// landing line could ever correlate) but stays OUT of the cast-completion stats —
/// twisting would swamp them.</param>
public record SpellCastEvent(DateTime Time, string Spell, bool Song = false) : GameEvent(Time);
/// <summary>"You activate Quick Buff." — EverQuest Legends' one-button rebuff. It casts the
/// player's own buffs with NO "You begin casting X." line per spell, so the landings that
/// follow it name no spell and no rank (DRA-339). Only the player's own activation is parsed;
/// "Mephisto activates Quick Buff." buffs Mephisto, not you.</summary>
public record QuickBuffEvent(DateTime Time) : GameEvent(Time);
/// <summary>"Your X spell is interrupted." — a started cast that never landed.</summary>
public record SpellInterruptedEvent(DateTime Time, string Spell) : GameEvent(Time);
/// <summary>"Your X spell did not take hold. (Blocked by Y.)" — the cast COMPLETED
/// (mana spent, no interrupt) but the buff never landed: another buff occupies its
/// stacking slot. A measured stacking fact — (Spell, BlockedBy) pairs feed the
/// per-character <see cref="StackingLedgerStore"/>. BlockedBy is "" for the
/// blocker-less form the game sometimes prints.</summary>
public record SpellBlockedEvent(DateTime Time, string Spell, string BlockedBy = "") : GameEvent(Time);
/// <summary>The player's pet announced itself — the attack order ("<Pet> told you,
/// 'Attacking X Master.'") or the leader query ("<Pet> says, 'My leader is Vataro.'").
/// Only pet lines that prove ownership are parsed into this event.</summary>
/// <param name="Leader">The owner the pet named, from the leader query only; null for
/// the attack order, which is a tell addressed to us and so needs no name. When present
/// it must be checked: a name that isn't the watched character disproves the claim.</param>
/// <param name="Fighting">False for the leader query: it answers a question in or out of
/// combat, so unlike the attack order it is no evidence that a fight is underway.</param>
public record PetClaimEvent(DateTime Time, string PetName, string? Leader = null,
    bool Fighting = true) : GameEvent(Time);
/// <summary>A creature blinked ("an asp blinks.") — the charm-spell tell; treated as a provisional pet claim.</summary>
/// <param name="Weak">"X moans." — the necro charm landing (eqlwiki, all three undead
/// charms). Unlike blinks, moaning is plausible ambient flavor, so a weak signal acts
/// ONLY when one of our casts is in flight; it never sets the provisional pet on its
/// own.</param>
public record PetBlinkEvent(DateTime Time, string Name, bool Weak = false) : GameEvent(Time);

/// <summary>The pet's own reply to /pet hold, which names it. A HELD pet does not start
/// attacks — so a same-named creature swinging at you while yours is held is a second
/// creature, not your pet turning on you (#135, bjstrange's charm6.txt).</summary>
public record PetHoldEvent(DateTime Time, string PetName, bool Holding) : GameEvent(Time);
/// <summary>Someone other than the player landed a melee hit (may be the player's pet).
/// Skill is the attack verb mapped to the same label the player's own hits use ("bashes" → Bash).
/// Critical comes from the same trailing annotation your own hits carry — third-party lines
/// do report it ("Lizzid slashes orc centurion for 13 points of damage. (Critical)").</summary>
public record ThirdMeleeEvent(DateTime Time, string Attacker, string Target, int Amount, string Skill = "", bool Critical = false) : PetAction(Time);
/// <summary>Spell/DoT damage from someone other than the player (may be the player's pet).</summary>
public record ThirdDotEvent(DateTime Time, string Caster, string Target, int Amount, string Spell, bool Critical = false) : PetAction(Time);
/// <summary>Direct spell hit by someone else: "Jibekn hit orc centurion for 11 points of magic damage by Lifespike."</summary>
public record ThirdSchoolEvent(DateTime Time, string Attacker, string Target, int Amount, string Spell, bool Critical = false) : PetAction(Time);
/// <summary>A missed attack between others (combat-clock signal only).</summary>
public record ThirdMissEvent(DateTime Time, string Attacker) : GameEvent(Time);
/// <summary>A resist. Target is set for the outgoing form ("X resisted your Y!") —
/// proof an AWAKE creature of that name exists, which the mez tracker uses to keep
/// a never-mezzed twin's attacks from eating a mezzed sibling's chip (#122).</summary>
public record ResistEvent(DateTime Time, string Spell = "", string Target = "") : GameEvent(Time);
/// <summary>A user-dropped camp/segment marker (hotkey or menu), timestamped with wall
/// clock. <see cref="LocY"/>/<see cref="LocX"/> are the last /loc seen when it was
/// dropped (World PR 4) — null when no /loc has been seen yet this session, which is
/// why they ride the marker rather than being re-derived later: a marker with no
/// location stays that way, it does not silently borrow a LATER one.</summary>
public record SessionMarkerEvent(DateTime Time, string Label, double? LocY = null, double? LocX = null) : GameEvent(Time);
/// <summary>A raw log line (message only, no timestamp prefix) kept because it matched a
/// <see cref="WatchKind.Text"/> rule's text. Only matching lines become events — journaling
/// every line would mean holding the whole log in memory, most of it chat.</summary>
public record RawLineEvent(DateTime Time, string Line) : GameEvent(Time);
/// <summary>"Shack begins casting Shield of Thistles IV." — another player's or an NPC's
/// cast, WITH spell name and rank (verified in eqlog_Hugzee). This is what lets a group
/// member's EQBuddy attribute a mez it merely witnessed: the caster's cast line plus the
/// bystander-visible landing line are both in everyone's log.</summary>
public record OtherCastEvent(DateTime Time, string Caster, string Spell) : GameEvent(Time);
/// <summary>"X has been mesmerized." — mez landing, bystander-visible exactly like
/// "has been charmed." (proven: NPC mezzes on other players appear in Hugzee's log).
/// Names no caster and no spell; correlation with a recent mez cast supplies both.</summary>
public record MezzedEvent(DateTime Time, string Target) : GameEvent(Time);
/// <summary>"X has been awakened by Terrak." — the game's own explicit mez-break
/// line, bystander-visible and naming the waker (Snagglefern's Plane of Hate log,
/// #122 — fourteen of them in one fight, never parsed before). The authoritative
/// break signal; damage inference stays as the fallback for breaks this line
/// doesn't cover.</summary>
public record MezAwakenedEvent(DateTime Time, string Target, string Waker) : GameEvent(Time);
/// <summary>"You assume a defensive stance." — stance state change (EQL-specific).</summary>
public record StanceEvent(DateTime Time, string Stance) : GameEvent(Time);
/// <summary>"You begin reciting the unyielding invocation." — invocation change
/// (first observed in Hugzee's enchanter respec, 2026-08-03; invocations logged
/// nothing we knew of before that). The preceding "You begin to change your
/// invocation." line is deliberately not parsed — the reciting line names the
/// state, and parsing both would be the unconscious-line mistake again.</summary>
public record InvocationEvent(DateTime Time, string Invocation) : GameEvent(Time);
/// <summary>One visible row of a <c>/who</c> listing: <c>[50 WAR/DRU/MNK] Dranak (Ancient Wolf)
/// &lt;Ascendancy&gt; ZONE: …</c>. Emitted for every row the game prints, because the parser does
/// not know whose log it is reading; <see cref="WhoTracker"/> keeps ONLY the row naming the
/// watched character and drops every other one on the spot — EQBuddy never measures other
/// players, and a /who row about someone else is never stored, counted or shown. An
/// <c>[ANONYMOUS]</c> row carries nothing and is not an event at all. See <see cref="WhoLines"/>.</summary>
public record WhoEntryEvent(DateTime Time, string Name, int Level, IReadOnlyList<string> Classes) : GameEvent(Time);
