# Screenshot fixture: a real EQBuddy.exe, a seeded session, an OPAQUE render.
#
# Two things made a capture unusable before this existed (2026-08-17):
#
#   1. An isolated EQBUDDY_APPDATA profile has no session, so every card renders
#      "0 dps / 0 kills / 0 items". Fixed by seeding the profile's log folder with the
#      time-shifted fixture (scripts/make-test-session.ps1) — the same recipe
#      tests/EQBuddy.E2E/FixtureLog.cs uses — so the app replays a rich session at
#      startup and the shot shows real numbers that are not a real person's.
#   2. Every window is translucent by design (it sits over a running game), so whatever
#      was behind it bled into the PNG. Fixed on two fronts: EQBUDDY_OPAQUE=1 makes the
#      window GROUND opaque (UI.Shared/CaptureTheme.cs), and a plain full-screen backdrop
#      sits behind everything so the rounded corners land on one flat colour instead of
#      the desktop.
#
# Nothing here touches the real profile: EQBUDDY_APPDATA points at a temp tree that is
# deleted afterwards unless -KeepProfile.
#
#   pwsh -NoProfile -File scripts/shoot.ps1                        # every shot
#   pwsh -NoProfile -File scripts/shoot.ps1 -Shot quest-tracker    # just one
#   pwsh -NoProfile -File scripts/shoot.ps1 -List                  # what it can shoot
#
# PREREQUISITE: dotnet build EQBuddy.slnx -c Release. This launches the BUILD output,
# not dist/publish, exactly like the E2E suite.
[CmdletBinding()]
param(
    # Which shots to take; omit for all of them. Names are the keys in $Shots below.
    [string[]]$Shot = @(),
    [string]$Out = '',
    # Behind every window, so a transparent corner lands on one flat colour. Neutral and
    # deliberately not a palette colour, so "outside the window" reads as outside.
    [string]$Backdrop = '#202225',
    # OWNER LOCK, ~3:45 PM CT 2026-09-07 (standing; the channel of record is HANDOFF.md): Evolved
    # screenshots, tutorial pictures and What's-new captures use the TEAL + GREY theme going
    # forward, not parchment/brass. `Turquoise` is that palette — a teal accent (#3FCFBE) on
    # a dark teal-grey ground — and it is landed HERE, as the default, rather than as a
    # sentence somebody has to remember: a convention with no mechanism is honoured until the
    # first person who has not read it.
    #
    # **The 105 captures already committed are PRE-LOCK and were deliberately not re-shot in
    # the change that landed this** (TR-1, #399). A theme pass over all of them belongs in a
    # change of its own: every re-shoot needs its prediction read against the picture (traps
    # 23/51), and a hundred PNGs inside a profile-import PR is a diff nobody can review. So
    # docs/screenshots/ is mixed until that pass runs — see DECISIONS.md, where it is named.
    [string]$Theme = 'Turquoise',
    # Seconds to let the startup replay land after the window appears. There is no
    # readiness signal without EQBUDDY_EXPAND (which changes what the widget looks like,
    # so it cannot be forced on every shot) — this is a settle, not a handshake.
    [int]$Settle = 8,
    [switch]$KeepProfile,
    # Run even though another screen job appears to hold the desktop. See the screen-lock
    # block below for what it overrides and what it deliberately does not.
    [switch]$Force,
    [switch]$List,
    # The 'trailer-*' rows only (scripts/trailer/README.md): a REAL character log staged in
    # place of the Testchar fixture, through scripts/real-log-staging.ps1 — copied into the
    # throwaway profile, never read in place, every stamp up to -CutAt shifted to end now.
    [string]$SourceLog = '',
    [string]$CutAt = ''
)
$ErrorActionPreference = 'Stop'
. (Join-Path $PSScriptRoot 'isolated-profile.ps1')

$repo = Split-Path $PSScriptRoot -Parent
if ($Out -eq '') { $Out = Join-Path $repo 'docs/screenshots' }

# --- what we can shoot -------------------------------------------------------------
# Title  = the window to capture, matched as a substring (scripts/shot.ps1).
# Env    = the EQBUDDY_* hook that opens it (the same family MainWindow already reads).
# Set    = extra settings.json overrides for this shot.

# EVERY creature the fixture drops from, seeded once and shared by every shot that
# photographs a Drops surface — and, since DRA-62, by `record-tray-gifs.ps1` as well, which
# is why the list and its writer now live in `drops-fixture-wiki.ps1` instead of here. The
# reason it was one variable in the first place is the reason it is one FILE now: a staging
# list is code a compiler cannot check (trap 30), and a second copy in the GIF harness would
# have been two current answers to "what does the fixture's wiki say" (trap 33).
. (Join-Path $PSScriptRoot 'drops-fixture-wiki.ps1')

$Shots = [ordered]@{
    # EIGHT CARDS since 2026-09-05 - nine after HUD subtraction cut 1 took Quests, eight
    # after cut 2 took World the same day. Seven of them visible on the default profile:
    # Motes ships hidden. PREDICTION for both of these shots, in order down the stack:
    # Combat, Healing, Kills & Drops, Gear & Loot, Watch, Buffs, Progress - with NO
    # "Quests" header between Kills & Drops and Gear & Loot, and NO "World" header at the
    # BOTTOM of the stack, which is where it was. Writing the order down is the point: an
    # absent control photographs as an unremarkable panel (trap 29), so the only way to
    # review a subtraction in a picture is to have said first what should NOT be in it.
    #
    # 'widget-expanded' loses a body as well as a header: EQBUDDY_EXPAND=1 opened Combat,
    # Healing, Watch AND World, and World was the only theme card in that set - so the
    # deaths/zones/markers lists at the bottom of that picture are gone with it. What is
    # expanded now is Combat, Healing and Watch, and nothing else.
    'widget-cards'    = @{ Title = 'EQBuddy'; Env = @{}; Set = @{} }
    'widget-expanded' = @{ Title = 'EQBuddy'; Env = @{ EQBUDDY_EXPAND = '1' }; Set = @{} }
    # The title area with a LONG zone name. The zone and the session line shared one grid
    # cell with no columns, so a long name overprinted the session text rather than
    # trimming — "The Plane of Fear 4 (Refine[sed]sion 0:11 · active 11m". Found in a
    # screenshot attached to #219, which was about something else; nobody reported it.
    # The fixture's own zones ("West Commonlands") are far too short to show it, which is
    # exactly why it survived every capture this repo has taken.
    'long-zone'       = @{ Title = 'EQBuddy'
                           Env = @{}
                           Append = @('You have entered The Plane of Fear 4 (Refined).')
                           Set = @{} }
    # One card, opened by name: a card's expanded state is not persisted, so a body can
    # only be photographed through this hook. EQBUDDY_EXPAND takes a comma-separated list
    # of the same keys SectionMap uses.
    # 'loot-card' is gone: the Loot card is a LAUNCHER now (the Gear & Loot theme), so
    # EQBUDDY_EXPAND = 'loot' would photograph a one-line button. The rows it used to
    # show are 'gearloot-loot' below, and the launcher line itself is in 'widget-cards'.
    # MOTES, which ships HIDDEN (AppSettings.MigrateMotesCard) — so the default profile
    # photographs a widget with no Motes card at all, which says nothing about the surface
    # (trap 22). MotesCardOffered is set here too, or the migration hides it again before
    # the window is drawn.
    'motes-card'      = @{ Title = 'EQBuddy'
                           Env = @{ EQBUDDY_EXPAND = 'motes' }
                           Set = @{ MotesCardOffered = $true; HiddenSections = @() } }
    # The widget's Kills & Drops LAUNCHER since the 2026-08-21 fold, not a card body -
    # the name is kept because docs/TestPlan.md cites it and the surface is still "what
    # the kills slot on the widget looks like". EQBUDDY_EXPAND stays for the debug dump;
    # there is no longer a card to expand.
    'kills-card'      = @{ Title = 'EQBuddy'; Env = @{ EQBUDDY_EXPAND = 'kills' }; Set = @{} }
    # The two remaining heavy card bodies (Gate 5b). Shot before and after their lift so
    # a refactor that changes what a player SEES shows up as a diff in the picture —
    # behaviour-preserving is a claim, and these are how it gets checked.
    'combat-card'     = @{ Title = 'EQBuddy'; Env = @{ EQBUDDY_EXPAND = 'combat' }; Set = @{} }
    # The same card, ALONE. The quick tour's Combat page wants the board and nothing else,
    # and the tour frame scales an image to fit 528x320 — a full widget with ten cards and
    # one of them open is 994px tall, which arrives 109px wide and unreadable.
    #
    # Hidden cards, not a pixel crop. A crop is a number that rots the moment a card gains
    # a row: it keeps producing a picture, of the wrong part, with nothing on screen to
    # say so (trap 23). HiddenSections is the app's own setting, so this shot is a real
    # state a player can also have.
    'combat-solo'     = @{ Title = 'EQBuddy'
                           Env = @{ EQBUDDY_EXPAND = 'combat' }
                           Set = @{ HiddenSections = @(
                               'healing','kills','loot','tracked',
                               'buffs','progress') } }
    # The Watch card alone, same reason, with the same three seeded rules as tracked-card.
    'watch-solo'      = @{ Title = 'EQBuddy'
                           Env = @{ EQBUDDY_EXPAND = 'tracked' }
                           Set = @{ HiddenSections = @(
                                       'combat','healing','kills','loot',
                                       'buffs','progress')
                                    TrackedRules = @(
                                   @{ Id = 'shot-spider'; Name = 'Spider parts'
                                      Pattern = 'Spider'; Kind = 0 }
                                   @{ Id = 'shot-bone'; Name = 'Bone chips'
                                      Pattern = 'Bone Chips'; Kind = 0 }
                                   @{ Id = 'shot-kills'; Name = 'Giant spiders'
                                      Pattern = 'giant spider'; Kind = 1 }
                               ) } }
    'healing-card'    = @{ Title = 'EQBuddy'; Env = @{ EQBUDDY_EXPAND = 'healing' }; Set = @{} }
    # THE BUFF ROSTER (OE-4). A NEW name, checked first (trap 21): nothing in docs/ or
    # README embeds 'buffs-card', and docs/screenshots holds no picture of this surface at
    # all — the card is Collapsed on a default profile and has never been staged, so until
    # this shot it was trap 22 exactly: a surface with no fixture state, which reads as
    # reviewed anyway.
    #
    # It exists to MEASURE, not only to illustrate. Bevel's item 1 flagged one thing it
    # could not answer from source — whether "est" and the duration source still fit inside
    # a chip at this density or have to move to the tooltip — and said to measure it against
    # a real screenshot rather than assume. This is that screenshot.
    #
    # Eight buffs, cast by SANCTARI rather than by You, so Spell Casting Reinforcement
    # cannot lengthen the estimates and make the numbers depend on the fixture's AAs. Names
    # deliberately span the range that decides the wrap: "Valor" (5) to "Riftwind's
    # Protection" (21), which is past the 104-unit trim.
    #
    # PREDICTION, written BEFORE the shot (trap 23):
    #   * Header "8". No set line and no suggestion rows — the fixture profile has no buff
    #     set, and the set line only appears when a SET buff is not cleanly up.
    #   * A WRAPPING GRID of eight chips, NOT eight full-width rows. No icon on any chip:
    #     every chip in this card is one family, so the emblem carried no information.
    #   * Chips in fade order (the tracker's own): Insight 40:00, Brilliance 40:00, Spirit
    #     of Ox 45:00, Symbol of Pinzarn 45:00, Valor 54:00, Health 54:00, Riftwind's
    #     Protection 60:00, Aegolism 150:00 — every one of them with " est" on the face and
    #     a gauge painted nearly full (they have just landed and these chips DRAIN).
    #   * "Riftwind's Protection" trims with an ellipsis; its full name is in the hover,
    #     which a capture cannot show.
    #   * Accent ink on every countdown and no warn borders: nothing is inside the 60 s
    #     warning window, which is what makes this the ROSTER rather than the HUD row.
    # Eight chips that came back as eight full-width rows is the trap-25 failure this
    # picture exists to catch, and no diff, test or build can see it.
    #
    # SHOT 2026-09-07, 338x546. Every element of the prediction held — eight chips in a
    # wrapping grid, no icons, in the predicted fade order, "Riftwind's Protecti…" trimmed,
    # no set line, no suggestions, accent ink throughout — with the clocks nine seconds
    # further on than predicted (39:51 rather than 40:00), which is the settle and not a
    # defect.
    #
    # WHAT IT MEASURED, which is why it was taken twice. With " est" on every face the eight
    # chips wrap to FIVE rows; without it, to FOUR. The suffix is ~22 of the card's ~306
    # usable units, and at five rows the wrap is roughly a WASH against the eight full-width
    # rows it replaced — so on this surface the marker was not a four-character cost, it was
    # most of the density the change exists to deliver. Bevel's item 1 flagged exactly this
    # as unanswerable from source, and the answer went the way the picture pointed:
    # BuffRosterPresentation.RosterFace drops it, the hover keeps the whole sentence, and the
    # HUD chicklet — one or two at a time, in a window that measures to its own contents —
    # still carries it on the face. THIS PICTURE IS THE FOUR-ROW ONE.
    'buffs-card'      = @{ Title = 'EQBuddy'
                           Env = @{ EQBUDDY_EXPAND = 'buffs' }
                           Set = @{}
                           AppendLive = @(
                               'Sanctari begins casting Insight.'
                               'Your mind fills with wisdom.'
                               'Sanctari begins casting Brilliance.'
                               'Your mind clears.'
                               'Sanctari begins casting Spirit of Ox.'
                               'You feel the spirit of ox enter you.'
                               'Sanctari begins casting Symbol of Pinzarn.'
                               'The symbol of Pinzarn flashes before your eyes.'
                               'Sanctari begins casting Valor.'
                               'You feel valorous.'
                               'Sanctari begins casting Health.'
                               'You feel healthy.'
                               "Sanctari begins casting Riftwind's Protection."
                               'Your skin glows with a pale greenish tint.'
                               'Sanctari begins casting Aegolism.'
                               'You are filled with the power of Aegolism.') }
    # The PROGRESS THEME's four tabs (docs/Themes.md). These replaced 'value-cards'
    # (motes,money,faction) and the widget half of 'raids-card': those five cards are one
    # launcher now, and their bodies live in the Progress window, which only EQBUDDY_PROGRESS
    # can open. A surface with no way to be photographed reads as reviewed anyway (trap 22).
    'progress-wealth' = @{ Title = 'EQBuddy Progress'; Env = @{ EQBUDDY_PROGRESS = 'wealth' }; Set = @{} }
    'progress-faction' = @{ Title = 'EQBuddy Progress'; Env = @{ EQBUDDY_PROGRESS = 'faction' }; Set = @{} }
    # ---- The EVOLVED SHELL (E-3 PR 1) ------------------------------------------------
    #
    # The illustration lock (Helm-signed 2026-09-04) says an illustration of our own UI is
    # a capture WITH A RECIPE or it does not ship, so these land in the same change as the
    # window. The shell's player door is the widget's "Guide…" context-menu row (OE-2;
    # "Open EQBuddy…" until 2026-09-08), and a capture cannot click one — EQBUDDY_SHELL is
    # how a shot lands on a NAMED
    # room, which is trap 22's condition and the reason the hook stays beside the row.
    #
    # Title is 'EQBuddy — Progress'. NOT the theme windows' 'EQBuddy Progress': this is
    # a normal Windows window with native chrome, which is the whole product point of the
    # host, and its title bar names the room the way a shell application's does.
    #
    # **That suffix is load-bearing for the harness, not decoration.** MainWindow.xaml's
    # title is exactly 'EQBuddy', so a bare 'EQBuddy' here would match the widget too —
    # trap 24 arriving INSIDE one process, where -OwnerPid cannot separate them because
    # both windows have the same owner. HistoryWindow already had this shape.
    #
    # Trap 53 applies from here on: this Title is an identity the WINDOW can invalidate
    # without touching this file, and one stale title stops the whole batch at its row.
    # It is derived from ShellPages.Label(page), so it moves only if a room is renamed —
    # at which point these three rows should indeed fail rather than photograph something
    # else.
    #
    # PREDICTION, written before the shot (trap 23):
    #   'shell-progress'  — the strip is THREE chips since E-3 PR 5 (Experience · Wealth ·
    #     Faction), not four: Raids moved to the Live room. The v1 Progress WINDOW still
    #     shows four, so 'progress-window' and this shot legitimately differ, and a fourth
    #     chip appearing here again would mean the room stopped reading `MovedToLive`.
    #   'shell-progress'  — a native title bar reading "EQBuddy — Progress" with real
    #     minimise / maximise / close and a taskbar entry, NOT the hand-drawn chrome
    #     every theme window has. Under it a title row: app icon, "EQBuddy", and a search
    #     field on the right with a magnifier and the hint "Search  Ctrl+K". Down the left,
    #     a rail on a panel ground. **This prediction was written at PR 1 and said ONE row
    #     — a chart icon and "Progress" — and it is FIVE now** (Home · Progress · Gear ·
    #     Quests · World), because a room's row lands in the PR that lands the room. What
    #     has not changed and is still the assertion: Progress is lit as selected, and there
    #     is no Settings row, because that room does not exist and a disabled row is an
    #     affordance that opens nothing. (There IS a Live row now — E-3 PR 5 — and this
    #     prediction has been amended rather than left, since a stale prediction is worse
    #     than none: it makes a correct picture look like a regression.) To its right, the
    #     Progress room: a THREE-chip wrapped strip (Experience · Wealth · Faction) with the
    #     same badges the Progress WINDOW's strip carries, Experience lit, and the Experience
    #     body under it. The window's own fourth chip, Raids, is on `shell-live-raids` now.
    #   'shell-narrow' — the SAME window at the floor width. The rail must be icons only
    #     (chart glyph, no "Progress" word) with the room name still on hover, and the
    #     room content must not clip. That is degrade axis 1, and it is the half of the
    #     resize story no unit test can photograph.
    #
    # **'shell-progress-raids' IS GONE, and its disappearance is the point** (E-3 PR 5). The
    # Raids tab moved from the Progress room to the Live room, so `progress:raids` no longer
    # resolves — and trap 53 is exactly what happens to a shot whose address a surface
    # invalidated without touching this file: `$ErrorActionPreference = 'Stop'` makes one
    # stale row stop the whole batch at that line, which is how `shoot.ps1` was dark for six
    # days across four releases. The replacement is 'shell-live-raids' below; the committed
    # `docs/screenshots/shell-progress-raids.png` is DELETED rather than left, because an
    # illustration of a state the code no longer produces is precisely the drift the
    # illustration lock exists to stop.
    'shell-progress'  = @{ Title = 'EQBuddy — Progress'; Env = @{ EQBUDDY_SHELL = 'progress' }; Set = @{} }
    'shell-narrow'    = @{ Title = 'EQBuddy — Progress'
                           Env = @{ EQBUDDY_SHELL = 'progress'; EQBUDDY_SHELL_SIZE = '580x480' }
                           Set = @{} }
    # ---- E-3 PR 2: the World and Gear rooms ------------------------------------------
    #
    # Same lock, same reason: an illustration of our own UI is a capture with a recipe or
    # it does not ship, so a room's shot lands in the PR that lands the room — exactly the
    # way its rail row does.
    #
    # Titles are 'EQBuddy — World' and 'EQBuddy — Gear', derived from ShellPages.Label.
    # Trap 53 applies: these are identities the WINDOW can invalidate without touching this
    # file, and one stale title stops the whole batch at its row. They should indeed fail if
    # a room is renamed.
    #
    # PREDICTIONS, written before the shots (trap 23):
    #
    #   'shell-world' — the same native chrome and title row as 'shell-progress', with a
    #     rail of THREE rows now, in RailOrder: Progress (chart), Gear (bag), World (pin).
    #     World lit, the other two dim. Still no Home / Live / Quests / Settings row — those
    #     rooms do not exist and a disabled row is an affordance that opens nothing.
    #     The room: a four-chip wrapped strip Map · Camps · Path · Travels with Map lit and
    #     badged with the fixture's zone, and under it the zone map canvas 'zone-map' shows
    #     — the same MapView, in a different host. Pinned BELOW the body, on every tab: a
    #     location icon and the words "Drop camp marker".
    #     **And one thing that must NOT be there**: the star and "Show in mini dashboard"
    #     that sit beside that button in WorldWindow. It is the only writer MiniStats has
    #     for "deaths" and it stays with the window this PR does not retire — copying it
    #     here would make two writers of one settings key (trap 13). A picture is the only
    #     thing that can confirm an absence like that was deliberate rather than lost.
    #
    #   'shell-gear' — rail of five (three when this was written) with Gear lit; a
    #     three-chip strip Loot · Wishlist ·
    #     Inventory carrying the same badges 'gearloot-loot' shows (a loot count on Loot;
    #     no wishlist badge and no inventory badge, since this profile seeds neither); and
    #     the loot list itself in the body. Again one deliberate absence: the
    #     "Show in mini dashboard: ★ Loot" row stays with GearLootWindow, for the same
    #     reason and with the same retirement blocker recorded against it.
    #
    #   'shell-gear-narrow' — THE ONE THAT CAN DISPROVE SOMETHING, and it is here for that
    #     rather than for illustration. ShellLayoutPolicy.MinRoomWidth is 520 —
    #     ProgressWindow's shipped width — and PR 2 added a room whose own window opens at
    #     880. This is that room, on its widest tab, at the floor (520 + the 60-unit
    #     collapsed rail). Predicted: the rail is icons only, three glyphs and no words,
    #     room names on hover; the five seeded wishlist rows read without horizontal
    #     clipping; and the ⧉ copy of /outputfile inventory is still visible without
    #     scrolling, which is the affordance trap 34 keeps a must-list row for on this
    #     surface. **If a row clips, the constant moves — not this shot, and not a
    #     horizontal scrollbar, which would hide a layout failure behind an affordance.**
    'shell-world'     = @{ Title = 'EQBuddy — World'
                           Env = @{ EQBUDDY_SHELL = 'world:map' }; Set = @{} }
    'shell-gear'      = @{ Title = 'EQBuddy — Gear'
                           Env = @{ EQBUDDY_SHELL = 'gear' }; Set = @{} }
    # ---- E-3 PR 3: the Quests room, and the split threshold ---------------------------
    #
    # Same illustration lock: a room's shot lands in the PR that lands the room. Title is
    # 'EQBuddy — Guide' since 2026-09-08 — the room was relabelled by the owner's amendment
    # to Bevel's cog/Options IA faces (the WIRE key is still `quests`, which is why the
    # EQBUDDY_SHELL addresses below did not move). Derived from ShellPages.Label, so trap 53
    # applies and these rows should indeed fail rather than photograph something else if the
    # room is renamed again. The SHOT NAMES stay `shell-quests*`: a shot name is a filename
    # the docs already point at (trap 21), and renaming one is its own change.
    #
    # PREDICTIONS, written before the shots (trap 23):
    #
    #   'shell-quests' — native chrome and the title row as every shell shot has, with the
    #     rail now FOUR rows in RailOrder: Progress (chart), Gear (bag), QUESTS (quest
    #     icon), World (pin). **Quests must sit BETWEEN Gear and World** — the rail walks
    #     RailOrder filtering by Landed, so this is correct by construction and would look
    #     identical to a healthy build if it silently were not, which is the whole reason
    #     this line is written down. Quests lit, the other three dim.
    #     The room: the character caption ("Quest Tracker — <name>", dim, one line), then
    #     a four-chip wrapped strip Quests · Epic 1.0 · Plane of Sky · Unlocks with their
    #     real badges, the search box spanning the header with its placeholder, the
    #     era/state/class filter row, the mode strip on the right, and under it the LIST at
    #     400 wide beside the DETAIL pane — the fixture's ledger picks a first row and the
    #     pane shows its rewards and turn-ins.
    #     **And one thing that must NOT be there**: the view's own title row with the app
    #     icon and the close button. QuestsRoom calls HideOwnTitleBar(), and a second title
    #     bar under the shell's native one is exactly what a picture is for.
    #
    #   'shell-quests-sky' — the same frame addressed to a room inside the room. Plane of
    #     Sky lit; the two ⧉ command buttons (/outputfile achievements and /outputfile
    #     inventory) side by side above the rows; the #243 leftover boxes if the fixture's
    #     dump produces any; and NO detail pane — a checklist has nothing to select, so its
    #     width goes back to the rows. This is the shot that says the five presentation
    #     rules came across the lift.
    #
    #   THE SPLIT THRESHOLD, both sides, which is what the signed ruling asked for. The
    #   room's share is the window minus the 200-wide rail, so at 900 the room is EXACTLY
    #   SplitRoomWidth and at 899 it is one unit short. The rail is expanded at both
    #   (RailLabelWidth is 520 + 200 = 720), so the pair isolates axis 2 from axis 1 —
    #   which is the whole reason the two thresholds are separate numbers.
    #
    #   **THE FIRST RUN OF THIS PAIR DISPROVED THE CONSTANT, which is what it was for.**
    #   The ruling said to shoot SplitRoomWidth = 640 both sides, so the pair was 840/839
    #   and the prediction was "two panes, then one". The 840 picture came back with two
    #   panes and a detail column of about 190 units: the quest title broke MID-WORD
    #   ("Bone / Chips / (Kaladi / m)") and the 220-capped reward tiles clipped. 640 was
    #   HistoryWindow's measured pair (a 330-wide list), and this room's list is 400 —
    #   Gate 2's shipped number, which a lift may not re-decide. So the CONSTANT moved to
    #   700 and this pair with it, per MinRoomWidth's own rule: the number is a claim, the
    #   screenshot is what tests it, and a room that clips at the threshold moves the
    #   number rather than the shot. The 840 picture is not committed — an illustration of
    #   a state the code no longer produces is exactly the drift the lock exists to stop.
    #
    #   PREDICTION for the second run, written before it:
    #   'shell-quests-split' (900) — two panes: the 400-wide list and a ~300 detail pane
    #     beside it. The title reads on one or two lines with NO mid-word break, and a
    #     reward tile shows its whole name or ellipsizes cleanly. No back button.
    #   'shell-quests-narrow' (899) — ONE unit narrower and a different layout: the list
    #     takes the full width, the detail pane is gone, and no back button is on screen
    #     yet (there is nothing to come back from until a row is clicked). The rail must
    #     still show its labels in BOTH — if it collapses in one of them, the two axes are
    #     not independent and it is the arithmetic that moves, not this shot.
    'shell-quests'    = @{ Title = 'EQBuddy — Guide'
                           Env = @{ EQBUDDY_SHELL = 'quests:general' }; Set = @{} }
    'shell-quests-sky' = @{ Title = 'EQBuddy — Guide'
                           Env = @{ EQBUDDY_SHELL = 'quests:sky' }; Set = @{} }
    # The GUIDED Plane of Sky (P1c). The fixture log infers Warrior and every Warrior
    # reward is authored, so this frame is the guide engine's own acceptance criterion:
    # the item rows are GONE and the walkthrough is in their place.
    #
    # IT HAD STOPPED BEING THAT, AND THE RECIPE DID NOT NOTICE. Folding landed in #491 and
    # this shot expands nothing, so from that day it photographed six folded headings and
    # NO rows - a duplicate of shell-quests-sky-guide-folded, under a comment claiming to
    # be the walkthrough's acceptance criterion. Trap 22's other half: staging that stops
    # matching what the recipe SAYS it shows fails silently, because the picture is still
    # a real state of something. It now expands the one reward it is about.
    #
    # PREDICTED before shooting (trap 23), from the shipped catalog and the ticks below:
    #   * six heading LINES, each a "+" then the name and its counts - except "Runed Wind
    #     Amulet", which shows "-" and its steps;
    #   * NO caption line on any of the six. Every Warrior reward has been fully authored
    #     since DRA-44 and none is skipped here, and the caption now draws only where it
    #     adds stubs or skipped. (This prediction used to promise "Guide - n of m - k
    #     stub(s)" under all six, and both halves of that stopped being true.)
    #   * under the open one: its NEXT card, then "Isle 4: Keeper of Souls" with the Stone
    #     Amulet row TICKED, "The wind rune"
    #     then the Wind Rune Azia row - authored, NOT stubbed, carrying the zone page's
    #     "any Plane of Sky mob" line - then "Turn in to Torgon Blademaster" and its row
    #     reading "after: ..." naming the step that still gates it. TALLER THAN THE DEFAULT
    #     so that last row is IN the frame: the first take of this restaging clipped it one
    #     line below the fold, which is the same below-the-fold miss the card shot had.

    #   * a pencil at the end of EVERY row, not only hollow ones;
    #   * "Belt of the Four Winds" reads "3/4 - ready" and offers "Mark turned in" on its
    #     heading - every piece held, and the turn-in row does NOT count itself among the
    #     pieces. That is the claim this shot keeps that the folded one cannot.
    'shell-quests-sky-guide' = @{ Title = 'EQBuddy — Guide'
                           Env = @{ EQBUDDY_SHELL = 'quests:sky'
                                    EQBUDDY_SHELL_SIZE = '1000x900' }
                           Set = @{
                               GuideExpanded = @('Warrior|Runed Wind Amulet')
                               SkyQuestChecklist = @(
                                   @{ Id = 'sky-198'; Acquired = $true }   # Stone Amulet
                                   @{ Id = 'sky-200'; Acquired = $true }   # Belt: every
                                   @{ Id = 'sky-201'; Acquired = $true }   # piece held,
                                   @{ Id = 'sky-202'; Acquired = $true }   # so: ready
                               )
                           } }
    # ---- Delivery 3 (DRA-41): EPIC 1.0 ON THE GUIDED MODEL ---------------------------
    #
    # Two frames on purpose, and the pair is the point: the SHORTEST epic chain beside the
    # LONGEST one. Fable §4 asks Bevel to rule between two answers for long chains (fold at
    # the stage level, or "step 12 of 66 · section 3 of 5" on the card) and neither can be
    # judged from the short frame alone.
    #
    # PREDICTED before shooting (trap 23), from the shipped catalog and the ticks below:
    #
    # 'shell-quests-epic-guide' — PALADIN, 14 rows in 2 sections, expanded.
    #   * The per-class band at the top: "Paladin" and a "Mark as complete" button (the
    #     verb, since the 2026-09-11 Founder smoke — a green "Epic complete" over 0/14 read
    #     as a done-badge). Epic completion is per CLASS, so that band stays where it was —
    #     the guide did not move it and did not grow a second control for it.
    #   * ONE heading line where the classic tab drew TWO (one per section): a "−" fold
    #     control, then "Paladin · Epic 1.0   0/14". NO "· done/ready/in progress" note —
    #     nothing is ticked. The heading opens the Paladin Epic Quest wiki page, not a page
    #     called "Epic 1.0"; its hover lists the reward the page lists ("Rewards Fiery
    #     Defender.") and shows NO item stats block, because an epic pays several items and
    #     eqlwiki names none of them "the epic".
    #   * NO caption line: 0 skipped and 0 stubs. Transcribed is NOT a stub — 486 rows that
    #     ARE directions must not tell the player we cannot give them directions.
    #   * The NEXT card under it: "NEXT:" then the page's own first sentence verbatim
    #     ("Complete quest for The Fiery Avenger, which includes …"), then "Works toward your
    #     Paladin epic." — and NOTHING ELSE. No direction sentence and no detail line, which
    #     is the whole visible difference between Transcribed and Authored: the page states a
    #     sentence, not who and where, so the card draws no line claiming otherwise. Then
    #     Done / Skip / the pencil.
    #   * Below it the stage heading "Checklist" and 13 rows, then "Resources" and 1 — the
    #     page's own sections, in the page's order, as the stage headings.
    #   * A pencil at the end of EVERY row. The sentence is the page's, so the page is where
    #     a wrong one gets fixed, and every row is a place that can be wrong.
    #   * NO dim second line under any row: who and where are empty by rule on a transcribed
    #     step, and a row line that is sometimes there and usually not reads as a bug.
    #
    # 'shell-quests-epic-guide-long' — DRUID, 66 rows in ONE section, expanded. The frame
    #   Bevel is being asked to rule on.
    #   * The same class band and ONE heading, "Druid · Epic 1.0   0/66".
    #   * ONE stage heading, and it reads "Druid Epic Quest" rather than "Checklist": the
    #     page has no sub-headings, so naming the run after the quest says something where
    #     "Checklist" over the whole quest says nothing.
    #   * Then sixty-six rows, which will NOT fit the frame — that is the finding, not a
    #     staging miss. The card scrolls away with them, so "what do I do next" leaves the
    #     screen the moment you start reading, and there is no way to fold a SECTION because
    #     there is only one. Both of Fable's candidate answers address exactly this.
    'shell-quests-epic-guide' = @{ Title = 'EQBuddy — Guide'
                           Env = @{ EQBUDDY_SHELL = 'quests:epic'
                                    EQBUDDY_SHELL_SIZE = '1000x900' }
                           Ledger = @{ Classes = @('Paladin') }
                           Set = @{
                               # The fold key of a guided EPIC group is its GUIDE ID — an
                               # epic group has no reward key to fold under. Same key the
                               # "+" writes (GuideChecklistProjection.FoldKey).
                               GuideExpanded = @('epic-paladin')
                           } }
    'shell-quests-epic-guide-long' = @{ Title = 'EQBuddy — Guide'
                           Env = @{ EQBUDDY_SHELL = 'quests:epic'
                                    EQBUDDY_SHELL_SIZE = '1000x900' }
                           Ledger = @{ Classes = @('Druid') }
                           Set = @{
                               GuideExpanded = @('epic-druid')
                           } }
    # 'shell-quests-epic-marks' — the Founder's 2026-09-29 ask: "it's very confusing having
    #   the track checkbox next to every line ... show a green check next to them. For
    #   tracking, it should just be the sections we can select." PALADIN again (14 rows, 2
    #   sections), expanded, with FOUR steps done, ONE skipped and the Checklist section
    #   tracked, so all four states of a row are in one frame. Ids are the shipped catalog's.
    #
    # PREDICTION, written before the run (trap 23):
    #   * The class band, then "Paladin · Epic 1.0   4/14" (the skipped step does not count
    #     as done) with a caption naming 1 skipped.
    #   * The NEXT card names step 4 ("Give Tainted Darksteel Breastplate and Pure Crystal to
    #     Reklon Gnallen ...") — rows 0-3 are done.
    #   * The "Checklist" section heading has a SQUARE Track tick to its left, TICKED; the
    #     "Resources" heading has one too, unticked. Those two squares are the only square
    #     controls in the list.
    #   * Every step row leads with a ROUND mark instead of a box: rows 0-3 a green ring with
    #     a green check and their text struck through and dimmed; rows 4-12 an empty grey
    #     ring and normal text; row 13 (Resources, skipped) an EMPTY ring with struck,
    #     dimmed text — the ring is what tells skipped from done.
    #   * A pencil at the end of every row, as in shell-quests-epic-guide.
    'shell-quests-epic-marks' = @{ Title = 'EQBuddy — Guide'
                           Env = @{ EQBUDDY_SHELL = 'quests:epic'
                                    EQBUDDY_SHELL_SIZE = '1000x1000' }
                           Ledger = @{ Classes = @('Paladin')
                                       # The per-character tick store the Epic rows read
                                       # (QuestLedgerStore.QuestTicks) — the SAME store the
                                       # step mark writes through GuideProgressRouter.
                                       QuestTicks = @{ EpicAcquired = @(
                                           'epic-paladin-0-checklist-complete-quest-for-the-fiery-avenger-which-includes-the-quest-for-soulfire-and-camping'
                                           'epic-paladin-1-checklist-tainted-darksteel-breastplate-thought-destroyer-in-plane-of-hate'
                                           'epic-paladin-2-checklist-do-the-pure-crystal-quest-or-in-other-words-find-jark-in-north-kaladim-tell-him-i-will'
                                           'epic-paladin-3-checklist-give-cold-plate-of-beef-and-bread-to-jark-receive-pure-crystal'
                                       ) }
                                       TrackedSections = @('epic-paladin/checklist')
                                       Guides = @{
                                           'epic-paladin' = @{
                                               DoneObjectiveIds = @()
                                               SkippedObjectiveIds = @(
                                                   'epic-paladin-13-resources-the-white-cross-fiery-defender-walkthrough-with-pictures'
                                               )
                                           }
                                       } }
                           Set = @{
                               GuideExpanded = @('epic-paladin')
                           } }
    'shell-quests-split' = @{ Title = 'EQBuddy — Guide'
                           Env = @{ EQBUDDY_SHELL = 'quests:general'
                                    EQBUDDY_SHELL_SIZE = '900x640' }; Set = @{} }
    'shell-quests-narrow' = @{ Title = 'EQBuddy — Guide'
                           Env = @{ EQBUDDY_SHELL = 'quests:general'
                                    EQBUDDY_SHELL_SIZE = '899x640' }; Set = @{} }
    # ---- Delivery 2 N2 (DRA-46): A HARVESTED GUIDE ON THE GENERAL TAB -----------------
    #
    # The frame the whole slice is about, and the one claim no other shot can make: the
    # guide's "Turn-in pieces" are the ITEM ROWS this pane already drew, not a second list
    # of checkboxes beside them.
    #
    # 'Aviak Talons' is PINNED so it is the pane's selection. Not left to the fixture's
    # bags: with no pin the list selects whatever happens to overlap, and a picture of the
    # wrong quest is a real state of something else (trap 23). Chosen off a survey of the
    # shipped harvest rather than by looking at frames (Fable recipe lesson 6) — it is the
    # smallest quest carrying BOTH kinds of row plus a prose stage, so the split is legible
    # in one screen. Expanded through the guide id, which is a quest group's fold key.
    #
    # PREDICTED before shooting (trap 23), from the survey of the shipped catalog:
    #
    #   * Native shell chrome, the four-row rail with Guide lit, the character caption, the
    #     four-chip tab strip with Quests lit, search box, filter row, mode strip on 'mine'.
    #   * The LIST at 400: 'Aviak Talons' FIRST and selected (raised background, accent
    #     border) — a pinned quest sorts first and stays visible with zero items held.
    #   * The DETAIL pane, top to bottom:
    #     - the title 'Aviak Talons' in accent, then four icons: a FILLED pin (accent), and
    #       Check / Close / Flag dim at 0.55.
    #     - the status line 'nothing held yet' — 0 of 2 pieces.
    #     - 'Rewards' and ONE tile reading 'Faction'. The wiki lists no item, so there is no
    #       item silhouette to speak of and no stats block anywhere on this frame.
    #     - **the guide block**: a '−' fold control then the word 'Guide', and under it the
    #       caption 'Guide · 2 stubs'. NOT 'Guide · 0 of 4' — the caption draws only where it
    #       adds stubs or skipped, and both Collect rows are stubs by DRA-45's rule.
    #     - the NEXT card: 'NEXT:' then the page's own sentence verbatim ('Hand Bumle
    #       Reminjar 4 Aviak Talons, randomly looted from a krag elder, …'), then 'Works
    #       toward Aviak Talons.' and NOTHING BETWEEN THEM. No direction line and no detail
    #       line: the step is Transcribed, so the card draws no line claiming a who or a
    #       where the page never stated. Then Done / Skip / the pencil.
    #     - the stage heading 'Walkthrough' and ONE checkbox row carrying that same sentence,
    #       with a pencil and NO dim second line.
    #     - the stage heading 'Turn-in pieces', then the Bag provenance note ONCE (not once
    #       per item), then **TWO ITEM ROWS** — 'Aviak Chick Talon  0 / 1' and 'Aviak Talon
    #       0 / 1', dim, each with an item silhouette and a raised pill background. THESE
    #       ARE THE CLAIM: they are rows, not checkboxes, and there is no third and fourth
    #       checkbox repeating them. The stub sentence rides their hover, so it is not on
    #       screen in this frame.
    #     - then ONE checkbox row 'Hand the pieces to Bumle Reminjar.' with the dim
    #       'after: Collect Aviak Chick Talon, Collect Aviak Talon' naming what gates it,
    #       and a pencil.
    #     - 'Details' with Zone Kaladim, Giver Bumle Reminjar, Level 8+.
    #   * And one thing that must NOT be there: a 'Turn-ins' section label. The guide
    #     ABSORBED it — its stage heading is where those rows live now — and both on one
    #     frame would be the two-lists defect this slice exists to avoid.
    #   * Nor a 'Mark as turned in' button: nothing is held, so the hand-in is not offered.
    #
    # THE FIRST TAKE MISSED ITS OWN LAST LINE, and the prediction is what caught it. At
    # 1000x900 — the size the two epic frames use — everything above held, and the hand-in
    # row wrapped one line below the fold with 'Details' off-screen entirely. So the frame
    # showed the two piece rows and NOT the row they gate, which is half of what "the
    # turn-in pieces are the item rows" is about. Same below-the-fold miss the Sky card shot
    # had; the size moves, not the claim. The 900 picture is not committed.
    #
    # AND THE SECOND TAKE OVERSHOT THE MONITOR. 1120 is taller than this desk's 1032-high
    # work area, so the window ran off the bottom and the capture came back with 200 rows of
    # black under a complete frame — a picture that would look like a rendering bug to
    # anyone reading the docs. **A shot size is bounded by the smallest desk that has to
    # take it, not by the content**; 1000 leaves room for the taskbar on a 1080p screen,
    # which is the floor the rest of this file already assumes.
    'shell-quests-general-guide' = @{ Title = 'EQBuddy — Guide'
                           Env = @{ EQBUDDY_SHELL = 'quests:general'
                                    EQBUDDY_SHELL_SIZE = '1000x1000' }
                           Ledger = @{ Tracked = @('Aviak Talons') }
                           Set = @{
                               # A quest group has no reward key, so its fold key is the
                               # GUIDE ID — the same string the "+" writes.
                               GuideExpanded = @('harvested-aviak-talons')
                           } }
    # WHILE YOU'RE HERE (DRA-42 D1, requirements §18) — the block above the Guide room's tabs.
    # Staged through the same keys the app reads (trap 23): the pin through the quest ledger,
    # the zone through a real "You have entered" line appended to the fixture log, so the
    # block answers for the LATEST entered zone exactly as it does in play.
    #
    # Predicted before the first take (trap 23: a shot whose numbers nobody predicted has not
    # been reviewed):
    #   * The heading reads 'While you're in West Commonlands', with a +/− fold at its right.
    #   * 'Required — quests you track' holds TWO rows, both 'Armor of Ro Quests': 'Collect
    #     Nightfall Giant's Head' (its only drop zone is West Commonlands) and 'Collect Sand of
    #     Ro'. NOT the hand-in: its pieces are missing, so it is not actionable here.
    #   * 'Optional — other quests with a step here' names five quests on ONE wrapped line and
    #     then the cap's own line ('…and N more quests — the Quests tab's zone view lists every
    #     quest here').
    #   * Whatever 'Relevant rewards' shows comes from the fixture log's own loot: a quest the
    #     log already started. Four rows at most, then '…and N more steps here'. Its rows name
    #     the quest and who drops it here, and nothing on the block calls anywhere safe or easy.
    #   * Under it all, the count of Armor of Ro's OTHER open steps — pieces whose item pages
    #     name no drop zone — said rather than silently dropped (trap 50).
    #   * The General tab's list starts BELOW the block — the block pushes, it does not overlap.
    #
    # THE FIRST TAKE CAPPED AT SIX and pushed the tab strip to y≈570 of a 1000-high room; the
    # cap is four since (WhileHerePresentation.StepsPerGroup's own note). And its unplaced sentence
    # blamed Epic 1.0 steps on a profile tracking no epic — the twelve were item pages with no
    # drop zone, and the sentence names both causes now.
    'shell-quests-while-here' = @{ Title = 'EQBuddy — Guide'
                           Env = @{ EQBUDDY_SHELL = 'quests:general'
                                    EQBUDDY_SHELL_SIZE = '1000x1000' }
                           Append = @('You have entered West Commonlands.')
                           Ledger = @{ Tracked = @('Armor of Ro Quests') }
                           Set = @{} }
    # BEFORE YOU LEAVE (DRA-42 D2, requirements §19, the log-only reading) — the same block after
    # the log has taken the player OUT of West Commonlands and into Commonlands. Two real entered
    # lines, so the departure is the snapshot's own zone list exactly as in play.
    #
    # Predicted before the first take (trap 23):
    #   * Heading 'While you're in Commonlands'. Directly under it, OUTSIDE the fold, an
    #     accent-edged notice: 'You left West Commonlands with N open steps of quests you track
    #     or have started there.', then a per-quest line opening 'Armor of Ro Quests (2)', then
    #     two doors, 'Show them' and 'Dismiss'. The rows are NOT drawn — it arrives closed.
    #   * N is the West Commonlands shot's Required count PLUS its Relevant count: the same
    #     producer asked about the zone left, and never its Optional quests.
    #   * Below, Commonlands' own groups (not Armor of Ro — its pieces drop only in West
    #     Commonlands), then 'Before you leave Commonlands' and its line: either the per-quest
    #     count of the fixture log's started work there, or the clear sentence naming EQBuddy's
    #     catalogs. Nothing says complete, safe or 'Continue anyway'.
    'shell-quests-while-here-left' = @{ Title = 'EQBuddy — Guide'
                           Env = @{ EQBUDDY_SHELL = 'quests:general'
                                    EQBUDDY_SHELL_SIZE = '1000x1000' }
                           Append = @('You have entered West Commonlands.', 'You have entered Commonlands.')
                           Ledger = @{ Tracked = @('Armor of Ro Quests') }
                           Set = @{} }
    # The ACTIVE-STEP CARD (P1d / DRA-36). The frame used to show a stub row above the
    # fold; DRA-4205 authored that step, so the picture is the card plus the ticked row.
    #
    # The lens is DRUID, not Warrior. DRA-44 authored the wind runes, and DRA-4205 authored
    # the last Sky stubs (both Efreeti Statuettes and the Bixie Essence), so this frame no
    # longer has a stub row to photograph. The Druid's Shillelagh is still the reward small
    # enough to fit a card and its rows in one frame.
    #
    # The Statuette is ticked so the card sits on the NEXT step, the Spiroc Lord, with the
    # ticked Statuette row still in the same picture.
    #
    # PREDICTED before shooting (trap 23), from the catalog and the one tick below:
    #   * Druid lens; the six Druid rewards render as guides.
    #   * "Druid - Shillelagh" reads "- Druid - Shillelagh  1/4 - in progress" on one line,
    #     the "-" being the fold control OPEN, and no stub caption under it. DRA-4205
    #     authored the Efreeti Statuette, so no Druid heading carries a stub. The caption
    #     draws only when it adds stubs or skipped steps.
    #   * Its card leads "NEXT:" + "Kill The Spiroc Lord on Isle 5 and loot the Spiroc
    #     Battle Staff.", then the direction sentence "Travel to Plane of Sky - Isle 5, then
    #     find The Spiroc Lord." (find, not fight: that step's objectiveType is Loot, and
    #     fight is the Kill verb in GuidePresentation.Directions), then "Works toward the
    #     Shillelagh." - SENTENCES, not Where/What/Who labels (David, 2026-09-09) - then
    #     Done / Skip / the pencil.
    #   * No "Before leaving" line anywhere: no Sky objective waits on a later stage, so that
    #     warning cannot fire on this data (NoShippedSkyGuideCanTriggerTheBeforeLeavingWarningYet).
    #   * BELOW the card, the rows in stage order: Isle 5, the Efreeti drop, the wind rune,
    #     then the turn-in. The ticked row reads "Loot the Efreeti Statuette from any of the
    #     three Efreeti-drop mobs." and names Noble Dojorn, the Overseer of Air, or the Hand
    #     of Veeshan on Isles 1.5, 4 and 8. There is no "Not placed" stage and no
    #     "Wiki incomplete" caption (DRA-4205).
    # A class's quests FOLDED - the state a player now lands on (David, 2026-09-09: "see all
    # the quests for my class while they're collapsed and then dig into the details for each
    # by expanding the ones I want"). Druid, and none of the six rewards still has a stub.
    #
    # NOTHING is expanded here, deliberately: this is the state a player LANDS on, and the
    # claim being photographed is "a whole class fits on one screen". The expanded state has
    # its own frame (shell-quests-sky-guide-card); a shot with one quest open spends most of
    # its height on that quest and proves the opposite of what this row is for.
    #
    # PREDICTED before shooting: six "Druid - <reward>" heading LINES, each one a small "+"
    # followed on the SAME line by the name and its counts, and NOTHING between them - all
    # six readable without scrolling, in six lines rather than twelve. The + leads the name
    # rather than sitting under it (David, 2026-09-09: "I imagined the + would be next to the
    # quest name, not wasting space between each quest name"), which is also where a
    # disclosure control belongs - the eye reads the + and then the thing it opens. The face
    # is +/- rather than words because six "Show steps" stacked down a folded list is more
    # text than the headings they sit under.
    #
    # NONE of the six carries a caption line. Shillelagh's Efreeti Statuette was the last
    # Druid stub, and DRA-4205 authored it. The heading owns pieces/ready, and the caption
    # draws only when it ADDS stubs or skipped steps (Bevel's SIGNED one-liner and Fable's
    # #491 defect 3). This frame is where a repeated "Guide - 1 of 4" under "1/4 - in
    # progress" was seen and removed.
    #
    # The Track tick sits on that same heading line, between the + and the name (the Sky
    # reward's track control, 2026-09-29). It does not add a line between the six headings.
    #
    # DRA-4211. A 1000-tall take on a 1032-high work area came back 986x993, and the open
    # block still covered the rows (folded stopped at Nature Walker's Mantle, the card on
    # the Isle 5 kill line, island at the Island 4 heading). Folding it
    # (EQBUDDY_WHILE_HERE=shut) put the six headings and the Shillelagh card in frame, and left the departure
    # notice, which sits outside the fold on purpose — that notice pushed Island 6 out of
    # the island frame. These three shots therefore use =off, which draws nothing. Review
    # only, off by default, no settings key. The while-here shots do not set it.
    'shell-quests-sky-guide-folded' = @{ Title = 'EQBuddy — Guide'
                           Env = @{ EQBUDDY_SHELL = 'quests:sky'
                                    EQBUDDY_SHELL_SIZE = '1000x900'
                                    EQBUDDY_WHILE_HERE = 'off' }
                           Ledger = @{ Classes = @('Druid') }
                           Set = @{
                               SkyQuestChecklist = @(
                                   @{ Id = 'sky-060'; Acquired = $true }
                               )
                           } }
    # TALLER THAN THE DEFAULT ON PURPOSE. The first attempt at this frame put the card in
    # and pushed the rows off the bottom - the same below-the-fold miss the two earlier guide
    # shots had, just caused by the thing being added. A shot that cannot show the card AND
    # a row together is not evidence about how they read together.
    'shell-quests-sky-guide-card' = @{ Title = 'EQBuddy — Guide'
                           Env = @{ EQBUDDY_SHELL = 'quests:sky'
                                    EQBUDDY_SHELL_SIZE = '1000x900'
                                    EQBUDDY_WHILE_HERE = 'off' }
                           Ledger = @{ Classes = @('Druid') }
                           Set = @{
                               # Guided quests now start FOLDED, so the frame that is about
                               # the card has to open the one it is about.
                               GuideExpanded = @('Druid|Shillelagh')
                               SkyQuestChecklist = @(
                                   @{ Id = 'sky-060'; Acquired = $true }   # Efreeti Statuette
                               )
                           } }
    # ---- DRA-164: the ISLAND view ----------------------------------------------------
    #
    # THE FOUNDER'S OWN EXAMPLE, staged: warrior/monk/druid, grouped by island. The ask
    # (2026-09-17) was "multi-select which classes I am, then group checklist by island -
    # everything to collect on island N before moving to next", and the three classes are
    # named in it, so the picture is of the thing that was asked for rather than of a
    # convenient single class.
    #
    # PREDICTION, written before the run (trap 23). Eight groups, in this order, with these
    # counts - derived from the shipped GuideCatalog by scripts/dra164-island-survey.py and
    # narrowed to the three classes. DRA-4205 moved the Druid's Efreeti Statuette out of
    # "Not placed" onto the three-boss set, which is why that group is 0/5 and "Not placed"
    # is gone:
    #
    #     Island 3    0/3      Island 6    0/3      Islands 1.5 / 4 / 8   0/5
    #     Island 4    0/3      Island 7    0/4      The wind rune         0/18
    #     Island 5    0/4      Island 8    0/3
    #
    # 43 gathering rows drawn out of 61 objectives; the other 18 are hand-ins and are
    # EXCLUDED, so the frame must carry the line saying so above the rows. NO "Island 1"
    # and NO "Island 1.5" group: the catalog locates no gathering work on either, and an
    # invented 1-8 scaffold is exactly what this view does not do.
    #
    # Every row says its own class and reward, because the reward heading is no longer above
    # it - that is the half of the design a count cannot check and a picture can.
    #
    # RE-PREDICTED FOR D4 (Founder CLARIFY 2026-09-17 ~8:11 AM CT, plan P8), because the
    # change is to the ROWS this frame exists to show and re-running the old recipe would
    # commit a picture nobody had predicted (trap 23). The class moved from the trailing
    # accent run to the FRONT of the title:
    #
    #   was:  Kill Gorgalosk on Isle 3 and loot...   Warrior - Belt of the Four Winds   <drop>
    #   now:  [Warrior] Kill Gorgalosk on Isle 3 and loot...   Belt of the Four Winds   <drop>
    #
    # So every row opens with a bracketed class, in accent-free body ink (the prefix is part
    # of the title run, not a second coloured run), and the accent run beside it is the
    # REWARD ALONE - no "Warrior - " in front of it any more. The class appears ONCE per row.
    # Three classes are staged, so a single island's block should show [Druid], [Monk] and
    # [Warrior] rows interleaved in that order (the sort is class, then reward, then title,
    # and it is unchanged). The headings, the counts, the exclusion line and the ORDER of the
    # islands are all untouched by D4 - if any of those moved, the re-shoot found a bug.
    #
    # TALLER THAN THE DEFAULT, for the reason the guide-card shot is: eight headings and 43
    # rows, and a frame that shows only the first island is not evidence about a view whose
    # whole claim is the ORDER the islands come in.
    #
    # MEASURED, and the prediction held: Island 3 0/3, Island 4 0/3, Island 5 0/4, Island 6
    # 0/3, ascending, with the hand-in line above them and no hidden-rewards line (nothing
    # is turned in). Every row says its class and reward.
    #
    # TWO THINGS THE PICTURE SAID THAT THE COUNTS COULD NOT, both recorded rather than
    # fixed here:
    #
    # 1. THE FRAME REACHES ISLAND 6 AND STOPS. The four groups below it - Island 7, Island
    #    8, "Islands 1.5 / 4 / 8" and "The wind rune" - are under the fold at
    #    900px, which is already about as tall as the shot host gets. So this frame is
    #    evidence that the islands ASCEND and that a player reads one island's work
    #    together; it is NOT evidence about where the multi-island set and the unlocated
    #    rows sit. Said out loud rather than cropped quietly, per the illustration lock.
    #
    # 2. THE ISLAND IS SAID THREE TIMES ON EVERY GUIDED ROW: the heading ("Island 3"), the
    #    step title ("Kill Gorgalosk on Isle 3 and loot..."), and the detail ("Gorgalosk -
    #    Plane of Sky - Isle 3."). That is the exact redundancy SkyIslands.WithoutIslePrefix
    #    removes for CLASSIC rows, and it does not reach a guided row's detail - which comes
    #    from GuidePresentation. It is NOT new in the island view and not this slice's to
    #    fix: the same three copies are on screen in class view under the stage heading
    #    "Isle 3: Gorgalosk", so touching it would change the view DRA-164 was told to KEEP.
    #    Filed for Bevel with this frame as the evidence.
    # Same review hook as the two guide frames above (DRA-4211): EQBUDDY_WHILE_HERE=off.
    'shell-quests-sky-island' = @{ Title = 'EQBuddy — Guide'
                           Env = @{ EQBUDDY_SHELL = 'quests:sky'
                                    EQBUDDY_SHELL_SIZE = '1000x900'
                                    EQBUDDY_WHILE_HERE = 'off' }
                           Ledger = @{ Classes = @('Warrior', 'Monk', 'Druid') }
                           Set = @{
                               SkyGroupByIsland = $true
                           } }
    # ---- DRA-218: Closest to Completion, and the blocked quest under it ---------------
    #
    # **A state with a SKIPPED step in it, because that is the only state the lens visibly
    # changes on this catalog.** Measured with the slice: the Warrior's six Sky guides hold
    # three or four objectives each, and over those sizes the class view's own
    # progress-descending order and this lens's fewest-remaining order cannot disagree
    # (`k/4 > j/3` and `4-k > 3-j` have no solution). So a shot of the lens over a fresh
    # profile would photograph the class view and read as a passing feature — trap 22's
    # failure with the fixture present but wrong-shaped, and trap 23's with a real state of
    # something else in frame.
    #
    # The staged skip is the Azure Ruby Ring's Azure Ring loot step, which is a prerequisite
    # of that quest's hand-in — so the quest has one step left by the count, cannot be
    # finished at all, and is alphabetically FIRST (which is where the class view puts it).
    # Ids are the shipped catalog's; `GuideCatalog.Validate` refuses a prerequisite that
    # names nothing, so a rename breaks the build rather than this picture silently.
    #
    # PREDICTION, written before the run (trap 23). At 1000x900 in class view with the box
    # ticked: the Azure Ruby Ring heading is NOT first - it is LAST among the Warrior's six -
    # and reads "Warrior · Azure Ruby Ring 0/3 · blocked", with the line under it
    # "Waiting on a step you skipped: Loot the Azure Ring from Gorgalosk." Above it sit the
    # other five rewards, each 0/3 or 0/4 and each reading no state word at all (nothing is
    # started), ordered fewest-left first. The "Closest to completion first" box is ticked,
    # beside the Class view / Island view chips and the "Repeat multi-island steps" box.
    'shell-quests-sky-closest' = @{ Title = 'EQBuddy — Guide'
                           Env = @{ EQBUDDY_SHELL = 'quests:sky'
                                    EQBUDDY_SHELL_SIZE = '1000x900' }
                           Ledger = @{ Classes = @('Warrior')
                                       Guides = @{
                                           'pos-warrior-azure-ruby-ring' = @{
                                               DoneObjectiveIds = @()
                                               SkippedObjectiveIds = @('azure-ring')
                                           }
                                       } }
                           Set = @{
                               SkyClosestToCompletion = $true
                           } }
    # ---- E-3 PR 4: the HOME room, and the default landing ----------------------------
    #
    # **`EQBUDDY_SHELL = '1'` is deliberate and is half of what these shots prove.** Every
    # other shell row above names an explicit address; the bare hook asks for no room at
    # all, so the picture is evidence about the WINDOW's own default rather than about
    # whatever the harness typed. That is the same reason the E2E for it exists — until
    # PR 4 nothing walked this path, and the default was written in three places that were
    # never forced to agree.
    #
    # PREDICTION, re-written for DRA-63 before the re-shoot (trap 23). **Two of the three
    # rows below changed, and the changes are the whole of what this PR is:** the "Go to"
    # block is gone (Founder smoke 2026-09-11 — the rail down the left edge of the same
    # window already IS that list), and the ⧉ catch-up is now on EVERY readiness row rather
    # than only the ones that have never been run.
    #   'shell-home' — a native title bar reading "EQBuddy — Character" (DRA-66: the
    #     room the enum and the dump keys still call Home reads "Character" to a
    #     player — trap 53 is why these titles changed in the same diff as the label). The
    #     rail has SEVEN rows and Character is the TOP one, above Live, lit as
    #     selected — it did not have to be arranged there, `RailOrder` has had Home first
    #     since PR 1 and the room joining `Landed` put it in place. A rail that appended the
    #     room at the BOTTOM, or a shell that still opened on Progress, is a build that
    #     looks healthy in every way except this picture. Under it, THREE blocks with
    #     small-caps headings, in this order:
    #       Character  — "Testchar" in accent ink, "test · <zone>" under it, then the class
    #         line (DRA-66): "Warrior (inferred from your log)" — MEASURED, not assumed
    #         (trap 23: the first prediction said not-known-yet, and the fixture's own
    #         combat lines qualify Warrior). The "Set class…" door sits under it in accent
    #         ink. The not-known-yet sentence is the other healthy state, on a profile
    #         whose log has earned nothing — what this row must never show is no class
    #         line at all.
    #       Readiness — heading "Readiness — 4 not run yet"; four rows (Bags, Achievements,
    #         Factions, Spellbook), each with "Not run yet" in accent ink on the right, a dim
    #         line saying what it feeds, and a ⧉ copy button under it. FOUR buttons: the
    #         shoot profile has no dumps, so this shot cannot tell the change apart from the
    #         old build — 'shell-home-ready' below is the one that can.
    #       Recent session — "Session in progress" and one sentence. **No numbers**: the
    #         fixture IS a live session with 82 kills in it and the Home/Live boundary says
    #         Home does not draw them.
    #     **And NOTHING under it.** A fourth block headed "Go to", with a row per room, is
    #     the state this shot now disproves: the picture is the only place a resurrected
    #     block would show up, because nothing in the dump counts blocks by name.
    #     The block column is capped at `MinRoomWidth` and pinned LEFT — the first take of
    #     this shot is what asked for that, with "Not run yet" stranded about 600 units from
    #     the row it belonged to. If the answers drift back toward the right edge as the
    #     window widens, it is the cap that has come off.
    #   'shell-home-narrow' — the SAME room at the floor. The rail is icons only and the
    #     block column must look UNCHANGED, because its cap IS the floor's room width: this
    #     is the shot that can disprove that, the way 'shell-gear-narrow' can disprove
    #     MinRoomWidth itself. Anything clipping horizontally here means the cap is wrong,
    #     not the shot — and never a horizontal scrollbar, which hides a layout failure
    #     behind an affordance.
    #   'shell-home-ready' — the SAME room with an inventory dump staged, which is the only
    #     way to photograph the difference the Readiness block exists to draw AND the only
    #     way to photograph DRA-63's ask 1. Heading reads "Readiness — 3 not run yet"; the
    #     Bags row now carries a DATE in dim ink where the other three say "Not run yet",
    #     and — **this is the change** — it STILL carries its ⧉ copy button, with an "Open"
    #     link under it. Four ⧉ buttons in this picture, not three. On the old build the
    #     Bags row's button was gone and the "Open" stood alone; if this shot looks like
    #     that, the catch-up is still an empty-state affordance.
    #     The date-versus-"Not run yet" difference is the OTHER thing this pair proves: if
    #     the two pictures are indistinguishable, never-scanned and healthy have collapsed
    #     into one state, which is exactly what the pre-design forbade.
    #
    # There is NO shot of the room-level empty (no character at all), and that is a gap
    # named rather than hidden: this harness seeds a fixture log by construction, so
    # "EQBuddy has never seen a character" cannot be staged without a second profile shape
    # that nothing else here needs. `RoomEmptyState` and its words are unit-tested
    # (`HomeRoomTests`) and `shellHomeEmpty` is in the dump; the POSITION — centred in the
    # room's cell — is the part still unphotographed. Whoever adds that profile shape gets
    # the shot with it.
    #
    # ---- DRA-70: the HELPER room ------------------------------------------------------
    #
    # Same illustration lock: a room's shot lands in the PR that lands the room. Title is
    # 'EQBuddy — Helper', derived from ShellPages.Label, so trap 53 applies and this should
    # fail loudly rather than photograph something else if the room is ever renamed.
    #
    # **The rail is EIGHT rows now**, and every shell shot above says SEVEN in its own
    # prediction. Those lines are the state they were written in rather than a claim about
    # today — the count is asserted by `ShellNavigationTests.EightRoomsHaveLandedSoFar` and
    # by `shellRail` in E2E, which are the two places it can be wrong and say so.
    #
    # PREDICTIONS, written before the shots (trap 23):
    #
    #   'shell-helper' — THE STATE A NEW PLAYER MEETS, and the one this profile can stage
    #     honestly: a character with a live log and no dumps at all. Native title bar
    #     "EQBuddy — Helper". The rail has EIGHT rows and Helper is SECOND, directly under
    #     Character and above Live, lit as selected. **That position is the assertion.**
    #     Unlike every room above it, Helper is NEW to `RailOrder` — nothing inherited its
    #     slot from PR 1 — so a build that appended it at the bottom of the rail is a build
    #     that looks healthy in every way except this picture.
    #     Three blocks with small-caps headings:
    #       Your goals — one dim sentence ("Pick what you are working toward…") over a
    #         WRAPPED strip of NINE chips in the Founder's order: Level Up · Farm Gear ·
    #         Unlock Classes · Unlock Races · Farm Motes · Work on Faction · Farm Materials ·
    #         Make Money · Achievements. **None of them lit** — nothing picked means EQBuddy
    #         weighs all of them, and a strip that arrived with everything selected would be
    #         saying the same thing in a way the player cannot turn off.
    #       Work on Faction — the sub-picker, drawn because nothing is picked (which weighs
    #         every goal). With no dump it is one dim sentence and a ⧉ copy of
    #         /outputfile faction.
    #       Worth doing next — the values line in dim metadata ink, then FOUR gap sentences
    #         (Level Up wants stored play; Work on Faction wants a pick; Unlock Classes and
    #         Unlock Races each want the achievements dump) and FIVE "not ranking this one
    #         yet" lines, each with its own accent-ink door to the room that answers it
    #         today. FOUR ⧉ buttons in the picture — the picker's, Work on Faction's, and
    #         one under EACH unlock goal. The repetition is deliberate (DRA-63's rule: a row
    #         that asks names its own answer); `helperCopyCmd` is the assertion, this is the
    #         review.
    #     **The prediction said "what must NOT be in this picture is a recommendation", and
    #     the shot disproved it — correctly.** The reasoning was that this profile has no
    #     stored sessions, so a %/hr here would mean the engine divided a LIVE session it was
    #     told not to touch. The premise was wrong: the fixture log's session ends a minute
    #     before the app starts, so it is ARCHIVED on ingest and is a stored 1.1-hour sitting
    #     in West Commonlands by the time the room draws. The picture is therefore honest and
    #     the prediction was not — which is the useful direction for this to fail in, and it
    #     is written down rather than quietly corrected because the next person predicting a
    #     shot of this profile needs to know the fixture arrives already archived.
    #     SHOT 2026-09-12, 946x633. What it actually shows: the nine chips as predicted, none
    #     lit; the picker's no-dump state with its ⧉; then ONE recommendation — "West
    #     Commonlands", "Level Up", "14.5%/hr here, from 1 stored session (1.1 hours)", "Your
    #     fights here run 6 sec on average, over 82 kills you have recorded", and a Map door.
    #     Under it THREE gap sentences (Work on Faction wants a pick, both unlocks want the
    #     achievements dump) and the five deferred lines. FOUR ⧉ buttons.
    #     **And the first take is what found two wordings**, which is the whole argument for
    #     the illustration lock: "across 1 of your session" (a lone plural toggle in the
    #     middle of an interpolation) and, on the picked shot, "you stand at 1,000, 1,000 from
    #     the top" (a comma that reads as a thousands separator). Both are fixed with a
    #     regression row; neither was visible in a passing assertion.
    #   'shell-helper-picked' — the SAME room with two chips ON and a faction dump staged,
    #     which is the only way to photograph the difference the picker exists to draw. Level
    #     Up and Work on Faction lit; the other seven dim. The picker now carries real chips
    #     reading "<faction> — N to go", with the picked one lit. Work on Faction's gap line
    #     is GONE and a recommendation stands in its place, headlined with the zone the
    #     appended kills happened in, with why-lines naming the standing and the player's own
    #     movers ("Your kills of Orc centurion in <zone> moved it +5 each — seen on 3 of your
    #     kills."), then a row of accent-ink doors (Map · eqlwiki · Standings). The five
    #     deferred goals are silent here, because a filter that still reported about what it
    #     filtered out would not be a filter.
    #     **The prediction expected Level Up to stay a gap here and the join to have no
    #     picture. Both were wrong, for the same reason as above** — the fixture's session is
    #     already archived — and the result is the shot this room most needed:
    #     SHOT 2026-09-12, 946x633. ONE row, headlined "West Commonlands", with
    #     "Level Up · Work on Faction" under it. **That second line IS HOME-005** — one place
    #     answering two goals, which is the cross-domain chain the PRD calls the key
    #     differentiator and which no single-goal list could draw. Under it, four why-lines
    #     from two different engines (the rate, the fight length, the standing, the mover:
    #     "Your kills of Orc centurion in West Commonlands moved it +5 each — seen on 3 of
    #     your kills."), a "1 more reason not shown" from the per-row cap, and THREE doors:
    #     Map · eqlwiki · Standings. The picker shows both dumped factions with the picked one
    #     lit. No ⧉ anywhere, because nothing is missing.
    #   'shell-helper-narrow' — the SAME room at the floor width. The rail is icons only and
    #     the nine chips must WRAP rather than clip: a horizontal strip that runs off the
    #     edge with no ellipsis is trap 25's canonical failure and this is the picture that
    #     can disprove it. Anything cut off horizontally here means the WrapPanel is wrong,
    #     not the shot — and never a horizontal scrollbar, which hides a layout failure
    #     behind an affordance.
    #
    # ---- DRA-71 D2: the nine chips became ONE DROPDOWN --------------------------------
    #
    # **The three predictions above are now the state they were written in, not a claim about
    # today.** The Founder smoked the D1 shots and called the chip strip flat checkbox soup, so
    # the nine goals moved inside an EqMultiPicker. Every "WRAPPED strip of NINE chips" line
    # above described what shipped in D1 and is left standing rather than rewritten — a
    # prediction edited after the fact is a prediction nobody made. What the three shots show
    # NOW, re-predicted before re-running them:
    #
    #   'shell-helper' / 'shell-helper-narrow' — where the nine pills were, ONE button reading
    #     "Any goal", left-aligned under the same dim sentence ("Pick what you are working
    #     toward…"), which now reads as a caption for a control rather than as an explanation
    #     of an off-state. The Work on Faction block below it likewise becomes a face, and with
    #     no dump it is still its dim sentence and its ⧉. Everything under "Worth doing next" is
    #     UNCHANGED — same recommendation, same why-lines, same doors, same FOUR ⧉ — because
    #     nothing about what the room decides moved in this slice. **The narrow shot's whole
    #     original job is retired by this change and that is worth saying out loud**: there is no
    #     strip left to wrap, so trap 25 cannot fire here any more. It is kept because "the room
    #     still reads at the floor width" is a different question that still has an answer.
    #   'shell-helper-picker' — the state the button hides, and the only picture in which D2 is
    #     visible at all. The face reads "Any goal"; under it an open popup on PopupBrush with a
    #     hairline border and card corners, holding NINE check rows in the Founder's order —
    #     Level Up · Farm Gear · Unlock Classes · Unlock Races · Farm Motes · Work on Faction ·
    #     Farm Materials · Make Money · Achievements — NONE ticked. The popup must sit BELOW the
    #     face and overlap the answers rather than push them down; anything that reflows the room
    #     when the picker opens means the popup was laid out inline, which is the one way this
    #     control can be wrong and still work.
    #   'shell-helper-picker-light' — the same popup in SOLARIZED, the only light palette, with
    #     Level Up and Work on Faction ticked and the face reading "Level Up · Work on Faction"
    #     (26 characters, inside the 34 the room budgets). **This is the shot most likely to
    #     disprove something.** The popup's chrome is four theme brushes and its rows are
    #     DesignSystem.Text at Role.Body; a control that reads fine on a dark ground and turns
    #     into grey-on-cream here is a real defect that every assertion in this repo passes
    #     (trap 31). Check the check-box glyphs too — they are WPF's own and are the one part of
    #     this popup the design system does not paint.
    #
    #   **WHAT ACTUALLY HAPPENED, and it took three takes to get a reviewable picture.**
    #     SHOT 2026-09-13, 946x633. The room and the popup are as predicted — face "Any goal",
    #     nine rows in the Founder's order, none ticked, the popup OVERLAPPING the answers
    #     rather than reflowing them; and on the light shot the face reads "Level Up · Work on
    #     Faction" with two rows ticked. Getting there disproved two things:
    #       (a) **The first take of 'shell-helper-picker' was BYTE-IDENTICAL to
    #           'shell-helper'.** A WPF Popup is its own top-level HWND, so PrintWindow on the
    #           owner renders everything except the dropdown the shot is about. Nothing in the
    #           picture said so — it is a correct, well-composed photograph of a button — and
    #           only `md5sum` on the two files caught it. Fixed in `shot.ps1` (-WithPopups).
    #           **A screen grab was tried first and reverted twice**: take two had the
    #           always-on-top widget across the left half of the room, take three had an
    #           unrelated application on this machine's desktop in it. That is the failure
    #           PrintWindow exists to prevent, arriving by the door marked "just this once".
    #       (b) **The Solarized shot then showed a hard BLACK hairline round the popup** that
    #           appears nowhere else in that palette. It is not a product defect and it is not
    #           the theme: Solarized's `BorderBrush` is `#66586E75`, 40% alpha, and a popup's
    #           TRANSLUCENT pixels composite against the fresh (transparent-black) bitmap it
    #           is rendered into. A real state of the CAPTURE, photographed as if it were a
    #           state of the app — trap 23 one layer further out than usual.
    #           **CAVEAT, and it stays a caveat: this is NOT fixed.** Seeding the popup's
    #           bitmap with the pixels behind it was tried and changed nothing, because
    #           PrintWindow overwrites the DC rather than blending into it — so the
    #           translucent edge cannot be recovered. *In both picker shots, the popup's 1px
    #           outline is darker than the app draws it; everything INSIDE the popup is
    #           faithful.* Do not read the hairline as a palette decision, and if a future
    #           popup shot shows a border darker than its theme's value, suspect the capture
    #           before the theme.
    #
    # ---- DRA-71 D3: the level, and what it changes about an answer -------------------
    #
    # PREDICTIONS, written before the shots (trap 23):
    #
    #   'shell-home-level' — the Character room with the level editor OPEN, which is a state
    #     no shot of the shut room can reach (trap 22: a link and a link-over-a-box look the
    #     same). The Identity block, in order: "Testchar" in accent ink, "test · West
    #     Commonlands" under it, then the NEW row — "Level 28 — set by you" — then the accent
    #     link reading "Done" (the editor is open, so the door carries its open-state label),
    #     the dim note "Type the level this character actually is and press Enter…", a NARROW
    #     right-aligned box holding 28, and the accent row "Let EQBuddy work it out". Only
    #     THEN the class line ("Warrior (inferred from your log)") and "Set class…".
    #     **The order is the thing to check**: level before class, because the class editor is
    #     sixteen chips and would push this row off the fold every time it opened. And the
    #     zone line must still be there under the name — the plan's P4 says level is an ADDED
    #     identity row, and a shot where "Level 28" replaced "test · West Commonlands" would
    #     be this slice quietly reversing a documented DRA-63 decision while looking finished.
    #     Three blocks still, not four: the editor lives INSIDE Identity.
    #   'shell-helper-outgrown' — the Helper with ONE real archived session behind it (Prime)
    #     and a real ding appended, so every number is the fixture's own. Under "Worth doing
    #     next" and the source note, a NEW dim line: "Weighed at level 30, from your log's ding
    #     lines." Then the West Commonlands row carrying its measured rate, its cadence, and
    #     the P6 sentence — "The creatures you conned here ran L5–11, across N kills — you are
    #     level 30." The fixture's only /consider lines are Lvl 5 and Lvl 11, both in West
    #     Commonlands, so that band is a fact about this fixture and not a number I chose.
    #     **What must NOT be in the picture**: any sentence about the zone being easy, finished
    #     with, or worth leaving; any predicted rate for a zone the player has not farmed; and
    #     any "Level 0" anywhere. The goals face reads "Level Up".
    #
    #   WHAT ACTUALLY HAPPENED. SHOT 2026-09-13, 946x633. Both as predicted, and the
    #     Character one took two takes because the prediction was WRONG in a way nothing else
    #     could have caught:
    #       (a) **'shell-home-level' came back with an EMPTY box.** The prediction said "a
    #           narrow right-aligned box holding 28", and it held nothing — because the hook
    #           flipped `_editingLevel` on its own while a player clicking the same link went
    #           through a path that also seeds the draft. A correct, well-composed photograph
    #           of a real state of SOMETHING ELSE, which is trap 23 exactly, and invisible to
    #           every assertion in the repo: the box was there, the words were right, the
    #           level was right. Fixed with one `OpenLevelEditor` both paths call, and
    #           `shellHomeLevelDraft` now says from outside what is IN the box rather than
    #           that a box exists. Re-shot: the box holds 28. **The prediction is the whole
    #           reason this was found. A shot taken without one photographs whatever happens.**
    #       (b) 'shell-helper-outgrown' was right first time, and the numbers are the
    #           fixture's own: "14.2%/hr here, from 1 stored session (1.1 hours)", "your
    #           fights here run 6 sec on average, over 82 kills", and the P6 line reading
    #           "The creatures you conned here ran L5-11, across 26 kills - you are level 30."
    #           L5-11 is the fixture's only two /consider lines and 26 is the kill count of
    #           the creatures they belong to — a band nobody staged. ONE recommendation,
    #           because one prime run archives one session and West Commonlands is its primary
    #           zone; that is honest rather than thin. Nothing in the picture calls the zone
    #           easy, finished with, or worth leaving, and no rate is predicted for anywhere
    #           the player has not farmed.
    #
    #   AND THE REGRESSION PICTURES: every 'shell-home*' and 'shell-helper*' shot changes in
    #     this slice — the Character room gains an identity row and the Helper gains the
    #     "Weighed at level …" line — so all seven were re-run rather than left stale. A
    #     committed shot that no longer matches the build is worse than no shot, because it is
    #     the one thing a reviewer trusts without checking.
    #
    #   AND THE REGRESSION PICTURE IS 'quest-tracker', which needs no new shot and no new
    #     prediction: the class lens moved onto the same primitive in this slice, so that
    #     window's filter row must look EXACTLY as it did — era combo, state combo, the class
    #     face, then the mode strip, all on one row that does not wrap. The whole acceptance bar
    #     for the migration is "identical", and a shot that already exists is the cheapest way
    #     to check it. Re-run it.
    #     SHOT 2026-09-13: the row is intact and unchanged. **One prediction was wrong and is
    #     corrected here rather than quietly:** it said the face would read "Bard". It reads
    #     "Any class", because this row passes no `Ledger` and `Write-Ledger $null` DELETES
    #     quest-ledger.json — the Bard seeding belongs to the v1-import staging, not to the
    #     shared fixture. The "Warrior (inferred from your log)" line in the detail pane is
    #     class INFERENCE, which is a different producer from the picker (trap 4's two-sources
    #     shape, and the picture is where the two are easiest to confuse).
    #
    # ---- DRA-71 D4: the throughput lines (plan P7, Founder smoke item 3) --------------
    #
    # PREDICTIONS, written before the shots (trap 23). **What is pinned and what is not is
    # the first thing to read here.** The rates, the damage-per-second figures, the combat
    # hours and the fight lengths are the fixture's own arithmetic over a compressed hour;
    # the block above records, in this same file, what guessing a number the staging does not
    # pin costs the next reader. So the SHAPE is predicted, and the only literals predicted
    # are the ones the staging actually decides: the two zone names, the level, and the
    # absence of a difficulty badge.
    #
    #   'shell-helper-throughput' — the Helper with TWO real archived sessions in TWO zones
    #     and a real ding appended. The rail of seven with Helper lit, the goals face reading
    #     "Level Up", the source note, and the "Weighed at level 30, from your log's ding
    #     lines." line D3 added. Then TWO recommendation rows — West Commonlands (the
    #     fixture's own zone, from the first prime) and Kithicor Forest (this staging's, from
    #     the second) — each carrying, in this order:
    #       1. the measured experience rate with its session scope,
    #       2. **NEW — "You put out N damage a second here, over H hours of fighting. Across
    #          the 2 zones EQBuddy has measured, your damage and healing together run M a
    #          second; here, N."** The "2 zones" IS pinned: two primes, two primary zones, and
    #          the comparison clause exists at all only because there are two. A picture with
    #          one row, or with that clause missing, means the second prime collapsed into the
    #          first row (the adoption case `ShiftDays` exists to prevent) and the shot is of
    #          something else.
    #       3. the cadence line, **now with its own comparison** — "Everywhere EQBuddy has
    #          measured you, they run X." — or without it if the two round to the same words,
    #          which is a real arm and not a defect.
    #       4. the P6 outgrown line on West Commonlands only: its conned band is the
    #          fixture's own (Lvl 5 and Lvl 11), thirty-odd under 30. Kithicor's creatures
    #          conned Lvl 27, so it must NOT carry that sentence — and that is the row worth
    #          checking, because a discount sentence on a zone in band would be the P6 rule
    #          inverted and would look perfectly reasonable.
    #     **What must NOT be in the picture**, and each of these is a specific failure:
    #       - No "D0".."D4" badge anywhere. Neither zone is an instance, and a tier drawn for
    #         an open-world zone would be `InstanceTier` guessing the one thing its own line
    #         refuses to guess.
    #       - No sentence calling either place safe, easy, hard, tough, trivial, comfortable
    #         or efficient — in either direction. HOME-006 is a refusal, the vocabulary sweep
    #         is the guard, and this is the picture where a word that slipped past it would
    #         show.
    #       - No "and 0.0 healing a second". The fixture's character heals nothing, so the
    #         healing clause must be ABSENT rather than a zero.
    #       - No "Level 0" and no predicted rate for anywhere the player has not farmed.
    #       - No downtime line unless the fixture's own active/elapsed gap is over half, which
    #         it is not expected to be — the fixture is a dense hour. If one appears it is a
    #         finding about the fixture, not about the feature, and the honest response is to
    #         read the numbers rather than to change the threshold.
    #
    #   'shell-helper-throughput-light' — the same staging in SOLARIZED, the only light
    #     palette, because the new lines are the densest block of dim body text the room has
    #     and light is where dim-on-light contrast fails. Same content, same two rows; what is
    #     being checked is that six stacked personal sentences under one headline are still
    #     READABLE and still read as one row rather than as a paragraph. The translucency
    #     caveat of trap 79 does not apply — there is no popup in this shot.
    #
    #   AND THE REGRESSION PICTURE: 'shell-helper-outgrown' changes in this slice, because it
    #     has an archived session and therefore now carries the throughput line. Its ONE row
    #     has one measured zone, so the comparison clause must be ABSENT — this is the picture
    #     of the single-zone arm, and a clause reading "across the 1 zones" or comparing the
    #     zone with itself would be the tautology `ThroughputBaseline.Known` exists to refuse.
    #     Re-run it.
    #     The other 'shell-helper*' shots have no `Prime` and so no archived session and no
    #     zone rows at all; nothing in D4 reaches them, and re-running them would produce
    #     byte-identical files.
    #
    #   WHAT ACTUALLY HAPPENED. SHOT 2026-09-13, 946x633, TWO takes — and the second take
    #     exists because the first found TWO wording defects that no assertion in this repo
    #     could have seen. Both sentences were correct, both numbers were real, and both were
    #     furniture. This is the whole case for writing a prediction down.
    #       (a) **"You healed 0.1 a second." on a WARRIOR.** The healing clause was gated on
    #           `Hps > 0`, which is the obvious reading of "only when there was some" — and
    #           the fixture's log has regen ticks in it, so "some" was 0.1 against 13.3 damage.
    #           The prediction said this clause must be ABSENT, which is the only reason it
    #           was looked for. Fixed with `HelperPresentation.HealingClauseShare` (a
    #           twentieth of the output); the WEIGHT still counts every point healed, because
    #           it was measured — only the clause is suppressed.
    #       (b) **"…together run 13.2 a second; here, 13.4."** A whole line spent saying a zone
    #           is exactly average, on the row where that is least interesting. Fixed with
    #           `BaselineClauseGap` (a tenth, either side), and the threshold RELATIONSHIP
    #           with `Recommendations.ThroughputShortfall` is now asserted rather than left to
    #           two numbers staying apart — a zone marked down with its explanation suppressed
    #           is the one failure this slice had to refuse.
    #     Everything else was as predicted: two rows (Kithicor Forest 14.4%/hr first, West
    #     Commonlands 13.2%/hr second, which is the P6 halving doing its job), the new
    #     throughput line on both, the cadence comparison ("…they run 6 sec.") on Kithicor,
    #     the P6 sentence on West Commonlands ONLY — its band is the fixture's own L5–11
    #     against level 30 — and none on Kithicor, whose creatures conned Lvl 27. No D-badge,
    #     no safety or difficulty vocabulary in either direction, no "Level 0", no downtime
    #     line (the fixture's hour is dense, as predicted).
    #
    #   AND THE ONE THING THESE SHOTS CANNOT SHOW, stated rather than staged. *After fix (b)
    #     neither row draws the baseline comparison, because both zones are within a tenth of
    #     the pooled figure — and no staging built on the shared fixture can do better. A
    #     session's dps is a SESSION figure attributed whole to its primary zone, so two
    #     slices of one log always carry nearly the same output however different their
    #     appended kills are. A genuinely different per-zone figure needs sittings actually
    #     played in different zones, which a compressed one-hour fixture does not contain.
    #     The comparison clause is unit-tested at both ends and prove-failed
    #     (`HelperPresentationTests`, `RecommendationsThroughputTests`); inventing a fixture
    #     whose damage was chosen to make the sentence appear would be staging a number to
    #     photograph a string, which is the failure trap 23 and trap 73 name from either
    #     side.*
    #
    # ---- DRA-71 D8: the professions block (plan P13; Founder smoke item 6) -----------
    #
    # PREDICTIONS, written before the shots (trap 23):
    #
    #   'shell-helper-materials' — the NARROWED state: one goal picked (Farm Materials) and two
    #     professions picked (Baking, Blacksmithing), with ONE real skill-up appended to the log
    #     so exactly one row carries a number and one does not. That pairing is the whole point
    #     of the picture: "no skill-up seen yet" and "skill 122" have to read as two different
    #     answers rather than as a number and a blank.
    #       - The goals face reads "Farm Materials" — one pick is always named, never counted.
    #       - One block headed "Farm Materials", its note, then the profession face reading
    #         "Baking · Blacksmithing" (19 chars against the room's 34-char budget, so it names
    #         rather than counts) and the picks in the CURATED list's own order — Baking before
    #         Blacksmithing, which is the enum's order and not the click order.
    #       - TWO rows, in that same order. The first says Baking has no skill-up in the log yet
    #         and names the game's own "You have become better at…" line. **It must not print a
    #         0.** The second reads "Blacksmithing — your log last raised it to 122, on <today>"
    #         — the date is the appended line's own stamp, so it is today's, and it is a fact
    #         about the fixture rather than a staged string.
    #       - TWO controls on each row: "Watch skill-ups" and "eqlwiki". Both say "Watch" rather
    #         than "Watching" — the fixture profile has no skill-up rule, and the label is read
    #         from the player's own rules every paint.
    #       - Then the park note, with its two numbers in it (10,957 pages read, 14 naming a
    #         profession). The block that says what EQBuddy cannot do is part of the picture.
    #       - Under "Worth doing next": NO recommendations — Farm Materials is still Deferred —
    #         and the deferral sentence naming which half is missing, with the Gear door under
    #         it. A picture where the block above is full of the player's own numbers and the
    #         sentence below says "not ranking this one yet" is exactly the reading this slice
    #         had to get right.
    #       - No sentence calling a profession easy, hard or trivial, in either direction. The
    #         HOME-006 sweep covers these sentences now and this is where a word that slipped
    #         past it would show.
    #
    #   'shell-helper-materials-light' — the same staging in SOLARIZED, the only light palette.
    #     Eight short caption rows with two accent links each is a new density for this room and
    #     light is where dim-on-light contrast fails. No popup, so trap 79's translucency caveat
    #     does not apply.
    #
    #   'shell-helper-professions' — the picker OPEN over the DEFAULT state: the goal picked and
    #     NO profession picked, which is the filter's empty state and therefore all eight rows.
    #     A dropdown that is shut photographs as a button (trap 22), and this is also the only
    #     picture that answers the product question the block invites — whether eight rows, each
    #     with a sentence and two links, reads as a list or as a wall. `EQBUDDY_HELPER_PICKER`
    #     is the room's own review hook, unset in every shipping run; `helperPickerOpen` in the
    #     E2E is the assertion that it is wired to the control rather than merely spelled right.
    #       - The face reads "Any profession" — nothing picked, and the control says so in its
    #         own words.
    #       - The popup holds EIGHT check rows in the curated order (Alchemy, Baking,
    #         Blacksmithing, Brewing, Fletching, Jewelcrafting, Pottery, Tailoring), none
    #         ticked, with Blacksmithing reading "Blacksmithing — 122" and the other seven
    #         "— not seen yet".
    #       - Eight rows under it, sixteen controls between them.
    #
    #   AND THE REGRESSION PICTURES: 'shell-helper', 'shell-helper-narrow' and
    #     'shell-helper-picker' all change, because none of them picks a goal and "nothing
    #     picked" weighs every goal — so the new block is drawn in full, eight rows of "not seen
    #     yet". Re-run them. The other 'shell-helper*' shots pick goals that are not Farm
    #     Materials, so the block is absent and their pictures are unchanged.
    #
    #   WHAT ACTUALLY HAPPENED. SHOT 2026-09-13, 946x633, TWO takes — and the second take
    #     exists because the first found a defect that no assertion in this repo could have
    #     seen. Every sentence was correct, every number was real, and the block was a wall.
    #       (a) **The unknown-standing sentence was thirty words, and there are eight rows.**
    #           "…no skill-up in your log yet. EQBuddy reads your standing from the game's own
    #           'You have become better at…' line, so it starts from your next one." — eight
    #           times, one after another, in the default state that every player sees first.
    #           Distinct-count is the tell in prose exactly as it is in data (trap 73): eight
    #           rows carrying one distinct sentence is a template, and the fact it states
    #           belongs to the BLOCK. Fixed with `HelperPresentation.ProfessionLearnNote`, said
    #           once under the picker; the row is now "Baking — no skill-up in your log yet."
    #       (b) **The park note had no margin of its own**, so it butted against the last row's
    #           two links and read as belonging to that profession rather than to the block.
    #           A caveat attached to the wrong subject is worse than one nobody reads.
    #     Everything else was as predicted: the goals face names the one pick, the profession
    #     face reads "Baking · Blacksmithing" in the curated order, the Baking row prints no
    #     zero, Blacksmithing reads "raised it to 122, on Sep 13" (the appended line's own
    #     stamp), both rows carry "Watch skill-ups" and "eqlwiki" and neither says "Watching",
    #     no recommendation is drawn, and the deferral names the missing half under it. The
    #     open picker holds the eight in curated order, none ticked, Blacksmithing reading 122.
    #     No safety or difficulty vocabulary anywhere in the block.
    #
    # ---- E-3 PR 5: the LIVE room, and the Raids move ---------------------------------
    #
    # Same illustration lock: a room's shot lands in the PR that lands the room, exactly the
    # way its rail row does. Title is 'EQBuddy — Live', derived from ShellPages.Label — trap
    # 53 applies, and it should indeed fail rather than photograph something else if the room
    # is renamed.
    #
    # PREDICTIONS, written before the shots (trap 23):
    #
    #   'shell-live' — native chrome and the title row as every shell shot has, with the rail
    #     now SIX rows in RailOrder: Home (tray), LIVE (bolt), Progress (chart), Gear (bag),
    #     Quests (quest), World (pin). **Live must sit BETWEEN Home and Progress** — the rail
    #     walks RailOrder filtering by Landed, so this is correct by construction and would
    #     look identical to a healthy build if it silently were not, which is the whole reason
    #     this line is written down. Live lit, the other five dim.
    #     The room: a session report at the top — "This sitting — <fixture zone>" in accent
    #     ink with a facts line under it (elapsed · N kills · dps), then a SIX-chip wrapped
    #     strip Damage · Healing · Pet · Timeline · Kills · Raids carrying their real badges,
    #     Damage lit. Under it the Damage body: the title "Your damage", a subtext line, the
    #     compact Fight/Session toggle with **Session** selected (the room is about the
    #     sitting; the floating breakout defaults the other way, deliberately), the four-chip
    #     sort strip, the Combat card's own summary lines, and the ability bar rows.
    #     **And one thing that must NOT be there**: a "0 deaths" anywhere in the report. The
    #     one number whose absence is the good news is omitted rather than printed as a zero,
    #     and a picture is the only thing that can confirm an absence like that.
    #   'shell-live-raids' — the same frame addressed straight to a room inside the room, and
    #     the DESTINATION half of the Raids move (the departure half is `shell-progress`
    #     showing three chips). Raids chip lit, badged "0 / 21".
    #     THE BODY IS THE EMPTY STATE, and that is the prediction rather than a miss: this
    #     shot seeds no raid-kills.json (that is 'raids-card' / 'raids-import'), so what
    #     shows is "Nothing defeated yet …" plus the ⧉ copy of /outputfile achievements.
    #     That button is the thing worth photographing here — the room reuses the real
    #     RaidsCardView, so "a surface that needs an in-game command must SHIP the command"
    #     survived a SECOND host change for free, and trap 34's whole lesson is that a
    #     missing affordance is invisible to everything except a picture or a must-list.
    #     (The predecessor shot, 'shell-progress-raids', predicted a ledger and was wrong for
    #     the same reason; the note is carried rather than re-learned.)
    #   'shell-live-timeline' — the tab that is a CANVAS rather than a list, which is the one
    #     layout claim in this room no unit test can make. Predicted: the fight name and its
    #     "m:ss · N events · peak N dps @ m:ss" line, a DPS graph 96 units tall, and under it
    #     the lanes filling the rest of the cell — a lane per skill with the 176-unit name
    #     gutter on the left. **No vertical scrollbar**: the room disables that scroller for
    #     this tab so the canvas gets the viewport instead of an infinite measure. If a
    #     scrollbar is there, the canvas is being measured with infinite height and the lanes
    #     are the wrong size (trap 36's arithmetic, on the axis that hides).
    'shell-live'      = @{ Title = 'EQBuddy — Live'
                           Env = @{ EQBUDDY_SHELL = 'live' }; Set = @{} }
    'shell-live-raids' = @{ Title = 'EQBuddy — Live'
                           Env = @{ EQBUDDY_SHELL = 'live:raids' }; Set = @{} }
    'shell-live-timeline' = @{ Title = 'EQBuddy — Live'
                           Env = @{ EQBUDDY_SHELL = 'live:timeline' }; Set = @{} }
    # ---- OE-6: the first-run Setup screen --------------------------------------------
    #
    # **The staging is the whole shot, and it is INVERTED from every row above it.** The
    # batch profile now carries `SetupDismissed = $true` (see Write-Settings) precisely
    # because it is otherwise the profile Setup opens for — so this row is the one place
    # that has to put the screen BACK. It does it through `EQBUDDY_SETUP=1`, a forced open,
    # rather than by seeding `SetupDismissed = $false` and relying on the predicate: the
    # picture is then evidence about the SCREEN rather than about whether the dumps
    # happened to be absent this run, and it keeps working on the day the fixture gains one.
    # (The predicate itself is asserted where an assertion belongs — `SetupReadoutTests` for
    # the rule, `ShellHostTests` for the auto-launch reaching a running app.)
    #
    # Title is 'EQBuddy — Character': Setup is a LAYER over the active room and not a
    # room, so the window's title is the room underneath — which is itself half of what this
    # picture proves. Trap 53 applies as it does to every row here: if a rename makes this
    # title stale the row fails rather than photographing something else — which is exactly
    # what DRA-66's rename did, and why this row changed in the same diff as the label.
    #
    # PREDICTION, written before the shot (trap 23):
    #   'setup-screen' — a native title bar reading "EQBuddy — Character" and the rail
    #     on the left with Character lit, both UNCHANGED and both visible: the screen
    #     covers the ROOM cell only. Where the four Home blocks would be, an opaque panel with a hairline
    #     border and rounded corners, inset by one card pad, holding:
    #       "Set EQBuddy up" in accent ink at window-title size, one wrapped paragraph under
    #       it, then the small-caps heading "What EQBuddy is waiting for" and THREE rows —
    #       Bags, Achievements, Factions — each with "Not run yet" in accent ink on the
    #       right, a dim line saying what it feeds, and a ⧉ copy button under it.
    #       **Three buttons. Not two, not zero** — the batch profile stages no dumps, and a
    #       screen that asked for output files without handing over the commands is the
    #       defect David reported on 2026-08-20 (trap 34), which nothing but a picture or a
    #       must-list can see.
    #     Then a "Got it" button and, under it, one dim line naming BOTH ways back (Home
    #     keeps asking; Settings → Behavior → Setup re-opens this). If that line is missing,
    #     the one close on this screen is a permanent one with nothing saying so.
    #     The column is capped at MinRoomWidth and pinned LEFT, the same cap Home's blocks
    #     take — if the paragraph runs the full width of a wide window, the cap has come off.
    'setup-screen'    = @{ Title = 'EQBuddy — Character'
                           Env = @{ EQBUDDY_SHELL = '1'; EQBUDDY_SETUP = '1' }; Set = @{} }
    # ---- TR-1: the one-time EQBuddy 1.x profile import question ------------------------
    #
    # The illustration lock: an illustration of our own UI is a capture with a recipe, and
    # this surface lands in the PR that lands it. Checked docs/screenshots/ and grepped docs/
    # for 'import-consent' first (trap 21): nothing.
    #
    # It is the ONLY shot in this file whose window is not the widget, a satellite or a
    # room — it is a startup MODAL, asked before AppSettings.Load and therefore before
    # anything else in the app exists (ProfileImportStartup says why that ordering is not
    # negotiable). So the capture waits for a window nothing else will have opened, and the
    # teardown is the batch's own Stop-Hard rather than a WM_CLOSE to a widget that was
    # never built.
    #
    # `V1Profile` is what makes the question reachable at all — see Write-V1Profile: it
    # moves this batch's settings.json into a FAKE v1 profile and empties the Evolved one,
    # because the import refuses a non-empty target and would otherwise stage the refusal
    # instead of the offer (trap 23). EQBUDDY_IMPORT_CONSENT is deliberately NOT set: with
    # it set there would be no dialog to photograph.
    #
    # PREDICTION, written before the shot (trap 23/51): a NATIVE title bar reading "EQBuddy
    # — Import from EQBuddy 1.x" (not a bare "EQBuddy" — trap 24 inside one process, and not
    # a frameless widget-style box, which is the least trustworthy frame for "may I copy
    # your profile"). Headline "You already have EQBuddy 1.x" in the accent ink, the lead
    # under it, then a TICKED box reading "Bring my EQBuddy 1.x settings and history over"
    # — ticked is door D2's stated assumption and the one thing in this picture a reader
    # should check first. Two dim lines under it: "copied, never moved … EQBuddy 1.x keeps
    # working" and the start-fresh sentence. Then "What would come over", a volume line
    # reading "2 files · <a few KB>", and exactly TWO manifest rows — quest-ledger.json and
    # settings.json — because that is what Write-V1Profile stages and nothing else. One
    # button, "Continue", left-aligned. **What must NOT be there: any widget, any shell
    # window, and any second EQBuddy in the taskbar** — the app has not got that far.
    #
    # SHOT 2026-09-07, 506x307. Every prediction above held, including the two manifest rows
    # and the ticked box.
    #
    # ONE THING THE FIRST TAKE SHOWED THAT NO PREDICTION HAD ASKED FOR, and it changed the
    # app rather than the note: the dialog came back in ParchmentBrass whatever -Theme said,
    # because it is drawn before any settings exist to read a theme OUT of (which is the
    # ordering this whole change is about), so App.OnStartup was applying AppSettings'
    # DEFAULT palette. It now reads the palette from the SOURCE v1 profile — the player's
    # own EQBuddy, which is the only honest answer available at that moment and the right one
    # on a screen whose job is to say "you already have EQBuddy 1.x". So -Theme reaches this
    # shot through the staged v1 settings.json, and the owner's ~3:45 PM CT teal+grey lock
    # applies to it like every other row. Re-shot under it; teal accent, dark grey ground,
    # nothing else moved.
    'import-consent'  = @{ Title = 'EQBuddy — Import from EQBuddy 1.x'
                           Env = @{}
                           Set = @{}
                           V1Profile = @{} }
    # E-3 S3 — HistoryWindow's this-session half, the two rooms it brings.
    #
    # PREDICTIONS, written before the shots (trap 23):
    #
    #   'shell-live-pace' — the same 'EQBuddy — Live' chrome and six-row rail as
    #     'shell-live', and an EIGHT-chip wrapped strip: Damage · Healing · Pet · Timeline ·
    #     PACE · ENCOUNTERS · Kills · Raids. **Pace must sit between Timeline and
    #     Encounters** — narrowest scope first — and it must NOT read "Timeline", which is
    #     the whole signed §3 refusal and the one thing this picture can disprove that a
    #     unit test cannot make obvious: two chips, two different words, on one strip, an
    #     inch apart.
    #     Pace lit, badged "peak N dps" from the fixture's own timeline.
    #     The body: a dim caption "DPS over time — peak N/s (h:mm PM–h:mm PM, per minute)"
    #     over a 120-unit panel-backed frame carrying ONE accent polyline. Nothing else —
    #     no lanes, no gutter, no names. That is the difference from 'shell-live-timeline'
    #     photographed rather than described, and the two pictures side by side are the
    #     argument for the rename.
    #     **What must NOT be there**: the "Not enough of this sitting has happened…" empty
    #     line. The caption, the frame and that line are one switch (trap 17), so a picture
    #     with both is a pair that has drifted apart.
    #   'shell-live-encounters' — the same frame with Encounters lit, badged "N pulls".
    #     The body is a list of COLLAPSED rows, oldest first, each "▸ <creature> — h:mm tt ·
    #     N dmg · N dps · Ns · took N" with a dim ⧉ beside it. No row is open on first
    #     paint, and the ⧉ is the thing worth photographing: it is the fourth caller of
    #     `FightExport.ToText`, and a missing affordance is invisible to a diff, a build and
    #     a test alike (trap 34).
    #     A vertical scrollbar is EXPECTED here and not on Pace — the room's scroller is
    #     Auto for both, and this is the tab with real overflow.
    #   'shell-progress-history' — 'EQBuddy — Progress' chrome, rail of six with Progress
    #     lit, and a FOUR-chip strip: Experience · Wealth · Faction · HISTORY. That fourth
    #     chip is the picture's point: it is the first tab in `ProgressSurface` that only
    #     one host draws, so a phone screenshot or a v1 `ProgressWindow` shot taken the same
    #     day must show THREE and four respectively — the two shots together are what says
    #     `DesktopShellOnly` is wired and not merely written.
    #     History lit, badged "3 sittings" from the three primed sessions.
    #     The body is a LIST BESIDE A DETAIL PANE — the first time Progress has needed the
    #     second axis (`RoomSinglePane`, Bevel §4's predict-before-shoot). Left: "3
    #     sessions" over three two-line rows, newest first, each "<Day> <Mon d>, <h:mm tt> —
    #     West Commonlands" over "0h NNm · N kills · N% xp · <coin>".
    #     **The zone and the duration are DERIVED, not invented** — this shot replays the
    #     one shared fixture log, so its zone is the fixture's (West Commonlands, never a
    #     zone of one's choosing) and its span is the fixture's own compressed hour. The
    #     first draft of this block guessed "Lower Guk" and "2h 14m" and the shot came back
    #     disagreeing with its own prediction on two literals that were never predictions at
    #     all. That is trap 23's tripwire firing on noise: a prediction you did not derive
    #     costs the next reader a real investigation, because the honest response to a
    #     mismatch is to suspect the fixture. Predict the SHAPE and only those literals the
    #     staging actually pins. The DATES are `ShiftDays` behind the run day and so are
    #     unpinnable by construction. Right, with nothing picked: the
    #     ladders block — "Character progress — every stored session" in small caps, a level
    #     caption "Level 22 → 24 (…, 3 dings)" over an accent staircase, an AA caption over
    #     a green one — and under it the dim studio-pointer paragraph naming
    #     "Session history…".
    #     **The ladders are the half that can be wrong and look right**: they need dings
    #     across MORE THAN ONE stored session, which is exactly what the three primes are
    #     for, and an unprimed profile would render a correct picture of an empty career.
    #     Primed under the FIXTURE'S OWN character for the reason 'progress-levelups'
    #     already records: `SessionSummary.Stored` compares (server, character) with SQL
    #     `=`, so rows under any other name are rows this surface can never match.
    'shell-live-pace' = @{ Title = 'EQBuddy — Live'
                           Env = @{ EQBUDDY_SHELL = 'live:pace' }; Set = @{} }
    'shell-live-encounters' = @{ Title = 'EQBuddy — Live'
                           Env = @{ EQBUDDY_SHELL = 'live:encounters' }; Set = @{} }
    #   'shell-progress-history-narrow' — THE ONE THAT CAN DISPROVE SOMETHING, and it is
    #     here for the reason 'shell-gear-narrow' is. `RoomSinglePane` is arithmetic
    #     `ShellLayoutPolicyTests` already covers; what no unit test can say is whether the
    #     ROOM applied it — "present in the build" and "in effect at runtime" are different
    #     claims and only the second is the feature (trap 42). At 580 wide the room is below
    #     `SplitRoomWidth`, so: rail collapsed to icons, the LIST filling the whole room, no
    #     detail pane, and NO "‹ All sittings" button — that appears only after a row is
    #     picked, and an affordance that opens nothing is a trap. If the detail pane is still
    #     beside the list here, the forward from `ProgressRoom.ApplyLayout` is not wired.
    'shell-progress-history' = @{ Title = 'EQBuddy — Progress'
                           Env = @{ EQBUDDY_SHELL = 'progress:history' }
                           Set = @{}
                           Prime = @(
                               @{ Character = 'Testchar'; Fraction = 0.35; ShiftDays = 3
                                  Lines = @('You have gained a level! Welcome to level 22!',
                                            'You have gained an ability point!  You now have 3 ability points.') }
                               @{ Character = 'Testchar'; Fraction = 0.65; ShiftDays = 2
                                  Lines = @('You have gained a level! Welcome to level 23!',
                                            'You have gained 3 ability point(s)!  You now have 6 ability point(s).') }
                               @{ Character = 'Testchar'; Fraction = 0.9;  ShiftDays = 1
                                  Lines = @('You have gained a level! Welcome to level 24!',
                                            'You have gained 3 ability point(s)!  You now have 9 ability point(s).') }
                           ) }
    'shell-progress-history-narrow' = @{ Title = 'EQBuddy — Progress'
                           Env = @{ EQBUDDY_SHELL = 'progress:history'
                                    EQBUDDY_SHELL_SIZE = '580x480' }
                           Set = @{}
                           Prime = @(
                               @{ Character = 'Testchar'; Fraction = 0.35; ShiftDays = 3
                                  Lines = @('You have gained a level! Welcome to level 22!') }
                               @{ Character = 'Testchar'; Fraction = 0.9;  ShiftDays = 1
                                  Lines = @('You have gained a level! Welcome to level 24!') }
                           ) }
    'shell-home'      = @{ Title = 'EQBuddy — Character'; Env = @{ EQBUDDY_SHELL = '1' }; Set = @{} }
    'shell-home-narrow' = @{ Title = 'EQBuddy — Character'
                           Env = @{ EQBUDDY_SHELL = '1'; EQBUDDY_SHELL_SIZE = '580x480' }
                           Set = @{} }
    'shell-home-ready' = @{ Title = 'EQBuddy — Character'; Env = @{ EQBUDDY_SHELL = '1' }; Set = @{}
                           Dump = @{ 'Testchar_test-Inventory.txt' = @(
                               "Location`tName`tID`tCount`tSlots"
                               "General1`tBone Chips`t0`t12`t0"
                               "General2`tFlawless Diamond`t0`t1`t0") } }
    # DRA-71 D3: the level editor OPEN. A shut editor photographs as a link, so without the
    # hook the slice's Character-room half is a picture of a word (trap 22). EQBUDDY_HOME_EDITOR
    # is the room's own review hook and is unset in every shipping run; `shellHomeLevelBox` in
    # the E2E is the assertion that it is wired to the build rather than merely spelled right.
    # The STATEMENT is seeded into the ledger so the undo row exists to be photographed — with
    # only a ding there is nothing to take back, and the row that proves a correction is
    # reversible would be absent from the one picture of the editor.
    #
    # DRA-356 (DRA-352 D4): the editor is now a DROPDOWN, so the hook opens its list and the
    # shot composites the popup's own HWND (Popups = $true, trap 79). PREDICTION: the line
    # "Level 28 — set by you", under it the class line, then the pair — a level dropdown whose
    # face reads "Level 28" beside the class pill — and the open list headed by "Let EQBuddy
    # work it out" then "Level 1", "Level 2"… scrolled so the SELECTED "Level 28" row is in view.
    'shell-home-level' = @{ Title = 'EQBuddy — Character'
                           Env = @{ EQBUDDY_SHELL = '1'; EQBUDDY_HOME_EDITOR = 'level' }
                           Ledger = @{ StatedLevel = 28; StatedLevelAt = '2026-09-12T20:00:00' }
                           Popups = $true; Set = @{} }
    # DRA-356: the class PILL open. PREDICTION: the pill's popup — sixteen class rows, with
    # the fixture's inferred Warrior ticked (no statement stands, so there is no "Let EQBuddy
    # work it out" action above the rows) — hanging under a face reading "Warrior".
    'shell-home-class' = @{ Title = 'EQBuddy — Character'
                           Env = @{ EQBUDDY_SHELL = '1'; EQBUDDY_HOME_EDITOR = 'class' }
                           Popups = $true; Set = @{} }
    # ---- DRA-70: the Helper room. Predictions are above, with the shell-home block. -----
    'shell-helper'    = @{ Title = 'EQBuddy — Helper'
                           Env = @{ EQBUDDY_SHELL = 'helper' }; Set = @{} }
    'shell-helper-narrow' = @{ Title = 'EQBuddy — Helper'
                           Env = @{ EQBUDDY_SHELL = 'helper'; EQBUDDY_SHELL_SIZE = '580x480' }
                           Set = @{} }
    # DRA-71 D2: the goal picker OPEN. A dropdown that is shut photographs as a button, so
    # without this hook the slice's whole player-visible change is a picture of a rectangle
    # reading "Any goal" (trap 22). EQBUDDY_HELPER_PICKER is the room's own review hook and is
    # unset in every shipping run; `helperPickerOpen` in the E2E is the assertion that it is
    # wired to the control rather than merely spelled correctly.
    'shell-helper-picker' = @{ Title = 'EQBuddy — Helper'
                           Env = @{ EQBUDDY_SHELL = 'helper'; EQBUDDY_HELPER_PICKER = 'goals' }
                           Popups = $true; Set = @{} }
    # The same open picker with two already ticked, in SOLARIZED — the only light palette, and
    # the one a popup drawn from theme brushes is most likely to get wrong. A dropdown that
    # inherits a dark panel's ink onto a light ground is unreadable and passes every assertion
    # in this repo (trap 31: a capture surface pins its own theme).
    # The theme rides `Set`, which is the only per-shot override Write-Settings honours — the
    # -Theme PARAMETER is batch-wide, and a shot that needed the whole batch re-run in another
    # palette to be reviewable is a shot nobody re-runs.
    # DRA-71 D5: the UNLOCK sub-picker, OPEN. The slice's whole player-visible control, and
    # the same trap-22 argument the goals picker's shot makes — a dropdown that is shut
    # photographs as a button, so without the hook this is a picture of a rectangle reading
    # "Any unlock". Popups = $true composites the popup's own HWND (trap 79).
    #
    # The achievements dump is staged through the REAL seam — beside the log, in the game's
    # own filename shape — because the picker's rows ARE that dump: without it the block is
    # its honest empty state and the ⧉ that fills it, which is a different picture of a
    # different thing.
    #
    # PREDICTION, written before the shot: the GOALS face names both rather than counting —
    # "Unlock Classes · Unlock Races" is 29 characters against the Helper's 34-char budget,
    # and the order is the enum's, not the click order. Under it one block headed "Races and
    # classes you are unlocking", its note, and a face reading "Human (Freeport)" — one pick
    # is always named, never counted.
    # The open popup holds THREE rows in closest-to-done order, each with its own count:
    # Human (Freeport) — 0 of 2 done, Barbarian — 0 of 1 done, Warrior — 0 of 1 done (ties
    # break alphabetically, so Barbarian precedes Human precedes Warrior). The FACTION
    # sub-picker is absent: Work on Faction is not among the picked goals.
    #
    # SHOT 2026-09-13: as predicted — the goals face names both, the block and its note are
    # there, the face reads the one pick, and the popup holds Barbarian · Human (Freeport) ·
    # Warrior in that order with Human ticked. The ANSWERS under it were not predicted and
    # are the better half of the picture: Warrior survives the race pick (its section is
    # untouched) and the Human (Freeport) unlock is headed **West Commonlands** rather than
    # by its own name, because the fixture's kills move Coalition of Tradesfolk and the
    # cross-domain join gave that unlock a place to go. Barbarian is absent, which is the
    # pick firing. The popup overlaps the source note behind it, which is a dropdown doing
    # what a dropdown does.
    #
    # AND THE REGRESSION PICTURES: 'shell-helper', 'shell-helper-narrow' and
    # 'shell-helper-picker' all change in this slice, because none of them picks a goal and
    # "nothing picked" weighs every goal — so the new block is drawn in its honest no-dump
    # state, with the ⧉ that fills it. That is the fifth copy button
    # `TheHelperHandsOverTheCommandsItsOwnEmptyStatesAskFor` now asserts. The other
    # 'shell-helper*' shots pick goals that are not unlock goals, so the block is absent and
    # their pictures are unchanged.
    'shell-helper-unlocks' = @{ Title = 'EQBuddy — Helper'
                           Env = @{ EQBUDDY_SHELL = 'helper'; EQBUDDY_HELPER_PICKER = 'unlocks' }
                           Popups = $true
                           Dump = @{
                               'Testchar_test-Achievements.txt' = @(
                                   'Untapped Potential: Races'
                                   "I`tRace Unlock - Human (Freeport)"
                                   "I`t`tGet maximum faction with Coalition of Tradesfolk."
                                   "I`t`tGet maximum faction with Knights of Truth."
                                   "I`tRace Unlock - Barbarian"
                                   "I`t`tGet maximum faction with Rallosian Army."
                                   'Untapped Potential: Classes'
                                   "I`tClass Unlock - Warrior"
                                   "I`t`tObtain Azure Ruby Ring."
                               )
                           }
                           Set = @{
                               HelperGoals = @{ 'testchar_test' = @('UnlockRaces', 'UnlockClasses') }
                               UnlockPicks = @{ 'testchar_test' = @('Human (Freeport)') }
                           } }
    # ---- DRA-71 D8: the professions block. Predictions are above. ---------------------
    # The skill-up arrives through the LOG rather than through a seeded ledger, so the whole
    # chain in the picture is the real one: parser, session fold, ledger, standing, row. A
    # seeded store would photograph a room nobody had used, and it would look exactly like a
    # room whose writer was never wired (trap 20 is the bug; trap 23 is why the staging has to
    # go through the seam).
    'shell-helper-materials' = @{ Title = 'EQBuddy — Helper'
                           Env = @{ EQBUDDY_SHELL = 'helper' }
                           Append = @('You have become better at Blacksmithing! (122)')
                           Set = @{
                               HelperGoals = @{ 'testchar_test' = @('FarmMaterials') }
                               HelperProfessions = @{ 'testchar_test' = @('Baking', 'Blacksmithing') }
                           } }
    'shell-helper-materials-light' = @{ Title = 'EQBuddy — Helper'
                           Env = @{ EQBUDDY_SHELL = 'helper' }
                           Append = @('You have become better at Blacksmithing! (122)')
                           Set = @{
                               Theme = 'Solarized'
                               HelperGoals = @{ 'testchar_test' = @('FarmMaterials') }
                               HelperProfessions = @{ 'testchar_test' = @('Baking', 'Blacksmithing') }
                           } }
    # No HelperProfessions key at all: absent means all eight, which is the state a player who
    # has never touched the control is in and the only one that shows what the block costs.
    'shell-helper-professions' = @{ Title = 'EQBuddy — Helper'
                           Env = @{ EQBUDDY_SHELL = 'helper'; EQBUDDY_HELPER_PICKER = 'professions' }
                           Popups = $true
                           Append = @('You have become better at Blacksmithing! (122)')
                           Set = @{
                               HelperGoals = @{ 'testchar_test' = @('FarmMaterials') }
                           } }
    'shell-helper-picker-light' = @{ Title = 'EQBuddy — Helper'
                           Env = @{ EQBUDDY_SHELL = 'helper'; EQBUDDY_HELPER_PICKER = 'goals' }
                           Popups = $true
                           Set = @{
                               Theme = 'Solarized'
                               HelperGoals = @{ 'testchar_test' = @('LevelUp', 'WorkOnFaction') }
                           } }
    # The picked state, staged through the real seams: a faction dump beside the log (the
    # finder's own filename shape, class code and all) and kills in the log that MOVE that
    # faction, so the movers come out of the real pool rather than out of a fixture. The
    # goal chips are seeded under the LEDGER's character key — `testchar_test`, lowercased,
    # which is what the room writes under; a different key here would photograph a room
    # nobody had used and it would look exactly like a room that lost its writer.
    'shell-helper-picked' = @{ Title = 'EQBuddy — Helper'
                           Env = @{ EQBUDDY_SHELL = 'helper' }
                           Dump = @{
                               'Testchar_test-WAR-Factions.txt' = @(
                                   "ID`tName`tStandingValue`tPointsToMax"
                                   "229`tCoalition of Tradefolk`t1000`t1000"
                                   "304`tKnights of Truth`t1600`t400"
                               )
                           }
                           Append = @(
                               'You have slain an orc centurion!'
                               'Your faction standing with Coalition of Tradefolk has been adjusted by 5.'
                               'You have slain an orc centurion!'
                               'Your faction standing with Coalition of Tradefolk has been adjusted by 5.'
                               'You have slain an orc centurion!'
                               'Your faction standing with Coalition of Tradefolk has been adjusted by 5.'
                           )
                           Set = @{
                               HelperGoals = @{ 'testchar_test' = @('LevelUp', 'WorkOnFaction') }
                               HelperFactions = @{ 'testchar_test' = @('Coalition of Tradefolk') }
                           } }
    # DRA-71 D3: the discount, which needs a real archived session to discount. `Prime` runs
    # the app once over the fixture and closes it GRACEFULLY so the sitting is finalized into
    # history.db — one real session with the fixture's own numbers, which is what
    # `ZoneHistory.Fold` reads. The LEVEL arrives through the LOG rather than through a seeded
    # ledger, so the whole chain in the picture is the real one: parser, stamp, store, resolve,
    # rank. The fixture's only /consider lines are (Lvl: 5) and (Lvl: 11), both in West
    # Commonlands — so the band in the sentence is a fact about this fixture and not a number
    # staged to make the sentence appear (trap 23: a shot whose numbers you did not predict has
    # not been reviewed).
    'shell-helper-outgrown' = @{ Title = 'EQBuddy — Helper'
                           Env = @{ EQBUDDY_SHELL = 'helper' }
                           Prime = @( @{} )
                           Append = @('You have gained a level! Welcome to level 30!')
                           Set = @{
                               HelperGoals = @{ 'testchar_test' = @('LevelUp') }
                           } }
    # DRA-71 D4: the throughput lines, which need TWO measured zones for the comparison
    # clause to exist at all — a baseline folded from one zone IS that zone, and the sentence
    # refuses to compare a place with itself (`ThroughputBaseline.Known`). So two prime runs
    # under the FIXTURE'S OWN character (`SessionSummary.Stored` matches (server, character)
    # with SQL `=`; a row under any other name is one this room can never fold), at different
    # `Fraction`/`ShiftDays` so the adopter sees two distinct sessions rather than one row
    # updated twice — the lesson 'shell-progress-history' records above.
    #
    # The SECOND run ends in a different zone and kills there, so the pool has creatures in
    # it and the session's PrimaryZone is it: `CurrentZone` is the LAST zone entered, and
    # kills are keyed on where they happened. Kithicor Forest is not in the fixture, which is
    # the point — it is unambiguously this staging's zone and not a slice of the shared one.
    # The consider line gives it its own band so its row is not silently the outgrown one too.
    #
    # NOT predicted, by construction: every rate, every dps, the combat hours and the fight
    # lengths. They are the fixture's own arithmetic over a compressed hour, and the block
    # above records what guessing them costs — predict the SHAPE and the literals the staging
    # actually pins (the zone names, the level, the absence of a D-badge).
    'shell-helper-throughput' = @{ Title = 'EQBuddy — Helper'
                           Env = @{ EQBUDDY_SHELL = 'helper' }
                           Prime = @(
                               @{ Character = 'Testchar'; Fraction = 0.55; ShiftDays = 3 }
                               @{ Character = 'Testchar'; Fraction = 1.0;  ShiftDays = 1
                                  Lines = @(
                                      'You have entered Kithicor Forest.',
                                      'A decaying skeleton judges you amiably -- looks kind of risky, but you might win. (Lvl: 27)',
                                      'You crush a decaying skeleton for 31 points of damage.',
                                      'You crush a decaying skeleton for 12 points of damage.',
                                      'You have slain a decaying skeleton!',
                                      'A decaying skeleton judges you amiably -- looks kind of risky, but you might win. (Lvl: 27)',
                                      'You crush a decaying skeleton for 28 points of damage.',
                                      'You crush a decaying skeleton for 9 points of damage.',
                                      'You have slain a decaying skeleton!',
                                      'A decaying skeleton judges you amiably -- looks kind of risky, but you might win. (Lvl: 27)',
                                      'You crush a decaying skeleton for 24 points of damage.',
                                      'You have slain a decaying skeleton!') }
                           )
                           Append = @('You have gained a level! Welcome to level 30!')
                           Set = @{
                               HelperGoals = @{ 'testchar_test' = @('LevelUp') }
                           } }
    'shell-helper-throughput-light' = @{ Title = 'EQBuddy — Helper'
                           Env = @{ EQBUDDY_SHELL = 'helper' }
                           Prime = @(
                               @{ Character = 'Testchar'; Fraction = 0.55; ShiftDays = 3 }
                               @{ Character = 'Testchar'; Fraction = 1.0;  ShiftDays = 1
                                  Lines = @(
                                      'You have entered Kithicor Forest.',
                                      'A decaying skeleton judges you amiably -- looks kind of risky, but you might win. (Lvl: 27)',
                                      'You crush a decaying skeleton for 31 points of damage.',
                                      'You crush a decaying skeleton for 12 points of damage.',
                                      'You have slain a decaying skeleton!',
                                      'A decaying skeleton judges you amiably -- looks kind of risky, but you might win. (Lvl: 27)',
                                      'You crush a decaying skeleton for 28 points of damage.',
                                      'You crush a decaying skeleton for 9 points of damage.',
                                      'You have slain a decaying skeleton!',
                                      'A decaying skeleton judges you amiably -- looks kind of risky, but you might win. (Lvl: 27)',
                                      'You crush a decaying skeleton for 24 points of damage.',
                                      'You have slain a decaying skeleton!') }
                           )
                           Append = @('You have gained a level! Welcome to level 30!')
                           Set = @{
                               Theme = 'Solarized'
                               HelperGoals = @{ 'testchar_test' = @('LevelUp') }
                           } }
    # ---- DRA-71 D6: Farm Gear asks the intent first --------------------------------------
    #
    # The three staged states are the three claims the slice makes: the intent strip with its
    # answers, the worn picker OPEN, and the OTHER intent producing a different top zone from
    # the SAME profile.
    #
    # The anchors are staged through the real seam — an inventory dump beside the log, in the
    # game's own tab-separated shape — and both item names are REAL rows in the shipped
    # catalog with no class lock on them ("Cloth Cap", AC 2, HEAD; "Cloth Choker", AC 1, NECK).
    # A made-up item would resolve to no stats, drop out of `GearUpgrades.WornFrom`, and the
    # picture would be the honest empty state of something else (trap 23).
    #
    # PREDICTION, computed against the shipped catalog before the run and confirmed by the E2E
    # rows that assert the same numbers: the fixture infers WARRIOR, so the class lock is WAR.
    # 'shell-helper-gear' — one block headed "Farm Gear": its note, a three-segment strip with
    #   "Upgrade what I wear" selected, a worn face reading "Cloth Cap" (one pick is always
    #   named), the "Include quest rewards" pill UNSELECTED, and the catalog caveat under it.
    #   The answers are THREE zones in this order — Temple of Veeshan (3 upgrades), Clan
    #   Runnyeye (2), Kael Drakkel (1) — each naming its items with "+N AC/HP/…" and the
    #   estimate label, the room cap saying 2 more answers matched, and the sweep's own cap
    #   saying 103 more upgrades are not listed with a Gear door under it.
    # 'shell-helper-gear-picker' — the same state with the WORN picker open over it. Two check
    #   rows in slot order — "Cloth Cap — head" ticked, "Cloth Choker — neck" not — because
    #   the popup offers every worn item and the offer is never narrowed by its own filter.
    #   Popups = $true composites the popup's own HWND (trap 79); without it this shot is
    #   byte-identical to the one above.
    # 'shell-helper-gear-replace' — SOLARIZED, and the same stored pick. No picker at all (that
    #   is the intent difference made visible), and the top zone changes to Western Wastes,
    #   which feeds eight of the NECK upgrades — so the picture shows the two intents being
    #   different questions rather than two labels on one answer. 225 held back.
    #
    # SHOT 2026-09-13: all three as predicted — the strip, the selected segment, the face, the
    # unselected pill, the caveat, the zone order and the item sentences with their estimate
    # labels; the picker composites its two rows in slot order with Cloth Cap ticked, and the
    # replace shot's top zone is Western Wastes with no picker above it.
    #
    # THREE THINGS THE PREDICTIONS DID NOT COVER, and the third is the one worth acting on:
    #   (a) The per-row cap is visible only in the REPLACE shot — "5 more reasons not shown."
    #       under Western Wastes, which is 8 upgrades minus the 3 named. In the other two no
    #       zone had more than three, so trap 50's sentence had nothing to say. That is the cap
    #       behaving, and it took the third staging to photograph it at all.
    #   (b) The unknown-level line is drawn above the answers in all three, with its Character
    #       door — the shoot profile has no ding and no statement. Correct, and a reminder that
    #       Farm Gear is EXEMPT from level: the line says the ranking is unaffected, and for
    #       this goal that is literally true.
    #   (c) **THE BLOCK IS TALL, AND THE TWO CAP SENTENCES FALL BELOW THE FOLD** at this
    #       window size. The note, the strip, the picker, the pill and the four-line catalog
    #       caveat come before the first answer, so "2 more answers matched" and "103 more
    #       upgrades are not listed" are off-screen in every one of the three. They are drawn —
    #       `helperGearWithheld` asserts the number from the same Build — and a player scrolls
    #       to them. It is a density question rather than a defect, and it is filed in
    #       `BEVEL.md` against these shots rather than restyled here.
    'shell-helper-gear' = @{ Title = 'EQBuddy — Helper'
                           Env = @{ EQBUDDY_SHELL = 'helper' }
                           Dump = @{ 'Testchar_test-Inventory.txt' = @(
                               "Location`tName`tID`tCount`tSlots"
                               "Head`tCloth Cap`t0`t1`t0"
                               "Neck`tCloth Choker`t0`t1`t0") }
                           Set = @{
                               HelperGoals = @{ 'testchar_test' = @('FarmGear') }
                               HelperWornPicks = @{ 'testchar_test' = @('Cloth Cap') }
                           } }
    'shell-helper-gear-picker' = @{ Title = 'EQBuddy — Helper'
                           Env = @{ EQBUDDY_SHELL = 'helper'; EQBUDDY_HELPER_PICKER = 'worn' }
                           Popups = $true
                           Dump = @{ 'Testchar_test-Inventory.txt' = @(
                               "Location`tName`tID`tCount`tSlots"
                               "Head`tCloth Cap`t0`t1`t0"
                               "Neck`tCloth Choker`t0`t1`t0") }
                           Set = @{
                               HelperGoals = @{ 'testchar_test' = @('FarmGear') }
                               HelperWornPicks = @{ 'testchar_test' = @('Cloth Cap') }
                           } }
    'shell-helper-gear-replace' = @{ Title = 'EQBuddy — Helper'
                           Env = @{ EQBUDDY_SHELL = 'helper' }
                           Dump = @{ 'Testchar_test-Inventory.txt' = @(
                               "Location`tName`tID`tCount`tSlots"
                               "Head`tCloth Cap`t0`t1`t0"
                               "Neck`tCloth Choker`t0`t1`t0") }
                           Set = @{
                               Theme = 'Solarized'
                               HelperGoals = @{ 'testchar_test' = @('FarmGear') }
                               HelperWornPicks = @{ 'testchar_test' = @('Cloth Cap') }
                               HelperGearIntent = @{ 'testchar_test' = 'ReplaceSlot' }
                           } }
    # ---- DRA-216 D4: the goal that outlived its offer --------------------------------------
    #
    #   'shell-helper-tracked' — 'shell-helper-gear' with TWO tracked goals seeded into the
    #     profile, and the pairing is what makes it evidence: put it beside 'shell-helper-gear'
    #     and the only difference is the block this slice adds.
    #
    #   THE STAGED GOALS ARE DELIBERATELY NOT IN TODAY'S ANSWERS. A Blade of Carnage and a
    #   Wurmslayer are not upgrades over a Cloth Cap in HEAD or a Cloth Choker in NECK, so the
    #   sweep below offers neither — which is exactly the state the slice exists for. A shot
    #   staged so that the block and the answers named the same item would photograph the easy
    #   case and say nothing about the hard one (trap 23: a wrong-shape staging photographs a
    #   real state of something else).
    #
    #   PREDICTED (trap 23), before the take:
    #     * A block headed "What you are going after", ABOVE "Worth doing next" and below the
    #       Farm Gear block — the room's own order, because a goal outlives the list under it.
    #     * Its note, saying the two things it does NOT claim: nothing ticks itself off, and
    #       EQBuddy has no numbers for what a "+N" adds to either side.
    #     * TWO rows, NEWEST FIRST — Wurmslayer (17 Sep) above Blade of Carnage (15 Sep) —
    #       each naming what it replaces and its slot, each with "Tracked ✓" and a Gear door.
    #     * Every item line under the answers gains a "Track" of its own, and NONE of them
    #       reads "Tracked ✓", because neither staged goal is in today's list.
    #
    #   THE HEIGHT IS PART OF THE STAGING, for 'shell-helper-gear-who''s own reason one block
    #   along: this slice adds a heading, a four-line note and two rows ABOVE the answers, so at
    #   the default 946x633 the Track controls this shot is half about would be below the fold.
    #   The density question stays with Bevel and is not restyled from here.
    'shell-helper-tracked' = @{ Title = 'EQBuddy — Helper'
                           Env = @{ EQBUDDY_SHELL = 'helper'; EQBUDDY_SHELL_SIZE = '946x880' }
                           Dump = @{ 'Testchar_test-Inventory.txt' = @(
                               "Location`tName`tID`tCount`tSlots"
                               "Head`tCloth Cap`t0`t1`t0"
                               "Neck`tCloth Choker`t0`t1`t0") }
                           Set = @{
                               HelperGoals = @{ 'testchar_test' = @('FarmGear') }
                               HelperWornPicks = @{ 'testchar_test' = @('Cloth Cap') }
                               TrackedUpgrades = @{ 'testchar_test' = @(
                                   @{ Item = 'Blade of Carnage'; Slot = 'PRIMARY'
                                      Over = 'Rusty Short Sword +3'
                                      TrackedAt = '2026-09-15T20:14:00' }
                                   @{ Item = 'Wurmslayer'; Slot = 'SECONDARY'
                                      Over = 'Shiny Brass Shield +6'
                                      TrackedAt = '2026-09-17T21:02:00' }) }
                           } }
    # ---- DRA-84 D2: the band gate visibly refusing ----------------------------------------
    #
    #   'shell-helper-gear-band' — 'shell-helper-gear' with ONE thing added: a stated level in
    #     the ledger. That is the picture the Founder's acceptance 3 asks for, and the pairing
    #     is what makes it evidence: the three shots above leave the level UNKNOWN, so their
    #     gate stands down and they are the SAME room with the gate off. Put the two side by
    #     side and the difference is the whole slice.
    #
    #   PREDICTED (trap 23) — computed from `ZoneLevelBands.json` before the take, and the same
    #   prediction the E2E row `TheBandGateRefusesTheZonesOutsideYourLevelAndSaysSo` makes:
    #     * The level readout says 28, source "you told EQBuddy".
    #     * THREE answers, and the top one CHANGES from Temple of Veeshan to Clan Runnyeye —
    #       Clan Runnyeye (2 upgrades), Kael Drakkel, Tower of Frozen Shadow.
    #     * Temple of Veeshan `60+` and Veeshan's Peak `60+` are GONE: bottom 60 is 32 over 28,
    #       which is the BOTTOM arm. Kael Drakkel `30-60+` survives (bottom 30 is 2 over, and an
    #       open top has no maximum to be under); Tower of Frozen Shadow `26-51` contains 28;
    #       Clan Runnyeye has no band at all and an unanswered question gates nothing.
    #     * A caption naming both numbers and the source: "2 zones EQBuddy has upgrades for are
    #       not listed at your level 28: Temple of Veeshan (60 and above), Veeshan's Peak (60 and
    #       above). Those are eqlwiki's own creature levels…" with a Gear door under it.
    #
    #   THE HEIGHT IS PART OF THE STAGING, and it is here for a reason worth reading. The first
    #   take used the default 946x633 and was a correct, well-composed photograph of a room with
    #   the feature OFF-SCREEN: the source note, the level note and the vendor caveat come before
    #   the first answer, so a caption under three answers falls below the fold — the same
    #   density finding already filed in `BEVEL.md` against the three shots above. A shot of a
    #   refusal that does not show the refusal proves nothing (trap 22's shape: a surface with no
    #   reviewable state). `EQBUDDY_SHELL_SIZE` opens the window tall enough to contain it.
    #   **That is a staging choice and NOT a claim the caption fits a default window** — it does
    #   not, and the density question stays with Bevel rather than being restyled from here.
    #
    #   AND THE REGRESSION PICTURES: none. Every other 'shell-helper*' shot leaves the level
    #     unknown or picks a goal that is not Farm Gear, so the gate cannot fire in any of them —
    #     which is exactly why this one has to seed a level to say anything at all.
    'shell-helper-gear-band' = @{ Title = 'EQBuddy — Helper'
                           Env = @{ EQBUDDY_SHELL = 'helper'; EQBUDDY_SHELL_SIZE = '946x880' }
                           Dump = @{ 'Testchar_test-Inventory.txt' = @(
                               "Location`tName`tID`tCount`tSlots"
                               "Head`tCloth Cap`t0`t1`t0"
                               "Neck`tCloth Choker`t0`t1`t0") }
                           Ledger = @{ StatedLevel = 28; StatedLevelAt = '2026-09-12T20:00:00' }
                           Set = @{
                               HelperGoals = @{ 'testchar_test' = @('FarmGear') }
                               HelperWornPicks = @{ 'testchar_test' = @('Cloth Cap') }
                           } }
    # ---- DRA-84 D4: every drop row saying WHO, and the ones that could not -----------------
    #
    #   'shell-helper-gear-who' — the Founder's acceptance item 2 in a picture, and item 3's
    #     second mechanism beside it. A DIFFERENT anchor from the four shots above, chosen
    #     because it is the one in the shipped catalog that makes both halves visible at once:
    #     a warrior in AC-2 `Cloth Gloves` on the REPLACE intent.
    #
    #   PREDICTED (trap 23) — computed against the shipped `ItemCatalog.json.gz` before the take,
    #   and the same prediction the E2E row
    #   `AnUpgradeNothingCanNameADropperForIsWithheldAndTheRoomSaysSo` makes:
    #     * THREE answers — Temple of Veeshan (3 upgrades), Kael Drakkel (2), Dragon Necropolis
    #       (1) — and "3 more answers matched" under them.
    #     * SIX item lines, and every one of them names a creature, which is the half that read
    #       as empty on the build the Founder failed: Vulak`Aerr, Lendiniara the Keeper and Lord
    #       Vyemm under Temple of Veeshan; King Tormax and Yetarr under Kael Drakkel.
    #     * THE PLURAL CLAUSE is the Dragon Necropolis line and it is the reason this anchor was
    #       picked: *"Flayed Paebala Gloves beats the Cloth Gloves in your hands — +15 DEX. a
    #       Chetari master, a Chetari dominator and Dominator Yisaki drop it."* Three names, one
    #       verb, one sentence. The four shots above happen to name one creature apiece.
    #     * "5 more drop offers are not listed: their item pages name nothing that drops them
    #       in those zones…", with a Gear door under it. **All five are one record** — `Slime Blood of
    #       Cazic-Thule`, whose DropZones the promoter parsed out of a bulleted wiki line as
    #       `Plane of Fear<br>`, `:* Fright`, `:* Dread`, `:* Terror` and `:* Cazic Thule (God)
    #       (needs confirmation)`. So this picture is also the evidence for the promoter defect
    #       filed in `FABLE.md`: before D4 those five strings were five recommended CAMPS.
    #     * "89 more upgrades matched and are not listed" — the sweep's own cap, a DIFFERENT
    #       number with a different cause, which is why the two sentences are separate.
    #     * The unknown-level line above the answers with its Character door: no ding and no
    #       statement in this profile, so the band gate stands down and nothing here is about it.
    #
    #   THE HEIGHT IS PART OF THE STAGING, for the reason 'shell-helper-gear-band' records: the
    #   two withheld captions come AFTER three answers, so at the default 946x633 this would be a
    #   well-composed photograph of the feature off-screen. The density question stays with
    #   Bevel and is not restyled from here.
    #
    #   AND THE REGRESSION PICTURES: all four 'shell-helper-gear*' shots above change in this
    #     slice — every one of their item lines gains a creature clause it did not have. That is
    #     the slice working, and they are re-taken in the same change.
    #
    #   **946x880 → 946x1080 in DRA-219**, and the re-take is what found it. That slice adds two
    #   captions to this same block (*"82 better base items are not listed at all"* and *"21
    #   better base items come only from quests"* — this fixture has the toggle OFF), which
    #   pushed the who caption this shot exists FOR below the fold. The picture stayed
    #   well-composed and stopped being of the feature, which is the paragraph above happening a
    #   second time rather than a new lesson.
    'shell-helper-gear-who' = @{ Title = 'EQBuddy — Helper'
                           Env = @{ EQBUDDY_SHELL = 'helper'; EQBUDDY_SHELL_SIZE = '946x1080' }
                           Dump = @{ 'Testchar_test-Inventory.txt' = @(
                               "Location`tName`tID`tCount`tSlots"
                               "Hands`tCloth Gloves`t0`t1`t0") }
                           Set = @{
                               HelperGoals = @{ 'testchar_test' = @('FarmGear') }
                               HelperGearIntent = @{ 'testchar_test' = 'ReplaceSlot' }
                           } }
    # ---- DRA-219: the QUEST acquisition path, and the two the sweep never passed on -------
    #
    #   'shell-helper-gear-quest' — the same shape as 'shell-helper-gear-who' with the
    #     include-quests toggle ON, on a DIFFERENT anchor: a warrior in an AC-4
    #     `Cape of Underfoot`.
    #
    #   WHY NOT THE GLOVES. The first draft reused this file's `Cloth Gloves` and was predicted
    #   from a sweep with NO class. In the app, which knows the character is a warrior, the
    #   class-lock filter removes every quest-sourced glove before the per-anchor cap is
    #   reached — so the picture would have been a well-composed photograph of three zone rows,
    #   i.e. of the feature being absent. The fixture moved, not the number (trap 23, and the
    #   same lesson `mobile-helper-gear` records one surface over).
    #
    #   PREDICTED (trap 23) — computed against the shipped `ItemCatalog.json.gz` AND
    #   `QuestCatalog.json` before the take, with `MyClasses = ["WAR"]`, and the same prediction
    #   the E2E row `QuestSourcedUpgradesAnswerTheSixQuestionsAndTheirRefusalsAreCountedApart`
    #   makes:
    #     * THREE answers: Temple of Veeshan (3 cloaks), then two QUESTS — `Aid the Dar Brood`
    #       and `Deck of Spontaneous Generation Quest`.
    #     * THE SENTENCE THIS SHOT EXISTS FOR, first on each quest row: *"eqlwiki has Aid the Dar
    #       Brood starting with Harla Dar in Western Wastes from level 60. It takes 1 turn-in
    #       item — Frakadar's Talisman."* Before this slice that row was the quest's NAME and an
    #       item line, and nothing else.
    #     * THE SECOND QUEST ROW CARRIES NO COMPONENT CLAUSE — *"eqlwiki has Deck of Spontaneous
    #       Generation Quest starting with Ferjeneror in Plane of Mischief from level 46."* — and
    #       that is the trap-73 half of the feature ON SCREEN: its page lists no turn-in items, so
    #       nothing is drawn rather than a zero. Predicting the blank is the point.
    #     * A MAP BUTTON on each quest row, beside Quests and Gear, pointing at the START ZONE
    #       (Western Wastes; Plane of Mischief) — the S11.2 door a hand-in could never offer
    #       until the quest catalog was joined.
    #     * FOUR captions under the answers, and the point of the shot is that they are four
    #       different numbers with four different causes: *"2 more answers matched your goals"*
    #       (the room's own list cap), *"8 more upgrades matched"* (the sweep's per-anchor cap),
    #       *"5 more quest rewards are not listed"* (the new rule — the shipped quest list does
    #       not hold the quests those item pages name), and *"6 better base items are not listed
    #       at all"* (no page names a zone OR a quest for them). The last two have doors of their
    #       own — Quests and Gear — because the lists they point at are different lists.
    #     * NO who-rule caption and NO band or era sentence: every page this anchor reaches names
    #       a creature, and the level is unknown so both gates stand down.
    #     * NO "5 better base items come only from quests" line, because the toggle is ON here.
    #       That caption belongs to the DEFAULT screen and the E2E row
    #       `WithQuestsOffTheRoomCountsTheUpgradesTheToggleIsHiding` is where it is pinned.
    #
    #   THE HEIGHT IS PART OF THE STAGING, for the reason 'shell-helper-gear-band' records: the
    #   captions come AFTER three answers, two of which now carry a six-question line as well as
    #   their item lines.
    #
    #   AND THE REGRESSION PICTURES: every 'shell-helper-gear*' shot above gains the quest-only
    #     caption in this slice, because all of them have the toggle off. They are re-taken in
    #     the same change.
    'shell-helper-gear-quest' = @{ Title = 'EQBuddy — Helper'
                           Env = @{ EQBUDDY_SHELL = 'helper'; EQBUDDY_SHELL_SIZE = '946x1020' }
                           Dump = @{ 'Testchar_test-Inventory.txt' = @(
                               "Location`tName`tID`tCount`tSlots"
                               "Back`tCape of Underfoot`t0`t1`t0") }
                           Set = @{
                               HelperGoals = @{ 'testchar_test' = @('FarmGear') }
                               HelperGearIntent = @{ 'testchar_test' = 'ReplaceSlot' }
                               HelperGearQuests = @{ 'testchar_test' = $true }
                           } }
    # ---- DRA-149 D5: the FOUNDER'S OWN DUMP, and the two halves of FAIL 3 ------------------
    #
    #   'shell-helper-founder' — the picture of the whole card. HIS dump, copied verbatim from
    #     `tests/fixtures/inventory/dranak.txt` (the `DumpFrom` key exists for this), at HIS
    #     level 29, on the intent he failed. Every other Helper shot in this file stages a
    #     two-item fixture whose point is the shape; this one stages the thing that broke.
    #
    #   PREDICTED (trap 23) — measured against the shipped catalog before the take, and the
    #   same numbers `FounderResmokeTests` and the E2E row
    #   `TheFoundersOwnDumpReachesTheHelperWithCandidatesAndRefusals` pin:
    #     * The worn face reads "Any worn item" — nothing picked, so the sweep runs over all
    #       TWENTY-ONE of his readable rows. (The tests say 20 anchors because they exclude
    #       AMMO; the room counts what it drew.)
    #     * NO "EQBuddy has never read about:" caption. That caption is D2's and it ships — it
    #       is what would have told him his bow had vanished. On HIS dump it is correctly
    #       absent, because after the alias nothing is unreadable, and **predicting the blank is
    #       the point**: a correct absence is indistinguishable from a missing feature.
    #     * THREE answers — Kael Drakkel, Great Divide, Clan Runnyeye — places a 29 can stand
    #       in, each with item lines naming their creatures.
    #     * THE SENTENCE THIS SHOT EXISTS FOR, under them: *"18 zones EQBuddy has upgrades for
    #       are not listed at your level 29: Chardok (50 and up), … and 13 more. Those are
    #       eqlwiki's own creature levels — EQBuddy leaves a zone out of this list when its band
    #       starts 5 or more levels over you."* Temple of Veeshan, Sleeper's Tomb, Plane of
    #       Fear, Plane of Hate and Veeshan's Peak are all in that list. **It reads like a
    #       failure and is the fix working**, which is exactly why it is photographed and why
    #       `docs/ops/dra149-founder-resmoke.md` leads with it.
    #     * "8 more drop offers are not listed: their item pages name nothing that drops them in
    #       those zones" — the who rule, a DIFFERENT number with a different cause, which is why
    #       it is a second sentence.
    #     * "1,190 more upgrades matched and are not listed" — the sweep's own cap, a third
    #       cause and a third sentence. Three withheld numbers in one picture is the density
    #       question this shot puts to Bevel; it is not restyled from here.
    #     * The base-claim line: *"a better BASE item than yours — at the same +, it wins"*,
    #       said ONCE for the block. Not once per row — eight item lines carrying one caveat
    #       apiece is trap 73 in prose, and D1 chose the block.
    #     * NO unknown-level line and no Character door: the level is stated, so the disclosure
    #       says where the 29 came from instead.
    #
    #   WHAT ACTUALLY HAPPENED, AND THE CAVEAT THIS SHOT SHIPS WITH. Taken 2026-09-17. Every
    #   prediction above is met — "Any worn item", the base claim said once, "Weighed at level
    #   29, set by you", Kael Drakkel / Great Divide / Clan Runnyeye in that order, creature
    #   clauses on every item line including a plural one ("a furious tizmak warrior, a tizmak
    #   champion and a tizmak warrior drop it"), and no unread-worn caption. **The three withheld
    #   captions are BELOW THE FOLD and this picture does not show them.** The shell window
    #   clamps near 885px tall on a 1080 screen whatever `EQBUDDY_SHELL_SIZE` asks for — a first
    #   take at `946x1000` came back 932x993 with the bottom ~110px black and the content ending
    #   mid-sentence at the same place. So the sentence this shot was chosen to photograph is
    #   the one it cannot reach, which is stated here rather than worked around by restyling the
    #   product (trap 79's rule: say which part of a capture is unfaithful). `shell-helper-
    #   founder-bow` below is the picture that DOES show a refusal caption whole, and the
    #   numbers themselves are asserted by `FounderResmokeTests` and the E2E row, which is where
    #   a caption below a fold cannot hide.
    #
    #   'shell-helper-founder-bow' — the same dump and the same level, NARROWED to the bow, with
    #     include-quests ON. Short enough that the captions fit, and it is a state worth its own
    #     picture: every place the one anchor's upgrades drop is refused, so the room draws the
    #     refusal AND `EveryZoneOutsideYourBand` — which exists precisely because
    #     `NoCatalogUpgrade` would be a lie there.
    #
    #   MEASURED, AND IT CORRECTS THE PLAN'S WORKED EXAMPLE. P6 predicted four base-better items
    #   for the bow, and there are — but **only for a character who is both a Ranger and a
    #   Shaman**, which is nobody. The class lock decides: `Bow of the Silver Fang` (Temple of
    #   Veeshan) is `RNG` only and `Rune Shafted Harpoon` (The Mighty Snowfang Hero) is `SHM`
    #   only, while the two Velium Reinforced bows in Sleeper's Tomb are `WAR|PAL|RNG|SHD|ROG`.
    #   So the fixture character sees **one** refused zone, not two, and no quest row at all.
    #   The four-item figure in `FounderResmokeTests` is measured with NO class lock and is a
    #   fact about the CATALOG; what any real character sees is a subset of it, and the picture
    #   is what made the difference visible.
    #
    #   'shell-helper-vendors' — FAIL 3's second half, which has no picture anywhere else.
    #     Farm Materials picked and NO profession picked, which is the filter's empty state and
    #     therefore all eight — so this is also the density question for the vendor sub-list,
    #     asked at its worst case rather than its best.
    #       - Under each profession's standing row and its two controls: up to THREE shop lines,
    #         one per zone, in eqlwiki's own words with the zone in front. Jewelcrafting reads
    #         Ak'Anon, Cabilis, Erudin — the catalog's own order, never ranked.
    #       - "and 14 more zones — eqlwiki's zone pages have the rest." under Jewelcrafting. The
    #         cap says what it held back (trap 50) and counts ZONES, because that is what a
    #         player deciding where to travel is choosing between.
    #       - TWO doors under each line — `eqlwiki` and `Map` — which is six controls under one
    #         profession, and the second thing this shot asks Bevel about.
    #       - NO profession draws the "No zone page's map key names a … shop" sentence on the
    #         current catalog: all eight match at least one zone. If one appears in this
    #         picture, a keyword row has been lost.
    #       - The block caption under the whole list: *"Shops eqlwiki's zone maps name, in the
    #         wiki's own words — EQBuddy matched them on each profession's materials and tools
    #         and changed nothing else."*
    #
    #   'shell-helper-vendors-light' — the same staging in SOLARIZED, the only light palette.
    #     Twenty-four transcribed caption lines with two accent links each is a new density for
    #     this room and light is where dim-on-light contrast fails.
    #   **946x880 → 946x1240 in DRA-219, fixing a PRE-EXISTING crop rather than one that slice
    #   caused.** The recipe above promises *"THE SENTENCE THIS SHOT EXISTS FOR, under them: 18
    #   zones EQBuddy has upgrades for are not listed at your level 29…"*, and in the committed
    #   picture that sentence was below the fold — verified by pixel-diffing the re-take against
    #   `HEAD`: 122 rows differ and all of them are scrollbar, so the crop predates this change.
    #   A picture that contradicts its own recipe is the illustration lock failing quietly, so it
    #   is corrected in the change that re-takes it. Nothing about the STAGING moved. **The
    #   capture comes back 932x1093 rather than 1240** — the shell is clamped to the desk it is
    #   shot on, which is why this asks for more than it needs rather than for the exact figure.
    #   At 1093 the band sentence and the who sentence are both on screen; the two DRA-219
    #   captions under them are not, and they have their own shot.
    'shell-helper-founder' = @{ Title = 'EQBuddy — Helper'
                           Env = @{ EQBUDDY_SHELL = 'helper'; EQBUDDY_SHELL_SIZE = '946x1240' }
                           DumpFrom = @{ 'Testchar_test-Inventory.txt' = 'inventory/dranak.txt' }
                           Ledger = @{ StatedLevel = 29; StatedLevelAt = '2026-09-16T20:00:00' }
                           Set = @{
                               HelperGoals = @{ 'testchar_test' = @('FarmGear') }
                           } }
    'shell-helper-founder-bow' = @{ Title = 'EQBuddy — Helper'
                           Env = @{ EQBUDDY_SHELL = 'helper'; EQBUDDY_SHELL_SIZE = '946x880' }
                           DumpFrom = @{ 'Testchar_test-Inventory.txt' = 'inventory/dranak.txt' }
                           Ledger = @{ StatedLevel = 29; StatedLevelAt = '2026-09-16T20:00:00' }
                           Set = @{
                               HelperGoals = @{ 'testchar_test' = @('FarmGear') }
                               HelperWornPicks = @{ 'testchar_test' = @('Deterioriated Ancient Faydark Longbow +2') }
                               HelperGearQuests = @{ 'testchar_test' = $true }
                           } }
    'shell-helper-vendors' = @{ Title = 'EQBuddy — Helper'
                           Env = @{ EQBUDDY_SHELL = 'helper'; EQBUDDY_SHELL_SIZE = '946x1000' }
                           Set = @{
                               HelperGoals = @{ 'testchar_test' = @('FarmMaterials') }
                           } }
    'shell-helper-vendors-light' = @{ Title = 'EQBuddy — Helper'
                           Env = @{ EQBUDDY_SHELL = 'helper'; EQBUDDY_SHELL_SIZE = '946x1000' }
                           Set = @{
                               Theme = 'Solarized'
                               HelperGoals = @{ 'testchar_test' = @('FarmMaterials') }
                           } }
    # ---- DRA-71 D7: motes and money, both from the player's own play ----------------------
    #
    # The two staged states are this slice's two claims: what a place has paid you in MOTES,
    # and what it has paid you in COIN and in things you sold. Both are ranked from evidence
    # only — the shipped catalog names no real zone for a mote ("Various Zones" on all eleven
    # records) and its vendor prices are quoted at somebody else's Charisma — so there is no
    # catalog state to stage and no catalog sentence to photograph.
    #
    # EVERYTHING GOES THROUGH THE LOG, which is the point of the staging. `Prime` runs the app
    # over the fixture and closes it gracefully so the sitting finalizes into history.db; the
    # extra `Lines` are the real log grammar for the real parsers — a zone line, a consider, the
    # kills, the mote loot, the coin, and one vendor sale. Nothing is seeded into a store.
    #
    # THE FIFTY KILLS ARE NOT DECORATION. `MoteHistory.MinKills` is 50: under it the fold
    # quotes no rate at all, because one lucky Infinite mote in a real hour is thirty potency
    # an hour that will never happen again. A shot staged with six kills would photograph the
    # honest empty state and look exactly like a broken engine (trap 23). They are generated
    # rather than typed so the count is a number somebody can read and change.
    #
    # THE ZONE IS "Najena - Solo", and the name is the only input: `InstanceTier.FromZoneName`
    # reads D0 off it, which is OUTSIDE the D2-D4 band the mote engine prefers, so the tier
    # preference fires and draws its sentence. An open-world zone would photograph the engine
    # with one of its three criteria invisible.
    #
    # PREDICTION for 'shell-helper-motes' — one answer, "Najena - Solo", serving Farm Motes and
    #   Make Money (the cross-domain join firing on one place, which is the whole room). Under
    #   it: the mote rate with its count and its scope; the coin rate through the one coin
    #   formatter; "Bone Chips drops here from a shadowed man … and a vendor has paid you …";
    #   the tier sentence saying EQBuddy ranks motes toward D2-D4 so this one sits lower; and
    #   the vendor-price note under the answers. The unknown-level line is drawn above them
    #   with its Character door, as it is in every shot of this room — the shoot profile has
    #   no ding. The RATES are the fixture's own arithmetic over a compressed hour and are NOT
    #   predicted (the D4 block above records what guessing them costs).
    # PREDICTION for 'shell-helper-motes-light' — the same in SOLARIZED, the only light palette.
    #
    # SHOT 2026-09-13: every sentence as predicted, in that order, with the join, the tier
    # sentence and the vendor-price note all present.
    #
    # FOUR THINGS THE PREDICTION DID NOT COVER, and two of them changed the code:
    #   (a) **TWO answers, not one.** West Commonlands comes second, also serving both goals,
    #       because the SHARED FIXTURE LOG has motes of its own in it and that zone has enough
    #       kills to clear `MoteHistory.MinKills`. That is the floors behaving exactly as
    #       designed — the floor is on the ZONE's kills, not the creature's, which is why a
    #       zone whose motes came off four Ghoul kills still qualifies — and it makes a better
    #       picture than the single row that was predicted: a ranked list with the staged zone
    #       on top.
    #   (b) **The cadence discount FIRES on the staged zone, and only because of (a).** Najena
    #       runs 44.0 kills an hour against a pooled 95.7, so the sentence is drawn and the
    #       weight is applied. With one mote zone there would have been no baseline and no
    #       clause at all — the same "never compare a place with itself" rule D4 photographed,
    #       visible here by accident.
    #   (c) **TWO WORDING DEFECTS, FOUND ONLY BY READING THE PICTURE** (trap 23). The first
    #       take read "Shadowed man gave you 8 motes of it (40 experience) across your 50 kills
    #       of it" — two pronouns pointing at different things and the first at nothing — and
    #       "Bone Chips drops here from Shadowed man — 3 of your 50 kills of it", where the 50
    #       belongs to the creature and reads as kills of the item. Every assertion passed on
    #       both. `HelperPresentation` was changed and both shots retaken.
    #   (d) The vendor-price note sits at the very bottom edge and its last line is cut at this
    #       window size — the same density observation D6 filed against its own gear shots, and
    #       it is filed in `BEVEL.md` rather than restyled here.
    'shell-helper-motes' = @{ Title = 'EQBuddy — Helper'
                           Env = @{ EQBUDDY_SHELL = 'helper' }
                           Prime = @(
                               @{ Character = 'Testchar'; Fraction = 1.0; ShiftDays = 1
                                  Lines = @(
                                      'You have entered Najena - Solo.'
                                      'A shadowed man judges you amiably -- looks kind of risky, but you might win. (Lvl: 27)'
                                  ) + (1..50 | ForEach-Object {
                                      "You have slain a shadowed man!"
                                      "You receive 4 silver and 2 copper from the corpse."
                                  }) + (1..8 | ForEach-Object {
                                      "--You have looted a Mote of Major Potential from a shadowed man's corpse.--"
                                  }) + @(
                                      "--You have looted 2 Bone Chips from a shadowed man's corpse.--"
                                      "--You have looted 2 Bone Chips from a shadowed man's corpse.--"
                                      "--You have looted 2 Bone Chips from a shadowed man's corpse.--"
                                      'You receive 1 gold 2 silver from Lanadin for the Bone Chips(s).'
                                  ) }
                           )
                           Set = @{
                               HelperGoals = @{ 'testchar_test' = @('FarmMotes', 'MakeMoney') }
                           } }
    'shell-helper-motes-light' = @{ Title = 'EQBuddy — Helper'
                           Env = @{ EQBUDDY_SHELL = 'helper' }
                           Prime = @(
                               @{ Character = 'Testchar'; Fraction = 1.0; ShiftDays = 1
                                  Lines = @(
                                      'You have entered Najena - Solo.'
                                      'A shadowed man judges you amiably -- looks kind of risky, but you might win. (Lvl: 27)'
                                  ) + (1..50 | ForEach-Object {
                                      "You have slain a shadowed man!"
                                      "You receive 4 silver and 2 copper from the corpse."
                                  }) + (1..8 | ForEach-Object {
                                      "--You have looted a Mote of Major Potential from a shadowed man's corpse.--"
                                  }) + @(
                                      "--You have looted 2 Bone Chips from a shadowed man's corpse.--"
                                      "--You have looted 2 Bone Chips from a shadowed man's corpse.--"
                                      "--You have looted 2 Bone Chips from a shadowed man's corpse.--"
                                      'You receive 1 gold 2 silver from Lanadin for the Bone Chips(s).'
                                  ) }
                           )
                           Set = @{
                               Theme = 'Solarized'
                               HelperGoals = @{ 'testchar_test' = @('FarmMotes', 'MakeMoney') }
                           } }
    'shell-gear-narrow' = @{ Title = 'EQBuddy — Gear'
                           Env = @{ EQBUDDY_SHELL = 'gear:gear'; EQBUDDY_SHELL_SIZE = '580x480' }
                           Set = @{
                               GearChecklistName = 'Kael push'
                               GearChecklist = @(
                                   @{ Slot = 'HEAD'; Item = 'Crown of Narandi'; Source = 'Kael Drakkel' }
                                   @{ Slot = 'HANDS'; Item = 'Gloves of Dark Embers'; Source = 'Sebilis'; Acquired = $true }
                                   @{ Slot = 'PRIMARY'; Item = 'Blade of Carnage'; Source = 'Kael Drakkel' }
                                   @{ Slot = 'NECK'; Item = 'Silver Chain of Dread'; Source = 'Plane of Fear' }
                                   @{ Slot = 'HEAD'; Item = 'Exquisite Velium Shard'; IsExaltation = $true
                                      ExaltationEffect = '+15 hp'; Source = 'Kael Drakkel' }
                               ) } }
    # ---- E-3 lane S, S2: World's fifth tab -------------------------------------------
    #
    # Same illustration lock: a room's shot lands in the PR that lands the room, and this is
    # a tab ARRIVING in a room that already had four. Both use $DropsFixtureWiki, seeded at
    # the top of this file for the reason recorded there — a partial seed does not fail, it
    # sends the app to the live wiki and turns the capture into a picture of whatever
    # eqlwiki said that minute.
    #
    # PREDICTIONS, written before the shots (trap 23/51):
    #
    #   'shell-world-drops' — native chrome reading "EQBuddy — World", the rail of SIX in
    #     RailOrder with World lit. The room's wrapped strip is FIVE chips now —
    #     Map · Camps · Path · Travels · Drops — with DROPS lit and badged "13 creatures"
    #     (the fixture's creatures-with-loot: the same thirteen seeded above and the same
    #     number 'drops-window' shows). Map is badged with the fixture's zone; Camps and
    #     Path carry no badge, because a running timer count on a tab strip is a countdown
    #     by another name. Under it the Drops body exactly as 'drops-window' draws it: the
    #     filter box with Copy text / Copy CSV / Save CSV… beside it, the dim orientation
    #     footer ABOVE the rows (trap 37 — it carries the only in-app pointer to where the
    #     wiki pack went), then a heading per creature with its drop rows, each reading
    #     "wiki read just now" with a dim ↻ except Skeleton at "wiki read 5d ago" with a
    #     live one. Pinned BELOW the body, as on every other World tab: "Drop camp marker".
    #     **Two things that must NOT be there**: the deaths star and its "Show in mini
    #     dashboard" label, which stay with WorldWindow because that star is the only writer
    #     MiniStats has for "deaths" (trap 13/20); and any second title bar, since the room
    #     is a view in the shell's chrome rather than a window shrink-wrapped into one.
    #
    #   'shell-world-drops-narrow' — THE ONE THAT CAN DISPROVE SOMETHING, and the reason it
    #     is here rather than for illustration. Bevel's pre-design §5 named one real width
    #     risk before any of this was built: the filter/export bar is a four-column Grid —
    #     the filter as the STAR column, three auto-sized TEXT buttons — and
    #     DropsCardView's own remarks say it was "sized for a 560px window". MinRoomWidth is
    #     520. This is that row at the floor (520 + the 60-unit collapsed rail).
    #     Predicted: the rail is icons only, six glyphs and no words; the three buttons keep
    #     their full labels, because auto columns take what they ask for; the filter box
    #     absorbs the whole squeeze as the star column and stays wide enough to type in; and
    #     the creature headings and drop rows read without horizontal clipping.
    #     **The failure this can show is the star column collapsing to nothing** — three
    #     buttons crushed against a filter box with no width left. If it does, the fix is
    #     the BAR (wrap it, the way the Inventory bar already had to be) and NOT
    #     MinRoomWidth, which is ProgressWindow's shipped width and a measured floor rather
    #     than a fresh guess.
    #
    # OUTCOME, both taken 2026-09-05 and both matching, which is worth writing down
    # because the narrow one was taken to DISPROVE something and did not:
    #  * 946x633 / 566x473. Five chips on one wrapped row at both widths, Drops lit and
    #    badged "13 creatures"; Map badged "West Commonlands"; Camps, Path and Travels
    #    unbadged (the fixture has no deaths, so Travels has nothing to say either).
    #  * The freshness captions read "wiki just now" and Skeleton "wiki 5d ago" — the
    #    prediction said "wiki read just now", which is the surface's older wording. The
    #    behaviour predicted is what shipped; only my quotation of it was stale.
    #  * **THE WIDTH RISK IS CLOSED AND `MinRoomWidth` DOES NOT MOVE.** At the floor the
    #    three buttons keep their full labels, the filter box absorbs the whole squeeze
    #    as the star column and is still comfortably typable, and no creature heading or
    #    drop row clips horizontally. The bar "sized for a 560px window" survives 520
    #    because the only thing that had to give was the star column, which is what a
    #    star column is for.
    #  * Neither picture shows the deaths star or a second title bar — the two absences
    #    only a picture can confirm were deliberate.
    'shell-world-drops' = @{ Title = 'EQBuddy — World'
                           Env = @{ EQBUDDY_SHELL = 'world:drops' }; Set = @{}
                           Wiki = $DropsFixtureWiki }
    'shell-world-drops-narrow' = @{ Title = 'EQBuddy — World'
                           Env = @{ EQBUDDY_SHELL = 'world:drops'; EQBUDDY_SHELL_SIZE = '580x480' }
                           Set = @{}
                           Wiki = $DropsFixtureWiki }
    # ---- E-3 / SR-5: the SETTINGS room, the seventh and last row of the rail -----------
    #
    # NEW names, per trap 21: 'options-window', 'options-cards', 'options-mez' and
    # 'options-behavior' are all committed, all embedded in docs, and every one of them means
    # the v1 WINDOW — which this PR does not retire, rename or reshape. Checked
    # docs/screenshots/ and grepped docs/ for 'shell-settings' first: nothing.
    #
    # The illustration lock: a room's shots land in the PR that lands the room, and these are
    # the four the rail can reach. Nothing here fetches the wiki, and every staged state is
    # settings-driven, so all four are shot offline.
    #
    # PREDICTIONS, written before the run (trap 23/51) — the SHAPE and only the literals the
    # staging actually pins:
    #
    #   All four — a native title bar reading "EQBuddy — Settings" (not "Options", and not a
    #     bare "EQBuddy": the room is in the title because that is the only thing that tells
    #     this window from the widget, trap 24 inside one process). The rail shows SEVEN rows
    #     with labels — Home · Live · Progress · Gear · Quests · World, then a VISIBLE GAP,
    #     then Settings, lit. That gap is the picture's own assertion: `BelowTheGap` has
    #     answered true for Settings since PR 1 and until now there was no room to see it
    #     with. A four-chip strip under the title: Look · Alerts · HUD · Behavior. **The
    #     third chip must read "HUD" and not "Cards & windows"** — the signed word (Bevel
    #     I-11 §3) landing structurally, and the one thing in these four pictures that a
    #     reader should check first.
    #
    #   'shell-settings-look' — Look lit, and NO second strip under the main one (the Alerts
    #     family sub-strip is collapsed on every other tab). Body: "Theme" over a combo
    #     reading the palette this run was shot in, then four labelled sliders with live
    #     percentages beside them, the alignment grid and its spacing, the cursor ring.
    #     **What must NOT be here is the sentence "Drag either side edge to widen this
    #     window"** — that is about `OptionsWindow`'s resize grips, a room does not have
    #     them, and SR-1 left it declared beside them in the window's own XAML for exactly
    #     this moment. Its absence is the only thing in this shot that can disprove that.
    #
    #   'shell-settings-alerts' — Alerts lit, and a SECOND strip appears under the first:
    #     Watch rules · Buffs · Spawns · Crowd control. Badges from `AlertSurface.Tabs()`
    #     with this profile's real counts, so: Watch rules "3" (the three rules staged
    #     below, the same three 'tracked-card' seeds), Buffs "0", Spawns "0" (TrackSpawns is
    #     off in every shot profile), and **Crowd control with NO badge at all** — null means
    #     "not applicable" where 0 means "none yet, and that is actionable", and a "0" beside
    #     a tab that configures a switch would read as failure rather than as a default.
    #     Body: the shared sound/voice/volume/rate header, THEN the Watch rules editor with
    #     three rows. The header is above the sub-strip's content and drawn once — Bevel §2's
    #     cross-cutting default, not one family's content — so a second copy of it inside the
    #     Watch block would be the thing this picture disproves.
    #     Both strips WRAP (trap 25): the second one carries badges, so its chip widths depend
    #     on content, and a horizontal StackPanel would clip "Crowd control" off the end with
    #     no ellipsis. If the fourth chip is missing, that is the bug, not the shot.
    #
    #   'shell-settings-hud' — HUD lit, no sub-strip. Body: "What EQBuddy shows" over the
    #     EIGHT panel rows the widget has since the two HUD cuts (Combat, Healing, Kills &
    #     Drops, Gear & Loot, Watch, Buffs, Progress, Motes), then "No longer on the widget"
    #     with the six retired names under it, then "Mini dashboard" and the floating-window
    #     list. **This is the same body 'options-cards' photographs, in a second host** —
    #     shot at 100% here rather than that shot's 0.55 zoom, because the shell window is
    #     tall enough not to need it. The two pictures side by side are the parity claim.
    #     RE-SHOT 2026-09-08 for the prose-to-hover pass. **Each of the three headings now
    #     carries an ⓘ and NO paragraph under it** — the panel-list, mini-dashboard and
    #     floating-window explanations are hovers, and this picture is the only thing that
    #     can say the affordance rendered at all. **The two long notes under the tick boxes
    #     are STILL PRINTED IN FULL** (XP/DPS/HPS, and pet damage's always-on row); they were
    #     deliberately not moved, and a picture missing them is the defect rather than the
    #     tidier screen it would look like.
    #
    #   'shell-settings-behavior' — Behavior lit, no sub-strip. Body: "EQBuddy Mobile (Beta)"
    #     and its button first (NOT buried at the bottom), the three hide-when rules with the
    #     Alt+Tab note, keep-above, the hotkey rows, the regen override, auto-empty +
    #     archive, the tutorial toggle and the perf readout. **The log-archive explanation
    #     appears ONCE** — the v1 tab declared it twice, one dim paragraph under a strict
    #     superset of itself, and SR-1 collapsed it for both hosts; a second copy here would
    #     mean the collapse did not travel.
    #
    # SHOT 2026-09-06, all four 946x633. Every prediction above held: the title, the seven-row
    # rail with the gap above Settings, the four chips with "HUD" third, the sub-strip on
    # Alerts alone with badges 3 / 0 / 0 / none, the sound header above the rules editor, the
    # eight panel rows, and no resize sentence on Look. Two amendments, both to the
    # PREDICTION rather than to the app:
    #
    #   * 'shell-settings-hud' — the retired list is TWO ROWS naming six surfaces ("Quests is
    #     now the Quest Tracker window — Sky Quest · Epics are tabs in it…", "World is now the
    #     World window — Travels & Deaths · Zone map · Travel route · Spawn timers are tabs in
    #     it…"), not six rows. The block was predicted as "the six retired names", which is
    #     what the LIST says and not what it is SHAPED like; `OverlaySections.Retired` is
    #     keyed by the cut, one row per cut. The dump agrees (`shellSettingsHudRetired=2`), so
    #     the number the E2E compares across the two hosts is rows, deliberately.
    #   * 'shell-settings-alerts' — **the shared header's sentence reads "While Options is
    #     open, the ★ alert banner tile is visible", on this host too, and that is the KNOWN
    #     divergence rather than a stale string.** `MainWindow.OnOptions` pairs
    #     `AlertTile.EnterPlacement()` with the v1 window's `Closed`; a room is navigated to
    #     and away from rather than opened and closed, so the room does not enter placement
    #     and the tile is not draggable while you are here. The sentence is true as written —
    #     it describes Options, which still exists and still works — and rehoming the drag
    #     target is a named blocker on the commit that retires `OptionsWindow`
    #     (`SettingsRoom.cs`, `SettingsRoomTests`, flagged to Bevel). If a later pass gives
    #     the shell a placement affordance, this sentence and this shot both change with it.
    #
    # RE-SHOT 2026-09-08 for the prose-to-hover PASS 2, which reaches the three tabs the HUD
    # pass did not. These windows are a fixed 946x633, so unlike 'options-*' there is no
    # height to read — the CONTENT is the whole evidence, and each clause below is written
    # before the capture. **This is also the parity claim in a second host**: every paragraph
    # named here left the v1 window in the same commit, and the two pictures side by side are
    # what says one block serves both.
    #
    #   * 'shell-settings-look' — the grid-overlay tick box carries an ⓘ at the end of its row
    #     and NO paragraph under it. Everything else on the tab is unchanged, INCLUDING the
    #     four short lines under the sliders and the cursor ring's two sentences: they are
    #     under the twenty-word ceiling and a picture missing one of them is the defect.
    #   * 'shell-settings-alerts' — an ⓘ on "Slow alert…" and on "Only during raids", with
    #     their two paragraphs gone. **The shared header's alert-banner sentence is STILL
    #     PRINTED** (the known divergence above still stands, and it is now also a Pass 2
    #     exemption: the banner tile has no control on this screen to hang an ⓘ beside).
    #     **So is the Watch block's opening paragraph** — the sub-strip lands on Watch rules,
    #     and that explanation stayed for the same reason: the block's only heading belongs to
    #     the host, so there is nothing inside it to hang on.
    #   * 'shell-settings-behavior' — EIGHT ⓘ, one more than the v1 window has, because this
    #     host is the one that draws the Setup row and its note moved too. Gone from the body:
    #     the two hide/keep-above explanations, the hotkeys paragraph (its ⓘ is on the
    #     HEADING), the regen override's, auto-empty's, the archive's, the CPU/memory one, and
    #     Setup's. **STILL PRINTED IN FULL: the Alt+Tab note, the "hide while the game isn't
    #     running" note, and EQBuddy Mobile's two lines** — each names a door or a default.
    #     The log-archive explanation still appears ONCE, on its ⓘ rather than twice.
    #
    # SHOT 2026-09-08, all three 946x633. Every clause above held, with ONE amendment to the
    # PREDICTION rather than to the app:
    #
    #   * 'shell-settings-behavior' — **"EIGHT ⓘ" is not a claim this picture can make.** The
    #     room is a fixed-height window that scrolls, and the tab ends below the fold: the
    #     shot reaches the regen row, so auto-empty, the archive, the tutorial toggle, the
    #     CPU/memory line and the Setup row are all off the bottom, along with four of the
    #     eight ⓘ. What it DOES show is the half that matters here — the four conversions and
    #     all three exemptions are above the fold together, which is the comparison. The
    #     eight-versus-seven claim is `ShellHostTests`' (`behaviorHints` minus
    #     `behaviorSetup`), and it was always going to be, because a scrolling room cannot
    #     photograph a count. The prediction should have said so; a picture asked for a number
    #     it cannot hold is trap 22's shape wearing an assertion.
    # RE-SHOT 2026-09-23 for DRA-352 D2/D3 (Founder direction). PREDICTED BEFORE THE
    # CAPTURE — 'shell-settings-hud': the same body 'options-cards' now shows, in the room
    # (no retired block, no mini-dashboard notes or restore button, no Floating windows
    # list; the dump agrees - no `shellSettingsHudRetired`/`HudWindows` keys at all).
    # 'shell-settings-alerts': the shared header with NO alert-banner sentence (so the
    # "known divergence" amendment above is moot - the sentence is gone from both hosts)
    # and NO "Used wherever EQBuddy speaks" line; the Watch block below is unchanged.
    'shell-settings-look' = @{ Title = 'EQBuddy — Settings'
                           Env = @{ EQBUDDY_SHELL = 'settings:look' }; Set = @{} }
    # DRA-3212 (discussion #1067): the cursor-ring row. The window is click-through, so
    # the hint must not offer a drag-resize. PREDICTION, written before the shot: Settings
    # room, Look lit, scrolled to this block (EQBUDDY_RING_ROW=1, shell 960x900). The
    # checkbox reads "Cursor ring (never lose your pointer)" and is ticked. Under it a
    # dim line says the ring is click-through and "Size it with the slider", and does NOT
    # say "Drag its edge". Then "Ring size" with "80 px" on the right and a slider beneath
    # (CursorRingSize staged at 80).
    # SHOT 2026-10-28: 946x893. Every clause above held — Look lit, the checkbox ticked,
    # the hint names the slider and not a drag, and the value reads 80 px.
    'shell-settings-ring' = @{ Title = 'EQBuddy — Settings'
                           Env = @{ EQBUDDY_SHELL = 'settings:look'; EQBUDDY_SHELL_SIZE = '960x900'
                                    EQBUDDY_RING_ROW = '1' }
                           Set = @{ ShowCursorRing = $true; CursorRingSize = 80 } }
    'shell-settings-alerts' = @{ Title = 'EQBuddy — Settings'
                           Env = @{ EQBUDDY_SHELL = 'settings:alerts' }
                           Set = @{ TrackedRules = @(
                                   @{ Id = 'shot-spider'; Name = 'Spider parts'
                                      Pattern = 'Spider'; Kind = 0 }
                                   @{ Id = 'shot-bone'; Name = 'Bone chips'
                                      Pattern = 'Bone Chips'; Kind = 0 }
                                   @{ Id = 'shot-kills'; Name = 'Giant spiders'
                                      Pattern = 'giant spider'; Kind = 1 }
                               ) } }
    'shell-settings-hud' = @{ Title = 'EQBuddy — Settings'
                           Env = @{ EQBUDDY_SHELL = 'settings:hud' }; Set = @{} }
    'shell-settings-behavior' = @{ Title = 'EQBuddy — Settings'
                           Env = @{ EQBUDDY_SHELL = 'settings:behavior' }; Set = @{} }
    # The PROGRESS theme EXPANDED IN PLACE (Inline themes PR 1). Title is 'EQBuddy' — this
    # is the widget, not the window, which is the whole point of the change. A NEW name,
    # per trap 21: 'progress-card' and 'section-progress' are both embedded in the docs and
    # both still mean the old thing.
    #
    # It stages the same level-up 'progress-card' does, and for a second reason on top of
    # that one: the inline body is CAPPED (WidgetMetrics.ThemeBodyMaxHeight), and a room
    # shorter than its cap photographs as a card with no cap at all. A shot that cannot
    # reach the state under review reads as reviewed anyway (trap 22).
    #
    # PREDICTION, written before the shot (trap 23): the Progress card is the ONLY expanded
    # one (the named EQBUDDY_EXPAND form opens just its key). Under its header, a four-chip
    # wrapped strip — Experience, Wealth, Faction, Raids — each carrying the badge the
    # window's strip carries. Experience is lit, being the room that moves while you play.
    # Below it the Experience body, now TALLER than the cap: the same lines 'progress-card'
    # shows (16 xp gains, Last 15m, 1 AA point, Next level, Level 12 at ...), then "New at
    # level 12" with Heroic Leap and Unbound Wrath, and it should CUT with a scrollbar
    # rather than run the widget off the screen. On the header, right of the summary and
    # left of the chevron, a ↗ that opens the window; the chevron itself reads DOWN.
    #
    # THE CUT DID NOT HAPPEN, and the prediction was wrong about the interesting half.
    # Everything above is what the picture shows EXCEPT the cap: the full body — through
    # "Double Riposte / Archetype · 3 ranks" — fits in about 175 units against a cap of
    # 320, with no scrollbar. Staging a level-up does not make this room tall; nothing in
    # the Progress theme is tall. That is the finding, not a fixture bug: the cap is a
    # guard for the themes with LISTS in them (PR 2's Loot rows and Drops), and the reason
    # to keep the append anyway is the "New at level 12" block, which is real content this
    # card has to draw and the shared fixture never produces.
    # SKILL-UPS staged since 1.99.15 (the fold, David's ask): the shared fixture never
    # produces a skill-up line, so before this append NO shot could show the heading at
    # all — the fold shipped into a surface no picture covered (trap 22), which the
    # release review closed. PREDICTION (trap 23), added before the re-shoot: between the
    # ding block and the AA lines, a "Skill-ups" heading with an open chevron and two
    # rows — "1H Slashing  112 (+1)" and "Dodge  55 (+1)" — because ShowSkillUps defaults
    # true; everything else identical to the previous capture.
    'theme-inline-progress' = @{ Title = 'EQBuddy'
                           Env = @{ EQBUDDY_EXPAND = 'progress' }
                           Append = @('You have gained a level! Welcome to level 12!'
                                      'You have become better at 1H Slashing! (112)'
                                      'You have become better at Dodge! (55)')
                           Set = @{ ShowNextUnlocks = $true; ShowAllAAs = $true } }
    # PR 2's first theme. PREDICTION: the Kills & Drops card expanded with a two-chip
    # strip (Kills carrying the fixture's kill count, Drops carrying "N creatures"), and
    # under it the Kills room - the kills/hr summary line, the per-creature kill rows,
    # and the Farming block with loot sub-rows. NOT the drops list: that room is a
    # Glance, and this shot proves the FULL room.
    'theme-inline-kills' = @{ Title = 'EQBuddy'
                           Env = @{ EQBUDDY_EXPAND = 'kills' }
                           Set = @{} }
    # The Drops GLANCE (Bevel's move: it reads the wiki, which an expanded card over a
    # running game must not). PREDICTION: the Drops chip lit, and under the strip ONE
    # dim line reading "Drops by Creature - N types" - no creature headings, no rows,
    # no filter, no export buttons. The window is one ⧉ away and that is the point.
    'theme-inline-kills-glance' = @{ Title = 'EQBuddy'
                           Env = @{ EQBUDDY_EXPAND = 'kills:drops' }
                           Set = @{} }
    # 'theme-inline-quests' AND 'theme-inline-quests-epic' WERE HERE, and both went with
    # the Quests card on 2026-09-05 (HUD subtraction cut 1). There is no card to expand and
    # EQBUDDY_EXPAND no longer answers 'quests', so leaving the rows would have stopped the
    # whole batch dead at this line - $ErrorActionPreference is 'Stop' and a shot whose
    # window never appears takes every shot after it with it (trap 53, which cost six days
    # of a dark acceptance criterion). Their committed PNGs were deleted in the same commit:
    # an illustration is a capture WITH A RECIPE or it does not ship, and these two no
    # longer have one. What they showed is still shot, by 'shell-quests' and
    # 'shell-quests-sky' - the same four rooms, in the room that owns them now.
    # PR 2's second theme. PREDICTION: the Gear & Loot card expanded with a three-chip
    # strip (Loot with the item count badge, Wishlist, Inventory), and under it the Loot
    # room's slice strip and rows, capped by the shared body height with its own
    # scrollbar if the fixture overflows it.
    'theme-inline-loot' = @{ Title = 'EQBuddy'
                           Env = @{ EQBUDDY_EXPAND = 'loot' }
                           Set = @{} }
    # ---- #250: the theme body's cap follows the height grip ----
    #
    # These two are the ACCEPTANCE for the 320-cap change, and 'theme-inline-loot' above is
    # their baseline: same card, same room, same fixture, undragged. The Loot room is the
    # one that overflows 320 on this fixture (the committed baseline shows 17 rows and a
    # scrollbar), which is what makes "more rows" a thing a picture can settle.
    #
    # NOT the Paineless Motes/SectionScroll image: that is #250's OWN track (Helm-signed
    # 2026-08-29) and using it here would be accepting one change with another's evidence.
    #
    # PREDICTIONS, written before the first run (trap 23 — a shot whose numbers you did not
    # predict in advance has not been reviewed):
    #
    #  theme-body-dragged (100%, ContentHeight 900)
    #    * The widget window is TALLER than the baseline's 851px — the drag is what does
    #      that, and it is the half Paineless could already see working.
    #    * The Loot body is capped near the CEILING rather than the floor: 900 units of
    #      granted stack minus the other cards' headers (eleven of them, plus this card's
    #      own header and its two chip strips) leaves comfortably more than 640, so the cap
    #      clamps to 640 — exactly 2x the baseline.
    #    * So the room shows MORE loot rows than the baseline's 17, and its scrollbar is
    #      shorter or gone. It must NOT show a different SET of rows: same order, same
    #      counts, same "×11 Bone Chips" at the top. A changed order would mean the shot is
    #      of a different state (trap 23), not of a taller body.
    #    * Every sibling card is still visible and still collapsed. The point of the cap is
    #      that one open card does not push the glance off the widget, and 640 with the
    #      stack at 900 leaves room for all of them.
    #
    #  theme-body-dragged-125 (125%, same drag)
    #    * FEWER body units than the 100% shot, not more — and this is the prediction most
    #      likely to be got wrong by intuition. ContentHeight is pre-scale, so a 900-unit
    #      drag on a work area of H screen pixels is granted min(900, (H-160)/1.25): on a
    #      1080p screen that is 736 units, and the cap lands under the ceiling rather than
    #      on it. Everything is DRAWN 1.25x larger, so the row count drops again.
    #    * It must still be well above the 320 floor. If this shot shows the same rows as
    #      the baseline, the monitor clamp is eating the whole drag and the pairing above
    #      is the thing to re-read — not the formula.
    #
    # WHAT ACTUALLY HAPPENED, measured off the app's own dump on a 1032px work area, kept
    # beside the prediction rather than replacing it — a corrected prediction that erases
    # the miss teaches nobody anything:
    #
    #    100%   sectionCapScreen 872, granted 872, chrome 379, cap 493   (predicted 640)
    #    125%   sectionCapScreen 872, granted 698, chrome 379, cap 320   (the floor)
    #    auto   cap 320                                                  (predicted, exact)
    #
    #  * Every VISIBLE claim held: 925px vs 851px, 21 rows vs 17, the body scrollbar gone,
    #    same order and counts, every sibling card still on screen. The 640 was wrong for
    #    two reasons worth writing down. The drag never gets what it asked for — 900 is
    #    clamped to the 872-unit work area before the cap sees it — and the CHROME is far
    #    bigger than a card-count guess suggests: ten sibling headers plus this card's own
    #    header, two chip strips and its padding come to 379 units, nearly half the stack.
    #    **The ceiling is not the operative bound on a 1080p screen; the chrome is.**
    #  * The 125% shot landed on the branch the prediction named as its own falsifier: 698
    #    granted minus 379 chrome is 319, under the floor, so the floor holds and the
    #    picture is the baseline's 17 rows. That is CORRECT and not a defect — at 125% with
    #    ten cards showing, a 1032px screen has no room left to give, and the widget is
    #    already at its full height. It is also the honest limit of this change: #250's fix
    #    buys real room at 100% and nothing at 125% on a small screen. Raising the floor
    #    globally is the alternative, and the three-class lock forbids it.
    'theme-body-dragged' = @{ Title = 'EQBuddy'
                           Env = @{ EQBUDDY_EXPAND = 'loot' }
                           Set = @{ ContentHeight = 900 } }
    'theme-body-dragged-125' = @{ Title = 'EQBuddy'
                           Env = @{ EQBUDDY_EXPAND = 'loot' }
                           Set = @{ ContentHeight = 900; UiScale = 1.25 } }
    # The GLANCE room. Raids is the Progress theme's only one, and its contract is that it
    # draws a LINE instead of a body — so a picture of it is the only way to see that the
    # 29-row ledger did not come along for the ride.
    # PREDICTION (re-shot after Bevel's ruling, Helm-signed 2026-08-22): the Raids chip lit
    # and still reading the scoreboard "2 / 21"; under the strip ONE line reading exactly
    # "19 left" in the dim summary ink -- the remainder, which is the thing the chip cannot
    # say. No second fraction and no second "Raids": the first shot printed "Raids — 2 / 21"
    # an inch under a chip saying the same, which is one fact twice. No rows, no zone
    # headings, no re-check button. The ↗ on the header is the way to the ledger and is the
    # reason the line is allowed to be a line.
    'theme-inline-raids' = @{ Title = 'EQBuddy'
                           Env = @{ EQBUDDY_EXPAND = 'progress:raids' }
                           Set = @{}
                           # The same two clears 'raids-card' seeds — one witnessed, one
                           # imported — so the line's numerator is a number both shots
                           # agree on and the E2E suite already asserts as 2.
                           Raids = @{
                               'testchar_test|phinigel autropos' = @{
                                   Kills = 3
                                   FirstKill = '2026-07-02T21:15:00'
                                   LastKill = '2026-08-09T22:40:00'
                                   AchievementComplete = $false
                                   TierKills = @{ d2 = 2; open = 1 }
                               }
                               'testchar_test|lord nagafen' = @{
                                   Kills = 0
                                   AchievementComplete = $true
                                   TierKills = @{}
                               }
                           } }
    # Wealth inline is COIN ONLY (Bevel's table, Helm's correction): the four summary
    # lines, no sold ledger, no mote rate. The window's Wealth tab shows all three, so this
    # shot and 'progress-wealth' are deliberately DIFFERENT pictures of one room, and the
    # difference is the ruling.
    # PREDICTION (re-shot after Bevel's ruling): the Wealth chip lit and now reading COIN
    # ONLY -- "Wealth 5p 1g 4s 8c", with the "· 1 mote · 0.9/hr" it used to carry GONE, so
    # the chip matches the body under it. Four lines — Corpses, Merchant sales, per hour /
    # per active hour, and "Last 15m" — and NOTHING else. No "Sold" heading, no sold rows
    # (the window's shot has 24), no motes line. The Progress LAUNCHER line above still
    # carries motes/hr, which is a different surface and stays.
    'theme-inline-wealth' = @{ Title = 'EQBuddy'
                           Env = @{ EQBUDDY_EXPAND = 'progress:wealth' }; Set = @{} }
    # The breakout needs no hook of its own: it shows whenever the widget is minimized and
    # its stat is starred, and both are plain settings. Session scope is the one with the
    # filter strips on it (Target is a different axis and hides them).
    # #182 (Ladylag): the damage-by-ability rows, in the narrow window she had. This is
    # the shot whose rows read ".", ".." and nothing at all.
    'damage-breakout' = @{ Title = 'Damage breakout'
                           Env = @{}
                           Set = @{ Minimized = $true; MiniStats = @('dps'); BreakoutDamageScope = 'session' } }
    # DRA-5192 synthetic replay. Ten seconds, 12 + 6 + 3 = 21 DPS.
    'pet-breakout'    = @{ Title = 'Pet breakout'
                           Env = @{}
                           Fixture = 'eqlog_Testchar_pets.txt'
                           Set = @{ Minimized = $true; MiniStats = @('pet'); BreakoutPetScope = 'fight'
                                    DisabledBreakouts = @('Damage','Healing','Watch','Loot','Buffs','Quests') } }
    # DRA-5192. Only Wolf is still charmed. The clock runs over both pets' damage.
    'pet-charm-clock' = @{ Title = 'Pet breakout'
                           Env = @{}
                           Fixture = 'eqlog_Testchar_petclock.txt'
                           Set = @{ Minimized = $true; MiniStats = @('pet'); BreakoutPetScope = 'session'
                                    DisabledBreakouts = @('Damage','Healing','Watch','Loot','Buffs','Quests') } }
    # 'progress-breakout' RETIRED 2026-08-25. The tab-less 272x125 Progress float is gone
    # (Bevel's fold, Helm-signed): the mini bar's xp chip opens the Progress WINDOW, which
    # has the tabs. Shoot 'progress-card' / 'progress-wealth' / 'progress-faction' /
    # 'raids-card' for that surface instead. Not re-pointed at the window under the old
    # name, because a shot name IS a filename (trap 21) and the old PNG is a picture of a
    # surface that no longer exists.
    'loot-breakout'   = @{ Title = 'Loot breakout'
                           Env = @{}
                           Set = @{ Minimized = $true; MiniStats = @('loot'); BreakoutLootScope = 'session' } }
    'quest-tracker'   = @{ Title = 'Quest Tracker'; Env = @{ EQBUDDY_QUESTS = '1' }; Set = @{} }
    'quest-tracker-all' = @{ Title = 'Quest Tracker'; Env = @{ EQBUDDY_QUESTS = 'all' }; Set = @{} }
    # The Plane of Sky checklist, staged so all three reward states are on one screen:
    # one turned in (offers Reopen), one with every piece held (offers Mark turned in),
    # one part-collected (offers neither). Ticks survive the catalog merge because
    # ApplyDefaultSkyQuestChecklist matches on Id and never touches Acquired.
    'sky-checklist'   = @{ Title = 'Quest Tracker'
                           Env = @{ EQBUDDY_QUESTS = 'sky' }
                           # TWO classes, because the cross-class surfaces are the whole
                           # point of #205/#209/#210 and neither of them draws itself for
                           # one class: the Ready band would list a single row and the
                           # D/R/P summary suppresses itself below two. Shot with one
                           # class, both are invisible and the screenshot proves nothing.
                           Ledger = @{ Classes = @('Warrior', 'Cleric') }
                           Set = @{
                               # Warrior is what the fixture log infers; Cleric rides in
                               # on the ledger above.
                               SkyQuestCompleted = @('Warrior|Azure Ruby Ring')
                               SkyQuestChecklist = @(
                                   @{ Id = 'sky-194'; Acquired = $true }   # turned in
                                   @{ Id = 'sky-195'; Acquired = $true }
                                   @{ Id = 'sky-200'; Acquired = $true }   # every piece held
                                   @{ Id = 'sky-201'; Acquired = $true }
                                   @{ Id = 'sky-202'; Acquired = $true }
                                   @{ Id = 'sky-203'; Acquired = $true }   # part collected
                                   @{ Id = 'sky-050'; Acquired = $true }   # Cleric, ready
                                   @{ Id = 'sky-051'; Acquired = $true }
                                   @{ Id = 'sky-041'; Acquired = $true }   # Cleric, part
                               )
                           } }
    # The same staging, with the state lens ON — the control restored for #205/#209 acts
    # only on OTHER controls, so a shot of it switched off proves nothing.
    'sky-ready'       = @{ Title = 'Quest Tracker'
                           Env = @{ EQBUDDY_QUESTS = 'sky:ready' }
                           Ledger = @{ Classes = @('Warrior', 'Cleric') }
                           Set = @{
                               SkyQuestCompleted = @('Warrior|Azure Ruby Ring')
                               SkyQuestChecklist = @(
                                   @{ Id = 'sky-194'; Acquired = $true }
                                   @{ Id = 'sky-195'; Acquired = $true }
                                   @{ Id = 'sky-200'; Acquired = $true }
                                   @{ Id = 'sky-201'; Acquired = $true }
                                   @{ Id = 'sky-202'; Acquired = $true }
                                   @{ Id = 'sky-203'; Acquired = $true }
                                   @{ Id = 'sky-050'; Acquired = $true }
                                   @{ Id = 'sky-051'; Acquired = $true }
                                   @{ Id = 'sky-041'; Acquired = $true }
                               )
                           } }
    # THE UNLOCKS TAB'S GUIDED DETAIL (DRA-65, Founder ask: "each Unlock needs more guided
    # detail; filter between race and class unlocks").
    #
    # Trap 22 at its purest: this tab has NEVER had a shot, because it exists only in response
    # to two /outputfile dumps and with neither of them staged it is an empty state asking for
    # a command. Everything the guided pass adds — the mover sentences, the kills-to-go
    # estimate, the piece count, the four ↗ doors and the section chip strip that replaced the
    # ComboBox — is unreviewable without all three of the dumps, the faction dump and a live
    # session that actually moved a faction.
    #
    # Staged through the REAL seams, never a back door: the two dumps sit where the game writes
    # them (game/, the Logs folder's parent) and the movers are LOG LINES the app's own tail
    # parses into the per-creature faction ledger. Append-Log gives every appended line ONE
    # timestamp, which is what puts each faction line inside its kill's 3-second reward window
    # — the attribution the pool folds.
    #
    # PREDICTION, written before the shot (trap 23). Four rows, and each is a different arm:
    #   * Coalition of Tradesfolk — the dump spells it "Coalition of Tradefolk" (one letter,
    #     a real disagreement from Hateborne's own pair), so the row proves FactionNames is
    #     doing the fold: standing "1,000 / 2,000 — 1,000 to go", and THREE guided lines —
    #       "Your kills of an orc centurion in West Commonlands moved it +5 each — seen on 3
    #        of your kills."
    #       "Your kills of a Freeport merchant in West Commonlands cost you 10 each — seen on
    #        1 of your kills."
    #       "≈200 more kills of an orc centurion in West Commonlands at +5 each — an estimate
    #        from your own log, not a target."   (1,000 to go ÷ 5 = 200)
    #     West Commonlands because that is the fixture's LAST zone, and the pool is keyed on
    #     the kill zone; both creatures are absent from the fixture, so their counts are the
    #     appended ones and nothing else.
    #   * Knights of Truth — maxed in the dump, so "maxed" and NO estimate.
    #   * Freeport Militia — deliberately NOT in the faction dump, so the existing honesty line
    #     ("not in your faction dump — tell us and we will add the name") stands, with the wiki
    #     door beside it and no arithmetic.
    #   * Obtain Azure Ruby Ring (Warrior) — the Sky checklist's own count: sky-194 ticked and
    #     sky-195 not, so "1 of 2 pieces acquired on the Sky checklist — the Plane of Sky tab has the guide." (worded so since DRA-728 D3) and a
    #     ↗ onto the Plane of Sky tab.
    # So: 4 rows · 4 doors (three wiki, one Sky) · 4 guided sentences · the All | Races |
    # Classes chip strip in the filter row with All selected, and no ComboBox anywhere.
    #
    # SHOT 2026-09-11: the four rows, the four doors, the chip strip and every number above
    # came out exactly as predicted — and the prediction was WRONG in two places that only a
    # picture was going to catch, which is the whole argument for taking one.
    #
    #   1. KNIGHTS OF TRUTH DRAWS TWO MOVERS OF ITS OWN. The fixture log already carries
    #      sixteen "Your faction standing with Knights of Truth has been adjusted by 5" lines
    #      — I predicted "nothing was farmed for it" without grepping the log I was staging
    #      into, which is trap 23 from the other side: the staging was right and my model of
    #      the fixture was not. Two of the sixteen land inside a kill's 3-second reward
    #      window (Orc pawn, Skeleton, one hit each) and the rest are attributed to no kill.
    #      The row is BETTER for it, and it is the maxed rule photographed: nothing left to
    #      divide, so the estimate goes and what your kills DID stays. Six guided sentences
    #      on screen, not four.
    #   2. THE CREATURE NAMES ARE THE PARSER'S, NOT THE LOG'S. "You have slain an orc
    #      centurion!" is pooled as "Orc centurion" — LogParser normalises the article away
    #      and title-cases — so the sentence reads "Your kills of Orc centurion in West
    #      Commonlands", not "of an orc centurion". Worth knowing before anyone predicts one
    #      of these strings again; the unit tests assert the format, and this is where the
    #      real feed's spelling shows up.
    'quest-unlocks'   = @{ Title = 'Quest Tracker'
                           Env = @{ EQBUDDY_QUESTS = 'unlocks' }
                           Dump = @{
                               'Testchar_test-Achievements.txt' = @(
                                   'Untapped Potential: Races'
                                   "I`tRace Unlock - Human (Freeport)"
                                   "I`t`tGet maximum faction with Coalition of Tradesfolk."
                                   "I`t`tGet maximum faction with Knights of Truth."
                                   "I`t`tGet maximum faction with Freeport Militia."
                                   "I`t`tThis achievement will autocomplete if your character was created as a Human."
                                   "I`t`tThis achievement can be bypassed using a Race Unlock Token."
                                   'Untapped Potential: Classes'
                                   "I`tClass Unlock - Warrior"
                                   "I`t`tObtain Azure Ruby Ring."
                               )
                               # The class code in the middle is the real shape
                               # (Hateborne_neriak-ENC-Factions.txt); the finder matches the
                               # SUFFIX, never a segment count.
                               'Testchar_test-WAR-Factions.txt' = @(
                                   "ID`tName`tStandingValue`tPointsToMax"
                                   "229`tCoalition of Tradefolk`t1000`t1000"
                                   "304`tKnights of Truth`t2000`t0"
                               )
                           }
                           Append = @(
                               'You have slain an orc centurion!'
                               'Your faction standing with Coalition of Tradefolk has been adjusted by 5.'
                               'You have slain an orc centurion!'
                               'Your faction standing with Coalition of Tradefolk has been adjusted by 5.'
                               'You have slain an orc centurion!'
                               'Your faction standing with Coalition of Tradefolk has been adjusted by 5.'
                               'You have slain a Freeport merchant!'
                               'Your faction standing with Coalition of Tradefolk has been adjusted by -10.'
                           )
                           Set = @{
                               SkyQuestChecklist = @(
                                   @{ Id = 'sky-194'; Acquired = $true }   # Azure Ring, held
                               )
                           } }
    # ---- DRA-71 D5: the unlock pick, and the row shape P12 gave these rows --------------
    #
    # RE-SHOT 2026-09-13, and 'quest-unlocks' above is a REGRESSION PICTURE of this slice —
    # its rows changed without its staging changing, which is exactly the shot the
    # illustration lock exists to keep honest.
    #
    # PREDICTION for the re-shot 'quest-unlocks', written before the run:
    #   * A NEW BUTTON in the filter row, beside the All | Races | Classes chips, reading
    #     "Any unlock" — nothing is picked, and the face says what the off-state means.
    #   * Coalition of Tradesfolk: the six guided lines become a dim POINTER line reading
    #     "Orc centurion · West Commonlands" and ONE visible sentence, the estimate
    #     ("≈200 more kills of Orc centurion in West Commonlands at +5 each…"). The two
    #     mover sentences are on the row's HOVER and are not in the picture — a tooltip is
    #     its own top-level window and PrintWindow does not composite one (trap 79's
    #     neighbour). Stated rather than staged: 'shell-helper-unlocks' below is where the
    #     new control is photographed, and the movers' own wording is asserted in
    #     UnlockGuidanceTests.
    #   * Knights of Truth: a pointer line and NO sentence under it. It is maxed, so there
    #     is nothing left to divide and no estimate — the one row in the picture that shows
    #     what P12 does to a row whose evidence is all prose.
    #   * Freeport Militia: unchanged and still silent. Not in the faction dump, so no
    #     mover, no pointer, no hover — absence of evidence stays silence (trap 73).
    #   * Obtain Azure Ruby Ring: unchanged. "1 of 2 pieces acquired on the Sky checklist" is a QUANTITY and stays
    #     on the row; the Sky shape has no creature and so draws no pointer.
    #
    # 'quest-unlocks-picked' — the SAME tab with a pick made. A second race is added to the
    # dump for this shot only, because a filter with one row to filter cannot be seen doing
    # anything: the pick names Human (Freeport), so Barbarian is hidden and the tab SAYS so.
    #
    # PREDICTION: the face reads "Human (Freeport)" (one pick is always named, never
    # counted); the Races section draws Human (Freeport) alone with the note "1 more unlock
    # is hidden by your pick. Untick them all to see every one." above it; and the CLASSES
    # section is untouched — Warrior is still there, with no note over it, because the pick
    # names nothing in that section. That last one is the whole argument for one flat list
    # of subject names, and it is the half a screenshot can actually show.
    # SHOT 2026-09-13: every prediction above came out as written, on both pictures — the
    # "Any unlock" face in the filter row, the two pointer lines, Knights of Truth's pointer
    # with no sentence under it, Freeport Militia still silent, the piece count still on the
    # row, the hidden note over a Races section of one, and the Classes section untouched.
    #
    # TWO THINGS THE PREDICTION DID NOT NAME, both correct and both worth knowing:
    #   1. The TAB BADGE on 'quest-unlocks-picked' reads "Unlocks 0 / 3" — all three, not the
    #      one in view. That is right: the badge is progress and the pick is a view, and a
    #      badge that moved when you filtered would be the window telling you that you had
    #      un-unlocked something.
    #   2. Knights of Truth's top raiser is "Orc pawn", not the Orc centurion the sibling row
    #      names. The 2026-09-11 note above recorded that the FIXTURE already carries sixteen
    #      Knights of Truth lines and that two of them land inside a kill's reward window;
    #      the pointer is naming the better of those two. The row is the picture's best
    #      argument for P12 — maxed, nothing to divide, and what your kills DID is one hover
    #      away instead of two sentences wide.
    'quest-unlocks-picked' = @{ Title = 'Quest Tracker'
                           Env = @{ EQBUDDY_QUESTS = 'unlocks' }
                           Dump = @{
                               'Testchar_test-Achievements.txt' = @(
                                   'Untapped Potential: Races'
                                   "I`tRace Unlock - Human (Freeport)"
                                   "I`t`tGet maximum faction with Coalition of Tradesfolk."
                                   "I`t`tGet maximum faction with Knights of Truth."
                                   "I`tRace Unlock - Barbarian"
                                   "I`t`tGet maximum faction with Rallosian Army."
                                   'Untapped Potential: Classes'
                                   "I`tClass Unlock - Warrior"
                                   "I`t`tObtain Azure Ruby Ring."
                               )
                               'Testchar_test-WAR-Factions.txt' = @(
                                   "ID`tName`tStandingValue`tPointsToMax"
                                   "229`tCoalition of Tradefolk`t1000`t1000"
                                   "304`tKnights of Truth`t2000`t0"
                               )
                           }
                           Append = @(
                               'You have slain an orc centurion!'
                               'Your faction standing with Coalition of Tradefolk has been adjusted by 5.'
                               'You have slain an orc centurion!'
                               'Your faction standing with Coalition of Tradefolk has been adjusted by 5.'
                               'You have slain an orc centurion!'
                               'Your faction standing with Coalition of Tradefolk has been adjusted by 5.'
                           )
                           Set = @{
                               UnlockPicks = @{ 'testchar_test' = @('Human (Freeport)') }
                               SkyQuestChecklist = @(
                                   @{ Id = 'sky-194'; Acquired = $true }
                               )
                           } }
    # The #243 leftover bands plus the inventory import report (Hateborne, 2026-09-03),
    # staged through the real seam: a dump beside the log and the game's own announcement.
    # PREDICTED before shooting (trap 23): Ready band "— 2" (WAR Belt of the Four Winds,
    # CLR Necklace of Resolution); report "1 Sky reward marked turned in" naming
    # Enchanter · Ivory Mask (the dump holds the finished reward, its class unplayed);
    # band A "No longer needed — 1" (Azure Ring — its one Sky wanter is the completed
    # Azure Ruby Ring); band B "Other classes still want — 1" (Silken Strands — Monk
    # only, and Monk is not played); and BOTH ⧉ copy buttons above the bands.
    'sky-leftovers'   = @{ Title = 'Quest Tracker'
                           Env = @{ EQBUDDY_QUESTS = 'sky' }
                           Ledger = @{ Classes = @('Warrior', 'Cleric') }
                           Dump = @{ 'Testchar_test-Inventory.txt' = @(
                               "Location`tName`tID`tCount`tSlots"
                               "General 1-Slot1`tAzure Ring`t0`t1`t10"
                               "General 1-Slot2`tSilken Strands`t0`t1`t10"
                               "Bank1-Slot1`tIvory Mask`t0`t1`t10"
                           ) }
                           Append = @('Outputfile Complete: Testchar_test-Inventory.txt')
                           Set = @{
                               SkyQuestCompleted = @('Warrior|Azure Ruby Ring')
                               SkyQuestChecklist = @(
                                   @{ Id = 'sky-194'; Acquired = $true }
                                   @{ Id = 'sky-195'; Acquired = $true }
                                   @{ Id = 'sky-200'; Acquired = $true }
                                   @{ Id = 'sky-201'; Acquired = $true }
                                   @{ Id = 'sky-202'; Acquired = $true }
                                   @{ Id = 'sky-203'; Acquired = $true }
                                   @{ Id = 'sky-050'; Acquired = $true }
                                   @{ Id = 'sky-051'; Acquired = $true }
                                   @{ Id = 'sky-041'; Acquired = $true }
                               )
                           } }
    # The same staging with all three bands FOLDED (sky:folded — a screenshot-only hook,
    # because the fold is session-only by design and has no settings backing; trap 22).
    # PREDICTED: three one-line RaisedBrush boxes reading "Ready to turn in — 2",
    # "No longer needed — 1", "Other classes still want — 1", chevrons pointing right.
    'sky-folded'      = @{ Title = 'Quest Tracker'
                           Env = @{ EQBUDDY_QUESTS = 'sky:folded' }
                           Ledger = @{ Classes = @('Warrior', 'Cleric') }
                           Dump = @{ 'Testchar_test-Inventory.txt' = @(
                               "Location`tName`tID`tCount`tSlots"
                               "General 1-Slot1`tAzure Ring`t0`t1`t10"
                               "General 1-Slot2`tSilken Strands`t0`t1`t10"
                           ) }
                           Append = @('Outputfile Complete: Testchar_test-Inventory.txt')
                           Set = @{
                               SkyQuestCompleted = @('Warrior|Azure Ruby Ring')
                               SkyQuestChecklist = @(
                                   @{ Id = 'sky-194'; Acquired = $true }
                                   @{ Id = 'sky-195'; Acquired = $true }
                                   @{ Id = 'sky-200'; Acquired = $true }
                                   @{ Id = 'sky-201'; Acquired = $true }
                                   @{ Id = 'sky-202'; Acquired = $true }
                                   @{ Id = 'sky-203'; Acquired = $true }
                                   @{ Id = 'sky-050'; Acquired = $true }
                                   @{ Id = 'sky-051'; Acquired = $true }
                                   @{ Id = 'sky-041'; Acquired = $true }
                               )
                           } }
    # sky-ready's staging with Cleric's unlock already complete (Hateborne, 2026-09-03).
    # PREDICTED: the Ready view's CLR — Necklace of Resolution row carries "Cleric
    # already unlocked — turn in for the item only" and the WAR row does not.
    'sky-ready-unlocked' = @{ Title = 'Quest Tracker'
                           Env = @{ EQBUDDY_QUESTS = 'sky:ready' }
                           Ledger = @{ Classes = @('Warrior', 'Cleric')
                                       UnlockedClasses = @('Cleric') }
                           Set = @{
                               SkyQuestCompleted = @('Warrior|Azure Ruby Ring')
                               SkyQuestChecklist = @(
                                   @{ Id = 'sky-194'; Acquired = $true }
                                   @{ Id = 'sky-195'; Acquired = $true }
                                   @{ Id = 'sky-200'; Acquired = $true }
                                   @{ Id = 'sky-201'; Acquired = $true }
                                   @{ Id = 'sky-202'; Acquired = $true }
                                   @{ Id = 'sky-203'; Acquired = $true }
                                   @{ Id = 'sky-050'; Acquired = $true }
                                   @{ Id = 'sky-051'; Acquired = $true }
                                   @{ Id = 'sky-041'; Acquired = $true }
                               )
                           } }
    # The Epic tab's per-class master check (#138, restored for #210). Two classes, so
    # the band is visibly PER CLASS rather than a single header that could be anything.
    #
    # RESTAGED AND SPLIT 2026-09-11 (DRA-41), and the split is the finding. One frame used
    # to carry BOTH claims — "the band is per CLASS" (two bands) and "a complete class's
    # rows are locked and LOOK locked" (its rows on screen). A guided class is one tall
    # group where the classic tab drew short sections, so expanding the complete class now
    # pushes the other class's band off the bottom of a window with no size hook. Keeping
    # one frame would have meant a picture that no longer shows what the recipe says it
    # shows, which is trap 22's other half and exactly what happened to
    # shell-quests-sky-guide when folding landed.
    #
    # A guided epic group's fold key is its GUIDE ID — it has no reward key to fold under.
    #
    # 'epic-checklist' — THE LOCKED ROWS. One class, expanded.
    #   PREDICTED before the re-shoot (trap 23):
    #   * A "Cleric" band with a "Reopen" button — the complete state of the master check.
    #   * ONE heading where the classic tab drew one per section: "Cleric · Epic 1.0  0/20",
    #     and under it the NEXT card and the stage heading "Cleric Epic Quest" (the page has
    #     no sub-headings, so the run is named for the quest rather than "Checklist").
    #   * Its rows DIMMED and unclickable, each one's hover saying Cleric's epic is marked
    #     complete. Dimmed and not merely disabled: the CheckBox style carries no disabled
    #     visual, so IsEnabled alone reads as live and silently ignores clicks (trap 17).
    #   * The flag is written DIRECTLY, so Cleric reads "complete" at 0/20 — a state the
    #     app itself never produces, because the real MarkComplete ticks every row on its
    #     way in. It is here to photograph the locked rows; do not read the count as
    #     evidence of anything.
    'epic-checklist'  = @{ Title = 'Quest Tracker'
                           Env = @{ EQBUDDY_QUESTS = 'epic' }
                           Ledger = @{ Classes = @('Cleric') }
                           Set = @{ EpicQuestCompleted = @('Cleric')
                                    GuideExpanded = @('epic-cleric') } }
    # 'epic-checklist-classes' — THE BAND IS PER CLASS. Two classes, NOTHING expanded, which
    #   is also the state a player lands on.
    #   PREDICTED before shooting (trap 23): two bands and two headings, in four lines —
    #   "Cleric" + "Reopen" over "Cleric · Epic 1.0  0/20", then "Warrior" + "Mark as
    #   complete" over "Warrior · Epic 1.0  0/30". Alphabetical, so Cleric leads. That is
    #   the claim this row exists for: completion is per CLASS and never per section, so the
    #   control cannot ride a group heading the way the Sky turn-in does.
    #   THIS FRAME IS ALSO THE 2026-09-11 SMOKE DEFECT, STAGED: Warrior's band is green and
    #   its heading reads 0/30, which is exactly the pair the Founder read as a claim that
    #   the epic was done. The verb is what separates them now — "Mark as complete" is an
    #   offer, "Reopen" above it is the completed one. The green did not move (per the
    #   DRA-59 ruling) and neither did the progress row that carries the real state.
    'epic-checklist-classes' = @{ Title = 'Quest Tracker'
                           Env = @{ EQBUDDY_QUESTS = 'epic' }
                           Ledger = @{ Classes = @('Warrior', 'Cleric') }
                           Set = @{ EpicQuestCompleted = @('Cleric') } }
    # The collapsed HUD with EVERY cell up — the only way to see all the icons at once,
    # and the surface that is on screen for the whole session. Its icons were glyphs
    # until Gate 5c; a glyph that fails to render is a blank here and nowhere else.
    #
    # PREDICTION, rewritten BEFORE the re-shoot (trap 23), for Surface A / SA-1 and
    # AMENDED FOR DRA-81. The seed below names nine keys, and it is now a STATEMENT rather
    # than a pre-promotion profile being migrated under the shot: `HudStatStarsRestored`
    # stands the restore pass down, so what is seeded is what draws. 'hps' is deliberately
    # not among them — see the note above `mini-bar`. So expect, left to right:
    #   * the METRIC ROW first: the character name slot ("Testchar"), a Swords + dps
    #     reading, and a Chart + %/hr reading. Three slots, because two of the three
    #     metric ★s are set and 'hps' is not.
    #   * then SEVEN starred cells in MiniBarPresentation.Order: kills, pet, procs, loot,
    #     motes, money, deaths. dps and xp are NOT among them — they draw up on the row,
    #     and a duplicate of either is the bug this prediction exists to catch.
    #   * hairline dividers between all ten, none after the last.
    # The three metric slots are FIXED WIDTH (HudGlance), so the bar's width must not
    # change between takes of the same seed — a wobble there is trap 12 arriving.
    #
    # AMENDED FOR DRA-72, and it is a WIDTH amendment: the XP slot's reserved box went from
    # 66 to 76 (the '%' and '/' out-measure a rate string's leading spaces, and a four-digit
    # rate was trimming), so this row is ten units wider than the same row on the old build.
    # **The PNG's total width is NOT a clean measure of that**, which is worth saying out
    # loud before somebody subtracts two numbers: three of this bar's cells re-derive from
    # the fixture's own elapsed time on every take (procs "N.N/min", motes "N · N.N/hr",
    # coin), so 907x40 on 2026-09-07 and 889x40 today differ by the CELLS as well. The shot
    # that isolates the slot is `mini-bar-chips` — its four cells are plain counts, and it
    # moved 628 -> 638, exactly the ten.
    # RE-SHOT 2026-09-13, 889x40: every element of the OE-7 prediction below held — Testchar,
    # 13 dps, 14.5%/hr, then kills/pet/procs/loot/motes/money/deaths, DPS + XP%/hr + PET +
    # LOOT bordered, no divider after the last, no duplicate of any promoted number. There is
    # no hps slot here and that is the point of the pair. Until DRA-81 that was because the
    # fixture is melee and the slot decided for itself; it is now because this seed does not
    # star 'hps'. Same picture, and the reason it is the right picture is stronger — it is a
    # choice a player could make rather than a state the staging had to avoid. See
    # `mini-bar-healing` for the row that carries one.
    #
    # AMENDED FOR OE-7, and the last line above is the one that moved: **the divider is no
    # longer between all ten.** Every cell whose stat owns a floating window is an expansion
    # chip now — button chrome, no divider — because the ✕ on a float stopped writing
    # `DisabledBreakouts` and the chip is the only way back. So expect DPS, XP%/hr, PET and
    # LOOT bordered, and KILLS, PROCS, MOTES, MONEY and DEATHS as plain cells with hairline
    # dividers, none after the last. Re-shot 2026-09-07 at 907x40 and every element held,
    # including the width: the trio is still fixed-width, and a chip's border adds no
    # measured jitter because it is a constant.
    #
    # AMENDED FOR DRA-81 (the Founder LOCK), and the amendment is one dropped key: 'hps'
    # left this seed. Every slot on the metric row is a ★ now — nothing is "always on" and
    # nothing arrives from the log — so a seeded 'hps' would have drawn an HPS slot reading
    # "0 hps" here, and this shot and `mini-bar-healing` would have become two PNGs of one
    # picture differing only in a number. **A seeded MiniStats IS the row now**, which is
    # why 'dps' and 'xp' had to be stated in every bar shot below that had been relying on
    # them being unswitchable. Nothing about the committed PNGs changed: the row is the same
    # three elements it has always been.
    'mini-bar'        = @{ Title = 'EQBuddy'
                           Env = @{}
                           # Every breakout OFF: starring dps/hps/pet/loot while minimized
                           # is exactly what opens those windows, and the capture matches
                           # on title — so without this it photographs a breakout instead.
                           # EVERY kind in BreakoutKind, and the list has to grow with the
                           # enum: Progress joined it on 2026-08-19 and was not added here,
                           # so this shot silently stopped photographing the mini bar and
                           # started photographing the Progress breakout — same title, real
                           # window, wrong feature (trap 24). Re-running it would have
                           # overwritten a correct committed screenshot with that.
                           Set = @{ Minimized = $true
                                    DisabledBreakouts = @('Damage','Healing','Pet','Watch','Loot','Buffs')
                                    MiniStats = @('kills','dps','pet','procs','loot','motes','money','xp','deaths') } }
    # THE SAME BAR WITH HPS TICKED, which is the one state `mini-bar` cannot photograph:
    # that seed does not star 'hps', so its row is name · DPS · XP%/hr.
    #
    # **WHAT MAKES THE PAIR SINCE DRA-81 IS THE ★, NOT THE LOG.** Under DRA-72 these two
    # differed by three heals: the slot ARRIVED when healing out-weighed damage across a
    # ~30 s window, so the only way to photograph it was to stage the session. The Founder
    # LOCK deleted that rule — the slot is here because 'hps' is in this seed and for no
    # other reason — so the difference between the two PNGs is now exactly the difference
    # between the two tick boxes, which is the thing a reader is being shown.
    #
    # The heals STAY, and they are no longer staging the slot's membership: they are what
    # puts a real number in it. `Add-LogLines` stamps every appended line with ONE
    # timestamp. Without them this shot would be `mini-bar` plus "0 hps" — a correct
    # picture of the feature and a poor illustration of it.
    #
    # **The two shots are a PAIR**: one row narrower, one row wider, one key apart. A single
    # shot of the wide row would prove the slot draws and say nothing about what it cost the
    # bar's width, which is the half trap 12 is about — and since DRA-81 the pair also shows
    # the only thing that can ever change that width, which is the player ticking a box.
    #
    # PREDICTION, written before the capture (trap 23). The metric row reads name
    # ("Testchar") · Swords + "N dps" · **Heal + "N hps"** · Chart + "N.N%/hr" — FOUR slots
    # where `mini-bar` has three. `HudGlancePet` is unset here exactly as it is there, so the
    # pet chip is still a starred CELL and the seven cells that follow are the same seven in
    # the same order. So this PNG is WIDER than `mini-bar.png` by one metric slot plus its
    # gap, and that difference IS the acceptance criterion; every other element must be
    # identical. The hps reading will be small — the denominator is the fixture's whole
    # session of combat seconds and the three heals are one moment — and a small number is
    # the correct picture rather than a staging failure: the SLOT is what this shot is about.
    'mini-bar-healing' = @{ Title = 'EQBuddy'
                           Env = @{}
                           Set = @{ Minimized = $true
                                    DisabledBreakouts = @('Damage','Healing','Pet','Watch','Loot','Buffs')
                                    MiniStats = @('kills','dps','hps','pet','procs','loot','motes','money','xp','deaths') }
                           # Outgoing heals, the game's own wording — the same lines the E2E
                           # row uses, so the two harnesses are staging one state rather than
                           # two things that look alike.
                           AppendLive = @(
                               'You healed Grimwold for 9000 hit points by Light Healing.'
                               'You healed Grimwold for 9000 hit points by Light Healing.'
                               'You healed Grimwold for 9000 hit points by Light Healing.') }
    # SHOT 2026-09-13, 991x40, and the prediction held in every element: Testchar · Swords
    # "13 dps" · **Heal "34 hps"** · Chart "14.2%/hr", then the same seven cells in the same
    # order (82 kills, 1.6 dps pet, 0/min procs, 39 loot, "1 · 0.9/hr" motes, 5p 1g 4s 8c,
    # 0 deaths) and the ↗ / ✕. 991 against `mini-bar`'s 889 is one metric slot plus its gap.
    # The hps reading is a real number rather than the near-zero the prediction allowed for —
    # the three heals are large and the denominator is combat seconds, not wall time.
    # THE UNDER-BAR PANEL (OE-1). Its own window, so it is shot by its own title: the bar
    # ABOVE it is `mini-bar`'s picture and the two are separate windows on purpose — a panel
    # drawn inside the widget would resize a SizeToContent always-on-top window on a hover,
    # which is trap 12 / #173's exact mechanism.
    #
    # **Only the two TARGETS are shot, not the four MODES.** A peek and a pin render the
    # identical panel — that is what makes lock 4 a state rather than a look — so a
    # `hud-expand-peek` beside a `hud-expand-pinned` would be two committed PNGs of one
    # picture, which is worse than none: it reads as coverage of a distinction neither can
    # see. The mode is asserted from the dump instead (`hudExpandMode`, HudExpandTests).
    #
    # PREDICTION, written before the shot (trap 23):
    #   * `hud-expand-dps` — a rounded panel with a hairline edge: Swords vector, "Your
    #     damage", ⧉ and ✕ on the header row; a dim "Session · Nm in combat · N dps"
    #     subtext; then up to FIVE damage bar rows off the melee fixture, each "total ·
    #     rate dps", and a dim "…and N more — ⧉ for the full list" if the session has more
    #     than five sources.
    #   * `hud-expand-progress` — a Chart vector, "Progress", and the Progress LAUNCHER
    #     line as the subtext (xp %, coin, motes/hr where there are motes); then the
    #     Experience room's own summary lines. Not bar rows: the glance, because the ⧉ here
    #     opens the Progress WINDOW and rebuilding its rooms in a panel is the tab-less
    #     float the 2026-08-25 fold retired.
    # A panel that is all empty-state text on either shot is a staging bug until proven
    # otherwise, not a feature — the fixture has both damage and experience in it.
    'hud-expand-dps'  = @{ Title = 'EQBuddy HUD Panel'
                           Env = @{ EQBUDDY_HUDEXPAND = 'dps' }
                           # Every breakout OFF for the same reason `mini-bar` does it: a
                           # float auto-shows while minimized and would sit over the panel.
                           # The list has to grow with BreakoutKind (trap 30).
                           Set = @{ Minimized = $true
                                    DisabledBreakouts = @('Damage','Healing','Pet','Watch','Loot','Buffs')
                                    MiniStats = @('kills','loot','dps','xp') } }
    # 2026-09-29, the player's own type colour (Options -> Look -> "Damage & healing
    # colours"). The same panel as 'hud-expand-dps' with Melee PICKED as magenta, staged
    # through the real setting (KindColours) so the pick travels the one palette producer.
    # PREDICTION, written before the capture: the fixture's last pull draws three rows,
    # Stinging Swarm V (DoT) 37 / Kick 26 / Crush 25; the Crush square, its bar and the Melee
    # segment + legend square in the strip are MAGENTA, while DoT stays violet (#9B86D6) and
    # Skills orange (#E8743B). A picture where every row went magenta is the defect.
    'hud-expand-dps-picked' = @{ Title = 'EQBuddy HUD Panel'
                           Env = @{ EQBUDDY_HUDEXPAND = 'dps' }
                           Set = @{ Minimized = $true
                                    DisabledBreakouts = @('Damage','Healing','Pet','Watch','Loot','Buffs')
                                    MiniStats = @('kills','loot','dps','xp')
                                    KindColours = @{ Melee = '#E040FB' } } }
    'hud-expand-progress' = @{ Title = 'EQBuddy HUD Panel'
                           Env = @{ EQBUDDY_HUDEXPAND = 'progress' }
                           Set = @{ Minimized = $true
                                    DisabledBreakouts = @('Damage','Healing','Pet','Watch','Loot','Buffs')
                                    MiniStats = @('kills','loot','dps','xp') } }
    # THE FOUR PANELS OE-7 ADDED. `HudExpandTarget` went from three members to seven, so
    # every floating-window kind can be summoned back from a chip and the ✕ on a float can
    # stop writing `DisabledBreakouts`. Three of them draw a body nothing else in this file
    # photographs, and an unreviewable surface reads as reviewed (trap 22).
    #
    # See pet-breakout for the by-name list shared with the Pet peek. The
    # hudExpandBody dump in HudExpandTests checks which meter the peek draws.
    #
    # PREDICTIONS, written before the first run (trap 23):
    #   * `hud-expand-loot` — Bag vector, "Loot", ↗ and ✕; subtext "Session · 39 items ·
    #     15 kinds" off the melee fixture; FIVE bar rows, most-picked-up first, each value a
    #     bare count with the gauge a share of the biggest; then "…and 10 more — ↗ for the
    #     full list". It is the UNCONFIGURED top slice on purpose: the float carries the view
    #     and sort strips (lock 6), and a peek with a second axis the player can see but not
    #     change would be a state with no switch.
    #   * `hud-expand-watch` — Target vector, "Watch list"; the same three seeded rules as
    #     `watch-solo`, all of which the fixture matches, so "Session · 3 pinned rules ·
    #     N total" and THREE rows with "count · N.N/hr", no overflow line. `TrackedRules` is
    #     seeded and `DefaultRulesVersion` pinned for the reason `HudBarTests` gives: the
    #     built-ins ship PINNED, so letting them apply would make the row count track however
    #     many the current version happens to carry rather than what this shot is about.
    #   * `hud-expand-buffs` — Timer vector, "Buff set"; subtext "8 buffs up"; FIVE rows,
    #     SOONEST TO FADE FIRST, which is the opposite order to every other panel here (the
    #     rest are biggest-first, and the urgent buff is the one with the least left). Off
    #     `buffs-card`'s own eight-buff staging that means Insight, Brilliance, Spirit of Ox,
    #     Symbol of Pinzarn, Valor — each face a countdown with " est", each gauge nearly
    #     FULL because these have just landed and the gauge draws what is LEFT — then
    #     "…and 3 more — ↗ for the full list".
    # A panel that is all empty-state text on any of the three is a staging bug until proven
    # otherwise: the fixture has loot, the rules match it, and the appended lines land buffs.
    #
    # The panel is ONE fixed width (300) as of OE-7, so all five `hud-expand-*` shots must
    # come back the same width. A difference between them is trap 12 arriving — the buff
    # countdown is what forced the fixed width, since a content-driven one would resize an
    # always-on-top window once a second.
    #
    # SHOT 2026-09-07. All five came back 300 wide, which is the fixed-width claim holding.
    #   * `hud-expand-loot` 300x201 — every element of the prediction held, numbers included:
    #     "Session · 39 items · 15 kinds", Bone Chips 11 / Spider Silk 8 / Spider Legs 4 /
    #     Ruined Cat Pelt 3 / Chunk of Meat 2, then "…and 10 more — ↗ for the full list".
    #   * `hud-expand-watch` 300x133 — "Session · 3 pinned rules · 30 total" and exactly the
    #     three seeded rules, biggest first, each "N.N/hr  count". No overflow line, as
    #     predicted, because three rules cannot reach the five-row cap.
    #   * `hud-expand-buffs` 300x201 — "8 buffs up", five rows, " est" on every face, gauges
    #     nearly full, "…and 3 more". **The ORDER was mispredicted and the code is right:**
    #     the five are Brilliance and Insight (both 39:52), Spirit of Ox and Symbol of Pinzarn
    #     (both 44:52), then Health (53:52) — Valor is in the "3 more" because it ties Health
    #     at 53:52 and loses the alphabetical tiebreak. The prediction listed Valor fifth off
    #     the per-buff durations quoted in `buffs-card`'s own comment, which are that shot's
    #     PREDICTION rather than what it captured; its recorded result already says the first
    #     clock came back 39:51 instead. **A prediction copied from another prediction is not
    #     a prediction** — read the result line, not the expectation above it.
    # `hud-expand-dps` and `-progress` were re-shot in the same pass (300x201 and 300x132)
    # because the fixed width changes them: both were previously content-sized inside the old
    # 260–340 band. Contents unchanged.
    'hud-expand-loot' = @{ Title = 'EQBuddy HUD Panel'
                           Env = @{ EQBUDDY_HUDEXPAND = 'loot' }
                           Set = @{ Minimized = $true
                                    DisabledBreakouts = @('Damage','Healing','Pet','Watch','Loot','Buffs')
                                    MiniStats = @('kills','loot','dps','xp') }
                           # **THE TARGET IS STAGED, and the first run is why.** Left alone
                           # this came back byte-identical to `hud-expand-loot-notarget`: the
                           # fixture's trailing lines are past `TargetLinger` (45s from the
                           # log's last event), so the session ends with no target at all and
                           # two shots photographed one state. `ConsiderRx`'s exact shape —
                           # a /consider is a target for the same 45 seconds a finished fight
                           # is, and it is the affordance the peek's own empty line names.
                           # "a giant spider" is a creature the fixture actually killed, so
                           # the OBSERVED half of the row list is real session data rather
                           # than a name the wiki has to answer for (trap 23).
                           AppendLive = @(
                               'a giant spider scowls at you, ready to attack -- what would you like your tombstone to say? (Lvl: 12)') }
    # OE-9 lock 2's OTHER empty state, and the one nothing else in this file can reach: with
    # no target the peek asks for one rather than falling back to the session. `ShowTargetDrops
    # = $false` is what stages it — the same gate the float's Target view passes through — so
    # the picture does not depend on where in the fixture's pull the replay settles (trap 51's
    # lesson one door over: a shot whose state is inherited is a shot of whatever ran before).
    # PREDICTION: Bag vector, "Loot", ↗ and ✕; a dim "No target" subtext; ONE dim line,
    # "Select a target — /consider a creature to see its drops here."; no rows, no overflow
    # line. A picture with loot rows on it is the session fallback the lock forbids.
    'hud-expand-loot-notarget' = @{ Title = 'EQBuddy HUD Panel'
                           Env = @{ EQBUDDY_HUDEXPAND = 'loot' }
                           Set = @{ Minimized = $true
                                    DisabledBreakouts = @('Damage','Healing','Pet','Watch','Loot','Buffs')
                                    MiniStats = @('kills','loot','dps','xp')
                                    ShowTargetDrops = $false } }
    'hud-expand-watch' = @{ Title = 'EQBuddy HUD Panel'
                           Env = @{ EQBUDDY_HUDEXPAND = 'watch' }
                           Set = @{ Minimized = $true
                                    DisabledBreakouts = @('Damage','Healing','Pet','Watch','Loot','Buffs')
                                    MiniStats = @('kills','loot','dps','xp')
                                    DefaultRulesVersion = 2147483647
                                    TrackedRules = @(
                                        @{ Id = 'shot-spider'; Name = 'Spider parts'
                                           Pattern = 'Spider'; Kind = 0 }
                                        @{ Id = 'shot-bone'; Name = 'Bone chips'
                                           Pattern = 'Bone Chips'; Kind = 0 }
                                        @{ Id = 'shot-kills'; Name = 'Giant spiders'
                                           Pattern = 'giant spider'; Kind = 1 }
                                    ) } }
    'hud-expand-buffs' = @{ Title = 'EQBuddy HUD Panel'
                           Env = @{ EQBUDDY_HUDEXPAND = 'buffs' }
                           Set = @{ Minimized = $true
                                    DisabledBreakouts = @('Damage','Healing','Pet','Watch','Loot','Buffs')
                                    MiniStats = @('kills','loot','dps','xp') }
                           # `buffs-card`'s staging verbatim — one producer for one set of
                           # eight buffs, so the roster and the peek cannot be photographed
                           # against different sessions and read as disagreeing.
                           AppendLive = @(
                               'Sanctari begins casting Insight.'
                               'Your mind fills with wisdom.'
                               'Sanctari begins casting Brilliance.'
                               'Your mind clears.'
                               'Sanctari begins casting Spirit of Ox.'
                               'You feel the spirit of ox enter you.'
                               'Sanctari begins casting Symbol of Pinzarn.'
                               'The symbol of Pinzarn flashes before your eyes.'
                               'Sanctari begins casting Valor.'
                               'You feel valorous.'
                               'Sanctari begins casting Health.'
                               'You feel healthy.'
                               "Sanctari begins casting Riftwind's Protection."
                               'Your skin glows with a pale greenish tint.'
                               'Sanctari begins casting Aegolism.'
                               'You are filled with the power of Aegolism.') }
    # ============================ OE-9: THE REST OF THE TRAY ==========================
    # `HudExpandTarget` went from seven members to eleven — the signed #389 plan's
    # four-target carve of the minimized bar. Four surfaces that nothing else in this file
    # photographs, so four shots (trap 22: a surface with no fixture state cannot be
    # reviewed and reads as reviewed anyway).
    #
    # **THERE IS NO `hud-expand-deaths` ROW, AND ITS PNG IS GONE WITH IT.** A Deaths target,
    # peek and shot were built, shot and then stripped on Helm's 2026-09-07 sign of #400 —
    # the Deaths gate, "#389 Deaths OUT stands". A recipe for a surface that no longer
    # exists stops the batch at that row under `$ErrorActionPreference = 'Stop'` (trap 53),
    # and a committed capture with no recipe is exactly what the illustration lock forbids,
    # so both halves left together. The deaths CELL still draws on the bar; `mini-bar` and
    # `world-travels` are where it and its star are photographed.
    #
    # **`hud-expand-procs` is STAGED rather than inherited, because the fixture has none.** A
    # `grep` for "feels alive with power" (the item-proc line `ItemProcRx` matches) comes
    # back ZERO — so left alone it would be one more picture of the empty-state layout
    # `hud-expand-watch` already covers, which is the reviewable half missing exactly where
    # the new code is. `AppendLive` supplies the lines.
    #
    # PREDICTIONS, written before the first run (trap 23) — each number grepped out of the
    # fixture rather than assumed:
    #   * `hud-expand-kills` — Skull vector, "Kills"; subtext "Session · 82 kills · N.N/hr"
    #     (the mini bar's own Kills cell reads 82 in `mini-bar-chips`' recorded result, so
    #     this is a cross-check as well as a prediction); FIVE bar rows, biggest first, each
    #     value a bare count, then "…and N more — ↗ for the full list".
    #   * `hud-expand-money` — Coin vector, "Coin"; subtext "Session · <coin> · <coin>/hr";
    #     FOUR rows and no fifth — Looted / Sold to vendors / Total / Per hour — with NO
    #     gauge on any of them, because this is one figure broken into its parts rather than
    #     a ranking. There is coin: thirty "You receive N silver … from the corpse" lines.
    #   * `hud-expand-motes` — Sparkle vector, "Motes"; ONE row, "Mote of Infinitesimal
    #     Potential", because the fixture carries exactly one mote line. Its gauge is full
    #     (it is the only tier) and the subtext carries #154's potency/hr.
    #   * `hud-expand-procs` — Bolt vector, "Weapon procs"; ONE row for the staged
    #     "Polished Mithril Mask (Exaltation)" proc, "×1 · N/min · 0 dmg" — zero damage
    #     because the staged line has no damage line behind it, which is a true state and
    #     the honest thing to photograph rather than faking a hit.
    # A panel that is all empty-state text on any of the four is a staging bug until proven
    # otherwise.
    #
    # SHOT 2026-09-07. All came back 300 wide, which is the fixed-width claim still holding
    # at eleven targets. Three predictions held exactly and TWO STAGINGS WERE WRONG, which
    # is the whole return on writing them down:
    #   * `hud-expand-kills` 300x201 — held. "Session · 82 kills · 74.6/hr"; Puma 21, Orc
    #     pawn 17, Giant spider 15, Skeleton 10, Asp 5; "…and 8 more — ↗ for the full list".
    #     The 82 cross-checks `mini-bar-chips`' own recorded Kills cell.
    #   * `hud-expand-money` 300x137 — held, including the no-gauge call: "Session · 5p 1g 4s
    #     8c · 4p 6g 8s 3c/hr" over Looted 1p 3g 4s 1c / Sold to vendors 3p 8g 7c / Total /
    #     Per hour, four rows and no fifth.
    #   * `hud-expand-motes` 300x89 — held. One row, full gauge, "Session · 1 · 0.9/hr · 0.9
    #     potency/hr".
    #   * `hud-expand-procs` — **WRONG TWICE, and both were staging.** (1) The proc line alone
    #     gave "0 procs · 0/min · 0 dmg": it only NAMES the vehicle, and a proc is recorded
    #     when spell damage arrives whose spell was never cast. (2) Adding a bare "points of
    #     non-melee damage" line gave the same empty panel: that parses with the source
    #     "Direct spell", which the proc rule explicitly excludes. The named-spell form works
    #     — 300x89, "Session · 1 proc · 0.1/min · 42 dmg", one row. **Both times the panel was
    #     a correct picture of a real state** (trap 23's second half), which is exactly how a
    #     wrong fixture reads as a working feature.
    #     → AND THE PICTURE FOUND SOMETHING NO TEST COULD: the row came back
    #     "Exaltation Strike · Polished Mithril…" over "0.1/min · 42 d…". A proc's name is
    #     "<spell> · <item>" whenever an item line named the vehicle, and that plus three
    #     facts does not fit 300 (trap 14's family). The rows now carry the untruncated line
    #     as a HOVER; the ↗ to the Damage float's procs block is the real answer.
    #   * `hud-expand-loot` — **also wrong, and the fix is the interesting one.** Left
    #     unstaged it came back byte-identical to `hud-expand-loot-notarget`: the fixture's
    #     trailing lines are past `TargetLinger` (45s from the log's last event), so the
    #     session ends with NO target and two shots photographed one state. With a /consider
    #     staged it is 300x161 — "Giant spider — 15 kills this session · drops (eqlwiki ·
    #     LIVE)" over Spider Silk 5 / Spider Legs 4 / Spider Venom Sac 2 (your observations,
    #     with percentages) and then "A Spider Venom Sac 22.8%" from the wiki. That last row
    #     is a DUPLICATE of the third under a leading article, which is `TargetDropsContent`'s
    #     own de-duplication and predates OE-9 — the Loot card and the float have always shown
    #     it. Filed for Bevel rather than fixed here.
    #   * `hud-expand-loot-notarget` 300x89 — held exactly: "No target" and the one dim line.
    #
    # RE-SHOT 2026-09-07 (`hud-expand-money` only, the owner's ~4:32 PM CT shot). THE
    # NO-GAUGE CALL RECORDED ABOVE WAS WRONG, and the committed picture is what said so:
    # `BreakdownRows.Row` floors a bar at 1%, so "no gauge" did not render as nothing — it
    # rendered as four identical stubs under four rows that plainly are parts of one figure.
    # The shares draw now. PREDICTION, written before the run and off the numbers this shot
    # already recorded (1p 3g 4s 1c + 3p 8g 7c = 5p 1g 4s 8c, which is 1341 + 3807 = 5148
    # copper — Core's own `Copper = CorpseCopper + VendorCopper`):
    #   * Still 300 wide and the same height — the bar row was always drawn, so nothing about
    #     the layout moves. A different height is a finding, not a detail.
    #   * Looted ~26% of the track, Sold to vendors ~74%, and the two together filling the
    #     width of Total's FULL bar directly under them. Per hour keeps the 1% stub, which is
    #     the one row where "no gauge" is the honest answer — worth LOOKING at, because that
    #     stub is what the owner reported and it has to read as deliberate beside three real
    #     bars rather than as the same bug on one row.
    #   * Every value string unchanged: the percentage is in the HOVER, not in the row (300
    #     wide, and `hud-expand-procs` above is what a coin string plus a percentage would do).
    # RESULT: held, and MEASURED rather than eyeballed — a bar's width is arithmetic, so a
    # look is not the check (trap 41's lesson at a smaller size). 300x159, values unchanged.
    # Against a full track of 279px: Looted 72px (25.8% vs the predicted 26.05%), Sold 206px
    # (73.8% vs 73.95%), Total the full 279, Per hour a 2px stub at the left edge — the 1%
    # floor, which is the row where "no gauge" is the honest answer. Beside three real bars
    # it reads as an absence rather than as a fourth bar that failed; that was the thing to
    # look at and it is the reason the row carries a tooltip saying so.
    # TWO CORRECTIONS TO THE RECORD ABOVE, neither about this change:
    #   * The "300x137" recorded for this shot on 2026-09-07 was never true — the committed
    #     PNG it describes is 300x159, and so is this one. The prediction was written against
    #     that number and the height did not move.
    #   * The old picture is ParchmentBrass and this one is Turquoise, because TR-1 (#399)
    #     moved this script's `-Theme` default at ~3:59 PM CT for the Helm OWNER LOCK of
    #     ~3:45 PM CT — teal + grey for Evolved captures. No palette NAMED "teal + grey"
    #     exists in `ThemePalettes`, so the lock is being served by the closest shipped one.
    #     The palette change is the lock arriving, not this change's doing; the other ten
    #     `hud-expand-*` shots are still pre-lock and will re-shoot into it when they are
    #     next touched.
    'hud-expand-kills' = @{ Title = 'EQBuddy HUD Panel'
                           Env = @{ EQBUDDY_HUDEXPAND = 'kills' }
                           Set = @{ Minimized = $true
                                    DisabledBreakouts = @('Damage','Healing','Pet','Watch','Loot','Buffs')
                                    MiniStats = @('kills','loot','dps','xp') } }
    'hud-expand-money' = @{ Title = 'EQBuddy HUD Panel'
                           Env = @{ EQBUDDY_HUDEXPAND = 'money' }
                           Set = @{ Minimized = $true
                                    DisabledBreakouts = @('Damage','Healing','Pet','Watch','Loot','Buffs')
                                    MiniStats = @('kills','money','dps','xp') } }
    'hud-expand-motes' = @{ Title = 'EQBuddy HUD Panel'
                           Env = @{ EQBUDDY_HUDEXPAND = 'motes' }
                           Set = @{ Minimized = $true
                                    DisabledBreakouts = @('Damage','Healing','Pet','Watch','Loot','Buffs')
                                    MiniStats = @('kills','motes','dps','xp') } }
    # THE TRACKED QUESTS PANEL AND ITS FLOAT (Founder, 2026-09-29). Three tracked rows, one of
    # each kind — a guided Quests-tab quest (Aviak Talons, the shell-quests-general-guide
    # quest), a Plane of Sky reward, and the Warrior epic's "The Blades" section — with the
    # quest and the section UNFOLDED so the +/- and the step marks are both in frame. The float
    # is the same staging through the panel's own pop-out (`quests:popout`), uncapped.
    'hud-expand-quests' = @{ Title = 'EQBuddy HUD Panel'
                           Env = @{ EQBUDDY_HUDEXPAND = 'quests' }
                           Ledger = @{ Tracked = @('Aviak Talons', 'Warrior Sky Test: Belt of the Four Winds')
                                       TrackedSections = @('epic-warrior/the-blades') }
                           Set = @{ Minimized = $true
                                    DisabledBreakouts = @('Damage','Healing','Pet','Watch','Loot','Buffs','Quests')
                                    QuestsFloatDefaulted = $true
                                    MiniStats = @('kills','quests','dps','xp')
                                    TrackedQuestsExpanded = @('Quest:Aviak Talons',
                                        'EpicSection:epic-warrior/the-blades') } }
    'hud-float-quests' = @{ Title = 'EQBuddy Quests breakout'
                           Env = @{ EQBUDDY_HUDEXPAND = 'quests:popout' }
                           Ledger = @{ Tracked = @('Aviak Talons', 'Warrior Sky Test: Belt of the Four Winds')
                                       TrackedSections = @('epic-warrior/the-blades') }
                           Set = @{ Minimized = $true
                                    DisabledBreakouts = @('Damage','Healing','Pet','Watch','Loot','Buffs','Quests')
                                    QuestsFloatDefaulted = $true
                                    MiniStats = @('kills','quests','dps','xp')
                                    TrackedQuestsExpanded = @('Quest:Aviak Talons',
                                        'EpicSection:epic-warrior/the-blades') } }
    'hud-expand-procs' = @{ Title = 'EQBuddy HUD Panel'
                           Env = @{ EQBUDDY_HUDEXPAND = 'procs' }
                           Set = @{ Minimized = $true
                                    DisabledBreakouts = @('Damage','Healing','Pet','Watch','Loot','Buffs')
                                    MiniStats = @('kills','procs','dps','xp') }
                           # **TWO lines, and the first run proved why.** The proc line only
                           # NAMES the vehicle; `SessionStats` records a proc when SPELL
                           # DAMAGE arrives whose spell was never cast ("a proc IS the
                           # absence" — Kerdude's Bolt of Flame, #85), and it labels it
                           # "<source> · <item>" when an item-proc line landed just before.
                           # Staged with the proc line alone the panel came back "0 procs ·
                           # 0/min · 0 dmg" — a REAL state, correctly drawn, and a picture of
                           # something else (trap 23's second half). The damage line is
                           # The damage line is `SchoolNukeOutRx`'s shape and NOT
                           # `NukeOutRx`'s: a bare "points of non-melee damage" line parses
                           # with the source "Direct spell", which the proc rule explicitly
                           # excludes ("the generic label can't name a proc, so it stays
                           # out"). Staged that way the panel came back empty a SECOND time —
                           # so the spell has to be NAMED, and the name is what the row is
                           # labelled with beside the item.
                           AppendLive = @(
                               'Your Polished Mithril Mask (Exaltation) feels alive with power.'
                               'You hit a giant spider for 42 points of magic damage by Exaltation Strike.') }
    # THE BAR ITSELF, with OE-7's chips on it — `mini-bar` above photographs the pre-promotion
    # ten-cell profile and does not carry the buff star, which is the one cell that had never
    # existed before this seat.
    #
    # PREDICTION, written before the first run (trap 23): left to right, the always-on trio
    # (Testchar, a Swords + dps reading, a Chart + %/hr reading), then Kills, then Pet, then
    # Loot, then the buff set's own cell reading 8. **Every cell except the name and Kills
    # wears BUTTON CHROME now** — a rounded hairline border, no divider beside it — because
    # every one of them owns a floating window and is therefore an expansion chip; Kills has
    # no window, so it keeps its hairline divider and no border. That mix is the picture this
    # shot exists to check: it is the only place the two chip shapes appear side by side, and
    # nothing in a diff, a test or a build can say whether the bar reads as one row or as two
    # kinds of thing jostling.
    #
    # SHOT 2026-09-07, 635x40. Every element held: Testchar · 13 dps · 14.2%/hr · 💀 82 ·
    # 🐾 1.6 dps · 🎒 39 · ⏱ 8, with borders on the four windowed cells and a divider only
    # after Kills. **Reviewed at 2× first and then re-shot at 100%**, because at 100% the
    # hairline border is a single dim pixel and the two shapes were genuinely not tellable
    # apart in the capture — which is the reading a reviewer would also get, and the reason
    # it is worth saying here rather than leaving the next person to squint. The mix reads as
    # one row; the borders group without shouting.
    #
    # **OE-9 RETIRES THE MIX, so both paragraphs above are the record of what the committed
    # image shows rather than a live prediction.** Every cell on the bar is an expansion chip
    # now (the owner's ~1:29 PM CT amend), so there is no un-bordered cell left for Kills to
    # be: NEW PREDICTION is the name slot, then six bordered chips and NO hairline divider
    # anywhere. That is a real question for this shot rather than a formality — the reason
    # the old mix was worth photographing was that two shapes might jostle, and the reason
    # this one is, is that six borders in a row might read as a toolbar. It needs re-shooting
    # and LOOKING at, not just re-running.
    #
    # RE-SHOT 2026-09-13 for DRA-72, 628x40 -> 638x40 — and this shot is the one that MEASURES
    # that change rather than merely containing it: its four cells are plain counts (kills 82,
    # pet 1.6 dps, loot 39, buffs 8), so nothing here re-derives from elapsed time. **The ten
    # units were then proved rather than attributed**: the same seed shot against a build with
    # `ExperienceReservedWidth` put back to 66 came out at 628 — the committed width to the
    # pixel — so the difference is that constant and nothing else on the bar. Looked at: name, dps,
    # 14.2%/hr, then the four chips; six borders in a row still read as chips rather than as a
    # toolbar, so the open question above is answered again in the same direction.
    'mini-bar-chips'  = @{ Title = 'EQBuddy'
                           Env = @{}
                           Set = @{ Minimized = $true
                                    DisabledBreakouts = @('Damage','Healing','Pet','Watch','Loot','Buffs')
                                    DefaultRulesVersion = 2147483647
                                    TrackedRules = @()
                                    MiniStats = @('kills','pet','loot','buffs','dps','xp') }
                           AppendLive = @(
                               'Sanctari begins casting Insight.'
                               'Your mind fills with wisdom.'
                               'Sanctari begins casting Brilliance.'
                               'Your mind clears.'
                               'Sanctari begins casting Spirit of Ox.'
                               'You feel the spirit of ox enter you.'
                               'Sanctari begins casting Symbol of Pinzarn.'
                               'The symbol of Pinzarn flashes before your eyes.'
                               'Sanctari begins casting Valor.'
                               'You feel valorous.'
                               'Sanctari begins casting Health.'
                               'You feel healthy.'
                               "Sanctari begins casting Riftwind's Protection."
                               'Your skin glows with a pale greenish tint.'
                               'Sanctari begins casting Aegolism.'
                               'You are filled with the power of Aegolism.') }
    # THE GUIDE BUTTON ON THE MINIMIZED BAR (DRA-700, Founder 2026-10-01) — the pair Reviewer
    # checks it on. The row is the Founder's own description of the bar: status dot, name,
    # then DPS / Pet DPS / HPS / XP; HudGlancePet puts the pet slot up on that row rather
    # than leaving it a starred cell.
    #
    # PREDICTION, written before the capture (trap 23). Left to right: the status dot,
    # "Testchar" in its fixed 92-unit slot and hairline, then the GUIDE button — accent
    # FILLED with the window's ground colour as its text, the one filled shape on the row —
    # then the four metric chips (Swords dps, pet dps, Heal hps, Chart %/hr), the ↗ and the ✕.
    # `mini-bar-guide-long` is the same bar with a 20-letter name (LiveCharacter, below): the
    # name ELLIPSIZES inside the same slot, so the two PNGs are the SAME WIDTH — a long name
    # can push nothing, and the button and the chips sit at the same x in both.
    'mini-bar-guide'  = @{ Title = 'EQBuddy'
                           Env = @{}
                           Set = @{ Minimized = $true
                                    DisabledBreakouts = @('Damage','Healing','Pet','Watch','Loot','Buffs','Quests')
                                    DefaultRulesVersion = 2147483647
                                    TrackedRules = @()
                                    HudGlancePet = $true
                                    MiniStats = @('dps','pet','hps','xp') } }
    'mini-bar-guide-long' = @{ Title = 'EQBuddy'
                           Env = @{}
                           # A name longer than the slot is sized for (16). The bar follows
                           # whichever log grew last, so this is a SECOND log under that name,
                           # written after the fixture's and removed before the next shot.
                           LiveCharacter = 'Xanthelarionwyndsong'
                           Set = @{ Minimized = $true
                                    DisabledBreakouts = @('Damage','Healing','Pet','Watch','Loot','Buffs','Quests')
                                    DefaultRulesVersion = 2147483647
                                    TrackedRules = @()
                                    HudGlancePet = $true
                                    MiniStats = @('dps','pet','hps','xp') } }
    # The Watch card with rules that the fixture session actually matches — without them
    # the card is a one-line empty state and its sort strip does not exist at all (it
    # appears only above two or more rules). "Spider parts" is deliberately a rule with
    # three kinds under it, so the "all N kinds" fold shows too.
    # The Raids card with clears in it: one boss with a witnessed tiered kill (badge and
    # count), one marked from an achievements import (no badge — honesty over flattery),
    # and the rest still open, so the tick, the bullet and the "0/n" heading all appear on
    # one screen.
    # The AUTO-IMPORT REPORT on the Raids surface. It exists only in response to a dump the
    # game announced, so trap 22 applies at its purest: with no staged dump this surface has
    # NO state at all, and until 2026-08-22 it had no renderer either — LastAchievementsImport
    # was written and never read, in both UIs, so an achievements dump marked Sky rewards and
    # raid clears silently with no report and no Undo.
    #
    # Staged through the REAL seam, not a back door: a dump file where the game writes them
    # (game/, the Logs folder's parent) plus the announcement line the log carries, so the
    # widget's own tail-parse-import path is what produces the picture.
    #
    # PREDICTION, written before the shot (trap 23). The dump names three things and each
    # exercises a different arm of the report:
    #   * Cleric — Primary Class Unlock, COMPLETE, with the "will autocomplete" criterion
    #     also complete. Granted, not earned, so its two Obtains prove nothing: SKIPPED = 2.
    #   * Warrior — Class Unlock, INCOMPLETE, so its per-criterion flags are trustworthy.
    #     "Azure Ruby Ring" is a real Warrior reward: MARKED = 1 (Apply counts REWARDS).
    #   * "Windblade of the Sky" is a reward no class has. It cannot fuzzy-match "Pauldrons
    #     of the Blue Sky" (neither "windblade" nor "pauldrons" finds a partner):
    #     UNRECOGNIZED = 1.
    # No Conqueror section, so RaidsMarked = 0 and the two seeded clears are untouched.
    # Expect, under the boss rows and the ⧉ copy button, ONE wrapped line in the warning ink:
    #   "Read your achievements dump (HH:mm) — 1 Sky reward marked. 2 rewards were skipped —
    #    the class unlock that flagged them was granted, not earned. 1 obtained reward
    #    matched nothing on the checklist — Import achievements names it."
    # and an Undo button beneath it, because one reward really was written.
    #
    # SHOT 2026-08-22: all three counts as predicted. The FIRST take also proved its own
    # worth on the copy rather than the code — it read "1 obtained reward … names them",
    # because the plural was baked into the string. Nothing but a picture was ever going to
    # catch that; the unit test asserted the same wrong sentence quite happily.
    #
    # RE-SHOT 2026-08-23 after Bevel's ruling (Helm-signed): the three sentences became ONE
    # counted line — "1 Sky reward marked · 2 skipped · 1 unmatched" — with the reasons on
    # hover. Predicted and confirmed. Expect a SCROLLBAR now and the footer (provenance note
    # + ⧉ copy) below the fold: 21 boss rows plus a report exceed the card's height cap, so
    # the scroller is correct rather than a regression. What matters is what holds the TOP,
    # and that is the report and its Undo (trap 44). A tooltip cannot be photographed, so
    # the hover half is asserted in OutputfileAutoImportTests, not here.
    'raids-import'    = @{ Title = 'EQBuddy Progress'
                           Env = @{ EQBUDDY_PROGRESS = 'raids' }
                           Set = @{}
                           Dump = @{ 'Testchar_test-Achievements.txt' = @(
                               'Untapped Potential: Classes'
                               "C`tPrimary Class Unlock - Cleric"
                               "C`t`tObtain Aegis of the Wind."
                               "C`t`tObtain Baton of the Sky."
                               "C`t`tThis achievement will autocomplete if you chose to confirm your Primary Class as a Cleric."
                               "I`tClass Unlock - Warrior"
                               "C`t`tObtain Azure Ruby Ring."
                               "C`t`tObtain Windblade of the Sky."
                           ) }
                           Append = @('Outputfile Complete: Testchar_test-Achievements.txt')
                           Raids = @{
                               'testchar_test|phinigel autropos' = @{
                                   Kills = 3
                                   FirstKill = '2026-07-02T21:15:00'
                                   LastKill = '2026-08-09T22:40:00'
                                   AchievementComplete = $false
                                   TierKills = @{ d2 = 2; open = 1 }
                               }
                               'testchar_test|lord nagafen' = @{
                                   Kills = 0
                                   AchievementComplete = $true
                                   TierKills = @{}
                               }
                           } }
    'raids-card'      = @{ Title = 'EQBuddy Progress'
                           Env = @{ EQBUDDY_PROGRESS = 'raids' }
                           Set = @{}
                           Raids = @{
                               'testchar_test|phinigel autropos' = @{
                                   Kills = 3
                                   FirstKill = '2026-07-02T21:15:00'
                                   LastKill = '2026-08-09T22:40:00'
                                   AchievementComplete = $false
                                   TierKills = @{ d2 = 2; open = 1 }
                               }
                               'testchar_test|lord nagafen' = @{
                                   Kills = 0
                                   AchievementComplete = $true
                                   TierKills = @{}
                               }
                           } }
    # The collapsed HUD as the quick tour's page describes it — the few stats you picked,
    # plus watch-rule chips — rather than as mini-bar shoots it, which is every cell up so
    # all the icons can be reviewed at once. Two stats and two PINNED rules: pinning is
    # what puts a rule on the bar, so without it the chips the sentence promises are absent
    # and the picture quietly contradicts the words beside it.
    #
    # PREDICTION, rewritten before the re-shoot (SA-1): the always-on trio (name, dps,
    # %/hr), then TWO starred cells — kills and loot — because the seed's third key, dps,
    # is now the trio's own second slot and the migration strips it. Then the two watch
    # chips, Motes and Ghouls. Seven cells; a bar with a dps reading TWICE on it is the
    # failure this names in advance.
    #
    # THE PINS ARE SEEDED EXPLICITLY, and they had to be. This shot's chips were once being
    # produced by a BUG, not by its staging: `Write-Settings` sets `WatchPinsMigrated`,
    # so `WatchPinMigration` skips and `PinWatchChips` stays at its default false — but
    # until 2026-08-31 the "any per-rule pin turns on the group pin" line sat ABOVE that
    # gate and ran every launch, which is #253 (HiramDucky) itself. `9b7f4daf` moved it
    # inside the gate, and from that day this shot's two chips were gone and nobody
    # noticed, because the committed PNG was last taken on 2026-08-24. Trap 22 exactly:
    # a surface with no fixture state photographs as an unremarkable bar, and the
    # sentence beside it in the tour goes on promising chips.
    #
    # `PinWatchChips = $true` left this staging in Surface A / SA-R: the master retired and
    # the per-rule 📌 below is the whole switch, so the two `Pinned = $true` lines are now the
    # entire reason the two chips are on the bar. The PREDICTION is unchanged at seven cells —
    # which is the point, because that master was ON here.
    # RE-SHOT 2026-09-05, 705x40: BYTE-IDENTICAL to the committed PNG (md5 725584fc…), which
    # is the finding rather than a formality. Seven cells exactly as predicted — Testchar,
    # 13 dps, 14.5%/hr, then 82 (kills) and 39 (loot), then "Motes 1" and "Ghouls 2" — with
    # dps read ONCE. The two chips now reach the bar through the 📌 alone, and the picture
    # cannot tell, which is what the retirement promised players.
    # RE-SHOT 2026-09-13 for DRA-72, 691x40 -> 686x40: seven cells exactly as predicted
    # (Testchar, 13 dps, 14.5%/hr, 82, 39, "Motes 1", "Ghouls 2"). **The width moved DOWN by
    # five while the XP slot gained ten, and the shortfall is not this change's**: the same
    # seed shot against a build with `ExperienceReservedWidth` back at 66 comes out at 676,
    # so the committed 691 was FIFTEEN units stale — some earlier change moved this bar and
    # nobody re-ran the shot. Trap 18's neighbour: a committed PNG is evidence about the build
    # that took it, and that build is not on `main` any more. This take repairs it.
    'mini-tour'       = @{ Title = 'EQBuddy'
                           Env = @{}
                           Set = @{ Minimized = $true
                                    DisabledBreakouts = @('Damage','Healing','Pet','Watch','Loot','Buffs')
                                    MiniStats = @('kills','dps','loot','xp')
                                    TrackedRules = @(
                                        @{ Id = 'shot-mote'; Name = 'Motes'
                                           Pattern = 'mote'; Kind = 0; Pinned = $true }
                                        @{ Id = 'shot-ghoul'; Name = 'Ghouls'
                                           Pattern = 'ghoul'; Kind = 1; Pinned = $true }
                                    ) } }
    # NOT called watch-card: docs/screenshots/watch-card.png is a hand-taken shot that
    # docs/WatchListGuide.md embeds, and a shot name IS its filename — this would have
    # quietly overwritten a guide's illustration with the fixture's three rules.
    'tracked-card'    = @{ Title = 'EQBuddy'
                           Env = @{ EQBUDDY_EXPAND = 'tracked' }
                           Set = @{ TrackedRules = @(
                                   @{ Id = 'shot-spider'; Name = 'Spider parts'
                                      Pattern = 'Spider'; Kind = 0 }
                                   @{ Id = 'shot-bone'; Name = 'Bone chips'
                                      Pattern = 'Bone Chips'; Kind = 0 }
                                   @{ Id = 'shot-kills'; Name = 'Giant spiders'
                                      Pattern = 'giant spider'; Kind = 1 }
                               ) } }
    # "Who wants this drop?" (#108, liminalwarmth) — the item-grouped search. Trap 22: this
    # layout EXISTS ONLY WHILE A QUERY IS LIVE, so with no staged search the tab shows the
    # ordinary per-class list and a shot of it proves nothing about the feature. The query
    # rides in on EQBUDDY_QUESTS after the colon.
    #
    # "Wind Rune Azia" is the case the ask was about: SEVEN classes want that one drop, so
    # before this it was seven sections to scroll between. Two are pre-ticked so the
    # "N of 7 in hand" count has something to say, and one of the seven belongs to a class
    # the fixture does not play — which is the point, since search crosses the class picker.
    'sky-item-search' = @{ Title = 'Quest Tracker'
                           Env = @{ EQBUDDY_QUESTS = 'sky:Wind Rune Azia' }
                           Ledger = @{ Classes = @('Warrior', 'Bard') }
                           Set = @{ SkyQuestChecklist = @(
                                   @{ Id = 'sky-002'; Acquired = $true }   # Bard
                                   @{ Id = 'sky-199'; Acquired = $true }   # Warrior
                               ) } }
    # The Progress card, lifted into ProgressCardView.cs (Gate 5b). Trap 22: its two most
    # interesting lists exist ONLY in response to a level-up, and the shared fixture has
    # none — so without the append below this shoots a card with an empty ding list and
    # proves nothing about the rows the lift actually moved. ShowNextUnlocks unfolds the
    # preview, which is collapsed by default and would otherwise be a label alone.
    #
    # RE-SHOT 2026-08-23 for two changes: the summary block grew a motes line, and the
    # next-level preview grew per-class groups. PREDICTION, written before the run — the
    # fixture picks NO classes, so the class source is the combat-inferred one, and the
    # fixture infers WARRIOR (its ding at 12 is Heroic Leap + Unbound Wrath, both Warrior
    # Class AAs, which is what 'dingRows=2' has always been). From there:
    #   - the summary block gains ONE line, "1 mote * <rate>/hr" -- the fixture loots
    #     exactly one Mote of Infinitesimal Potential (line 1388), so the count is 1 and
    #     the rate is 1 over the shifted session length rather than a number to predict.
    #   - "New at level 12": Heroic Leap and Unbound Wrath, unchanged.
    #   - the preview reads "At level 15: 1 new AA ability" and now splits: a chevron-less
    #     "Warrior" heading over a dim "Nothing new at 15", then an OPEN "Any class" fold
    #     holding "Double Riposte / Archetype * 3 ranks". Warrior has no spell table at any
    #     level and the AA catalog's only level-15 row for it is class-agnostic, so this is
    #     the exact case DefaultOpenIndex exists for: opening group 0 would have put an
    #     empty heading above the collapsed group holding the single row.
    'progress-card'   = @{ Title = 'EQBuddy Progress'
                           Env = @{ EQBUDDY_PROGRESS = '1' }
                           Append = @('You have gained a level! Welcome to level 12!')
                           Set = @{ ShowNextUnlocks = $true; ShowAllAAs = $true } }
    # THE LEVEL-UPS FOLD (#240, joeymavity), UNFOLDED. A new name per trap 21 —
    # 'progress-card' is embedded in the docs and keeps meaning the old thing, and it will
    # now also carry the fold's FOLDED label, which is the default state and needs no shot
    # of its own.
    #
    # Trap 22 applies as hard as it does to 'history-window': the whole point of this
    # surface is that it survives a session roll, and a single live fixture session can
    # only ever show what the summary line above it already showed. So the store is primed
    # with THREE finished sessions, each shifted to its own day and carrying its own ding.
    #
    # AND THEY ARE PRIMED UNDER THE FIXTURE'S OWN CHARACTER, which no shot had needed
    # before. 'history-charts' primes as 'Aludra' because its charts take a character
    # FILTER; this surface takes the archiver's identity and compares it with SQL `=`, so
    # rows written under any other name are rows it can never match — the picture would be
    # a correct render of an empty fold, which is trap 23's failure mode exactly.
    #
    # PREDICTION, written before the run. The fixture session announces no level of its own
    # (tests/EQBuddy.E2E asserts precisely that before it appends one), so every row comes
    # from the store:
    #   - the heading reads "Level-ups" — unfolded, so the count moves onto the rows.
    #   - THREE rows, newest first: Level 24 (yesterday), Level 23 (two days ago),
    #     Level 22 (three days ago), each with a wall-clock stamp like "Aug 30, 7:14 PM".
    #   - NO third token on any row. The gap since the previous ding is hover text only
    #     (Bevel, Helm-signed 2026-09-02), so nothing on screen says "3h 20m" or "x ago".
    #   - the Skill-ups heading below stays DOWN — the fixture has no skill-ups — so the
    #     fold's own rows are the last thing in the body.
    'progress-levelups' = @{ Title = 'EQBuddy Progress'
                           Env = @{ EQBUDDY_PROGRESS = '1' }
                           Set = @{ ShowLevelUps = $true }
                           Prime = @(
                               @{ Character = 'Testchar'; Fraction = 0.35; ShiftDays = 3
                                  Lines = @('You have gained a level! Welcome to level 22!') }
                               @{ Character = 'Testchar'; Fraction = 0.65; ShiftDays = 2
                                  Lines = @('You have gained a level! Welcome to level 23!') }
                               @{ Character = 'Testchar'; Fraction = 0.9;  ShiftDays = 1
                                  Lines = @('You have gained a level! Welcome to level 24!') }
                           ) }
    # THREE classes at once, which is what a Legends character actually is (David,
    # 2026-08-23) and what 'progress-card' cannot show: the fixture infers one, and one
    # class draws no expanders at all. A NEW name per trap 21 -- 'progress-card' and
    # 'section-progress' are both committed and both still mean the old thing.
    #
    # It shoots the INLINE card, not the window, and that is a finding rather than a
    # preference: the Progress WINDOW restores to a height whose body scrolls, so
    # 'progress-card' has been photographing a panel cut off mid-summary -- above the ding
    # list and the preview it is named for -- since it was taken. The inline body fits in
    # about 175 units (see 'theme-inline-progress'), so it is the only host that can show
    # this feature at all. Fixing the window shot is its own job; a shot that cannot reach
    # the state reads as reviewed anyway (trap 22).
    #
    # NO LEVEL-UP APPEND, and that is the second version of this shot. The first announced
    # level 12 the way 'progress-card' does, which added a six-row ding list above the
    # preview and pushed the THIRD group under the inline body's 320-unit cap -- so the
    # committed picture ended at Expulse Summoned with no Monk in it, while the prediction
    # below said the two empty groups were the point (found by Fable 5, v1.99.6 review;
    # trap 44 -- the shot fitted once). The level is seeded on the LEDGER instead: the
    # preview only needs a level to be KNOWN, not announced, so this isolates the feature
    # and the whole split fits.
    #
    # PREDICTION, written before the run. Ledger classes Warrior/Druid/Monk (David's own
    # combination) and ledger level 12, with nothing appended to the log:
    #   - NO "New at level 12" block at all -- nothing dinged this session, and the ding
    #     list is what just happened rather than what is remembered.
    #   - the summary block is five lines and includes "1 mote * <rate>/hr" (the fixture
    #     loots exactly one Mote of Infinitesimal Potential, line 1388).
    #   - the preview reads "At level 13: 3 new spells" -- 13 rather than 15, because with
    #     Druid in the list the next level with anything is the Druid spell tier.
    #   - under it, THREE groups in the ledger's own order: a chevron-less "Warrior" over
    #     "Nothing new at 13", an OPEN "Druid" holding Befriend Animal, Expulse Summoned
    #     and See Invisible (each "Druid spell"), and a chevron-less "Monk" over "Nothing
    #     new at 13". Druid opens because it is the first group with anything in it.
    #   - and no scrollbar on the Progress body.
    # The two empty groups are the point of the shot: they are what a tidy-minded refactor
    # deletes, and on screen their absence is indistinguishable from those classes not
    # being yours.
    'progress-next-classes' = @{ Title = 'EQBuddy'
                           Env = @{ EQBUDDY_EXPAND = 'progress' }
                           Ledger = @{ Classes = @('Warrior', 'Druid', 'Monk'); Level = 12 }
                           Set = @{ ShowNextUnlocks = $true; ShowAllAAs = $true } }
    # THE ONE CHIP ROW (Surface A / SA-2) — the companion window that replaced
    # SpawnChipsWindow and MezChipsWindow. A NEW name, checked against docs/screenshots/ and
    # the docs first (trap 21): nothing embeds 'hud-chips', and the two existing chip images
    # (mini-pet-chip, widget-mini-chips) are about the collapsed HUD bar's cells, not these.
    #
    # It is the only surface in this file that cannot be staged from settings alone: with no
    # running countdown and no mez, the row does not exist at all and a capture would be of an
    # empty desktop (trap 22 at its purest). So both families are seeded — spawn through
    # `Timers` (spawn-timers.json, the app's own file and shape), mez through two appended log
    # lines the game itself writes.
    #
    # PREDICTION, written BEFORE the shot (trap 23). Expect ONE horizontal row of four
    # chicklets, left to right, in HudChipRow.DefaultOrder — the MEZ family first:
    #   1. 💤-moon "Skeleton" with a counting mm:ss and a DRAINING gauge along its bottom.
    #      One skeleton only, so no "(1)" suffix.
    #   2. ⏳-timer "Bones Brackins" reading the word DUE in the warn ink, warn border, and
    #      its gauge SOLID in the bad ink — the flip the spawn family has and mez does not.
    #   3. ⏳-timer "Fright" — 20 minutes into a 30-minute cycle, so about 10:00 left and a
    #      gauge two-thirds filled.
    #   4. ⏳-timer "Kizdean Gix" — 60 s into a 30-minute cycle, so a countdown near 29:00
    #      and a gauge FILLING from the left, barely started.
    # Chicklets are separated by 3 units horizontally, each with the 7-radius border and the
    # BgBrush ground. The row sits under the widget, left edges aligned; this capture is of
    # the ROW WINDOW alone, so the widget is not in frame.
    #
    # A gauge direction that is the same on all four, or a fourth chicklet reading a
    # countdown instead of DUE, is the fold flattening a difference the two windows had —
    # which is precisely what this picture exists to catch and what no diff would show.
    # SHOT 2026-09-05: four chicklets, mez first, exactly as above — EXCEPT that the
    # PREDICTION had the three spawn chips in SEED order and they come out SOONEST-FIRST
    # (Bones DUE, Fright 9:50, Kizdean 28:50). That is not a render bug and not a staging
    # bug: SpawnTimers.Snapshot has always ordered by DueAt, and HudChipRow.Merge preserves
    # each family's own order rather than imposing one. The prediction was written from the
    # seed list instead of from the family's order; corrected above rather than quietly
    # accepted (trap 23 — a mismatch is a fixture bug until proven otherwise, and this one
    # was proven a prediction bug in one read of Snapshot).
    #
    # RE-PREDICTION for #425, written BEFORE the re-shoot: the SAME four chicklets, the same
    # order, the same faces and the same gauges — stacked VERTICALLY instead of left to
    # right, one per line, separated by the same 3 units. The owner's lock flips the
    # container's orientation and nothing else, so anything about an individual chicklet
    # that changes in this picture is a bug in the flip rather than the point of it. The
    # capture becomes tall and narrow: roughly one chicklet wide, four tall.
    #
    # RE-PREDICTION for DRA-352 D1, written BEFORE the re-shoot. The row is SPLIT: this title
    # is now the FIGHT row, so the capture holds ONE chicklet — the moon "Skeleton" with its
    # counting mm:ss and draining gauge — and its name AND countdown are BLUE (MezChipBrush;
    # Turquoise's #6CB4F0 at the default -Theme), not the old text-white name and accent
    # countdown. The three spawn chips moved to 'hud-chips-spawn' below, off the SAME seed.
    # A spawn chicklet in this picture is the split leaking; a white mez name is the ink
    # table not reaching the renderer.
    # SHOT 2026-09-23, 108x35: one chicklet, "Skeleton 0:13", as predicted. Pixel-sampled
    # rather than eyeballed: the text runs are #6CB4F0 (Turquoise's MezChipBrush), the moon
    # is TextBrush #E0F2EF and the gauge fill is the accent #3FCFBE.
    'hud-chips'       = @{ Title = 'EQBuddy HUD Chips'
                           Env = @{}
                           Set = @{ TrackSpawns = $true; MezChipsEnabled = $true }
                           Timers = @(
                               @{ Zone = 'Runnyeye Citadel'; Name = 'Kizdean Gix'
                                  KilledSecondsAgo = 60; DurationSeconds = 1800 }
                               @{ Zone = 'Befallen'; Name = 'Bones Brackins'
                                  KilledSecondsAgo = 30; DurationSeconds = 10 }
                               @{ Zone = 'Lower Guk'; Name = 'Fright'
                                  KilledSecondsAgo = 1200; DurationSeconds = 1800 }
                           )
                           Append = @('You begin casting Mesmerization.'
                                      'a skeleton has been mesmerized.') }
    # THE SPAWN ROW (DRA-352 D1) — respawn timers split off the fight row into a window of
    # their own. A NEW name, checked first (trap 21): nothing in docs/ or site/ embeds
    # 'hud-chips-spawn'. The title is the new window's, distinct from the fight row's so
    # shot.ps1 cannot photograph the sibling (trap 24).
    #
    # PREDICTION, written BEFORE the shot (trap 23). The SAME seed as 'hud-chips', so the mez
    # is running too and is NOT in this picture. A vertical column of THREE timer chicklets,
    # soonest-first (SpawnTimers.Snapshot orders by DueAt — hud-chips' own correction):
    #   1. "Bones Brackins" reading DUE in the WARN ink, warn border, gauge SOLID in the bad
    #      ink. The name is the TEXT ink.
    #   2. "Fright" about 10:00 left, gauge two-thirds FILLED.
    #   3. "Kizdean Gix" near 28:5x, gauge barely started.
    # Name and (non-due) countdown both in the theme's TEXT ink — near-white on Turquoise —
    # and NOT the accent the countdown used to wear, and never blue. A moon chicklet here is
    # the split leaking the other way.
    # SHOT 2026-09-23, 139x103: three chicklets, "Bones Brackins DUE", "Fright 9:50",
    # "Kizdean Gix 28:50", as predicted. Pixel-sampled: text #E0F2EF, DUE in warn #E0A030,
    # the due gauge in bad #D9634F; the accent appears only as the two filling gauges.
    'hud-chips-spawn' = @{ Title = 'EQBuddy Spawn Chips'
                           Env = @{}
                           Set = @{ TrackSpawns = $true; MezChipsEnabled = $true }
                           Timers = @(
                               @{ Zone = 'Runnyeye Citadel'; Name = 'Kizdean Gix'
                                  KilledSecondsAgo = 60; DurationSeconds = 1800 }
                               @{ Zone = 'Befallen'; Name = 'Bones Brackins'
                                  KilledSecondsAgo = 30; DurationSeconds = 10 }
                               @{ Zone = 'Lower Guk'; Name = 'Fright'
                                  KilledSecondsAgo = 1200; DurationSeconds = 1800 }
                           )
                           Append = @('You begin casting Mesmerization.'
                                      'a skeleton has been mesmerized.') }
    # SA-3's TWO NET-NEW FAMILIES on that same row — a watch rule that has just fired, and a
    # buff inside its expiry warning window. A NEW name, checked first (trap 21): nothing
    # embeds 'hud-chips-deadlines', and 'hud-chips' stays exactly as SA-2 shot it — that
    # picture is a reviewed record of the FOLD, and superseding it with a busier one would
    # spend a signed illustration to save a PNG.
    #
    # This is the only shot in the file that needs lines read while the app is RUNNING
    # (AppendLive, added with it). A watch rule staged the ordinary way is a rule that
    # correctly does nothing: the startup replay fires no banners, on purpose.
    #
    # PREDICTION, written BEFORE the shot (trap 23). ONE horizontal row of FIVE chicklets,
    # left to right, in HudChipRow.DefaultOrder — which is the first picture there has ever
    # been of all four families at once, and is the order SA-4's setting will default to:
    #   1. MEZ, moon: "Skeleton", counting mm:ss, gauge DRAINING.
    #   2. SPAWN, timer: "Bones Brackins" reading the word DUE in warn ink, warn border,
    #      gauge SOLID in the bad ink. Spawn chips are soonest-first, so the overdue one
    #      leads (the correction SA-2's own prediction earned).
    #   3. SPAWN, timer: "Kizdean Gix" near 28:5x, gauge FILLING and barely started.
    #   4. WATCH-FIRE, bell: "Assist call" — the RULE'S name, not the line it matched —
    #      counting its 30 s linger down, so about 0:21-0:23 at an 8 s settle, gauge
    #      DRAINING. The matched line is in the tooltip, which a capture cannot show.
    #   5. BUFF, hourglass: "Stalwart Regeneration" reading about "0:52 est" — the shortest
    #      buff in the shipped catalog is 60 s, so it lands INSIDE the DEFAULT 60 s warning
    #      window and this needs no cranked setting to exist. Gauge DRAINING, nearly full:
    #      it is measured against the WARNING WINDOW, not the spell. Cast by Sanctari rather
    #      than by You, so Spell Casting Reinforcement cannot lengthen the estimate and make
    #      the number here depend on the fixture's AAs.
    # Two chicklets reading DUE, or a bell and a timer drawn as the same shape, is the
    # net-new half failing exactly where #148/#166 says it fails — and no diff shows it.
    # SHOT 2026-09-05, 694x32: five chicklets, five DISTINCT vectors, in the predicted order
    # and with every number inside its predicted range — "Skeleton 0:13", "Bones Brackins
    # DUE" (warn ink, warn border), "Kizdean Gix 28:50", "Assist call 0:22", "Stalwart
    # Regeneration 0:51 est". The prediction is recorded unamended because nothing needed
    # amending, which has not been true of the last three shots added to this file.
    #
    # RE-PREDICTION for #425, written BEFORE the re-shoot: the same FIVE chicklets, the same
    # five distinct vectors, the same order and the same numbers — as a vertical COLUMN
    # rather than a row. Five lines, one chicklet each, roughly one chicklet wide.
    #
    # RE-PREDICTION for DRA-352 D1, written BEFORE the re-shoot. This title is the FIGHT row
    # now, so the two spawn chicklets are NOT in it (they are on the spawn row, which this
    # capture does not frame). THREE chicklets, top to bottom: MEZ "Skeleton" with name and
    # countdown in BLUE; WATCH-FIRE "Assist call" (text name, accent countdown, unchanged);
    # BUFF "Stalwart Regeneration … est" (text name, accent countdown, unchanged). The
    # landing page's copy of this picture (site/assets/img, LandingSiteTests' manifest) is a
    # separate asset and is NOT re-shot by this slice.
    'hud-chips-deadlines' = @{ Title = 'EQBuddy HUD Chips'
                           Env = @{}
                           Set = @{ TrackSpawns = $true; MezChipsEnabled = $true
                                    TrackedRules = @(
                                        @{ Id = 'shot-assist'; Name = 'Assist call'
                                           Pattern = 'assist on'; Kind = 6; AlertBanner = $true }
                                    ) }
                           Timers = @(
                               @{ Zone = 'Runnyeye Citadel'; Name = 'Kizdean Gix'
                                  KilledSecondsAgo = 60; DurationSeconds = 1800 }
                               @{ Zone = 'Befallen'; Name = 'Bones Brackins'
                                  KilledSecondsAgo = 30; DurationSeconds = 10 }
                           )
                           Append = @('You begin casting Mesmerization.'
                                      'a skeleton has been mesmerized.')
                           AppendLive = @(
                               'Sanctari begins casting Stalwart Regeneration.'
                               'Your feet anchor to the ground as you begin to regenerate.'
                               "Sanctari tells the group, 'assist on a froglok tad shaman'") }
    # SA-4's EDIT MODE on that same row — Place (nudge left/right) and Mute (per family), the
    # two verbs the signed spec gives the one row. A NEW name, checked first (trap 21):
    # nothing embeds 'hud-edit', and 'hud-chips'/'hud-chips-deadlines' are the LIVE row and
    # stay exactly as they were shot.
    #
    # It is the purest trap 22 case in the file: the mode is reached only by a human opening
    # the widget's context menu and clicking a row, and the four editors exist on a profile
    # with NOTHING running — which is the state the mode is for and the one nothing else can
    # photograph. EQBUDDY_HUDEDIT is the hook.
    #
    # One family is MUTED in the seeded profile on purpose, so this single capture carries
    # both states. The default state is this picture minus the dim.
    #
    # PREDICTION, written BEFORE the shot (trap 23). ONE horizontal row of FOUR editor
    # chicklets in HudChipOrder order, each with an ACCENT border (the mode's one visual
    # difference from a live chicklet), then a dim wrapped hint line with no border:
    #   1. "Mez & slow", moon emblem, ◀ DIMMED and disabled (it is leftmost), ✓ in accent, ▶ live.
    #   2. "Spawn timers", timer emblem, MUTED: emblem and label in DimBrush, the toggle an
    #      ✕ in warn ink. Both arrows live.
    #   3. "Watch alerts", BELL emblem beside a ✓ toggle — two DIFFERENT vectors, which is the
    #      whole reason the toggle is not itself a bell.
    #   4. "Buffs", hourglass emblem, ▶ DIMMED and disabled (it is rightmost), ✓ in accent.
    # No live chip anywhere: the fixture profile has no timer, no mez, no fired rule and no
    # buff, and the row is up regardless — that is the capability the mode adds.
    # Two chicklets reading as the same shape, or an end arrow drawn as though it were live
    # (trap 17 — IsEnabled has no disabled visual in this app's styles), is what this picture
    # exists to catch and what no diff shows.
    #
    # RE-PREDICTION for #425, written BEFORE the re-shoot. The four editors are the same four
    # in the same order, stacked VERTICALLY — and three things about them change with the
    # column, all of them deliberate:
    #   • The nudges are CHEVRON UP and CHEVRON DOWN, not left and right. An arrow pointing
    #     left on a column describes a row that is not there. "Mez & slow" has its UP arrow
    #     dimmed and disabled (it is topmost); "Buffs" has its DOWN arrow dimmed (bottom).
    #   • A FIFTH editor chicklet after "Follow the HUD again": a chevron button and the
    #     words "Stack grows: Down" — the owner's toggle, reading the STATE. Its chevron
    #     points DOWN on this profile, matching the word beside it. A chevron that disagrees
    #     with the label is the one thing on this chicklet no test can see.
    #   • The hint line's wording follows: "up or down the stack", and it names the toggle.
    # "Spawn timers" stays muted, so the dim/live pair is still carried by one picture.
    #
    # RE-PREDICTION for DRA-352 D1, written BEFORE the re-shoot. Edit HUD opens on BOTH rows
    # and each family's editor is in the row that draws it, so THIS (fight-row) capture has
    # THREE family editors — "Mez & slow" (UP dimmed, topmost), "Watch alerts", "Buffs" (DOWN
    # dimmed, bottom) — then "Follow the HUD again (fight row)", "Stack grows: Down", Done,
    # and the hint, which now names both rows. The MUTED family moves to "Watch alerts" so
    # this picture still carries the dim/live pair; "Spawn timers" is on 'hud-edit-spawn'.
    'hud-edit'        = @{ Title = 'EQBuddy HUD Chips'
                           Env = @{ EQBUDDY_HUDEDIT = '1' }
                           Set = @{ MutedChipFamilies = @('WatchFire') } }
    # EDIT HUD ON THE SPAWN ROW (DRA-352 D1). A NEW name, checked first (trap 21): nothing
    # embeds 'hud-edit-spawn'. PREDICTION, written BEFORE the shot: ONE family editor,
    # "Spawn timers", MUTED (dim emblem and label, the toggle an ✕ in warn ink) with BOTH
    # arrows dimmed and disabled — it is alone on its row, so it has nowhere to move — then
    # "Follow the HUD again (spawn row)" dimmed (nothing parked), "Stack grows: Down", and
    # Done. NO hint paragraph: it is on the fight row, once.
    'hud-edit-spawn'  = @{ Title = 'EQBuddy Spawn Chips'
                           Env = @{ EQBUDDY_HUDEDIT = '1' }
                           Set = @{ MutedChipFamilies = @('Spawn') } }
    'spawns-window'   = @{ Title = 'EQBuddy World'; Env = @{ EQBUDDY_SPAWNS = 'Runnyeye Citadel' }; Set = @{ TrackSpawns = $true } }
    # Plane of Sky's triggered spawns (#109 follow-up; FABLE.md). A NEW name — trap 21:
    # 'spawns-window' is embedded by the docs and stays Runnyeye. PREDICTION, written
    # before the shot: Bzzzt, Bazzt Zzzt, The Spiroc Guardian and The Spiroc Lord read
    # "triggered" in dim ink with NO track and an empty duration box; their tooltips name
    # the trigger. Every boss in the raid-target list (Noble Dojorn, Thunder Spirit
    # Princess, Eye of Veeshan, ...) reads "instance" with an EMPTY box -- the first
    # prediction here said "7d"/"6h" and was wrong, because RaidInstanced blanks the
    # default (trap 23: the render was right, the prediction was not). Only the four
    # catalog names outside that list (a presence, Gwan, Key Master, Sirran) read "8h".
    # 2026-09-02 re-shoot (World title fix): held, with the enumeration above corrected -
    # Bzzazzt is a fourth non-triggered, non-instanced row and reads 12h, not 8h. The
    # catalog did not change; the prediction was written short.
    # Nothing is seeded: the rows ARE the shipped catalog, which is the point.
    'spawns-sky'      = @{ Title = 'EQBuddy World'; Env = @{ EQBUDDY_SPAWNS = 'Plane of Sky' }; Set = @{ TrackSpawns = $true } }
    # Options on its DEFAULT tab, which is Look.
    #
    # RE-SHOT 2026-09-08 for the prose-to-hover pass 2 (Bevel's faces, Helm-signed).
    # PREDICTED BEFORE THE CAPTURE: exactly ONE paragraph leaves this tab — the grid
    # overlay's — replaced by an ⓘ at the end of its tick-box row, so the window comes back
    # SHORTER than 420x556 by roughly the two-or-three wrapped lines that paragraph occupied.
    # **The four short lines under the sliders are STILL PRINTED IN FULL** ("Only the dark
    # panel fades", "Fades everything, text included", the cursor ring's two sentences, and
    # the closing "Size also scales all text"); they are all under the ceiling and a picture
    # missing any of them is the defect rather than the tidier screen it would look like.
    # One paragraph is the finding rather than a shortfall — this tab is already mostly
    # sliders with a caption each, which is the shape the whole pass is trying to produce.
    # SHOT: 420x511, down from 420x556, and every clause above held — the ⓘ sits at the end
    # of the grid-overlay row, its paragraph is gone, and all four short lines are still
    # printed. The height is the reviewable number: a re-shoot at 556 would have meant the
    # affordance was ADDED and the prose left behind it.
    'options-window'  = @{ Title = 'Options'; Env = @{ EQBUDDY_OPTIONS = '1' }; Set = @{} }
    # DRA-1048 (discussion #1046, Miss Outlaw): the Font picker, and the three surfaces the
    # reporter named, all drawn in the bundled Atkinson Hyperlegible Next. NEW names, checked
    # against docs/screenshots/ and the docs first (trap 21) — nothing existed under any of them.
    # PREDICTION, before the shot (trap 23): Options -> Look opens on the Look tab (the
    # profile's default OptionsTab) with "Font" as the FIRST row under the colour block,
    # reading "Atkinson Hyperlegible Next" in that face, the tip line under it, NO fallback
    # line (a bundled face never falls back), then "EQBuddy size". EVERY word in the window -
    # labels, tabs, slider values - is Atkinson: the single-storey "a" and the slashed-free
    # but open "0" are the tells, and a Segoe "a" anywhere is the swap failing to reach it.
    # SectionLabel eyebrows read in MIXED case rather than small caps: neither bundled face
    # carries smcp, and WPF does not synthesise it (BundledFontFaceTests' class note).
    # NOT YET SHOT: the first run (2026-10-05, DRA-1048) was on a LOCKED console session and
    # every capture - the unchanged 'options-window' control included - came back solid black,
    # so nothing was committed. Shoot these on an unlocked desktop and check them against the
    # predictions above before any doc embeds them.
    'options-look-font' = @{ Title = 'Options'; Env = @{ EQBUDDY_OPTIONS = '1' }
                           Set = @{ AppFont = 'atkinson-hyperlegible-next' } }
    'options-look-font-light' = @{ Title = 'Options'; Env = @{ EQBUDDY_OPTIONS = '1' }
                           Set = @{ AppFont = 'atkinson-hyperlegible-next'; Theme = 'Solarized' } }
    # The alert banner, in its placement face (Options open is what shows it): one line,
    # "★ Alert banner — drag me to where alerts should appear", in Atkinson.
    'alert-banner-font' = @{ Title = 'EQBuddy Alert'; Env = @{ EQBUDDY_OPTIONS = '1' }
                           Set = @{ AppFont = 'atkinson-hyperlegible-next' } }
    # 'hud-chips' seed exactly (below), in Atkinson: one blue "Skeleton 0:13"-ish chicklet.
    'hud-chips-font'  = @{ Title = 'EQBuddy HUD Chips'
                           Env = @{}
                           Set = @{ TrackSpawns = $true; MezChipsEnabled = $true
                                    AppFont = 'atkinson-hyperlegible-next' }
                           Append = @('You begin casting Mesmerization.'
                                      'a skeleton has been mesmerized.') }
    # 2026-09-29: Options -> Look scrolled to "Damage & healing colours" (EQBUDDY_KIND_WHEEL =
    # 'block' brings it into view). PREDICTION: eleven rows in the legend's order (Melee,
    # Skills, Ranged, Spells, DoT, Damage shield, Procs, Pet, Direct heals, HoT, Other), each a
    # swatch + its word; Melee's swatch MAGENTA with a Reset beside it and no Reset on any
    # other row; "Reset all" under the list; an info hint beside the heading.
    'options-kind-colours' = @{ Title = 'Options'
                           Env = @{ EQBUDDY_OPTIONS = '1'; EQBUDDY_KIND_WHEEL = 'block' }
                           Set = @{ KindColours = @{ Melee = '#E040FB' } } }
    # The colour wheel OPEN on the DoT row (EQBUDDY_KIND_WHEEL = 'DoT'). A popup is its own
    # HWND, so Popups = $true composites it (trap 79). PREDICTION: a hue/saturation disc with
    # red at 3 o'clock and green up-left, the thumb on DoT's violet (#9B86D6: hue ~253, i.e.
    # lower-left of centre), a Brightness slider near 84%, a preview swatch and "#9B86D6" in
    # the hex box. The committed caveat for trap 79's translucent border applies.
    'options-kind-wheel' = @{ Title = 'Options'
                           Env = @{ EQBUDDY_OPTIONS = '1'; EQBUDDY_KIND_WHEEL = 'DoT' }
                           Popups = $true; Set = @{} }
    # Options → Cards & windows, which is the screen a player opens when a card has gone
    # missing — #219 (typical-usual-chaos) went looking for Motes here and found nothing
    # saying where it went. The "… are tabs in here now" lines under the folded cards only
    # exist on this tab, and the tab is a SETTING rather than a hook, so it has to be
    # staged or the shot photographs "Look" and proves nothing.
    # Options -> Alerts & chips, scrolled to the mez-duration editor. A row that is a
    # label, a box and a source line is exactly the shape traps 14 and 19 bite: a name
    # clipped against its box, or a heading that resolves to nothing and renders as body
    # text. Neither shows in a diff or a render test.
    # Zoomed out, because the rows sit below the fold of a tab this long and the window
    # scrolls: at 100% the shot is a picture of the buff-set editor above them.
    #
    # RE-SHOT 2026-09-08 for the prose-to-hover pass 2. PREDICTED BEFORE THE CAPTURE: THREE
    # paragraphs leave this tab — the slow chip's, the raid-detection one under "Only during
    # raids", and the buff-list one under "only show buffs about to fade" — each replaced by
    # an ⓘ at the end of its tick-box row, so the window comes back materially shorter than
    # 420x830. **The buff-set paragraph ("Pick the buffs this character never camps
    # without…") is STILL PRINTED IN FULL**, and that is the reviewable half: it is 109 words,
    # past what the bounded tooltip can be read in, so it stayed by policy rather than by
    # oversight (`SettingsProsePass2Tests`). So is the alert-banner sentence near the top,
    # which the recipe below already asserts. The mez-duration rows this shot exists for are
    # untouched — if the picture no longer reaches them, the zoom needs revisiting, not the
    # conversion.
    # SHOT: 420x796, down from 420x830, and every clause held — three ⓘ with no paragraphs
    # under them, the alert-banner sentence and BOTH kept paragraphs printed in full, and the
    # mez-duration rows still reached at the same 0.55 zoom.
    #
    # RE-SHOT 2026-09-23 for DRA-352 D3 (Founder direction on the card's screenshot).
    # PREDICTED BEFORE THE CAPTURE: the header has NO alert-banner sentence under Alert
    # sound and NO "Used wherever EQBuddy speaks" line under Alert voice; the Buffs block
    # ends at "warn at … seconds left" - NO "Buff set — the missing line" heading, paragraph,
    # character note, class picker or search box (the Buff set floating window is the
    # editor now); "Track spawns" and "Mez countdown chips" each carry an ⓘ with NO line
    # beneath; "Mez durations" carries an ⓘ and ONE printed line, "Defaults are as
    # documented on EQLWiki — type over any duration if your timers differ.", and each row's
    # note reads "as documented" with no "(eqlwiki)". The rows and boxes are all still
    # there. Materially SHORTER than 420x796 at the same 0.55 zoom.
    'options-mez'     = @{ Title = 'Options'
                           Env = @{ EQBUDDY_OPTIONS = '1' }
                           Set = @{ OptionsTab = 'alerts'
                                    WindowZooms = @{ options = 0.55 } } }
    # PREDICTION since 2026-09-05 (HUD subtraction cuts 1 and 2): EIGHT rows in the card
    # list - Combat, Healing, Kills & Drops, Gear & Loot, Watch, Buffs, Progress, Motes -
    # with no "Quests" and no "World" among them, and none of the four notes those two
    # carried: no "Sky Quest / Epics are tabs in here now", and no "Travels & Deaths / Zone
    # map / Travel route / Spawn timers are tabs in here now". A note hangs under the
    # SURVIVING card and there is none in either case.
    #
    # This screen is the one #219 was filed from, so it is the picture that says out loud
    # what the two cuts cost: someone hunting for any of those six names finds no row here
    # at all. Recorded in HELM-FEEDBACK.md rather than papered over - and cut 2's half is
    # the bigger one, four names against two.
    #
    # AMENDED SA-3 (2026-09-05), and the amendment IS the re-shoot that was owed. The two
    # paragraphs above describe a gap that has been CLOSED: #335/#336 landed Bevel's
    # Options-gap ruling (I-11 section 4), so the six names are on this screen again, under a
    # "No longer on the widget" heading below the card rows - "Sky Quests / Epics ... are
    # tabs in the Quest tracker now", "Travels & Deaths / Zone map / Travel route / Spawn
    # timers ... are tabs in the World window". The committed PNG predated that and could not
    # show it, which is precisely why the re-shoot was owed rather than optional.
    # SHOT 2026-09-05, 420x439: eight card rows exactly as predicted (Combat, Healing, Kills &
    # Drops, Gear & Loot, Watch, Buffs, Progress, Motes), no Quests row, no World row, and the
    # retired list present with both sentences. Height dropped from the prior 420x490 prediction
    # because SR-2 moved the gear-checklist import block off this Options tab onto GearCardView
    # — that chrome is gone here (standing: soft re-shoot amends its own shoot.ps1 prediction
    # in-commit). The rest of the tab is unchanged.
    #
    # RE-SHOT 2026-09-08 for the prose-to-hover pass (Bevel's faces, Helm-signed). PREDICTED
    # BEFORE THE CAPTURE: the three headings ("What EQBuddy shows", "Mini dashboard",
    # "Floating windows") each carry an ⓘ with NO paragraph beneath, the double-click and
    # target-drops rows carry an ⓘ at the end of the row with their paragraphs gone, the two
    # notes under the mini-dashboard tick boxes and the short recent-rate line are STILL
    # PRINTED, and the window is materially SHORTER at the same 420 width.
    # SHOT: 420x392, down from 420x439, and every clause above held. The height is the
    # reviewable number here — five paragraphs left the body and the window sizes to its
    # content, so a re-shoot that came back the same height would mean the conversion had
    # only ADDED affordances and left the prose behind it (the duplicate half of
    # `SettingsProsePolicyTests`, which a source scan can see but a player cannot).
    #
    # RE-SHOT 2026-09-23 for DRA-352 D2 (Founder direction on the card's screenshot).
    # PREDICTED BEFORE THE CAPTURE: "What EQBuddy shows" + its ⓘ over the same eight card
    # rows with their three absorbed notes; NO "No longer on the widget" block under them
    # (Helm LOCKED the drop of OverlaySections.Retired); "Mini dashboard" + its ⓘ over the
    # tick boxes with NOTHING under them - no top-row note, no pet note, no Restore default
    # order button; NO "Floating windows" heading or tick list at all (its switch is the pin
    # on each floating window now); then the double-click and target-drops rows with their
    # ⓘ, and the Recent-rate row with its one-line caption. Materially SHORTER than 420x392:
    # three paragraphs, a button, a heading and a six-box list left the body.
    'options-cards'   = @{ Title = 'Options'
                           Env = @{ EQBUDDY_OPTIONS = '1' }
                           Set = @{ OptionsTab = 'cards'
                                    WindowZooms = @{ options = 0.55 } } }
    # The quick tour itself, page by page. Its five illustrations went a month out of date
    # showing an app that no longer existed — emoji card icons, a card called "Tracked",
    # no KPI strip — and nothing caught it, because seeing page 4 meant installing the app
    # and clicking Next three times. These are what make the tour reviewable at all; shoot
    # them whenever an image under Assets/tutorial changes.
    'tour-widget'     = @{ Title = 'Welcome to EQBuddy'; Env = @{ EQBUDDY_TOUR = '2' }; Set = @{} }
    'tour-combat'     = @{ Title = 'Welcome to EQBuddy'; Env = @{ EQBUDDY_TOUR = '4' }; Set = @{} }
    'tour-watch'      = @{ Title = 'Welcome to EQBuddy'; Env = @{ EQBUDDY_TOUR = '5' }; Set = @{} }
    'tour-mini'       = @{ Title = 'Welcome to EQBuddy'; Env = @{ EQBUDDY_TOUR = '7' }; Set = @{} }
    'tour-history'    = @{ Title = 'Welcome to EQBuddy'; Env = @{ EQBUDDY_TOUR = '8' }; Set = @{} }
    # The GEAR & LOOT theme's window, one shot per tab. Trap 22 on the gear one: the
    # shared fixture imports no gear list, so without seeding it that tab is a one-line
    # empty state and the shot proves nothing about the rows.
    'gearloot-loot'   = @{ Title = 'Gear & Loot'
                           Env = @{ EQBUDDY_GEARLOOT = 'loot' }
                           Set = @{} }
    # #250 PR 2 re-shot this. PREDICTION, written before the run: the gear list stops
    # carrying its own hard 320 and takes the WINDOW's cap instead, so at the design opening
    # height (400) the list gets 306 and the 94 units of pinned chrome below it — the
    # auto-tick note, the ⧉ copy of /outputfile inventory, and the import report — fit
    # INSIDE the window body rather than pushing the panel past it. So: no outer scrollbar
    # on the window, and the ⧉ copy visible without scrolling, which is the affordance
    # trap 34 has a must-list row for on this very surface. Five seeded rows nowhere near
    # either cap, so the ROWS themselves must be identical to the committed shot — a
    # changed row set would mean this is a picture of something else (trap 23).
    'gearloot-gear'   = @{ Title = 'Gear & Loot'
                           Env = @{ EQBUDDY_GEARLOOT = 'gear' }
                           Set = @{
                               GearChecklistName = 'Kael push'
                               GearChecklist = @(
                                   @{ Slot = 'HEAD'; Item = 'Crown of Narandi'; Source = 'Kael Drakkel' }
                                   @{ Slot = 'HANDS'; Item = 'Gloves of Dark Embers'; Source = 'Sebilis'; Acquired = $true }
                                   @{ Slot = 'PRIMARY'; Item = 'Blade of Carnage'; Source = 'Kael Drakkel' }
                                   @{ Slot = 'NECK'; Item = 'Silver Chain of Dread'; Source = 'Plane of Fear' }
                                   @{ Slot = 'HEAD'; Item = 'Exquisite Velium Shard'; IsExaltation = $true
                                      ExaltationEffect = '+15 hp'; Source = 'Kael Drakkel' }
                               ) } }
    # The EMPTY gear tab, which is the state David was actually looking at on 2026-08-20
    # when he said the surface "is telling me to import it but not telling me how or giving
    # me the tool with which to do it". Trap 22 says a surface with no fixture state cannot
    # be reviewed - but here the empty state IS the state under review, and it is the only
    # one a new player ever sees. So it gets its own shot rather than being the accident of
    # an unseeded profile: same tab, deliberately nothing seeded, and the review question is
    # whether both routes out of it are legible (the shopping-list import, and the in-game
    # command that makes the ticks happen by themselves).
    # The INVENTORY tab - the Gear Locker and Inventory windows merged into it (David,
    # 2026-08-20: "we should at least put our gear locker into
    # this window so Gear and Loot can complete a theme"). It reads the real inventory
    # dump from the game folder, which the throwaway profile does not have - so this
    # shot photographs the no-dump state, which is a REAL state and the one a new player
    # meets. Predicted before running: the recipe line, the copy button, no slot groups.
    'gearloot-inventory' = @{ Title = 'Gear & Loot'
                           Env = @{ EQBUDDY_GEARLOOT = 'inventory' }
                           Set = @{} }
    'gearloot-gear-empty' = @{ Title = 'Gear & Loot'
                           Env = @{ EQBUDDY_GEARLOOT = 'gear' }
                           Set = @{} }
    # The post-update popup, which no shot covered until 2026-08-20 - and it is the ONE
    # surface every player sees on every release, on every platform. It opens by itself
    # when LastSeenVersion differs from the running build, so the fixture just has to lie
    # about which version was last seen; there is no env hook and it does not need one.
    #
    # 1.96.1 rather than "the previous release", deliberately: it makes the popup render
    # BOTH shipped versions, so a shot shows the MOVED badge next to ordinary bullets
    # rather than in isolation. A badge photographed alone proves it draws; a badge
    # photographed beside a bullet proves it reads as different (David, 2026-08-20).
    'whats-new'       = @{ Title = "What's new in EQBuddy"
                           Env = @{}
                           Set = @{ LastSeenVersion = '1.96.1' } }
    'zone-map'        = @{ Title = 'EQBuddy World'; Env = @{ EQBUDDY_MAP = '1' }; Set = @{} }
    # ---- DRA-216 D5: the map's target layer -------------------------------------------------
    #
    #   'zone-map-target' — the same window as 'zone-map' with THREE things staged that the
    #     row above deliberately has none of: a map pack, a tracked goal, and a kill with a
    #     fresh /loc behind it. Put the two side by side and the difference is exactly this
    #     slice plus the pack, which is why the no-pack row stays rather than being upgraded.
    #
    #   THE EXHIBIT IS THE SHIPPED CATALOGS' OWN, not a fixture's: Blackened Wand's item page
    #   names Priest Amiaz in Befallen, and the spawn catalog knows him as one of Befallen's
    #   nameds. So the ringed dot also carries a REAL learned countdown (S14) rather than the
    #   ordinary point's projection — a shot staged on an invented creature would photograph
    #   the estimate arm and say nothing about the one the slice claims (trap 23).
    #
    #   THE LINES ARE `AppendLive`, and they have to be. The point archives only where a kill
    #   lands near a /loc the app has already read, and the startup replay deliberately does
    #   not re-fire; staged through `Append` this would be a correct no-op photographed as a
    #   broken feature, which is the trap the AppendLive comment above was written for.
    #
    #   PREDICTED (trap 23), before the take:
    #     * The World window on its Map tab, drawing the staged square with the /loc marker
    #       at map (-200, -100) — the FromLoc inversion of "100, 200".
    #     * ONE spawn circle wearing the accent (Priest Amiaz is a catalog named), with a
    #       DASHED ring around it and no recolouring of the circle itself.
    #     * A side panel headed "Going after — Befallen" ABOVE "Named — Befallen": one goal
    #       row naming Blackened Wand and Priest Amiaz, then "1 of your 1 archived spawn
    #       points here is one of these", then the note saying EQBuddy does not know where
    #       anything spawns.
    #     * NO "Drops somewhere else" heading — Blackened Wand's page names Befallen and
    #       nowhere else, which is the honest single-zone case.
    #
    #   TAKEN 2026-09-20 AND EVERY PREDICTION HELD. One thing the prediction did not cover and
    #   the picture does: the /loc marker, the spawn circle, its target ring and the camp pin
    #   all land on the SAME spot, because one /loc staged both the position and the kill. That
    #   is a true consequence of the staging rather than a layout defect — a real session
    #   /locs in several places — but it does make the dashed ring hard to read at the fitted
    #   zoom. Said here rather than restyled: the density question is Bevel's, and trap 79's
    #   rule is that you do not change the product because of what a capture looks like.
    'zone-map-target' = @{ Title = 'EQBuddy World'
                           Env = @{ EQBUDDY_MAP = '1' }
                           Maps = @{ befallen = @(
                               'L -600.0, -600.0, 0.0, 600.0, -600.0, 0.0, 200, 200, 200'
                               'L 600.0, -600.0, 0.0, 600.0, 600.0, 0.0, 200, 200, 200'
                               'L 600.0, 600.0, 0.0, -600.0, 600.0, 0.0, 200, 200, 200'
                               'L -600.0, 600.0, 0.0, -600.0, -600.0, 0.0, 200, 200, 200'
                               'P 0.0, 0.0, 0.0, 240, 200, 60, 3, Zone_In') }
                           AppendLive = @(
                               'You have entered Befallen.'
                               'Your Location is 100.00, 200.00, 5.00'
                               'You have slain Priest Amiaz!')
                           Set = @{
                               TrackedUpgrades = @{ 'testchar_test' = @(
                                   @{ Item = 'Blackened Wand'; Slot = 'PRIMARY'
                                      Over = 'Rusty Dagger +2'
                                      TrackedAt = '2026-09-15T20:14:00' }) }
                           } }
    #   'zone-map-target-off' — the SAME fixture with the layer's own toggle off, which is the
    #   half the row above cannot photograph. D5's Planner review found the layer shipped with
    #   no way to turn it off at all (finding D5-1), so a picture of the switch in its other
    #   state is what makes the fix reviewable rather than described: put the two side by side
    #   and the ONLY differences are the chip's fill and the layer itself.
    #
    #   IT IS A SHOT AND NOT A CAVEAT because the state is stageable — one bool in the same
    #   `Set` block the row above already writes. An illustration of our own UI is a capture
    #   with a recipe or it does not ship, and "the off state presumably looks like the map
    #   without the block" is exactly the invented picture that lock exists to refuse.
    #
    #   PREDICTED (trap 23), before the take:
    #     * The same World window on Map, the same square, the same /loc marker and the same
    #       camp pin — the preference is about the layer, not about the map.
    #     * The "Going after" chip UNFILLED in the top bar, still there and still hoverable.
    #     * The spawn circle still drawn and still wearing the accent (Priest Amiaz is a
    #       catalog named), with NO dashed ring outside it.
    #     * NO "Going after — Befallen" block: the side panel starts at "Named — Befallen",
    #       which is the pre-D5 map exactly.
    #     * The goal is NOT untracked — nothing on this screen says otherwise, and the Helper
    #       room (not photographed here) still lists it.
    #
    #   TAKEN 2026-09-20 AND EVERY PREDICTION HELD.
    'zone-map-target-off' = @{ Title = 'EQBuddy World'
                           Env = @{ EQBUDDY_MAP = '1' }
                           Maps = @{ befallen = @(
                               'L -600.0, -600.0, 0.0, 600.0, -600.0, 0.0, 200, 200, 200'
                               'L 600.0, -600.0, 0.0, 600.0, 600.0, 0.0, 200, 200, 200'
                               'L 600.0, 600.0, 0.0, -600.0, 600.0, 0.0, 200, 200, 200'
                               'L -600.0, 600.0, 0.0, -600.0, -600.0, 0.0, 200, 200, 200'
                               'P 0.0, 0.0, 0.0, 240, 200, 60, 3, Zone_In') }
                           AppendLive = @(
                               'You have entered Befallen.'
                               'Your Location is 100.00, 200.00, 5.00'
                               'You have slain Priest Amiaz!')
                           Set = @{
                               ShowGearTargetsOnMap = $false
                               TrackedUpgrades = @{ 'testchar_test' = @(
                                   @{ Item = 'Blackened Wand'; Slot = 'PRIMARY'
                                      Over = 'Rusty Dagger +2'
                                      TrackedAt = '2026-09-15T20:14:00' }) }
                           } }
    # ---- DRA-42 D3: the map's guide-step layer ---------------------------------------------
    #
    #   'zone-map-guide' — 'zone-map-target''s staging shape for the SECOND layer: a pack, a
    #   TRACKED QUEST (not a tracked upgrade), and a kill with a fresh /loc behind it.
    #
    #   THE EXHIBIT IS D1's, off the shipped catalogs (trap 23): Armor of Ro Quests needs a
    #   Nightfall Giant's Head, whose item page names "a nightfall giant" in West Commonlands
    #   (map file commons.txt). The kill is the dropper's own log spelling, so the strict name
    #   fold is what joins it — no fuzzy match is involved. `AppendLive` for the reason the
    #   row above gives.
    #
    #   PREDICTED (trap 23), before the take:
    #     * The World window on Map, the staged square, the /loc marker at map (-200, -100).
    #     * ONE dim (ordinary, not named) spawn circle with a solid DIAMOND round it in the
    #       theme's good ink — and NO dashed ring, because nothing is tracked in the gear layer.
    #     * A side panel headed "Guide steps — West Commonlands" ABOVE "Named — …": step rows
    #       for Armor of Ro's West Commonlands steps (Nightfall Giant's Head, Sand of Ro), then
    #       "1 of your 1 archived spawn points here serves one of these steps.", then the note
    #       saying EQBuddy does not know where anything spawns.
    #     * NO "Going after" block (nothing tracked there), but BOTH chips in the top bar —
    #       "Going after" and "Guide steps" — filled.
    #
    #   TAKEN 2026-09-30. Held: the diamond (and no dashed ring), the block above "Named", the
    #   points line and the note, both chips filled. TWO MISSES, both true of the fixture rather
    #   than defects: (1) the circle is a NAMED, not an ordinary dot — the spawn catalog knows
    #   Nightfall Giant in West Commonlands, so the kill also started a learned countdown and
    #   planted its camp pin on the same spot; (2) the rows are not only Armor of Ro's — the
    #   shared fixture's own ledger has STARTED other quests with steps here (Assist the Great
    #   Xelha, Monk Sash Quests), which are the Relevant group, so the block lists four rows and
    #   counts "4 more", exactly the cap's sentence.
    'zone-map-guide'  = @{ Title = 'EQBuddy World'
                           Env = @{ EQBUDDY_MAP = '1' }
                           Maps = @{ commons = @(
                               'L -600.0, -600.0, 0.0, 600.0, -600.0, 0.0, 200, 200, 200'
                               'L 600.0, -600.0, 0.0, 600.0, 600.0, 0.0, 200, 200, 200'
                               'L 600.0, 600.0, 0.0, -600.0, 600.0, 0.0, 200, 200, 200'
                               'L -600.0, 600.0, 0.0, -600.0, -600.0, 0.0, 200, 200, 200'
                               'P 0.0, 0.0, 0.0, 240, 200, 60, 3, Zone_In') }
                           AppendLive = @(
                               'You have entered West Commonlands.'
                               'Your Location is 100.00, 200.00, 5.00'
                               'You have slain a nightfall giant!')
                           Ledger = @{ Tracked = @('Armor of Ro Quests') }
                           Set = @{} }
    # THE TRAVELS TAB, which had no recipe until 2026-09-05 and did not need one: it was
    # the one World room the WIDGET drew, on the misc card, so EQBUDDY_EXPAND=1 put it in
    # 'widget-expanded' for free. HUD subtraction cut 2 removed that card, which would have
    # left the surface unphotographable and therefore unreviewable-but-looking-reviewed
    # (trap 22) - so EQBUDDY_WORLD landed with the cut and this row landed with the hook.
    # It is also the illustration lock working the way it is supposed to: a capture arrives
    # WITH its recipe, in the same change.
    #
    # PREDICTION: the World window, native chrome reading "World", a four-chip strip (Map
    # badged with the fixture's last zone, Camps, Path, Travels - Travels lit), and under it
    # the Travels body: a "Deaths" heading with no rows (the fixture has no death line), a
    # "Zones visited" heading over SIX rows with times - the replay zones Befallen / West
    # Commonlands / Befallen / West Commonlands / East Commonlands / West Commonlands - and
    # NO markers heading at all (MarkersLabel collapses when the list is empty). Pinned
    # BELOW the body, exactly once: the "Drop camp marker" action row with the "Show in mini
    # dashboard" star and its label, which appear on the Travels tab alone - that star is
    # the only writer MiniStats has for 'deaths', and this shot is the only picture of it.
    #
    # TWO PREDICTION MISSES ON THE FIRST RUN, and the second is why this row was worth
    # adding at all. (a) "Befallen and West Commonlands" undercounted: the fixture zones
    # SIX times, not twice, and the number came from a doc line rather than from the log -
    # trap 23's rule is to derive the prediction, and a phrase copied from another comment
    # is not a derivation. (b) "Drop camp marker" appeared TWICE, once inside the scroller
    # and once pinned. That was not new: `TravelsView` inserted its own copy at the top of
    # the body FOR THE INLINE CARD - its own doc comment said so - while both surviving
    # hosts pin one as chrome. It had rendered twice since the World fold in a window no
    # committed illustration had ever photographed. The in-body copy went with the card.
    'world-travels'   = @{ Title = 'EQBuddy World'; Env = @{ EQBUDDY_WORLD = '1' }; Set = @{} }
    # The KILLS & DROPS theme (2026-08-21). Both were reachable before the fold — one as
    # a widget card, one as a cog-menu window — and both are tabs now, so both get a shot:
    # a tab nobody photographs is a tab nobody reviews (trap 22).
    #
    # THE FILENAME STAYS 'drops-window' even though the window did not. README.md embeds
    # docs/screenshots/drops-window.png, and a shot name IS a filename (trap 21) — renaming
    # it here would leave a broken image in the README and a stale PNG in the repo. The
    # TITLE had to change, because that is what the capture matches on.
    # The wiki re-check ↻ and its freshness caption on every creature heading (#226).
    # EVERY creature the fixture drops from is seeded, the same set as 'wiki-pack' below,
    # because the shot is NOT offline: the first run seeded two pages and predicted
    # "wiki not read yet" for the rest — and the app, correctly, fetched the rest live and
    # captioned them "just now". A real state, a correct render, and a picture of the
    # wrong fixture (trap 23). Seeding all of them is what makes the shot deterministic.
    #
    # PREDICTION, written before the shot: every heading reads "wiki read just now" with a
    # DIM ↻ (inside the 30 s rule) EXCEPT Skeleton, seeded five days old, which reads
    # "wiki read 5d ago" with a live ↻. Still inside the 7-day lifetime on purpose: older
    # than that is expired, re-fetched live, and "just now" again.
    'drops-window'    = @{ Title = 'Kills & Drops'
                           Env = @{ EQBUDDY_CREATURE = 'drops' }; Set = @{}
                           Wiki = $DropsFixtureWiki }
    'creature-kills'  = @{ Title = 'Kills & Drops'
                           Env = @{ EQBUDDY_CREATURE = 'kills' }; Set = @{} }
    # The quick tour's last page illustrates this window. Trap 22 applies hard: history
    # rows come from FINISHED sessions, and make-test-session.ps1 deliberately compresses
    # every idle gap so the fixture is ONE live session — so an unseeded profile shows an
    # empty list and a shot of it says nothing about the surface. Pre-runs below.
    'history-window'  = @{ Title = 'Session History'
                           Env = @{ EQBUDDY_HISTORY = '1' }
                           Set = @{}
                           Prime = @(
                               @{ Character = 'Aludra'; Fraction = 0.45 }
                               @{}
                           ) }
    # The cross-session level/AA charts. They render ONLY with a single-character filter
    # and NO session selected, so EQBUDDY_HISTORY=charts exists to reach that state.
    #
    # THREE primed sessions for ONE character, each shifted to its own day and carrying its
    # own ding. The shift is what makes them three: SessionRepository adopts on
    # (Server, Character, StartUtc), so same-fixture slices share a start and collapse to
    # one row no matter how their content differs. Fully real ingest — parse, SessionStats,
    # exit-checkpoint — the same path every other shot drives. Each run also carries an AA
    # total, because the surface draws TWO charts and a shot of one of them would quietly
    # under-report what the panel does (README's caption promises "level and AA charts").
    'history-charts'  = @{ Title = 'Session History'
                           Env = @{ EQBUDDY_HISTORY = 'charts' }
                           Set = @{}
                           Prime = @(
                               @{ Character = 'Aludra'; Fraction = 0.35; ShiftDays = 3
                                  Lines = @('You have gained a level! Welcome to level 22!',
                                            'You have gained an ability point!  You now have 3 ability points.') }
                               @{ Character = 'Aludra'; Fraction = 0.65; ShiftDays = 2
                                  Lines = @('You have gained a level! Welcome to level 23!',
                                            'You have gained 3 ability point(s)!  You now have 6 ability point(s).') }
                               @{ Character = 'Aludra'; Fraction = 0.9;  ShiftDays = 1
                                  Lines = @('You have gained a level! Welcome to level 24!',
                                            'You have gained 3 ability point(s)!  You now have 9 ability point(s).') }
                               @{}
                           ) }
    # The fight timeline, from the fixture log's own fights — the EQBUDDY_TIMELINE hook
    # existed (drag-verify uses it) and no shot ever did, so README's fight-timeline.png
    # was a hand-taken one-off nobody could regenerate.
    'fight-timeline'  = @{ Title = 'EQBuddy fight timeline'
                           Env = @{ EQBUDDY_TIMELINE = '1' }
                           Set = @{} }
    # Options → Behavior: the tab that answers "why is EQBuddy doing/not doing X", and as
    # of #238 the home of the Alt+Tab opt-out with its taskbar-cost warning. Zoomed out
    # like its siblings — the tab is one of the two longest and at 100% the shot is a
    # picture of its top third.
    #
    # RE-SHOT 2026-09-08 for the prose-to-hover pass 2, and this is the tab that loses the
    # most. PREDICTED BEFORE THE CAPTURE: SEVEN paragraphs leave — the two under "Hide
    # EQBuddy while the game is running but not focused" and "Keep EQBuddy above fullscreen
    # overlays", the one under "Global hotkeys" (its ⓘ is on the HEADING, since the rows
    # under it are rebuilt on every click), the regen-override one, the two under auto-empty
    # and its archive, and the CPU/memory one at the bottom. Setup's note is the eighth and
    # is NOT here: `OptionsWindow` has nowhere to put the first-run screen, so it draws no
    # Setup row at all — which is exactly why `ShellHostTests` compares `behaviorHints`
    # across the hosts as a DIFFERENCE rather than an equality. The window comes back much
    # shorter than 420x505.
    #
    # **THREE paragraphs are STILL PRINTED IN FULL, and a picture missing any of them is the
    # defect rather than the tidier screen it would look like**: the Alt+Tab note (*"the tray
    # icon is how you get EQBuddy back"* — this shot exists for #238's taskbar-cost warning
    # in the first place), the "hide while the game isn't running" note (*"Launch EQBuddy
    # again from the Start menu"*), and EQBuddy Mobile's two lines at the top. Each names a
    # DOOR or a default, and each is a row with its reason in `SettingsProsePass2Tests`.
    # SHOT: 420x379, down from 420x505 — the biggest drop of the pass, and the whole tab now
    # fits at 0.55 where it used to run past the fold. All seven ⓘ present with their
    # paragraphs gone, no Setup row (as predicted), and the three kept paragraphs printed in
    # full: EQBuddy Mobile's two lines, the "hide while the game isn't running" note, and the
    # Alt+Tab note ending "The tray icon is how you get EQBuddy back."
    'options-behavior' = @{ Title = 'Options'
                            Env = @{ EQBUDDY_OPTIONS = '1' }
                            Set = @{ OptionsTab = 'behavior'
                                     WindowZooms = @{ options = 0.55 } } }
    # Options → Behavior → "Help improve EQBuddy", the opt-in heartbeat's row (DRA-362 TEL-PR3,
    # docs/v2/telemetry.md §7/§8.3). Both states, because the row's whole job is to show the
    # entire payload in each. EQBUDDY_SCROLL_TELEMETRY brings the row (last in the tab) into view.
    #
    # PREDICTED BEFORE THE CAPTURE (trap 23). OFF: the toggle unticked; NO status line (§8.3 §D
    # state 4 draws nothing); the bold heading "Off — nothing is being sent. Heartbeats sent
    # earlier age out within 90 days."; the three numbered fields; the "What turning this OFF
    # does" / "does NOT do" pair; "Delete my telemetry data…" DIMMED.
    # ON: the toggle ticked; the status line "On — no heartbeats sent yet" — and it can never be
    # anything else here, because an isolated profile NEVER sends (TelemetryHeartbeat.MaySend)
    # and the fixture has no network; "On." + the lead; field 1 reading "3a71c04b… (your random
    # number, created when this was turned on…" (DRA-1980) off the seeded id (§8.3.1 row 14 — the fixture has no id, so it is seeded, trap
    # 23); the same OFF-consequence pair; the delete button at full strength.
    'options-telemetry-off' = @{ Title = 'Options'
                            Env = @{ EQBUDDY_OPTIONS = '1'; EQBUDDY_SCROLL_TELEMETRY = '1' }
                            Set = @{ OptionsTab = 'behavior'
                                     WindowZooms = @{ options = 0.8 } } }
    'options-telemetry-on' = @{ Title = 'Options'
                            Env = @{ EQBUDDY_OPTIONS = '1'; EQBUDDY_SCROLL_TELEMETRY = '1' }
                            Set = @{ OptionsTab = 'behavior'
                                     TelemetryEnabled = $true
                                     TelemetryInstallId = '3a71c04b-5e2d-4f18-9c6a-0b7d2e4f8a91'
                                     TelemetryPromptShown = $true
                                     WindowZooms = @{ options = 0.8 } } }
    # Options → Behavior → the character card file (DRA-1288 D2), its own block below the
    # heartbeat's. EQBUDDY_SCROLL_CHARACTER_CARD brings it (now last in the tab) into view. Shot
    # in the default theme and in Solarized (-light), the plan's two.
    #
    # PREDICTED BEFORE THE CAPTURE (trap 23): the toggle TICKED, labelled "Keep a character card
    # file for the character you are playing"; the lead printed in full ("EQBuddy keeps this file
    # on your PC and sends it nowhere. …"); the contents sentence ending "Other players are never
    # in it."; a "Folder:" line carrying this run's isolated profile path ending in
    # "\Character cards"; three buttons — Open folder, Write it now, Delete card files — and NO
    # result line under them (nothing has been pressed).
    #
    # DRA-1446 D2 extends it with the "Connect an AI app" sub-block under those rows. PREDICTED:
    # the heading; "An AI app on this PC that supports MCP can read your character card through
    # EQBuddy. …"; the lead above printed a SECOND time, word for word; "Add this to the app's
    # MCP server settings:"; a themed read-only box holding indented JSON whose "command" is this
    # build's own EQBuddy.exe (backslashes doubled) and whose "args" is ["--mcp"]; a Copy button
    # and NO "Copied." line.
    'options-character-card' = @{ Title = 'Options'
                            Env = @{ EQBUDDY_OPTIONS = '1'; EQBUDDY_SCROLL_CHARACTER_CARD = '1' }
                            Set = @{ OptionsTab = 'behavior'
                                     CharacterCardEnabled = $true
                                     WindowZooms = @{ options = 0.8 } } }
    'options-character-card-light' = @{ Title = 'Options'
                            Env = @{ EQBUDDY_OPTIONS = '1'; EQBUDDY_SCROLL_CHARACTER_CARD = '1' }
                            Set = @{ OptionsTab = 'behavior'
                                     Theme = 'Solarized'
                                     CharacterCardEnabled = $true
                                     WindowZooms = @{ options = 0.8 } } }
    # The v2.0.7 telemetry NOTE on the widget (DRA-2010; docs/v2/telemetry.md §8.3 §A). It
    # replaced DRA-1980's blocking notice window, so it is a widget shot, not a window shot. An
    # isolated profile is never switched on, so EQBUDDY_SHOW_TELEMETRY_NOTE draws the note
    # there, DISPLAY ONLY: it writes nothing and sends nothing. PREDICTED (trap 23): under the
    # header, a bordered box with the accent heading "EQBuddy now sends a small check-in"; the
    # body naming a random id, the app version and the Windows version, then "No names,
    # characters, chat, logs or files."; the purpose line "It shows how many people use EQBuddy
    # and how, so David can plan support and resources."; the dim off line "To turn it off, go
    # to Options → Behavior → Help improve EQBuddy. Off there stays off." ending in a "Learn
    # more" link; "Open Options" and "Got it" buttons. -returning adds, before the off line,
    # "This version turns it back on even if you said "Not now", turned it off or deleted your
    # data before. Only turning it off from now on stays off." -light is the generic form in
    # Solarized.
    'telemetry-note' = @{ Title = 'EQBuddy'
                            Env = @{ EQBUDDY_SHOW_TELEMETRY_NOTE = 'generic' }
                            Set = @{} }
    'telemetry-note-returning' = @{ Title = 'EQBuddy'
                            Env = @{ EQBUDDY_SHOW_TELEMETRY_NOTE = 'returning' }
                            Set = @{} }
    'telemetry-note-light' = @{ Title = 'EQBuddy'
                            Env = @{ EQBUDDY_SHOW_TELEMETRY_NOTE = 'generic' }
                            Set = @{ Theme = 'Solarized' } }
    # The "Review which session?" picker (#74): shows only for an archive holding MORE
    # than one session, which the fixture log never does — so the shot stages a
    # three-session archive (the fixture concatenated with day-shifted copies of itself;
    # sessions split on a 60-minute gap, so day shifts are unambiguous). The file lives
    # OUTSIDE the Logs folder on purpose: an extra eqlog in there with patched stamps
    # could become the newest log and hijack what the app tails (trap 24's shape).
    'session-picker'  = @{ Title = 'Review which session?'
                           Set = @{}
                           ReviewSessions = 3 }
    # The wiki contribution pack (#217 Ask 1). Trap 22: with an empty profile every row
    # is "not checked yet", because the pack's state comes from the WIKI LOOKUP and not
    # from the log — a shot of that proves nothing about the rows underneath and reads as
    # reviewed anyway. So the wiki page cache is seeded below, which also keeps the shot
    # offline and deterministic: without it the app would fetch eqlwiki for real and the
    # picture would change with the wiki.
    #
    # The spread is deliberate — one page with no loot at all, two pages missing drops,
    # and the rest complete so the "already on eqlwiki" count has something to say.
    # PageMissing and Pending are NOT staged: both need a lookup that fails, which cannot
    # be forced from a cache file. WikiPackRenderTests covers those two.
    'wiki-pack'       = @{ Title = 'Wiki contribution pack'
                           Env = @{ EQBUDDY_WIKIPACK = '1' }
                           Set = @{}
                           # The pack POOLS history (#217 ask 2), so the shot stages two
                           # stored sessions (fixture slices, day-shifted) under a second
                           # character - the scope line must read "across 3 sessions -
                           # Aludra and Testchar on test" and the per-creature kill counts
                           # must exceed the live session's own, or the picture is of the
                           # old single-session pack wearing the new chrome.
                           Prime = @(
                               @{ Character = 'Aludra'; Fraction = 0.4; ShiftDays = 2 }
                               @{ Character = 'Aludra'; Fraction = 0.7; ShiftDays = 1 }
                               @{}
                           )
                           # Three agreeing camped cycles for the Asp (its page below is
                           # complete, so the timer IS the contribution): the respawn row
                           # must read "observed 12.3 min over 3 agreeing cycles" beside
                           # the rare row, and the headline must count both facts.
                           Cycles = @{
                               'test|West Commonlands|Asp' = @(
                                   @{ DurationSeconds = 738; Kind = 'Rekill'; At = '2026-08-24T19:00:00' }
                                   @{ DurationSeconds = 744; Kind = 'Rekill'; At = '2026-08-24T19:15:00' }
                                   @{ DurationSeconds = 731; Kind = 'Sighting'; At = '2026-08-25T19:00:00' }
                               )
                           }
                           # The rare-only row (Bevel's kind): the Asp's page below is
                           # COMPLETE, so without these two cons it contributes nothing —
                           # which used to be the bug. One plain con and one rare con, so
                           # the row reads "rare on 1 of 2 /considers" rather than the
                           # degenerate one-con wording. The line shape is bjstrange's
                           # verbatim #185 evidence with the fixture's own creature.
                           Append = @(
                               'an asp scowls at you, ready to attack -- looks like quite a gamble. (Lvl: 19)',
                               'an asp - a rare creature - scowls at you, ready to attack -- looks like quite a gamble. (Lvl: 19)')
                           # KEYS ARE THE NAMES EQBUDDY STORES, not the names the log
                           # writes: the parser strips the article and capitalises, so the
                           # lookup (and therefore the cache filename) is "Asp", never
                           # "an asp". Seeding the log spelling silently misses, the app
                           # falls through to a real fetch, and the shot quietly becomes a
                           # picture of whatever eqlwiki says today — which is exactly what
                           # the first run of this shot did.
                           Wiki = @{
                               # Page exists, records no loot: everything looted is news.
                               'Orc pawn' = @()
                               # Pages that know some of it but not all.
                               'Puma' = @('Chunk of Meat')
                               'Giant spider' = @('Spider Silk', 'Spider Legs')
                               # Complete pages — no contribution, but they are what makes
                               # a small pack read as "the wiki is in good shape here".
                               'Skeleton' = @('Bone Chips', 'Rusty Scimitar')
                               'Asp' = @('Giant Snake Fang', 'Giant Snake Rattle', 'Snake Meat')
                               'Large rattlesnake' = @('Snake Egg', 'Snake Fang')
                               'Rattlesnake' = @('Snake Fang')
                               'Willowisp' = @('Burned Out Lightstone')
                               'Young kodiak' = @('Bear Meat', 'Chunk of Meat', 'Thick Grizzly Bear Skin')
                               'Zombie' = @('Cloth Cape', 'Zombie Skin')
                               'Ghoul' = @('Mote of Infinitesimal Potential')
                               'Lesser mummy' = @('Rusty Morning Star', 'Splintering Club')
                               'Plains cat' = @('Ruined Cat Pelt')
                           } }
}

# --- the launch trailer's rooms (scripts/trailer/README.md) ---------------------------
# Photographed from a REAL character's log (-SourceLog), which is the only thing that makes
# them worth having: the Helper ranks zones off his own sessions, the Gear goal starts from
# his own /outputfile inventory, the Sky tab reads his own achievements dump, and World ->
# Drops is his own kills. `Real` rows are never in a bare batch and refuse to run without
# -SourceLog; the fixture rows refuse to run WITH it, because a Testchar recipe photographed
# over somebody else's log is a picture of neither (trap 23). A '*' key inside a Set value
# is the per-character key ('dranak_freeport'), filled in from the staged log's name.
# Sizes are larger than the fixture rows' so a 1080p frame holds a room at 1:1.
$Shots['trailer-home']        = @{ Title = 'EQBuddy — Character'; Real = $true
                                   Env = @{ EQBUDDY_SHELL = '1'; EQBUDDY_SHELL_SIZE = '1240x820' }; Set = @{} }
$Shots['trailer-helper-hunt'] = @{ Title = 'EQBuddy — Helper'; Real = $true
                                   Env = @{ EQBUDDY_SHELL = 'helper'; EQBUDDY_SHELL_SIZE = '1240x820' }
                                   Set = @{ HelperGoals = @{ '*' = @('LevelUp') } } }
$Shots['trailer-helper-gear'] = @{ Title = 'EQBuddy — Helper'; Real = $true
                                   Env = @{ EQBUDDY_SHELL = 'helper'; EQBUDDY_SHELL_SIZE = '1240x820' }
                                   Set = @{ HelperGoals = @{ '*' = @('FarmGear') } } }
$Shots['trailer-quests-sky']  = @{ Title = 'EQBuddy — Guide'; Real = $true
                                   Env = @{ EQBUDDY_SHELL = 'quests:sky'; EQBUDDY_SHELL_SIZE = '1240x900' }; Set = @{} }
$Shots['trailer-world-drops'] = @{ Title = 'EQBuddy — World'; Real = $true
                                   Env = @{ EQBUDDY_SHELL = 'world:drops'; EQBUDDY_SHELL_SIZE = '1240x820' }; Set = @{} }
$Shots['trailer-world-map']   = @{ Title = 'EQBuddy — World'; Real = $true
                                   Env = @{ EQBUDDY_SHELL = 'world'; EQBUDDY_SHELL_SIZE = '1240x820' }; Set = @{} }

if ($List) {
    $Shots.Keys | ForEach-Object { "{0,-20} {1}" -f $_, $Shots[$_].Title }
    return
}

$wanted = if ($Shot.Count -gt 0) { $Shot } else { @($Shots.Keys | Where-Object { -not $Shots[$_].Real }) }
foreach ($name in $wanted) {
    if (-not $Shots.Contains($name)) { throw "Unknown shot '$name'. Try -List." }
    if ($Shots[$name].Real -and -not $SourceLog) { throw "'$name' is photographed from a real log: pass -SourceLog and -CutAt." }
    if ($SourceLog -and -not $Shots[$name].Real) { throw "'$name' is a fixture shot; -SourceLog is for the trailer-* rows only." }
}
# A real log is months of play for the launch replay to fold; eight seconds is the
# fixture's budget, not a player's.
if ($SourceLog -and -not $PSBoundParameters.ContainsKey('Settle')) { $Settle = 45 }

$exe = Join-Path $repo 'src/EQBuddy/bin/Release/net10.0-windows/EQBuddy.exe'
if (-not (Test-Path $exe)) {
    throw "EQBuddy.exe not built at $exe. Run: dotnet build EQBuddy.slnx -c Release"
}

# The What's-new popup fires whenever LastSeenVersion trails the build, and it would sit
# over every shot. Read the shipping version rather than hardcoding one.
$version = ([xml](Get-Content (Join-Path $repo 'Directory.Build.props'))).Project.PropertyGroup.Version |
    Where-Object { $_ } | Select-Object -First 1

# --- the isolated profile ----------------------------------------------------------
$root = Join-Path ([IO.Path]::GetTempPath()) "eqbuddy-shoot-$([Guid]::NewGuid().ToString('N').Substring(0,8))"
$profileDir = New-Item -ItemType Directory -Force (Join-Path $root 'profile')
Assert-EqIsolatedProfile $profileDir.FullName 'shoot.ps1'
$logsDir = New-Item -ItemType Directory -Force (Join-Path $root 'game/Logs')
# Existing but empty: UpdateChecker reads "configured folder, no EQBuddySetup.exe" as
# "no update", so no OneDrive scan and no GitHub call during a shoot.
$updateDir = New-Item -ItemType Directory -Force (Join-Path $root 'updates')

Write-Host "Profile: $profileDir"
& (Join-Path $PSScriptRoot 'make-test-session.ps1') -Out $logsDir.FullName | Write-Host
# The trailer rows: the real log REPLACES the fixture before the pristine copy is taken, so
# every shot's restore (trap 51) restores the real log, not Testchar's.
$realStage = $null
if ($SourceLog) {
    . (Join-Path $PSScriptRoot 'real-log-staging.ps1')
    $realStage = Copy-EqRealLogStaged $SourceLog $CutAt $logsDir.FullName
}

# The fixture log exactly as make-test-session wrote it. Every shot is restored to this
# BEFORE its own appends, because the log is shared by all 50 shots and Append-Log is
# cumulative — which made shots ORDER-DEPENDENT and the committed PNGs a function of
# which shots had run before them.
#
# Found 2026-08-24: `progress-card` came back 520x497 in a full run and 520x389 shot on
# its own, twice each, on identical code. Two different shots append "Welcome to level
# 12!", so in a batch the Progress ding list had TWO levels in it and the card grew. Both
# pictures are of a real state; only one is of the state the shot is about. That is trap
# 23's failure mode reached through the harness rather than through the staging, and it
# quietly made `shoot.ps1` unusable as the acceptance criterion CLAUDE.md relies on: a
# reviewer re-shooting one image to check a change would get a different picture than the
# batch that committed it, and read the difference as their own regression.
$pristineLog = Get-ChildItem -Path $logsDir.FullName -Filter 'eqlog_*.txt' | Select-Object -First 1
if (-not $pristineLog) { throw "make-test-session wrote no fixture log to $($logsDir.FullName)" }
$pristineCopy = Join-Path $root 'fixture-pristine.txt'
Copy-Item $pristineLog.FullName $pristineCopy -Force

# Extra log lines for one shot, stamped NOW so the replay treats them as the newest
# events. Some surfaces exist only in response to a line the shared fixture does not
# carry — the Progress card's ding list needs "Welcome to level N" — and the fixture
# CANNOT simply gain one: tests/EQBuddy.E2E replays the same file, and one E2E case
# asserts that the ding list is absent BEFORE it appends its own level-up. Per-shot
# appends give a shot the state it needs without making the fixture lie to a test.
function Add-LogLines([string[]]$lines) {
    if (-not $lines -or $lines.Count -eq 0) { return }
    $log = Get-ChildItem -Path $logsDir.FullName -Filter 'eqlog_*.txt' | Select-Object -First 1
    if (-not $log) { throw "No fixture log to append to in $($logsDir.FullName)" }
    # The game's own stamp shape, e.g. [Mon Jul 20 19:03:34 2026].
    $stamp = (Get-Date).ToString("[ddd MMM d HH:mm:ss yyyy]", [Globalization.CultureInfo]::InvariantCulture)
    foreach ($line in $lines) { Add-Content -Path $log.FullName -Value "$stamp $line" -Encoding utf8 }
}

function Append-Log([string[]]$lines) {
    $log = Get-ChildItem -Path $logsDir.FullName -Filter 'eqlog_*.txt' | Select-Object -First 1
    if (-not $log) { throw "No fixture log to append to in $($logsDir.FullName)" }
    # Unconditional, and BEFORE the early return: a shot with no appends of its own must
    # still be given a clean log, or it inherits the previous shot's level-ups.
    Copy-Item $pristineCopy $log.FullName -Force
    Add-LogLines $lines
}


# Prefer the secondary display for fixture windows so overnight shoot/E2E does not cover
# EQ on the primary. Falls back to 120,120 when only one screen is attached (CI).
# Same AllScreens pick as the backdrop below — one function, so the grey and the
# windows cannot land on different monitors.
function Get-EqShotSecondaryScreen {
    Add-Type -AssemblyName System.Windows.Forms -ErrorAction SilentlyContinue
    return [System.Windows.Forms.Screen]::AllScreens | Where-Object { -not $_.Primary } | Select-Object -First 1
}
function Get-EqShotOrigin {
    $sec = Get-EqShotSecondaryScreen
    if ($sec) {
        return @{ Left = [int]($sec.WorkingArea.X + 120); Top = [int]($sec.WorkingArea.Y + 120) }
    }
    return @{ Left = 120; Top = 120 }
}
function Write-Settings([hashtable]$extra) {
    $s = @{
        LogFolder    = $logsDir.FullName
        UpdateFolder = $updateDir.FullName
        Theme        = $Theme
        WindowLeft   = (Get-EqShotOrigin).Left
        WindowTop    = (Get-EqShotOrigin).Top
        QuestsLeft   = (Get-EqShotOrigin).Left
        QuestsTop    = (Get-EqShotOrigin).Top
        Minimized    = $false
        # Every popup that would cover a shot, pre-answered.
        ShowTutorial = $false
        # **The first-run Setup screen (OE-6), and this line is load-bearing rather than
        # tidy.** This profile has a character and NO dumps — which is exactly the state
        # Setup's auto-launch predicate opens for (every readiness row never scanned; see
        # 'shell-home', whose own prediction says "FOUR buttons: the shoot profile has no
        # dumps"). Without this, every one of the twenty shell shots would be
        # photographed with a screen over the room it is about: a real state, correctly
        # rendered, and not the state the shot is about (trap 23). The 'setup-screen' shot
        # below reaches it through EQBUDDY_SETUP, which is a forced open rather than a
        # re-run of the predicate — so the picture is of the screen and every other picture
        # is of the room.
        SetupDismissed = $true
        LastSeenVersion = $version
        WatchPinsMigrated = $true
        # BOTH one-time watch-pin passes marked done, for the same reason. SA-R's retirement
        # translates an unticked master into per-rule unpins, and a seeded profile leaves
        # PinWatchChips at its default false — so without this every shot's seeded 📌 would be
        # cleared before the bar rendered, and the picture would be of a real state that is
        # not the state the shot is about (trap 23).
        WatchChipMasterRetired = $true
        # **DRA-81's star restore, marked done — and this line was found by TAKING A SHOT
        # rather than by reading the diff.** `Write-Settings` writes a settings.json, so
        # `hadFile` is true and `MigrateHudStatStars` runs: it would ADD 'dps', 'hps' and
        # 'xp' to whatever `MiniStats` a recipe asked for, which is correct for a player's
        # own profile and wrong for a fixture. The first `mini-bar` take after the LOCK came
        # back 991x40 — `mini-bar-healing`'s width — because the migration had put an HPS
        # slot on a row the recipe had deliberately not starred. Same class of mistake as
        # the two pass flags above, and the same fix: a seeded profile is a STATED state.
        # With this set, a recipe's `MiniStats` IS the metric row (trap 23, and trap 42 for
        # how it was caught — the seed said one thing and the pixels said another).
        HudStatStarsRestored = $true
        # No chip windows floating over the capture, and no log rewriting under it.
        TrackSpawns  = $false
        TruncateLogs = $false
        ArchiveLogs  = $false
        # Already current, so Load() doesn't add the built-in CC-broke rule and the
        # Tracked card shows only what the fixture actually earned.
        DefaultRulesVersion = 1
    }
    foreach ($k in $extra.Keys) { $s[$k] = $extra[$k] }
    $s | ConvertTo-Json -Depth 6 | Set-Content (Join-Path $profileDir 'settings.json') -Encoding UTF8
}

# THE ONE-TIME EQBuddy 1.x PROFILE IMPORT QUESTION (TR-1), staged for the one shot that is
# about it — and the staging is the whole reason that shot can exist at all.
#
# Two things have to be true before the app will ask, and this function arranges both by
# MOVING the settings this batch just wrote into the fake v1 profile:
#
#   1. THE EVOLVED PROFILE MUST BE EMPTY. There is no merge path, ever, so a target with a
#      settings.json in it stages the REFUSAL rather than the question — a real state,
#      correctly rendered, and not the state the shot is about (trap 23). Everything the
#      batch left behind goes, which the next shot's Write-Settings puts back.
#   2. THE SOURCE MUST BE OVERRIDABLE. EQBUDDY_V1_APPDATA points at a FAKE v1 profile under
#      this run's temp root. It must never be %AppData%\EQBuddy: photographing a real v1
#      profile is the capture-surface failure this repo already paid for once, and here it
#      would be a whole-directory copy rather than a picture.
#
# Consent is NOT scripted for the shot: EQBUDDY_IMPORT_CONSENT stays unset, which is what
# makes the real dialog open and therefore what there is to photograph.
function Write-V1Profile([hashtable]$spec) {
    if ($null -eq $spec) { return $null }
    $v1 = New-Item -ItemType Directory -Force (Join-Path $root 'v1')
    Move-Item (Join-Path $profileDir 'settings.json') (Join-Path $v1.FullName 'settings.json') -Force
    # A second, non-settings file so the manifest in the picture is more than one row —
    # the same reason the E2E stages a quest ledger.
    @{ 'testchar_test' = @{ Classes = @('Bard') } } | ConvertTo-Json -Depth 6 |
        Set-Content (Join-Path $v1.FullName 'quest-ledger.json') -Encoding UTF8
    Get-ChildItem $profileDir -Force | Remove-Item -Recurse -Force -ErrorAction SilentlyContinue
    return $v1.FullName
}

# The class picker lives in quest-ledger.json, NOT settings.json, so a shot that needs
# more than the one class the log infers has to seed it here. Key is the ledger's own
# "{character}_{server}" lowercased, which for the fixture session is fixed.
function Write-Ledger([hashtable]$ledger) {
    $path = Join-Path $profileDir 'quest-ledger.json'
    if ($null -eq $ledger) { Remove-Item $path -ErrorAction SilentlyContinue; return }
    @{ 'testchar_test' = $ledger } | ConvertTo-Json -Depth 6 |
        Set-Content $path -Encoding UTF8
}

# Raid clears live in raid-kills.json, not settings.json, and the card's body only exists
# once something is defeated — with an empty ledger it is a one-line empty state, so the
# boss rows (the tick, the difficulty badge, the trimming) could not be photographed at
# all. Keys are "{character}_{server}|{boss}" lowercased; for the fixture the character
# half is fixed. Kills are high-water gated on replay, so seeded records survive it.
function Write-Raids([hashtable]$records) {
    $path = Join-Path $profileDir 'raid-kills.json'
    if ($null -eq $records) { Remove-Item $path -ErrorAction SilentlyContinue; return }
    @{ Records = $records; HighWater = '2026-08-01T00:00:00' } | ConvertTo-Json -Depth 6 |
        Set-Content $path -Encoding UTF8
}

# An /outputfile dump sitting where the game writes them: the Logs folder's PARENT, which
# is what OutputfileAutoImport.ResolvePath looks at. Paired with an Append line announcing
# it, this is the only way to photograph the auto-import REPORT — the surface that exists
# solely in response to a dump, and the one that shipped unreachable on 2026-08-20 because
# nothing rendered it (see ImportReportReachesASurfaceTests).
#
# **IT CLEARS FIRST, UNCONDITIONALLY AND BEFORE THE EARLY RETURN.** Staging here used to be
# additive only, so a dump written for one shot sat in the game folder for every shot after
# it — trap 51's cumulative-staging failure with an /outputfile dump in place of a log
# append, and the damage is the same shape: a picture that depends on which shots ran
# before it, correct for the state that was actually there and not for the state the shot
# is about. It went unnoticed because the only three dump-staging shots were near the END
# of the table and each wrote the one it needed. E-3 PR 4's Home shots are the first pair
# near the TOP, and an inventory dump leaking forward auto-ticks the wishlist that
# `shell-gear-narrow` photographs — a committed screenshot changing because a shot forty
# rows earlier gained a fixture. Reset is the contract, not an optimisation.
function Write-Dump([hashtable]$dump) {
    # Only the game folder itself, never its Logs child: the fixture log lives down there
    # and is restored by its own path.
    Get-ChildItem (Join-Path $root 'game') -Filter 'Testchar_*.txt' -File `
        -ErrorAction SilentlyContinue | Remove-Item -Force -ErrorAction SilentlyContinue
    if ($null -eq $dump) { return }
    foreach ($file in $dump.Keys) {
        Set-Content -Path (Join-Path $root "game/$file") -Value $dump[$file] -Encoding UTF8
    }
}

# ZONE MAP FILES, into the GAME's own maps folder (DRA-216 D5).
#
# **Without this, everything the map DRAWS is switched off and a shot of it is a picture of
# a blank canvas that looks like a finished review** (trap 22). `MapView` gates its spawn
# circles, its camp pins, its target rings and the /loc marker on a LOADED map, so the
# long-standing 'zone-map' row photographs the honest no-pack state and can never show a
# layer. A target ring cannot be reviewed from it at all.
#
# The stem is the map PACK's shortname, which is what `ZoneMapFiles.Resolve` looks for —
# 'befallen', not 'Befallen'. Written under `game/maps` rather than through `MapFolder` so
# the precedence under test is the one a player who has never opened "Maps folder…" has.
#
# **IT CLEARS FIRST, for `Write-Dump`'s reason above** (trap 51): a map left behind by one
# row would let a later shot draw circles on a picture its own recipe never asked for, and
# the picture would be correct for a state that is not the one under test.
function Write-Maps([hashtable]$maps) {
    $dir = Join-Path $root 'game/maps'
    if (Test-Path $dir) { Remove-Item $dir -Recurse -Force -ErrorAction SilentlyContinue }
    if ($null -eq $maps) { return }
    New-Item -ItemType Directory -Path $dir -Force | Out-Null
    foreach ($stem in $maps.Keys) {
        Set-Content -Path (Join-Path $dir "$stem.txt") -Value $maps[$stem] -Encoding UTF8
    }
}

# A COMMITTED dump, copied verbatim (DRA-149 D5).
#
# `Write-Dump` above builds a dump from lines in the recipe, which is right when the point of
# the picture is the SHAPE — two items, one slot each. It is the wrong tool for the Founder's
# re-smoke: his FAIL is about HIS dump, and every detail of it is something a slice of DRA-149
# fixed. Twenty-one worn rows rather than two, "+2".."+9" on every one (the tier rule's whole
# problem), an `Any Slot` shield, and a bow the game spells `Deterioriated`. Re-typing a
# stand-in into this file would photograph a real state that is not the one under test (trap
# 23), and it would drift from the fixture the tests predict against.
#
# Runs AFTER `Write-Dump`, which clears `Testchar_*.txt` before writing.
#
# The source is resolved against the REPO, not against `$root` — `$root` is the throwaway
# fixture tree this script builds per run, and the first take of `shell-helper-founder` looked
# for the committed dump inside it and refused. That refusal is the design: it THROWS with the
# path it tried rather than copying nothing, so a missing fixture is a failed shot and not a
# correct photograph of an empty inventory (trap 23 again, one layer down).
function Write-DumpFrom([hashtable]$from) {
    if ($null -eq $from) { return }
    foreach ($file in $from.Keys) {
        $src = Join-Path $PSScriptRoot "../tests/fixtures/$($from[$file])"
        if (-not (Test-Path $src)) { throw "shot fixture not found: $src" }
        Copy-Item -Path $src -Destination (Join-Path $root "game/$file") -Force
    }
}

# The wiki page cache, which is where the contribution pack's state actually comes from
# (EqlWikiMobService's 7-day disk cache, under <profile>/wiki-cache/mobs). A seeded entry
# is served without a fetch, so the shot is offline and deterministic; an unseeded
# creature would go to the live wiki and photograph whatever it says today.
#
# Format is the service's own CacheEntry: Title, Wikitext, FetchedAt. Drops are the
# wiki's {{:Item}} transclusions, which is what its parser reads.
function Write-Cycles([hashtable]$cycles) {
    $path = Join-Path $profileDir 'spawn-cycles.json'
    if ($null -eq $cycles) { Remove-Item $path -Force -ErrorAction SilentlyContinue; return }
    # The ledger's own shape: "server|zone|name" -> [{DurationSeconds, Kind, At}].
    $cycles | ConvertTo-Json -Depth 6 | Set-Content $path -Encoding utf8
}

function Write-Timers([array]$timers) {
    $path = Join-Path $profileDir 'spawn-timers.json'
    if ($null -eq $timers) { Remove-Item $path -Force -ErrorAction SilentlyContinue; return }
    # SpawnTimers.LoadPersisted's own shape: a list of SpawnTimerState.
    #
    # Server is 'test' — the FIXTURE CHARACTER'S server, and the whole staging turns on it.
    # LogWatcher assigns Spawns.Server from the character log it selects, and
    # SpawnTimers.Snapshot FILTERS on that value: seeded with anything else the timers load,
    # survive every purge, and are filtered out of every snapshot, so the row simply does not
    # appear. That is trap 23 exactly — a real state, and a picture of a different one.
    # Ages are relative to now so a countdown is always mid-cycle at capture time.
    $now = Get-Date
    @($timers | ForEach-Object {
        [pscustomobject]@{
            Server = 'test'
            Zone = $_.Zone
            Name = $_.Name
            KilledAt = $now.AddSeconds(-$_.KilledSecondsAgo).ToString('o')
            DurationSeconds = $_.DurationSeconds
        }
    }) | ConvertTo-Json -Depth 4 -AsArray | Set-Content $path -Encoding utf8
}

# This shot's profile, handed to the shared writer. The seed itself and every word about
# how it can go wrong are in `drops-fixture-wiki.ps1` — one producer for both harnesses.
function Write-WikiCache([hashtable]$pages) {
    Write-EqWikiCacheTo $profileDir.FullName $pages
}

# The force-stop, spelled once. `$proc.Kill($true)` (kill the tree) exists only on the
# .NET Core runtime pwsh 7 rides on — Windows PowerShell 5.1's .NET Framework has no
# such overload, so on a machine with only 5.1 every "fallback" below THREW instead of
# killing, the shot app outlived its shot, and the run wedged (Hateborne's machine,
# 2026-09-03). EQBuddy spawns no children, so a plain force-stop is the same act.
function Stop-Hard([Diagnostics.Process]$proc) {
    Stop-Process -Id $proc.Id -Force -ErrorAction SilentlyContinue
}

# The graceful close, aimed at the WIDGET by name rather than at whatever
# `CloseMainWindow()` picks.
#
# `Process.MainWindowHandle` is "the first visible, unowned top-level window of the
# process" — a description that fitted exactly one window until E-3, and now fits two:
# ShellWindow sets no Owner, and both the prime runs below and David's own
# `install-local.ps1 -Evolved` copy have it open. Only the widget's OnClosed finalizes the
# session into history.db and calls Application.Current.Shutdown(); closing the shell
# instead leaves the app running, which costs a prime run its stored session (staged
# history that silently is not there — trap 23's shape) and costs the stand-down a hard
# kill of a real player's session.
#
# The widget's title is exactly "EQBuddy"; the shell's carries its room. Returns $false
# when no such window is up, so the caller can fall back rather than assume.
Add-Type -Namespace EqShot -Name Win -MemberDefinition @'
[DllImport("user32.dll")] public static extern bool EnumWindows(EnumProc cb, IntPtr l);
public delegate bool EnumProc(IntPtr h, IntPtr l);
[DllImport("user32.dll")] public static extern bool IsWindowVisible(IntPtr h);
[DllImport("user32.dll", CharSet = CharSet.Unicode)] public static extern int GetWindowText(IntPtr h, System.Text.StringBuilder s, int n);
[DllImport("user32.dll")] public static extern int GetWindowThreadProcessId(IntPtr h, ref int pid);
[DllImport("user32.dll")] public static extern bool PostMessage(IntPtr h, uint msg, IntPtr w, IntPtr l);
'@
function Close-EqWidget([Diagnostics.Process]$proc) {
    $hit = [IntPtr]::Zero
    $cb = [EqShot.Win+EnumProc]{ param($h, $l)
        if ([EqShot.Win]::IsWindowVisible($h)) {
            $owner = 0
            [EqShot.Win]::GetWindowThreadProcessId($h, [ref]$owner) | Out-Null
            if ($owner -eq $proc.Id) {
                $sb = New-Object System.Text.StringBuilder 256
                [EqShot.Win]::GetWindowText($h, $sb, 256) | Out-Null
                if ($sb.ToString() -eq 'EQBuddy') { $script:hit = $h; return $false }
            }
        }
        return $true
    }
    [EqShot.Win]::EnumWindows($cb, [IntPtr]::Zero) | Out-Null
    if ($hit -eq [IntPtr]::Zero) { return $false }
    [EqShot.Win]::PostMessage($hit, 0x0010, [IntPtr]::Zero, [IntPtr]::Zero) | Out-Null   # WM_CLOSE
    return $true
}

# THE WINDOW THIS SHOT IS ABOUT, found the way shot.ps1 finds it — the same enumeration,
# the same owner check, and the same exact-wins-over-substring rule, so the readiness wait
# below cannot answer "yes" about a window the capture will then refuse.
#
# It exists because that wait was satisfied by the WRONG window (see the loop), and because
# a failed capture carried no evidence: "no visible window matching 'Options'" says nothing
# about what the process DID have on screen, which is the one fact that separates "the hook
# never fired" from "the window was still coming" from "something closed my app underneath
# me". Ship the instrument before the third theory (traps 33, 49, 56).
#
# Returns the matched TITLE (a non-empty string is the truthy answer) or $null. Note the
# $script: prefixes: the callback runs at script scope, so a plain $exact here would be a
# local the delegate never writes — a helper that always answers $null, which is the exact
# shape of guard that reads as coverage while being blind (trap 34).
function Find-EqShotWindow([string]$titleLike, [int]$ownerPid) {
    $script:eqShotExact = $null
    $script:eqShotLoose = $null
    $cb = [EqShot.Win+EnumProc]{ param($h, $l)
        if ([EqShot.Win]::IsWindowVisible($h)) {
            $owner = 0
            [EqShot.Win]::GetWindowThreadProcessId($h, [ref]$owner) | Out-Null
            if ($owner -eq $ownerPid) {
                $sb = New-Object System.Text.StringBuilder 256
                [EqShot.Win]::GetWindowText($h, $sb, 256) | Out-Null
                $t = $sb.ToString()
                if ($t -like "*$titleLike*") {
                    if ($t -eq $titleLike) { $script:eqShotExact = $t; return $false }
                    if ($null -eq $script:eqShotLoose) { $script:eqShotLoose = $t }
                }
            }
        }
        return $true
    }
    [EqShot.Win]::EnumWindows($cb, [IntPtr]::Zero) | Out-Null
    if ($script:eqShotExact) { return $script:eqShotExact }
    return $script:eqShotLoose
}

# Every visible window one process owns, for the failure message. An empty list and a list
# of four windows that are all the wrong one are two different diagnoses and they used to
# print identically — as nothing at all.
function Get-EqShotWindowTitles([int]$ownerPid) {
    $script:eqShotTitles = @()
    $cb = [EqShot.Win+EnumProc]{ param($h, $l)
        if ([EqShot.Win]::IsWindowVisible($h)) {
            $owner = 0
            [EqShot.Win]::GetWindowThreadProcessId($h, [ref]$owner) | Out-Null
            if ($owner -eq $ownerPid) {
                $sb = New-Object System.Text.StringBuilder 256
                [EqShot.Win]::GetWindowText($h, $sb, 256) | Out-Null
                if ($sb.Length -gt 0) { $script:eqShotTitles += $sb.ToString() }
            }
        }
        return $true
    }
    [EqShot.Win]::EnumWindows($cb, [IntPtr]::Zero) | Out-Null
    return $script:eqShotTitles
}

# --- THE SCREEN IS A MUTEX, AND UNTIL NOW NOTHING ENFORCED IT ----------------------
#
# `FABLE.md` §4 says it in as many words: *"The one hard mutex is the SCREEN … Dranak
# enforces this by kick order, not by tooling."* A convention with no interlock fails
# silently, and this is what the failure looks like from inside a batch:
#
#   `Get-Process EQBuddy` matches every EQBuddy on the machine by PROCESS NAME. Another
#   seat's `shoot.ps1` starting up therefore stands down THIS batch's in-flight fixture
#   app — and records its exe path for a relaunch it will do, with no EQBUDDY_APPDATA,
#   into the real profile. The shot that was mid-settle then finds its window gone:
#   *"no visible window matching 'EQBuddy — Gear' in process N"*. Three different rows
#   failed across three runs of #306's batch, each passing alone, and `DECISIONS.md`
#   (2026-09-05) already records the cause in one line: *"another seat's EQBuddy was
#   running on the same desktop … multi-shot runs died at a different shell shot each
#   time and every one of them passed alone."* The row that fails is whichever one was on
#   screen when the other seat started; nothing about it is a defect in that row.
#
# Two guards, because they catch different collisions:
#
#   1. A LOCK FILE held for the whole batch. It cannot go stale — the handle dies with the
#      process — and it is opened FileShare.Read so a refused seat can say WHO holds it.
#      This is the opposite call from UI.Shared/SingleInstance, deliberately: there, a
#      widget that will not launch is worse than two of them; here, a batch that runs
#      anyway corrupts someone else's acceptance criterion at a random row.
#   2. A RUNNING EQBUDDY OUT OF A BUILD OUTPUT. `tests/EQBuddy.E2E` launches the same exe
#      and takes no lock, so the lock alone cannot see it. A player's EQBuddy never runs
#      from `bin\Release`; a harness's always does, which makes the path the discriminator
#      — the same "what does the real thing actually write" move Core/GameWrittenLog makes
#      for log names (trap 48).
#
# -Force overrides both, for the case where the holder is known dead. It does NOT make the
# stand-down touch a build-output app: closing another harness's fixture app is the damage.
$screenLockPath = Join-Path ([IO.Path]::GetTempPath()) 'eqbuddy-screen.lock'
$screenLock = $null
try {
    $screenLock = [IO.File]::Open($screenLockPath, [IO.FileMode]::OpenOrCreate,
        [IO.FileAccess]::Write, [IO.FileShare]::Read)
}
catch [IO.IOException] {
    $holder = try { (Get-Content $screenLockPath -Raw -ErrorAction Stop).Trim() } catch { '(unreadable)' }
    $msg = "Another screen job holds $screenLockPath — $holder. " +
           "shoot.ps1 and the E2E suite own the desktop exclusively (FABLE.md §4); " +
           "running anyway kills that job's fixture app and fails a random row of BOTH batches. " +
           "Wait for it, or pass -Force if you know the holder is gone."
    if (-not $Force) { throw $msg }
    Write-Warning "$msg`n-Force given; continuing."
}
if ($screenLock) {
    $screenLock.SetLength(0)
    # ASCII only, deliberately: this line is read back by another process with Get-Content,
    # and under Windows PowerShell 5.1 that decodes as the ANSI code page. A holder line
    # nobody can read is trap 54 in a file whose whole job is to be read by a stranger.
    $stamp = [Text.Encoding]::UTF8.GetBytes(
        "pid $PID | $(Get-Date -Format o) | $repo")
    $screenLock.Write($stamp, 0, $stamp.Length)
    $screenLock.Flush()
}

$fixtureApps = @(Get-Process EQBuddy -ErrorAction SilentlyContinue | Where-Object {
    $p = try { $_.Path } catch { $null }
    $p -and $p -match '[\\/]bin[\\/](Release|Debug)[\\/]'
})
if ($fixtureApps.Count -gt 0) {
    $where = ($fixtureApps | ForEach-Object { "pid $($_.Id) $(try { $_.Path } catch { '?' })" }) -join "`n  "
    $msg = "An EQBuddy is already running from a BUILD OUTPUT, which means another harness " +
           "(shoot.ps1 or tests/EQBuddy.E2E) has the screen:`n  $where`n" +
           "It is not the player's app and this script will not close it. " +
           "Wait for that run, or pass -Force."
    if (-not $Force) { throw $msg }
    Write-Warning "$msg`n-Force given; continuing."
}

# --- stand the real EQBuddy down, and put it back afterwards ------------------------
# The running app is a worse problem than a mismatched capture. It is always-on-top, it
# holds the very window titles these shots ask for, and a capture of it would commit a
# real character name into docs/screenshots/. That has bitten three times: twice after
# release.ps1 reinstalled and relaunched it, and once as a Faction tab filed under
# another shot's name. -OwnerPid (shot.ps1) stops the wrong window being photographed;
# this stops the wrong window being on screen at all.
#
# CLOSED GRACEFULLY, not killed. EQBuddy finalizes the session into history.db on
# ApplicationExit, so a hard kill would throw away whatever the player was in the middle
# of — the cost of a screenshot must never be someone's session record. Force is the
# fallback for a window that will not go, not the opening move.
#
# AND IT STANDS DOWN THE PLAYER'S APP ONLY. `Get-Process EQBuddy` matches by process NAME,
# so it used to include another harness's in-flight fixture app — closing it mid-capture,
# failing a random row of that batch with "no visible window", and then relaunching its exe
# from the `finally` with no EQBUDDY_APPDATA, pointing a stray widget at the real profile.
# A build-output path is never a player's installed copy; the screen-lock block above
# refuses the run over it, and this loop leaves it alone even under -Force.
$relaunch = @()
foreach ($proc in @(Get-Process EQBuddy -ErrorAction SilentlyContinue)) {
    $path = try { $proc.Path } catch { $null }   # Access denied on a process we can't read
    if ($path -and $path -match '[\\/]bin[\\/](Release|Debug)[\\/]') {
        Write-Warning ("Leaving pid $($proc.Id) alone — it runs from a build output " +
            "($path), so it is another harness's fixture app, not the player's EQBuddy.")
        continue
    }
    if ($path) { $relaunch += $path }
    Write-Host "Standing down the running EQBuddy (pid $($proc.Id)) — it will be relaunched."
    try {
        if (-not (Close-EqWidget $proc)) { if (-not $proc.CloseMainWindow()) { Stop-Hard $proc } }
        if (-not $proc.WaitForExit(15000)) { Stop-Hard $proc; $proc.WaitForExit(5000) | Out-Null }
    }
    catch { }   # already gone between the enumerate and the close
}
$relaunch = @($relaunch | Select-Object -Unique)

# --- the backdrop ------------------------------------------------------------------
# A plain full-screen form, NOT topmost, so the app's own always-on-top windows stay above
# it. This is what stops a rounded corner photographing the desktop.
# One assembly per call: the comma-list form silently loads neither here (pwsh 7).
#
# WinForms Maximized lands on the PRIMARY display, with no screen assignment. Fixture
# windows already go to the secondary via Get-EqShotOrigin / EQBuddy SecondaryOrigin
# (#316); a Maximized backdrop would cover EverQuest on the primary while shots run.
# When a non-primary screen exists, pin Bounds to that screen (same pick as
# Get-EqShotOrigin). Single-screen (CI) keeps the Maximized fallback.
Add-Type -AssemblyName System.Windows.Forms
Add-Type -AssemblyName System.Drawing
$backdropForm = New-Object System.Windows.Forms.Form
$backdropForm.FormBorderStyle = 'None'
$backdropForm.ShowInTaskbar = $false
$backdropForm.BackColor = [System.Drawing.ColorTranslator]::FromHtml($Backdrop)
$backdropScreen = Get-EqShotSecondaryScreen
if ($backdropScreen) {
    $backdropForm.StartPosition = 'Manual'
    $backdropForm.Bounds = $backdropScreen.Bounds
} else {
    $backdropForm.WindowState = 'Maximized'
}
$backdropForm.Show()
$backdropForm.Refresh()

# Sessions only reach history.db when a session ENDS, and the fixture never ends one —
# every idle gap is compressed so the whole log reads as one live session. A shot that
# needs history rows therefore has to make some: run the app, let it replay, and close it
# GRACEFULLY, because EQBuddy finalizes the active session into history.db on
# ApplicationExit and the capture loop below kills its app instead (deliberately — that
# one is a throwaway). Each prime run is one real archived session, with the fixture's own
# numbers rather than invented ones.
function Invoke-PrimeRun([object[]]$runs) {
    $i = 0
    foreach ($run in $runs) {
        $i++
        Write-Host "  priming history ($i/$($runs.Count))…"
        # A second run over the SAME log does not mint a second session — the archiver
        # recognises the replay and updates the row it already has (#74). So a prime run
        # that wants a DISTINCT session writes a distinct log: another character, and a
        # prefix of the fixture rather than all of it, which gives that session its own
        # duration and its own numbers instead of a suspiciously identical twin.
        # A run gets its own SESSION WINDOW, not just its own length. SessionRepository
        # adopts an existing row on (Server, Character, StartUtc) — Fable checked the query
        # after my first diagnosis blamed the log path — so two runs that slice the same
        # fixture carry the SAME first timestamp and collapse into one row however much
        # their content differs. ShiftDays re-stamps the slice so each run is a distinct
        # session to the adopter, through the fully real ingest path.
        $extraLog = $null
        if ($run.Character) {
            $source = Get-ChildItem -Path $logsDir.FullName -Filter 'eqlog_*.txt' | Select-Object -First 1
            $lines = Get-Content $source.FullName
            $fraction = if ($run.Fraction) { $run.Fraction } else { 1.0 }
            $take = [Math]::Max(1, [int]($lines.Count * $fraction))
            $body = @($lines[0..($take - 1)])

            if ($run.ShiftDays) {
                $fmt = 'ddd MMM dd HH:mm:ss yyyy'
                $ci = [Globalization.CultureInfo]::InvariantCulture
                $span = [TimeSpan]::FromDays([double]$run.ShiftDays)
                $body = @($body | ForEach-Object {
                    if ($_ -match '^\[(?<t>[^\]]+)\] (?<m>.*)$') {
                        $t = [datetime]::ParseExact($Matches.t, $fmt, $ci)
                        "[$(($t - $span).ToString($fmt, $ci))] $($Matches.m)"
                    } else { $_ }
                })
            }

            # Per-run content, appended INSIDE this run's own window so it belongs to this
            # session rather than to a shared tail (Fable's design note, corrected: the flaw
            # was appending to a shared prefix, not the per-invocation idea).
            if ($run.Lines) {
                $fmt = 'ddd MMM dd HH:mm:ss yyyy'
                $ci = [Globalization.CultureInfo]::InvariantCulture
                $last = [datetime]::Now
                if ($body[-1] -match '^\[(?<t>[^\]]+)\]') {
                    $last = [datetime]::ParseExact($Matches.t, $fmt, $ci)
                }
                $body += @($run.Lines | ForEach-Object {
                    $last = $last.AddSeconds(1)
                    "[$($last.ToString($fmt, $ci))] $_"
                })
            }

            $extraLog = Join-Path $logsDir.FullName "eqlog_$($run.Character)_test.txt"
            $body | Set-Content $extraLog -Encoding utf8
        }
        $psi = New-Object Diagnostics.ProcessStartInfo $exe
        $psi.UseShellExecute = $false
        Assert-EqIsolatedProfile $profileDir.FullName 'shoot.ps1 prime'
        $psi.EnvironmentVariables['EQBUDDY_APPDATA'] = $profileDir.FullName
        $psi.EnvironmentVariables['EQBUDDY_OPAQUE'] = '1'
        # A prime run is a launch like any other, so it opens the shell like any other —
        # the order is about what appears on the monitor, and this is the one launch in
        # the script that used to put a bare v1 widget there for eight seconds.
        $psi.EnvironmentVariables['EQBUDDY_SHELL'] = '1'
        $proc = [Diagnostics.Process]::Start($psi)
        $deadline = (Get-Date).AddSeconds(60)
        while ((Get-Date) -lt $deadline -and $proc.MainWindowHandle -eq 0) {
            Start-Sleep -Milliseconds 400
            if ($proc.HasExited) { break }
            $proc.Refresh()
        }
        # The replay has to finish before the close, or the session archived is a partial
        # one — the numbers in the picture would then be smaller than the fixture's and
        # nothing on screen would say why.
        Start-Sleep -Seconds $Settle
        # The WIDGET, by name. This close is the whole point of a prime run — only the
        # widget's OnClosed finalizes the session into history.db — and with the shell up
        # `CloseMainWindow()` is no longer guaranteed to be aiming at it (see
        # Close-EqWidget). A prime that closed the wrong window would leave the app
        # running, be killed twenty seconds later, and stage history that is simply not
        # there, with the shot rendering a real empty state over it (trap 23).
        if (-not $proc.HasExited) {
            if (-not (Close-EqWidget $proc)) { $proc.CloseMainWindow() | Out-Null }
        }
        if (-not $proc.WaitForExit(20000)) { Stop-Hard $proc; $proc.WaitForExit(5000) | Out-Null }
        # Removed before the capture run: two logs in the folder means the widget follows
        # whichever grew last, and the shot's own character would flip under it.
        if ($extraLog) {
            Remove-Item $extraLog -Force -ErrorAction SilentlyContinue
            # A prime run for the FIXTURE'S OWN character writes eqlog_<char>_test.txt,
            # which IS the fixture log — so the line above has just deleted the file the
            # next prime run reads as its $source and the capture run tails. Put it back.
            #
            # That case is the only way to stage stored history for the character the shot
            # actually follows: `ProgressSeries` compares (server, character) with SQL `=`,
            # so priming under a different name (which is all `history-charts` ever needed)
            # archives rows the shot's own surface can never match. Harmless for a
            # different-character prime, where the fixture log was never touched.
            if (-not (Test-Path $extraLog) -and $extraLog -eq $pristineLog.FullName) {
                Copy-Item $pristineCopy $extraLog -Force
            }
        }
    }
}

New-Item -ItemType Directory -Force $Out | Out-Null
$taken = @()
$failed = @()
try {
    foreach ($name in $wanted) {
      # ONE BAD ROW MUST NOT DARKEN THE REST OF THE BATCH.
      # `$ErrorActionPreference = 'Stop'` made a single failure end the run AT that row, so
      # the ~25 shots after it were simply unreachable — which is trap 53's actual cost:
      # three stale titles took the batch dark for six days across four releases, and every
      # session that re-shot ONE image got a picture and moved on. The run still FAILS (a
      # stale title must), it just says so about every row rather than the first one.
      try {
        $spec = $Shots[$name]
        Write-Host "`n=== $name → $($spec.Title) ==="
        # THE ARCHIVE IS STAGING TOO, AND IT WAS THE ONE CUMULATIVE THING LEFT.
        # Trap 51 made the fixture LOG pristine before every shot; history.db sat in the
        # shared profile and accumulated every prime run in the batch, so a Prime shot
        # photographed its own sittings plus whatever earlier shots had archived.
        # Measured, not assumed: 'shell-progress-history-narrow' primes two sittings and
        # says "2 sessions" on its own, and said "3 sessions" in a batch behind
        # 'shell-progress-history' — same code, same spec, two pictures, and the batch one
        # is the picture that gets committed. It hid because the extra rows are PLAUSIBLE:
        # a career browse with one more sitting in it looks exactly like a career browse.
        # Unconditional and before the early return, for trap 51's own reason — a shot with
        # no Prime of its own must not inherit the last shot's archive either.
        Remove-Item (Join-Path $profileDir 'history.db*') -Force -ErrorAction SilentlyContinue
        # THE LEGACY TICK SIDECAR IS STAGING TOO (DRA-4215).
        # A shot that sets SkyQuestChecklist (the Sky card and the folded guide) is the
        # pre-DRA-47 section. QuestTickMigration.Drain copies it into
        # quest-ticks.pre-ledger.json on launch and then removes it from settings.
        # The next shot overwrites settings.json and quest-ledger.json and, until this
        # line, left the sidecar. A fresh character with no Adopted stamp unions that
        # sidecar back in, so shell-quests-sky-island inside a batch behind the card
        # painted the previous shot's sky-060 tick (Plane of Sky 1/222, DRU P1) and
        # the same shot alone painted 0/222. ProfileJson's .bak is the fallback read
        # when the live file is unreadable (trap 65), so both names go.
        Remove-Item (Join-Path $profileDir 'quest-ticks.pre-ledger.json'),
            (Join-Path $profileDir 'quest-ticks.pre-ledger.json.bak') -Force -ErrorAction SilentlyContinue
        # A `Popups` shot composites every EMPTY-TITLED window of this process that overlaps
        # the room (shot.ps1 -WithPopups). The widget's own chip-row and peek windows are
        # empty-titled too, and the batch parks the widget at the same origin as the shell —
        # so this moves it clear rather than teaching the compositor to tell one process's
        # popups apart from another of its own windows' popups, which it cannot do.
        $set = if ($spec.Set) { $spec.Set.Clone() } else { @{} }
        if ($realStage) {
            # The widget comes up with the room. Minimized and parked BELOW the room rather
            # than at the shared origin: PrintWindow photographs the room either way, but the
            # Founder watched the expanded panel sit over the Guide for the whole settle (and
            # walk through old sessions while the log replayed, 2026-09-28) and read it as the
            # shot's content. Measured the same day: the 62 MB Dranak log is ingested 12.7 s
            # after launch (ingestDone=1 in the EQBUDDY_EXPAND dump), so -Settle's 45 s
            # default for -SourceLog is ~3.5x the fold.
            $o = Get-EqShotOrigin
            $set['Minimized'] = $true
            $set['WindowLeft'] = [int]$o.Left
            $set['WindowTop'] = [int]($o.Top + 910)
            foreach ($k in @($set.Keys)) {
                if ($set[$k] -is [hashtable] -and $set[$k].Contains('*')) {
                    $v = $set[$k].Clone(); $v[$realStage.Key] = $v['*']; $v.Remove('*'); $set[$k] = $v
                }
            }
        }
        if ($spec.Popups) {
            $o = Get-EqShotOrigin
            # Far enough right that it clears the widest shell shot (946 wide) with room to
            # spare, and level with it so it stays on the same monitor.
            $set['WindowLeft'] = [int]($o.Left + 1100)
            $set['WindowTop']  = [int]$o.Top
        }
        Write-Settings $set
        Write-Ledger $spec.Ledger
        Write-Raids $spec.Raids
        Write-Dump $spec.Dump
        Write-Maps $spec.Maps
        # AFTER Write-Dump, which clears the folder before it writes (DRA-149 D5).
        Write-DumpFrom $spec.DumpFrom
        Write-WikiCache $spec.Wiki
        Write-Cycles $spec.Cycles
        Write-Timers $spec.Timers
        # LAST of the settings staging, because it MOVES what Write-Settings just wrote and
        # empties the profile behind it — anything staged after this would be staged into a
        # directory that is about to be cleared.
        $v1Profile = Write-V1Profile $spec.V1Profile
        # AFTER the prime runs, not before. A prime for the fixture's own character
        # overwrites the very log an append had just been written into, so staging the
        # live session first and the stored history second silently discarded the first
        # half. Append-Log restores the pristine fixture unconditionally before it appends,
        # which makes this ordering the one that leaves the capture run tailing exactly
        # what the shot asked for.
        if ($spec.Prime) { Invoke-PrimeRun $spec.Prime }
        Append-Log $spec.Append
        if ($spec.Fixture) {
            $fixturePath = Join-Path $PSScriptRoot "../tests/fixtures/$($spec.Fixture)"
            & (Join-Path $PSScriptRoot 'make-test-session.ps1') -Fixture $fixturePath -Out $logsDir.FullName | Write-Host
        }
        # LiveCharacter (DRA-700): the live session under ANOTHER name — the pristine fixture
        # copied to that character's log and stamped newest, because the app follows the
        # newest log. `_live` marks it as staging, and every shot removes any left by the
        # one before it (trap 51: reset is the contract), so a batch never photographs the
        # previous shot's character. Copy-Item keeps the SOURCE's write time, so it is set.
        Get-ChildItem -Path $logsDir.FullName -Filter 'eqlog_*_live.txt' | Remove-Item -Force
        if ($spec.LiveCharacter) {
            $liveLog = Join-Path $logsDir.FullName "eqlog_$($spec.LiveCharacter)_live.txt"
            Copy-Item $pristineCopy $liveLog -Force
            (Get-Item $liveLog).LastWriteTime = (Get-Date).AddSeconds(2)
        }
        # A multi-session archive for the review picker: the pristine fixture plus
        # day-shifted copies, oldest first so the file reads chronologically. Built
        # outside the Logs folder so the tail can never adopt it.
        $reviewLog = $null
        if ($spec.ReviewSessions) {
            $fmt = 'ddd MMM dd HH:mm:ss yyyy'
            $ci = [Globalization.CultureInfo]::InvariantCulture
            $src = Get-Content $pristineCopy
            $all = @()
            for ($d = $spec.ReviewSessions - 1; $d -ge 0; $d--) {
                $span = [TimeSpan]::FromDays($d)
                $all += @($src | ForEach-Object {
                    if ($_ -match '^\[(?<t>[^\]]+)\] (?<m>.*)$') {
                        $t = [datetime]::ParseExact($Matches.t, $fmt, $ci)
                        "[$(($t - $span).ToString($fmt, $ci))] $($Matches.m)"
                    } else { $_ }
                })
            }
            $reviewDir = New-Item -ItemType Directory -Force (Join-Path $root 'review')
            $reviewLog = Join-Path $reviewDir.FullName 'eqlog_Testchar_archive.txt'
            $all | Set-Content $reviewLog -Encoding utf8
        }

        $psi = New-Object Diagnostics.ProcessStartInfo $exe
        $psi.UseShellExecute = $false
        Assert-EqIsolatedProfile $profileDir.FullName 'shoot.ps1'
        if ($v1Profile) { Assert-EqIsolatedProfile $v1Profile 'shoot.ps1 v1 source' }
        $psi.EnvironmentVariables['EQBUDDY_APPDATA'] = $profileDir.FullName
        $psi.EnvironmentVariables['EQBUDDY_OPAQUE'] = '1'
        # THE EVOLVED SHELL COMES UP FOR EVERY SHOT, not just the shell-* ones. The owner's
        # standing order while E-3 is being built: a capture run must not pop a bare v1
        # widget on the monitor the game is on. It rides BEFORE $spec.Env so a shot that
        # names an address ('shell-quests-sky') still gets exactly the room it asked for.
        #
        # It does not change any picture. shot.ps1 uses PrintWindow, so occlusion is
        # already irrelevant, and it now prefers an EXACT title match — which is what keeps
        # the widget's 'EQBuddy' from resolving to the shell's 'EQBuddy — Character'
        # in the same process (trap 24's uncovered half).
        $psi.EnvironmentVariables['EQBUDDY_SHELL'] = '1'
        foreach ($k in $spec.Env.Keys) { $psi.EnvironmentVariables[$k] = $spec.Env[$k] }
        if ($reviewLog) { $psi.EnvironmentVariables['EQBUDDY_REVIEW'] = $reviewLog }
        if ($v1Profile) { $psi.EnvironmentVariables['EQBUDDY_V1_APPDATA'] = $v1Profile }
        $proc = [Diagnostics.Process]::Start($psi)
        try {
            # WAIT FOR THE WINDOW THIS SHOT IS ABOUT — which is not what this loop used to do.
            #
            # It asked two questions and the second one answered first, every time. Both
            # `MainWindowTitle` and `MainWindowHandle` describe ONE window: "the first
            # visible, unowned top-level window of the process", which is the widget. So for
            # every shot whose target is a satellite or a room — Options, Drops, the theme
            # windows, the shell — the `MainWindowHandle -ne 0` escape fired as soon as the
            # WIDGET appeared, the 90-second deadline was dead code, and the target window's
            # entire budget was $Settle: eight seconds, shared with the startup replay.
            #
            # Eight seconds is usually plenty and is not a wait. Every hook in DebugHooks
            # opens its window from a `Loaded` handler at DispatcherPriority.ApplicationIdle
            # — deliberately, so the replay lands first — and ApplicationIdle work is
            # starved for exactly as long as the app is busy. E-3 then put a second full
            # window (the shell, on every launch since #316) into that same eight seconds.
            # A budget that used to be generous is now a race, and losing it presents as
            # "no visible window matching …" on whichever row happened to draw the slow
            # launch. The escape hatch's comment was right about satellites not being
            # MainWindowTitle; the conclusion it drew — hand off to shot.ps1 immediately —
            # is what turned a 90-second wait into an 8-second gamble.
            #
            # Now it waits for the same window shot.ps1 will look for, by the same rule, and
            # $Settle goes back to being a settle. On a miss it does NOT throw here: it falls
            # through to the capture exactly as before, so this can only ever wait LONGER
            # than the old code, never fail where the old code succeeded.
            $deadline = (Get-Date).AddSeconds(90)
            $started = Get-Date
            $seen = $null
            while ((Get-Date) -lt $deadline) {
                Start-Sleep -Milliseconds 500
                if ($proc.HasExited) { throw "$exe exited early (code $($proc.ExitCode))." }
                $seen = Find-EqShotWindow $spec.Title $proc.Id
                if ($seen) { break }
            }
            if ($seen) {
                $waited = [int]((Get-Date) - $started).TotalMilliseconds
                Write-Host "  '$($spec.Title)' up after ${waited}ms"
            }
            else {
                # The instrument, not a guess: say what the process DID have on screen.
                # "nothing at all" (the app is still starting, or the hook never fired) and
                # "four windows, none of them this one" (a stale Title — trap 53) are
                # different diagnoses that used to print identically, as nothing.
                $had = @(Get-EqShotWindowTitles $proc.Id)
                $what = if ($had.Count -eq 0) { '(no visible windows at all)' }
                        else { ($had | ForEach-Object { "'$_'" }) -join ', ' }
                Write-Warning ("No window matching '$($spec.Title)' in pid $($proc.Id) after 90s. " +
                    "Visible windows of that process: $what. Capturing anyway so shot.ps1 " +
                    "reports the same failure it always did.")
            }
            # LINES THE APP MUST READ WHILE IT IS RUNNING, not during its startup replay.
            #
            # `Append` writes before launch, which is right for anything whose effect is
            # STATE — a level-up the Progress card lists, a mez the tracker is still holding.
            # It is useless for anything whose effect is an ALERT: replaying today's log at
            # startup deliberately fires no banners, because nobody wants a burst of them for
            # things that happened an hour ago. So a watch rule staged through `Append` is a
            # rule that correctly does nothing, and the shot would be a picture of an empty
            # row that looks exactly like a broken feature (trap 23's shape, arriving through
            # the harness like trap 51's).
            #
            # Written AFTER the target window is up and BEFORE the settle, so the tail's
            # 150 ms poll and the widget's 1 s tick both land inside the settle budget.
            # Append-only, deliberately: the restore-then-append that `Append` does would
            # rewrite the file underneath a running tail.
            if ($spec.AppendLive) { Add-LogLines $spec.AppendLive }

            $backdropForm.Refresh()
            # PARK THE POINTER OFF EVERY WINDOW BEFORE THE SETTLE, or the capture is a
            # picture of where the mouse happened to be. WPF paints :hover from the real
            # cursor whether or not anyone is driving it, so a surface with hover-painted
            # rows photographs one row filled — and a filled row reads as SELECTED, which
            # is a state the shot may be asserting is absent. The career tab's first take
            # showed exactly that: a highlighted sitting beside a detail pane still saying
            # "Pick a sitting on the left", one picture contradicting itself.
            # It is trap 51's shape from outside the app rather than inside it — the same
            # code, the same profile, two different pictures — and the ambient state is the
            # desktop's rather than the fixture's, so no amount of seeding reaches it.
            # Bottom-right of the virtual desktop: outside every window this harness opens,
            # and defined however many monitors are attached.
            $vs = [System.Windows.Forms.SystemInformation]::VirtualScreen
            [System.Windows.Forms.Cursor]::Position =
                New-Object System.Drawing.Point (($vs.Right - 1), ($vs.Bottom - 1))
            Start-Sleep -Seconds $Settle

            $png = Join-Path $Out "$name.png"
            # -OwnerPid, so a previous shot's app that is still exiting cannot be
            # photographed under this shot's name: four Progress-theme shots share the
            # title 'EQBuddy Progress', and a title is not an identity.
            # `Popups = $true` on a row whose SUBJECT is a dropdown: a WPF Popup is its
            # own top-level HWND and PrintWindow on the owner cannot see it, so shot.ps1
            # renders the popups separately and composites them (see its -WithPopups). Still
            # occlusion-proof — this is NOT a screen grab.
            & (Join-Path $PSScriptRoot 'shot.ps1') -TitleLike $spec.Title -Out $png `
                -OwnerPid $proc.Id -WithPopups:([bool]$spec.Popups) | Write-Host
            $taken += $png
        }
        finally {
            if (-not $proc.HasExited) { Stop-Hard $proc }
            # The return value used to go to Out-Null. A wait that times out and says
            # nothing leaves the next shot launching a SECOND app on one profile — two log
            # tails and two whole-file writers of settings.json, which is trap 13's shape
            # arriving through the harness. Say so, and give it one more push.
            if (-not $proc.WaitForExit(10000)) {
                Write-Warning ("pid $($proc.Id) did not exit within 10s after '$name'; " +
                    "forcing again before the next shot starts on the same profile.")
                Stop-Hard $proc
                if (-not $proc.WaitForExit(5000)) {
                    Write-Warning "pid $($proc.Id) is STILL alive — the next shot shares its profile."
                }
            }
        }
      }
      catch {
        $failed += [pscustomobject]@{ Shot = $name; Error = $_.Exception.Message }
        Write-Warning "SHOT FAILED — $name : $($_.Exception.Message)"
      }
    }
}
finally {
    if ($screenLock) { $screenLock.Dispose() }
    $backdropForm.Close()
    $backdropForm.Dispose()
    if ($KeepProfile) { Write-Host "`nProfile kept at $root" }
    else { Remove-Item -Recurse -Force $root -ErrorAction SilentlyContinue }
    # In the finally, so a thrown shot or a Ctrl+C still gives the app back.
    # UseShellExecute=false so we can STRIP harness redirects: an inherited
    # EQBUDDY_APPDATA=%AppData%\EQBuddy Evolved (the Evolved launcher's export)
    # would otherwise point the restored widget at Evolved even when the
    # stood-down exe was v1. Clearing the vars lets AppPaths pick the product
    # directory for that binary. IsolatedLaunchPolicy.ClearHarnessOverrides
    # is the C# twin.
    foreach ($path in $relaunch) {
        if (Test-Path $path) {
            Write-Host "Relaunching $path"
            $re = New-Object Diagnostics.ProcessStartInfo $path
            $re.UseShellExecute = $false
            $re.WorkingDirectory = Split-Path $path
            Clear-EqHarnessProfileOverrides $re
            [Diagnostics.Process]::Start($re) | Out-Null
        }
    }
}

Write-Host "`n$($taken.Count) shot(s):"
$taken | ForEach-Object { Write-Host "  $_" }

# The summary is the point of continuing past a failure: every stale row in ONE run,
# and a non-zero exit so nothing reads a partial batch as a green acceptance criterion.
if ($failed.Count -gt 0) {
    Write-Host "`n$($failed.Count) shot(s) FAILED:" -ForegroundColor Red
    $failed | ForEach-Object { Write-Host "  $($_.Shot): $($_.Error)" -ForegroundColor Red }
    exit 1
}
