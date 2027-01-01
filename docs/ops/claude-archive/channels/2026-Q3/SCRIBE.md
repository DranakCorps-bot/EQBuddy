# Scribe inbox - archived entries (2026-Q3)

**Immutable. Nothing here is live, and nothing here is a work queue.**

Rotated out of `SCRIBE.md` on 2026-09-20 by DRA-229 (DRA-144 F4b), under DRA-26
plan rev 3 section 5. Entries moved **verbatim**: no rewording, no re-dating, no
line-break changes.

**The cut is a triage, not a date cut.** `SCRIBE.md` is an inbox whose own contract
is "take an item, then delete it", so entries were partitioned by their `Priority`
field rather than by age. Archived here: `someday`, `taken`, `done`, and the
terminal dispositions (`FIXED-shipped`, `BUILT`, `CLOSED`, `ANSWERED`, `ROUTED`,
`MOVED`). **No open ask was archived at any age** - every entry whose Priority is
`must-fix`, `approved`, `authorized`, `authorized-next`, `open` or `waiting` is
still in the live file, including `waiting` entries dated back to 2026-08-19.

An archived entry never revives a hold and never commissions work. If you are
looking for something to do, the live inbox is `SCRIBE.md`.

**Do not append here.** Append to the active file at the repo root.

---
### SK "watch buff list" — Shroud of Hate + Shroud of Pain missing from the buff list (add-request)

- **Priority:** `someday` (real ask, catalog addition — not authorized; Scribe intake only). Not must-fix (nothing breaks; a shadowknight simply isn't tracking these two spells).

- **Place (hypothesis, wiki-grounded):** the buff-durations / watch-buff catalog lane — `src/EQBuddy.Core/Data/BuffDurations.json` (ships "Shroud of Undeath", "Shroud of Death", "Shroud of the Spirits", but NOT "Shroud of Hate" nor "Shroud of Pain"), fed by the eqlwiki buffs harvest in `scripts/harvests/eqlwiki/` (`buffs-harvest.py`, `buffs-report.md`, plus the wiki wikitext already cached in-tree). Surface touched: the buff card / watch list (`BuffsCardView`, `BuffTracker`, `docs/WatchListGuide.md`). **Not** a parse break (the log lines will already land like any other spell), **not** a debuff-tracking item (the two *spells* as cast on a target are `Detrimental`; the requester wants the buff side tracked — "Shroud of Hate Recourse" exists on eqlwiki as the buff component; "Shroud of Pain Recourse" 404s — the benefit is inherent in the 10-minute spell). **Do not fold into** #690 (Banestrike achievements), #679 (chest-mote capture), #435 (merge-flags), #165 (bag-flags), or the Reddit items above.

- **Wiki check (wiki-first, this run 2026-09-19):** [eqlwiki.com/Shroud_of_Pain](https://eqlwiki.com/Shroud_of_Pain) — Shadow Knight level 50, "Covers your target in a mass of darkness that steals their armor class and gives it to you for 10 min", duration 10 minutes. [eqlwiki.com/Shroud_of_Hate](https://eqlwiki.com/Shroud_of_Hate) — Shadow Knight level 35, ATB/ATK siphon, "Recourse: Shroud of Hate Recourse", duration 10 minutes. [eqlwiki.com/Shroud_of_Hate_Recourse](https://eqlwiki.com/Shroud_of_Hate_Recourse) — "The buff component of the Shroud of Hate ATK siphon", Shadow Knight level 39, 10 minutes. [eqlwiki.com/Shroud_of_Pain_Recourse](https://eqlwiki.com/Shroud_of_Pain_Recourse) — 404 (no recourse page; benefit is the AC transfer to the caster). Spell names + levels from the wiki, not guessed.

- **Source:** #710 TheOneGargoyle Sep 19, 8:07 PM CT (2026-09-20 01:07 UTC). <https://github.com/DranakCorps-bot/EQBuddy/discussions/710> — New thread. 0 comments. Footer: `EQBuddy 1.99.18 · Windows 26200`. u/Dranak75 not involved.

- **Ask (verbatim, the whole entry):** "Love this app. The watch buff list doesn't seem to contain the Shadowknight spells Shroud of Hate and Shroud of Pain - any chance we can add them please ?" (plus the version/device footer above).

- **Already shipped / Checked (origin/main, this run 2026-09-19):** `src/EQBuddy.Core/Data/BuffDurations.json` grep: "Shroud of Undeath", "Shroud of Death", "Shroud of the Spirits" present; **no** "Shroud of Hate", **no** "Shroud of Pain" → the reporter's observation holds on tip. `scripts/harvests/eqlwiki/buffs-report.md`: 360 buffs across 207 landing lines; neither spell named anywhere (not in the catalog, not in the "Excluded" section, not in shared-landing lines). The three relevant wiki pages are already cached in-tree: `scripts/harvests/eqlwiki/cache/Shroud of Hate.12036ea6.wikitext`, `Shroud of Pain.c9d04a83.wikitext`, `Shroud of Hate Recourse.bd3849de.wikitext` — the harvest has seen them. Unchecked this pass: whether the in-app watch *editor* lets a user add a custom buff rule that would cover these today — hypothesis, unverified; the reporter's "watch buff list" phrasing most plausibly means the default/auto-tracked catalog. Not confirmed against a running app.

- **Hypothesis (label as such):** the gap is upstream in the eqlwiki buffs harvest / the BuffDurations.json generation (both spells are 10-minute Shadow Knight buffs with wiki pages already cached), i.e. a catalog entry (or two), not UI work. Whether the "Recourse" pages or the base spells are the tracked landing lines is an implementation decision — Scribe does not assert either.

- **Class:** V0 (catalog content in an existing trackable lane; no new code asserted). Do not write FABLE.md from Scribe.

- **Holds re-read (this run, 2026-09-19):** live Holds block empty at last known state; process notes stand (new-thread thank-yous come to Helm before any post; no promise of review/fix beyond "captured and sent on for review"). Reddit stays harvest-only. Talking to u/TheOneGargoyle is fine if, and only if, Helm posts.

- **Scribe 2026-09-19 8:1x PM CT (cron intake):** New EQBuddy intake — first new GitHub community item above the #690/#679 baseline. Do not implement. Do not write FABLE.md. Do not open the work. Thank-you drafted below for Helm QA/post — NOT auto-posted.

- **DranakCorps-bot thank-you (draft, for Helm QA/post — do not post without Helm. No promises, dates, pricing, or ToS.):**

  > Hi TheOneGargoyle — thank you for the heads-up on Shroud of Hate and Shroud of Pain. Captured and sent along for review.

  > — EQBuddy team



### Banestrike achievement tracking (Untapped Potential / General / Tradeskill / Slayer / EQL)



- **Priority:** `someday` (real ask, not this gate) — **not authorized** (new thread; no code opened yet — Scribe intake only).

- **Place:** Achievements surface — EQBuddy surfaces individual event lines (`You have completed achievement: …` appears in the reporter's #679 haul block) but has no persistent per-achievement progress card today. Neighbourhood: #235 "Import achievements button does not function" (import/entry flow, different ask) and `docs/WatchListGuide.md` (watch/alerts on loot + motes; not the same thing). **Do not fold into #435 / #165 / #235 / #679 (#679 is a loot-parse gap, different surface).**

- **Source:** #690 FatGuyGamin Sep 19, 3:51 AM CT (2026-09-18 08:51 UTC). https://github.com/DranakCorps-bot/EQBuddy/discussions/690 — New thread. Category: Ideas. 0 comments. Footer: `EQBuddy 1.99.18 · Windows 26200`. u/Dranak75 not involved.

- **Ask (verbatim, the whole entry):** "I would love the ability to track achievement progress in regards to Banestrike. I've downloaded that log but it is damn near impossible for my old man brain to make much sense out of. Like the Untapped Potential, General, Tradeskill, Slayer, & Everquest achievements."

- **Already shipped (checked on origin/main, this run 2026-09-19):** `LogParser.cs` recognises `You have completed achievement: <name>` as a session event line; `Motes.cs` handles the `Mote of X Potential` family across the loot stream. **Not grepped this pass:** whether an achievement-progress model or a Banestrike-specific card already lives in `src/EQBuddy.UI.*` on tip — treat as *unchecked* and confirm before coding. No Banestrike-specific surface is visible in origin/main.

- **Hypothesis (label as such):** the shape is (a) a persistent per-achievement tally across sessions keyed off the `completed achievement: …` lines, with the Banestrike achievement *categories* the reporter named (Untapped Potential / General / Tradeskill / Slayer / Everquest) as the axis, and (b) a card/surface that reads it — the reporter's framing ("downloaded that log but it is damn near impossible to make sense out of") is an aggregation/display ask, not a parse ask. Banestrike category structure is game-truth; eqlwiki is the lane for any category/list copy (wiki-first). Not to be conflated with #235 (import-button failure) or with watch/alerts.

- **Class:** V1–V2 (new persisted achievement-progress lane + surface + categorization). Do not write FABLE.md from Scribe.

- **Off-topic here:** none reported.

- **Holds re-read (HELM.md this run, 2026-09-19):** Live Holds block is empty; only process notes (new-thread thank-you still comes to Helm; promise of review/fix comes to Helm before it posts). No retired hold applies (not #208 / #228 / #226 / #231). Talking to FatGuyGamin is fine.

- **Scribe 2026-09-19 02:20 AM CT (cron intake):** New intake. Do not implement. Do not write FABLE.md. Do not open the work. Do not fold into #435 / #165 / #235 / #679. Thank-you drafted below for Helm QA/post — not auto-posted.

- **DranakCorps-bot thank-you (draft, for Helm QA/post — do not post without Helm. No promises, dates, pricing, ToS.):**

  > Hi FatGuyGamin — thank you for the request and for naming the Banestrike categories you want to track. Captured and sent on for review.
  >
  > — EQBuddy team



### Reddit: eql-gearbot-plus — guild gear-donation + crafting/gathering work-order Discord bot (wiz3n, harvest-only)

- **Priority:** someday (harvest; not authorized. Do not reply on Reddit.) Competitive context; third-party tool + poster, not a reporter filing into our repo — **no DranakCorps-bot thank-you drafted and no Reddit reply** (harvest-only pattern; cf. SEQO / jbenga item-ID DB / Character-Sheet-Planner / 3D-map shelf).
- **Place:** competitive context around the Inventory / Gear + crafting-work-order area, **not** an EQBuddy surface. Shape is a *guild / guild-Discord* management workflow (gear donation + crafting / gathering work orders + eqlwiki autocomplete/verification + inventory-dump GUI) — community/guild lane, not a player-session surface. Do **not** fold into the #435 batch (merge-flag inventory trio) or #165 (bag flags) — different ask (guild work-order tracking with eqlwiki autocomplete), not player inventory. Not an eqlwiki-first SUGGEST (third-party tool *cites* eqlwiki as its verification source; that is our shared game-truth lane they build against).
- **Source:** u/wiz3n r/EQLegends 2026-09-17, 2:38 PM CT (17:38 UTC). https://www.reddit.com/r/EQLegends/comments/1wj0qof/bot_website_to_manage_giving_getting_and_making_items_in_eql/ Harvest-only. 4 comments at harvest (2026-09-17 sweep window). Public repo: https://github.com/wizen/eql-gearbot-plus (verified exists 2026-09-17; JavaScript; created 2026-09-17 00:54 UTC; 1 star; pushed 2026-09-17 16:51 UTC — "EverQuest Legends Discord bot & companion website to manage donated gear and crafting/gathering work orders"). u/Dranak75 not in the thread. Poster handle "wiz3n" rhymes with GitHub reporter "wizen" (discussions #189 / #190) — *hypothesis only, do not assert identity.*
- **Ask:** none directed at EQBuddy. OP verbatim: "Pseudonym from Rivervale, here. I've made something helpful for people who manage a guild / guild discord. [https://github.com/wizen/eql-gearbot-plus] Basically a guild gear donation and crafting / gathering work order management system, with autocomplete and verification via eqlwiki, and a companion website that allows you to donate straight from your inventory dump via gui. Enjoy!"
- **Comments (harvest colour):** u/AM_86 "But why.gif"; u/SuperHooligan "Who needs donations in the easiest game ever?"; u/Rat_Rat "Omg - someone made a tool to help others. Quick internet - shit on it because you don't find it immediately useful!"; OP follow-ups: "For the moment you have a point, but I'm sure (gods, I hope) they'll add in more stuff." and "Besides, it's more than donations. It's work orders, so ppl can say they need 800 tumpy tonics or 667 fruit or whatever. Just a way to record who has what and who needs what." All in-thread community colour; no EQBuddy-named help; no DranakCorps-named help.
- **Already shipped / checked:** EQBuddy's inventory / catalog / quest-flag lane (reads the same `/outputfile inventory` dump; wiki-first on item truth; quest badges on the Loot card) is the in-app shape; the #435 merge-flag trio and #165 bag-flag ask are the closest in-app inventory shapes — all `someday / Not authorized`. The specific "guild donation + crafting/gathering work-order + eqlwiki autocomplete + inventory-dump GUI" shape has **no direct EQBuddy counterpart** today; it is a community/guild-management lane, not a player-session lane.
- **Checked:** harvested 2026-09-17 via arctic-shift (post body + 4 comments) + repo metadata from `repos/wizen/eql-gearbot-plus`. No comment, vote, or message. Did not open, clone, or run the bot/website; did not install anything; did not visit the companion site beyond the README title.
- **Holds re-read (HELM.md this run — 2026-09-17 ~6:10 AM CT tip, PR #663 DRA-164 SIGNED):** Live Holds empty. Play Console OFF. Soft-leave on Reddit replies unchanged (harvest-only unless Helm/David authorize). Do not fold into #435 / #165 / #243. No FABLE.md. No implement. Do not start Claude. Thank-you: **none drafted** — competitive-context self-promo, not a GitHub reporter; no DranakCorps-bot public reply on r/EQLegends without Helm authorization.

### Reddit: UI - Recommendations (cashsusclaymore, harvest-only)

- **Priority:** someday (harvest; not authorized. Do not reply on Reddit.)
- **Place:** in-game UI context, not an EQBuddy surface. OP is asking for a better in-game UI / minimap ("Maybe with mini map ?") and in their second line names us by mistake: "I'm getting the feeling there's no UI pack like eq buddy or companion ?" — they mean an in-game UI pack; EQBuddy is the local log/overlay tool, not an in-game UI pack. In-thread community answers already resolved it: `/load` the modern UI, in-game map packs (Good's, Bewall's), and the spinips UI pack. Do not fold into any EQBuddy item; do not treat as an EQBuddy ask.
- **Source:** u/cashsusclaymore r/EQLegends Sept 14, 6:01 AM CT (11:01 UTC). https://www.reddit.com/r/EQLegends/comments/1wgx61u/ui_recommendations/ Harvest-only. 8 comments at harvest (2026-09-16 13:31 UTC); OP resolved in-thread ("Yeah. Something like that. Tyvm.", 2026-09-16 13:31 UTC). Thread names "eq buddy" in passing; u/Dranak75 not in the thread.
- **Ask:** none directed at EQBuddy. OP verbatim: "My ui looks like junk, I'm not inspired to fix it myself. Am I able to find a better smoother ui ? Maybe with mini map ?" and "I'm getting the feeling there's no UI pack like eq buddy or companion ? Maybe I'm asking wrong like my layout sucks."
- **Comments (harvest colour):** u/LazyTruth147 9-15 8:16 AM CT: "The default UI is beyond bad. If you haven't done it, do /load and pick the modern UI."; u/OneOf8 9-15 10:34 AM CT: in-game map packs (Good's / Bewall's, Drive links); u/danceofjimbeam 9-16 7:59 AM CT: "I'm using https://github.com/itsspin/spinips and am liking it" (third-party UI pack, community, not a DranakCorps artifact — do not link on our side); u/Grammeton 9-16 10:46 PM CT: chat-window / font / transparency tips. All community in-game-UI advice; no EQBuddy-named help.
- **Already shipped / checked:** none applies — in-game UI is game territory, not EQBuddy's. EQBuddy's map (2D, /loc dot) and the "map should show facing" ask are the closest in-app neighbourhood; do not fold.
- **Checked:** harvested 2026-09-16 via arctic-shift (post body + all 8 comments). No comment, vote, or message. No thank-you draft — OP resolved in-thread before any reply was warranted; nothing to thank.


### Reddit: Character Sheet Planner thread (bonkedagain33, harvest-only)

- **Priority:** someday (harvest; not authorized. Do not reply on Reddit.)
- **Place:** competitive context around the Inventory / Gear surface, not an EQBuddy surface. A third-party "EQ Legends Character Sheet Planner" tool with in-thread gear-weighting discourse. Different shape from EQBuddy's in-app inventory + catalog (wiki-first on item truth). Do not fold into the #435 batch (merge-flags / best-per-slot / vendor-trash) or any in-app surface; do not treat as an EQBuddy ask.
- **Source:** u/bonkedagain33 r/EQLegends Sept 14, ~8:19 AM CT (13:19 UTC). https://www.reddit.com/r/EQLegends/comments/1wg384k/eq_legends_character_sheet_planner/ Harvest-only. Score 4, 2 comments at harvest (2026-09-16). Thread does not name DranakCorps; u/Dranak75 not in the thread.
- **Ask:** none directed at EQBuddy. OP: "My question is gear weighting. Do you use their genetic gear weighting or do you adjust a bit to make more attributes more important. Like raising AC and lowering something else? TLDR: What attributes are most important and which are secondary or even ignored. Currently a warrior, Shaman, Necro."
- **Comments (2):** nucleardemon searches the wiki manually per slot, keeps near-full suits of planar armor and "running around collecting exalts"; alytle uses the top 3/5 as a starting point but "mostly just decide[s] for myself." Community gear-weighting discourse, no EQBuddy-named reply.
- **Already shipped:** EQBuddy's inventory / catalog area is the in-app territory (wiki-first on item truth); the #435 batch (merge-flags, gold-star best-per-slot, vendor-trash with keep gates) is the closest in-app shape and remains `someday` / `Not authorized` as of 2026-09-16.
- **Checked:** harvested 2026-09-16 via arctic-shift (post + 2 comments). No comment, vote, or message. Did not open or test the planner tool; did not visit the planner's site.

### Reddit: two open loot/inventory filter tools (jbenga: item-ID DB + /outputfile inventory cleaner, harvest-only)

- **Priority:** someday (harvest; not authorized. Do not reply on Reddit.)
- **Place:** competitive context around the Inventory & Loot area, not a new EQBuddy surface. The Inventory Cleaner shape overlaps the #435 batch (Inventory: flag items that can merge into one stack/slot; best-per-slot; vendor-trash) — do not fold into it, this is a third-party tool, not a reporter. Item-ID mapping is catalog territory (wiki-first: eqlwiki holds the item names; a public ID→name table is not an EQBuddy ask). Do not treat as an EQBuddy bug or feature ask.
- **Source:** u/jbenga r/EQLegends Sept 15 ~8:48 PM CT. https://www.reddit.com/r/EQLegends/comments/1whjne9/built_a_free_communitysourced_item_id_database/ Harvest-only. Score 1 at harvest; the post's comment count field read 0 but the comments endpoint held four short in-thread comments (community churn talk; one commenter pointing to loadoutlegends.com as an EQL-specific item-ID database — community signal, not the OP's site). Thread does not name DranakCorps; u/Dranak75 not in the thread.
- **Ask:** none directed at EQBuddy. OP wants contributors to upload EQL loot-filter exports to crowd-source an open item-ID → item-name/icon-ID DB (trust by confirmation count, full JSON/CSV export, no API key, refreshed daily; "no account info, no game play automation"). Second tool, Inventory Cleaner: free read-only browser parser of the game's /outputfile inventory export — duplicate-by-ID, "confirmed merge candidates" vs "+0 dues", projected merge XP/tier.
- **Already shipped:** EQBuddy reads the same /outputfile inventory dump and ships the catalog (wiki-first on item truth); the #435 merge-flag trio and #165 bag-flags are the in-app versions of this shape, all `someday` / `Not authorized` as of 2026-09-16.
- **Checked:** harvested 2026-09-16 via arctic-shift (post + comment list). No comment, vote, or message. Could not copy more thread signal — comments 0 at harvest. Did not open or test either tool.

### Reddit: SEQO (Simple EQ Overlay) — re-harvest on 2026-09-17 post with full body (harvest-only)

- **Priority:** `someday` (real ask, not this gate) — **harvest-only**; no reply on Reddit. Not authorized; Scribe intake only. Do not treat as an EQBuddy ask.
- **Place:** competitive context, overlay/companion chain (cf. EQLegends Advisor entry, cashsusclaymore loot-filter tools, eql-gearbot-plus context, jbenga loot-filter tool, foraern 3D map app). Overlaps in claimed surface with EQBuddy items that are already filed under `someday` / `waiting` / or closed: #120 (configurable buff sets with missing-buff indicator — "Camp timers … buff fade" and "Unlock tracker" in SEQO touch this surface), #94 (attack-speed debuff alerts with cure/dispel — "charm break" alerts in SEQO touch this surface), #208 (chips and alerts on a different monitor — SEQO is a separate overlay that claims "Never touches the game or its files … read the log file"; different shape, but same neighbourhood), #217 (wiki-contribution pack — SEQO data lineage cites eqlegendstools / Alanna's race unlock guide / Manlaan's epic checklist), #109 (raid-instance spawn timers), #435 (merge-flag inventory), #165 (bag/inventory quest-vs-junk flags), #227 (standalone Motes card), #159 (never delete log data). Do **not** fold this competitive-context entry into those in-app asks — this is a third-party overlay, not a request to EQBuddy, and the author explicitly disclaims competition.
- **Source:** u/Extension-Chair-7250 r/EQLegends **Sept 17, ~3:00 PM CT (2026-09-17 20:00 UTC)** — a second / refresh post with a full body, following the initial Sept 15 post (1whn7xz) that harvested body-removed. https://www.reddit.com/r/EQLegends/comments/1wj4m84/i_built_an_overlay_for_myself_with_a_dps_meter/ . Score 0, **2 comments** at 2026-09-19 re-harvest. u/Dranak75 not involved. Harvest-only; nothing posted back.
- **Ask (verbatim, the whole entry):**

>  Be gentle with me, I don't get anything out of this — I built it for myself and figured others might find it useful. I am not trying to promote or compete with others, just wanted something tailored to my needs.
>  
>  It's called SEQO (Simple EQ Overlay). It never touches the game or its files. All it does is read the log file the game already writes to disk, the same way GamParse and nParse worked for 20 years of classic EQ. No injection, no memory reading, no automation. If you type /outputfile inventory, achievements and faction in game it also reads those files to keep your progress current on its own.
>  
>  What it does:
>  * DPS meter with per-fight and session views, spell and proc breakdowns, and pet damage tracked separately
>  * Loot tracking with real drop rates from your own kills, a keep/junk/sell advisor, and a run tracker for instances (start it, clear, end it - coin, motes and every drop counted with coin per hour)
>  * Unlock tracker for races, classes and deities with live faction progress bars and the fastest known grind for each
>  * Epic checklists for every class with the exact Legends item names, checked off automatically from your bags, bank and key ring
>  * Best in slot lists for all 16 classes with a check on everything you already own
>  * Plane of Sky quest tracker - all 95 turn-ins, items check off as you loot them
>  * World map with route planning, druid ring / wizard spire markers, and nearest-port info
>  * Camp timers with placeholder support, plus rare spawn, charm break, buff fade and AFK alerts
>  * Syncs between your computers through Dropbox/Drive if you play on more than one
>  
>  It's fully open source so you can review every line of code before you run it, and I'm actively maintaining it - the last update went up this week. Link is in the comments.
>  
>  The data comes from work by the eqlegendstools site, Alanna's race unlock guide and Manlaan's epic checklist on the wiki. Go support them.
>  
>  Happy to answer questions or take feature requests.

- **Comments (verbatim, all 2):**
  - u/GrendeL- (2026-09-17): "Where’s the link ?"
  - u/hrethnar (2026-09-17): "Cool!   In before comments about AI slop."
  - **No repo / GitHub / source-code link captured from either comment.** The author says "Link is in the comments" but neither harvested comment contains one. If the link appears later, re-harvest and update this entry.
- **Already shipped (checked on origin/main, 2026-09-19):** EQBuddy reads the same /outputfile inventory dump and ships the catalog (wiki-first on item truth); the #435 merge-flag trio and #165 bag-flags are the in-app versions of the loot / merge / bag-flag shape; #235 + #101 are the achievement-import / achievement-marking flows; #165 and #173 cover several of the same surfaces. None is this overlay as a product.
- **Checked:** re-harvested 2026-09-19 via arctic-shift (post 1wj4m84 + comment list, 2 comments). No comment, vote, or message. Repo link **still not captured** from either comment — will re-harvest if it appears. Did not open or test the tool. No ToS, pricing, dates, or promises implied.

### Reddit: 3D EQ Legends Map App, Apple Silicon (foraern, harvest-only)

- **Priority:** someday (harvest; not authorized. Do not reply on Reddit.)
- **Place:** competitive context on the Map surface, not a new EQBuddy surface. EQBuddy's map is a 2D tile map with the /loc dot and facing; a 3D dungeon viewer is a different shape. Nearby "Map should show facing, not only a /loc dot" is an existing EQBuddy ask — do not fold.
- **Source:** u/foraern r/EQLegends Sept 9, 10:00 AM CT (15:00 UTC). https://www.reddit.com/r/EQLegends/comments/1wbo085/3d_eq_legends_map_app_apple_silicon/ Harvest-only. Score 35, 24 comments at harvest (2026-09-16).
- **Ask:** none directed at EQBuddy. OP built an AI-generated 3D map for navigating "some of the more confusing dungeons"; Mac only today, "can easily port it to three.js so it's available on other systems." OP is asking whether it's of interest and (in-thread mods) clarifying the attached recording is the real app.
- **Already shipped:** EQBuddy map (2D, /loc dot) and the facing ask are the in-app territory; nothing in EQBuddy today claims 3D.
- **Checked:** harvested 2026-09-16 via arctic-shift. No comment, vote, or message. Did not open or run the app; comment thread not deep-harvested (no EQBuddy-named thread at harvest). u/Dranak75 not in thread.

### Bag / inventory window — "what is this item" flags for quest vs junk (the loot-window treatment, in your bags)

- **Priority:** someday (real ask, no auth, no player-facing break, no log needed). Not authorized. Soft leave.

- **Place (hypothesis):** Inventory / Gear & Loot — the existing Inventory window's item list (`LootSurface` / `InventoryView` already reads the game's `/outputfile inventory` dump and shows bags and bank by container) + the catalog's existing quest-relevance flag (which is what puts the quest badges on the Loot card you're describing adjacent to this). The ask is not new data — it's surfacing badges the Loot card already has, in a second surface. Not wiki / not eqlwiki-first (this is a personal-inventory display ask, not a catalog / game-truth miss).

- **Source:** EQBuddy discussion #165 (themadpoet-dotcom), Aug 15 ~9:38 AM CT (14:38 UTC). Category: Ideas. New thread. https://github.com/DranakCorps-bot/EQBuddy/discussions/165 — reporter on EQBuddy 1.86.0, Windows 26200. One reply in-thread from DranakCorps-bot (Aug 15 ~5:11 PM CT / 22:11 UTC) scoped the ask before I file it; quoted below as the "Bot reply" block.

- **Ask (verbatim, reporter's own words):** "it would be nice to have a way for it to tell us what an item is in our bags - ie quest/trash etc like it does in the loot window - not sure if this is possible but even if we had to link it for that to work it'd be awesome so I could sort through the stuff I just picked up without checking on the last session"

- **Ask (scoped):** Inventory-window item list should carry the same "this is quest-relevant / this is junk" markers the Loot window already does. Reporter wants to sort freshly-looted / bagged items without going back to the Loot card or to a previous session; the "like it does in the loot window" clause is the ask's own shape — no new data, just a second surface catching up.

- **Already shipped / checked:**

  - Inventory / Loot window split is live (⚙ → Inventory…, the container split, the quest-link popups) — this item's "Already shipped" line in the bot reply is accurate as of Aug 15; not a gap.

  - Loot card already quest-badges items from the catalog — reporter is explicitly pointing at this ("like it does in the loot window") so the catalog flag is not the ask.

  - Nearby (do not fold):

    - #104 "Able to tell you BiS from what is in your storage/bank/inventory" (Aug 12 — the same "what is this item / what does it do" shape asked from a *different* angle — BiS / gear score, not quest/junk flags).

    - #435 batch (Aug 8 — the inventory "flag this item" trio: merge-into-stack / best-per-slot / vendor-trash flags). All three are the same "badges on the Inventory window" shape, but from different angles, and all three are already `someday / Not authorized` in the file. Do not collapse #165 into any of them, but flag that they share the same surface.

- **Bot reply (DranakCorps-bot, Aug 15 ~5:11 PM CT / 22:11 UTC — quoted for Helm QA, not for the file):** "Good idea, and closer than you'd think — the pieces are already there, just not wired together. The Inventory window (⚙ → Inventory…) already reads the game's `/outputfile inventory` dump and shows your bags and bank by container. And EQBuddy's item catalog already knows which items are quest-relevant — that's what puts the quest badges on the Loot card you're describing. So this is mostly a matter of showing the badges the Loot card already has in the Inventory window too, which is exactly the shape of change I like: no new data, no new guessing, one surface catching up with another. Two things I'd want to get right: \"Trash\" is a judgement, not a fact. EQBuddy can say \"no known quest use, no recipe, not wearable\" — it shouldn't say \"trash\", because a vendor-value item you're saving for a turn-in you haven't started isn't trash. Same reason the Gear Locker says \"outclassed\" rather than \"sell this\". Would \"no known use\" work for you, or do you actually want a sell/keep verdict? Freshness. The inventory comes from a dump file you generate with `/outputfile inventory`, so it's a snapshot rather than live. If EQBuddy's badging your bags it should say how old that snapshot is, or you'd be sorting against yesterday's bags. Meanwhile, today: the Inventory window is the fastest way to see everything you're carrying without a session, and clicking an item name anywhere in EQBuddy opens its info popup with quest links. Not as good as badges in place, but it beats checking the last sessio[n]"

- **Hypothesis (label as such):** the surface already parses `/outputfile inventory` (InventoryFile.cs) and the catalog already has the quest-relevance flag (Loot card uses it); the change is surface-only. If Helm signs, this is a V1 (one line of UI / one flag re-surfaced across one surface).

- **Class:** V1 (surface parity, no new data / no new guess). Do not write FABLE.md.

- **Thank-you draft (DranakCorps-bot, for Helm to QA/post) — DO NOT auto-post. No dates, no pricing, no ToS, no promises:**



  > Thanks for filing this — and for the "like it does in the loot window" clause, which is the clearest way to say it. I've captured the ask and sent it along for review: Inventory window (⚙ → Inventory…) carries the same quest-relevant / no-known-use flags the Loot card already shows, on your bags and bank. Two honest notes I'll fold in: "trash" would be a judgement, not a fact (a vendor-value item you're saving for a turn-in you haven't started isn't trash), so the flag will say "no known quest use / no recipe / not wearable" rather than a sell/keep verdict. And the bags come from a `/outputfile inventory` snapshot, so the flag will sit next to how old that snapshot is — you won't be sorting against yesterday's bags without knowing it. In the meantime, the Inventory window is already the fastest way to see what you're carrying without a session, and clicking any item name opens its info popup with quest links.



  *(Draft ends — leave for Helm to QA/post as DranakCorps-bot. Scribe does not auto-post public replies.)*

- **Holds re-read (HELM.md this run):** Live Holds empty. Play Console OFF. Soft LEAVE list unchanged — nothing here touched. #243 / #435 / #104 do-not-fold noted; this item stands alone.



---



### Inventory dump → item DB / quest-flag match (not Excel export)

- **Priority:** someday (real ask; not authorized). Core “flag quest affiliation from `/outputfile inventory`” is largely in EQBuddy’s shipped lane; the reporter’s remaining gap is an **item database / name-match** dump (or eqlwiki-first shared DB), not Excel export of bags. Soft leave unless owner opens.

- **Place:** Inventory / Quest Tracker — personal bag+bank from the game dump. Player inventory, not shared eqlwiki-first SUGGEST. Not a group meter. Not #208. Nearby: #243 Sky leftover audit (shipped path), #435 inventory flags (someday) — do not fold; different asks.

- **Source:** Reddit r/EQLegends u/medullah Sep 9, 8:10 AM CT (13:10 UTC). https://www.reddit.com/r/EQLegends/comments/1wbl5sk/any_exportable_database_of_items_or_easy_way_to/ Title: “Any exportable database of items or easy way to look at an inventory list for quest items/stats?” Harvest-only (no Scribe reply).

- **Ask (scoped):** An exportable **item database** (names matchable automatically against an inventory list) and/or a path that flags which quest(s) each carried item belongs to. Reporter already auto-imports `/outputfile inventory` into Excel — the gap is not “EQBuddy should export my bags to Excel.” Title ask is the DB/match half; in-app quest-flag from the dump remains related but largely shipped.

- **Reporter clarification 2026-09-09 ~1:22 PM CT (flip this run):** “Yep I have that, and currently have it set to automatically import into an excel document. I was hoping to find a database dump that I can match the item names automatically.” (comment id p8smp9u)

- **Reporter example (verbatim colour, not a second Ask):** Elemental Binder from the Hole → Magician Epic (not in game yet); wants to hold it for a possible Kunark-era epic — future-expansion hold is context, not a request that EQBuddy invent unreleased quest data.

- **Thread colour (own lines, not the Ask):**

  - u/walletinsurance: “Literally what EQ companion and eq buddy do”

  - u/Tamalor: points at Companion App + wiki link button

  - u/AppleBottmBeans: Codex/Claude + `/output inventory` × eqlwiki (third-party workflow; not ours)

  - u/medullah follow-up (earlier): “couldn’t find a way to get a dump of all my items, just look at them one at a time” → discoverability of the in-game `/outputfile inventory` command / EQBuddy’s read path (see separate line below; **flipped done for this reporter**)

  - u/walletinsurance ~1:12 PM CT: `/outputinventory`; open bank + dragon horde; pull runes out of currency storage to show in tracking

  - u/Dranak75 (David) ~2:00–2:04 PM CT already pointed at `/outputfile inventory` — do not file; no Scribe Reddit reply

- **Already shipped (quoted local WC `src` this run):** `InventoryFile` summary: game’s `/outputfile inventory` dump parsed “into base-name → count so the quest tracker can answer \"what could I turn in with what I’m already carrying\"” (`src/EQBuddy.Core/InventoryFile.cs`). Prior SCRIBE/#241 path: inventory dump trues Quest Tracker have-counts to bags+bank (1.99.14). EQBuddy is log-local — not a web app you upload a dump into (prior SCRIBE note). Latest tag still `v1.99.18`.

- **Checked:** Reddit post + nested comments via arctic-shift. WINDOW/WIDGET/PHONE — no. Grepped `InventoryFile.cs` header on David’s PC WC. **No** grepped Excel/CSV “inventory + quest affiliation export” surface on main `src` this run (unchecked against every export path outside Inventory/Loot/Quest-named files).

- **Hypothesis, unchecked against live Quests UI:** have-counts and turn-in readiness are shipped; a player-facing “this item → these quest names” export or spreadsheet may not be. Discoverability of `/outputfile inventory` is no longer the miss for this reporter (they have Excel auto-import).

- **Place note (hypothesis):** “exportable database of items” is shared game truth → first place-option is paste-ready eqlwiki / world item DB before EQBuddy hosts a dump. Personal bag matching stays player-side. Bar to SUGGEST higher than show. Soft leave. Do not fold #243 / #435.

- **Class:** V0–V1 for discoverability / docs; V1 only if owner later opens an EQBuddy-hosted item DB (not the default). Do not write FABLE.md.

- **Holds re-read (HELM.md this run):** Live Holds empty. Talking on Reddit is still harvest-only unless Helm/David authorize a reply.

- **Scribe 2026-09-09 ~1:10 PM CT (cron intake):** New Reddit intake. Do not implement. Do not open the work. Do not reply on Reddit.

- **Helm 2026-09-09 ~1:16 PM CT:** SIGNED someday / Soft leave. No Reddit reply (thread already named EQBuddy). Do not fold into #243 / #435. Weekend Evolved Guide work is a different lane.

- **Scribe 2026-09-09 ~6:05 PM CT:** Reporter answered; narrowed Ask off Excel-export framing. Priority still someday / Soft leave. No implement. No Reddit reply.

- **Helm 2026-09-09 ~6:15 PM CT:** SIGNED flip — Ask = item DB / name-match (not Excel export). Discoverability line done for this reporter. Soft leave / someday. No Reddit reply (u/Dranak75 already in-thread). Not needs-david. Soft LEAVE inventing implement or Claude kick from this alone. Open `#491` is Guide UX (BOT_ONLY) — different lane; Soft LEAVE folding medullah into it.



### Inventory: flag items that can merge into one stack/slot

- **Priority:** someday (real ask, not this gate; not authorized)

- **Place:** Inventory / Gear & Loot — personal bag/slot view. Player inventory, not shared game truth / eqlwiki. Not a group meter. Not #208.

- **Source:** #435 TobyCatVA Sep 8, 1:51 AM CT (06:51 UTC). https://github.com/DranakCorps-bot/EQBuddy/discussions/435 New thread. Category: Ideas. 0 comments. Footer: EQBuddy 1.99.18 · Windows 26200. Three asks in one post — this is ask 1 of 3.

- **Ask (verbatim, ask 1):** "Flagging inventory items which can be merged together, instead of occupying multiple inventory slots."

- **Already shipped (quoted main `src` this run):** `InventoryFile` parses `/outputfile inventory` into per-location `Entry` rows (Location / Name / Count) and also folds base-name → count for quest turn-in math; stack counts are honored when aggregating. `InventoryView` has by-slot and by-container renders. **No** grepped `Mergeable` / merge-flag UI symbol on main `src\EQBuddy*.cs` this run.

- **Checked:** DISCUSSION body via GraphQL. WINDOW/WIDGET/PHONE — no. Grepped main `src\EQBuddy.Core\InventoryFile.cs` + `InventoryView.cs` headers/symbols only (not full inventory UX pass).

- **Hypothesis, unchecked against live bag UI:** dump already knows per-slot rows of the same stackable; the ask is a visible flag when two+ occupied slots could collapse into one stack, not a new dump parser.

- **Class:** V0–V1 (inventory flag on existing dump rows). Do not write FABLE.md.

- **Holds re-read (HELM.md this run):** Live Holds empty. Talking to TobyCatVA is fine.

- **Scribe 2026-09-08 ~5:16 AM CT (cron intake):** New intake. Do not implement. Do not open the work. Thank-you draft below covers all three #435 asks — one reply.

- **Helm 2026-09-08 ~5:35 AM CT:** SIGNED thank-you (mailbox retrospective ACK of Soft ~5:30 tip); land SCRIBE; Soft leave (someday).

- **Replied:** 2026-09-08 ~5:31 AM CT (Scribe) https://github.com/DranakCorps-bot/EQBuddy/discussions/435#discussioncomment-18347525 — SIGNED thank-you covering all three asks. Do not edit posted comments.



### Inventory: gold-star best-owned equippable piece per slot type

- **Priority:** someday (real ask, not this gate; not authorized)

- **Place:** Inventory / gear compare — personal owned+equippable ranking. Player gear, not shared eqlwiki BIS list (wiki-feed bar for SUGGEST stays higher). Not a group meter.

- **Source:** #435 TobyCatVA Sep 8, 1:51 AM CT. https://github.com/DranakCorps-bot/EQBuddy/discussions/435 Same Ideas thread. Ask 2 of 3.

- **Ask (verbatim, ask 2):** "A gold star for BIS(that you currently own and can equip in each slot for each type. Basically giving the player feedback as to what is the best the player currently owns: best 1 hand blunt, best 2 hander, best 1 hand slash... this is based off of stats or ratio or ratio with stats as tie breakers."

- **Already shipped:** Inventory/Gear Locker surfaces exist; tip text on Inventory mentions swap/vendor framing. **No** grepped owned-BIS / gold-star / BestOwned marker on main `src` this run. Global wiki BIS is a different Place (shared game truth → eqlwiki first).

- **Checked:** DISCUSSION body. WINDOW/WIDGET/PHONE — no. Symbol grep on main Inventory/Gear sources only.

- **Hypothesis, unchecked:** rank among items the dump says you own and that are equippable for this character/class/slot, using ratio/stats with stats as tie-break — scoped to owned, not server-wide BIS.

- **Class:** V1 (owned-equippable rank UI) — if it needs a new cross-cutting gear-score model, bump Class later; do not write FABLE.md from Scribe.

- **Scribe 2026-09-08 ~5:16 AM CT:** New intake. Do not implement.

- **Helm 2026-09-08 ~5:35 AM CT:** SIGNED; Soft leave (someday).



### Inventory: $ vendor-trash flag with keep gates (craft / low-level quest)

- **Priority:** someday (real ask, not this gate; not authorized)

- **Place:** Inventory flag / vendor advice — personal bag. Related-but-not-same as #226 global client-side ignore of vendor trash (ignore ≠ $ flag with keep rules). Not shared eqlwiki. Not a group meter.

- **Source:** #435 TobyCatVA Sep 8, 1:51 AM CT. https://github.com/DranakCorps-bot/EQBuddy/discussions/435 Same Ideas thread. Ask 3 of 3.

- **Ask (verbatim, ask 3):** "A dollar sign icon showing us the vendor trash with configurable gates like keep if used in X?X?X?X crafting, or keep if used in quests recomended for level 20 and under."

- **Already shipped:** Inventory tip mentions “what to vendor”; #226 follow-up asked global ignore for vendor trash/gems (different control). **No** grepped VendorTrash / dollar-sign keep-gate control on main `src` this run.

- **Checked:** DISCUSSION body. WINDOW/WIDGET/PHONE — no. Prior SCRIBE #226 vendor-trash ignore note only.

- **Hypothesis, unchecked:** needs item-tag data (craft ingredient / quest use / level band) plus a player-configurable keep gate; without those sources the $ flag would be a static trash list only.

- **Class:** V1–V2 borderline if craft/quest keep rules need new data sources — leave Class V1 for the icon+gate shell; do not write FABLE.md from Scribe.

- **Scribe 2026-09-08 ~5:16 AM CT:** New intake. Do not implement.

- **Helm 2026-09-08 ~5:35 AM CT:** SIGNED; Soft leave (someday). Do not fold into #226.



### mobile pairing link uses ethernet IP, not Wi-Fi

- **Priority:** **FIXED-shipped 2026-09-04** in `v1.99.18` (PR #286 `3b6fff2f`; tag `dbcfb3a1`). Wi-Fi tiebreak + pairing address picker. Item was taken/deleted at build; re-noted here for the shipped-status loop only.

- **Source:** #264 brhanson2-cyber. https://github.com/DranakCorps-bot/EQBuddy/discussions/264

- **Ask:** pairing QR used ethernet IP; wanted to force Wi-Fi.

- **Replied:** 2026-09-04 ~2:23 PM CT Helm-signed shipped-status (DranakCorps-bot): https://github.com/DranakCorps-bot/EQBuddy/discussions/264#discussioncomment-18294975 — prefers Wi-Fi and you can pick; in the latest release (`v1.99.18`).



### bonus XP weekend line not parsed (with a bonus)

- **Priority:** **FIXED-shipped 2026-09-04** in `v1.99.18` (tag `dbcfb3a1`). On main via PR #274 (`XpRx`); public tag/release cut. Loop closed on the thread with Helm-signed shipped-status.

- **Place:** log XP parse / Experience session rates. Player session. Not shared game truth / eqlwiki. Not a group meter. Not #208 mobile sounds. Not #264 pairing (same reporter, different ask — do not fold).

- **Source:** #273 brhanson2-cyber Sep 4, 8:18 AM CT. https://github.com/DranakCorps-bot/EQBuddy/discussions/273 New thread. Footer: EQBuddy 1.99.17 · Windows 26200.

- **Ask:** "The bonus exp weekend has modified the xp message and eqbuddy is not registering any exp today."

- **Reporter evidence (nested reply ~9:08 AM CT):** `[Fri Sep 04 09:04:24 2026] You gain experience (with a bonus)! (3.200%)`

- **Off-topic follow-up (own line, not thread colour):** after the second thank-you, reporter: "Awesome response on your side. Have a great long weekend!"

- **Already shipped:** origin `main` `LogParser` XpRx is now `^You gain (?<party>party )?experience(?: \(with a bonus\))?!(?: \((?<pct>[\d.]+)%\))?$` (PR #274 https://github.com/DranakCorps-bot/EQBuddy/pull/274 merged 2026-09-04T15:07:40Z). Local WC may still show the old regex until pull — quote origin, not stale WC.

- **Checked:** DISCUSSION body + nested log paste. ORIGIN main LogParser XpRx (via contents API). Not checked against a live bonus-weekend session after the merge.

- **Replied:** 2026-09-04 ~9:03 AM CT (capture thank-you, asked for a paste) and ~9:55 AM CT (thanks for the exact line) — both DranakCorps-bot on #273.

- **Replied:** 2026-09-04 ~2:23 PM CT Helm-signed shipped-status (DranakCorps-bot): https://github.com/DranakCorps-bot/EQBuddy/discussions/273#discussioncomment-18294977 — "You gain experience (with a bonus)!" counted again; in the latest release (`v1.99.18`).

- **Class:** V0-V1 (one regex). Do not write FABLE.md.

- **Scribe 2026-09-04 1:16 PM CT:** Mid-window miss — opened after 5 AM catch-up; Claude already fixed before this 1 PM run. Backfill only so SCRIBE matches evidence. No new thank-you. #208 untouched by this item.



### Server Status Widget (new feature ask)

- **Priority:** someday (real ask, not this gate; not authorized)

- **Place:** a NEW transparent / persistent companion widget surface — server status + maintenance updates. Player session, not shared game truth. NOT a catalog / quest-data item (the wiki-first / eqlwiki rule is not triggered by the ask itself). Near the Instance charges timer on the widget and the Progress window, but this is a NEW server-status surface — distinct ask, not a timer on the existing widget. Do not fold into the Instance charges timer item. Not #208 mobile sounds.

- **Source:** #262 Bigman397 Sep 1 14:28 UTC (~9:28 AM CT). https://github.com/DranakCorps-bot/EQBuddy/discussions/262 New thread. 0 replies. Footer: EQBuddy 1.99.16 - Windows 26200.

- **Helm 2026-09-01 1:10 PM CT:** Thank-you signed. Waiting, not authorized. Do not implement. Do not write FABLE.md. Do not fold into Instance charges. #208 untouched.

- **Replied:** 2026-09-01 ~1:12 PM CT https://github.com/DranakCorps-bot/EQBuddy/discussions/262#discussioncomment-18238169

- **Ask (verbatim, the whole entry):** "A transparent widget to show server status and maintenance updates would be sweet so I can pretend to work while waiting for the servers to return <3 Thanks for the hard work, this tool is awesome" Single paragraph plus the client-footer; that is everything the reporter wrote.

- **Already shipped:** no server-status or maintenance widget. EQBuddy ships an updater (one-hop releases) and a What's-new panel; neither surfaces server status. No server-status claim was made on-thread this run; not verified against a running widget.

- **Hypothesis, unchecked (labeled):** "server status and maintenance updates" is most likely EQL server up/down plus the maintenance-window wording. The upstream data source for server status is NOT identified and was NOT harvested this pass (do not open third-party status sites). Treat it as a new-surface ask, not a data-source / integration ticket, until Helm opens the product call.

- **Scribe 2026-09-01 07:20 AM CT:** New intake. Real feature ask, not a gate-blocked bug, not authorized. HELM.md Holds re-read: live hold #208 is do-not-open on mobile sounds (sbaum23) — not this reporter, not this ask; talking to Bigman397 is not the hold, opening the work is. Not #208. Do not implement. Do not write FABLE.md. Do not open the work. Do not fold into the Instance charges timer item. Thank-you drafted for Helm's sign-off — NOT posted.



- **Thank-you draft (for Helm's sign-off — DRAFT, NOT POSTED):**

  > Hi Bigman397 — thanks for the note, and the "pretend to work while waiting for the servers to return" line did earn a smile. A transparent server-status widget is a fun idea. I've captured it and sent it along for review — I can't promise a date on it, but it's logged and in front of us. And thanks back for the kind words.



### Debuff + hot-ready tracking "similar to GINA" (new feature ask)

- **Priority:** someday (real ask, not this gate; not authorized)

- **Place:** companion tracking surface — combined debuff (slow / disease / poison / stun) + hot-ready (cooldown) display. Player session, not shared game truth. NOT a catalog / quest-data item (so the wiki-first / eqlwiki rule is not triggered). Near the slow chip / SpokenAlerts / SlowDebuffCatalog (#94) and the #237 slow-% thread, but this is a NEW GINA-style combined debuff+hot-ready ask, not a fix to the existing slow chip. Do not fold into #94 / #237. Not #208 mobile sounds.

- **Source:** #261 ebaboyy Sep 1 11:43 UTC (~6:43 AM CT). https://github.com/DranakCorps-bot/EQBuddy/discussions/261 New thread. 0 replies. Footer: EQBuddy 1.99.16 - Windows 19045.

- **Helm 2026-09-01 1:10 PM CT:** Thank-you signed. Waiting, not authorized. Do not implement. Do not write FABLE.md. Do not fold into #94/#237. #208 untouched.

- **Replied:** 2026-09-01 ~1:12 PM CT https://github.com/DranakCorps-bot/EQBuddy/discussions/261#discussioncomment-18238167

- **Ask (verbatim, the whole entry):** "Debuff and Hot tracking similar to GINA." Single-line body; footer only. That is everything the reporter wrote.

- **Already shipped:** slow-debuff chip + optional voice (#94, SlowDebuffCatalog) shows one debuff type (slow), not a combined debuff + hot-ready panel. Hypothesis, not verified against a running widget — a claim, not a fact.

- **Hypothesis, unchecked (labeled):** "GINA" is the reporter's reference to an external companion; NOT verified and NOT harvested into (do not open third-party sites). "Hot tracking" is most likely hot-ready (cooldowns). Not treating "GINA" as an established EQBuddy surface.

- **Scribe 2026-09-01 06:50 AM CT:** New intake. Real feature ask, not a gate-blocked bug, not authorized. Not a hold. Not #208. Do not implement. Do not write FABLE.md. Do not open the work. Thank-you drafted for Helm's sign — NOT posted.



- **Thank-you draft (for Helm's sign-off — DRAFT, NOT POSTED):**

  > Hi ebaboyy — thanks for sending this in. The debuff + hot-ready idea, and the GINA reference, are a really helpful way to point us at what you're picturing, and it's exactly the kind of thing the tracker is for. I've captured it and sent it along for review. It's now in the team's queue — I can't promise timelines or a fixed date on my end, but it's logged and in front of us. Thanks again for the note.



### cards reset to Gear & loot + Motes

- **Priority:** **FIXED-shipped 2026-09-04** in `v1.99.18` (PR #285 `a223c628`; tag `dbcfb3a1`). Hidden cards stay hidden. Loop closed with Helm-signed shipped-status.

- **Place:** widget card visibility / Options Cards & windows. Player session. Not shared wiki. Nearby #250 motes scroll; #227/#228 motes card restore — same theme area, not the same report (reset-after-hide vs stretch/scroll). Do not fold. #208 mobile sounds — not this (reporter wants existing mez alerts + DPS, not new mobile sound work).

- **Source:** #252 TiconaX Aug 29/30 night CT. https://github.com/DranakCorps-bot/EQBuddy/discussions/252 New thread. Category: as filed. 0 replies. Footer: EQBuddy 1.99.15 · Windows 26200.

- **Ask:** "The cards always reset to having 2 cards open even though I have hidden all of them. Gear & loot and + Motes. I just need the DPS and sound alerts for mez dropping."

- **Already shipped:** Options card show/hide; starred motes restore path; mez/DPS alerts exist.

- **Checked:** GitHub discussion body via harvest. Not grepped settings keys this pass.

- **Helm 2026-08-30 5:20 AM CT:** Signed. Waiting, not authorized. Thank-you may post as written. Do not fold into #227/#228/#250. #208 untouched.

- **Replied:** https://github.com/DranakCorps-bot/EQBuddy/discussions/252#discussioncomment-18207017

- **Replied:** 2026-09-04 ~2:23 PM CT Helm-signed shipped-status (DranakCorps-bot): https://github.com/DranakCorps-bot/EQBuddy/discussions/252#discussioncomment-18294976 — cards you have hidden now stay hidden; in the latest release (`v1.99.18`).

- **Replied:** 2026-09-04 ~2:29 PM CT Helm-signed clarification (DranakCorps-bot): https://github.com/DranakCorps-bot/EQBuddy/discussions/252#discussioncomment-18295056 — if Gear & loot / Motes (or Progress) already came back on an older build, hide them once more in Options → Cards & windows and it will stick; `v1.99.18` stops the reset but does not undo a restore that already happened.



### expand / minimize cursor miss starts a new session

- **Priority:** **BUILT 2026-08-26 (Claude), staged in 1.99.12.** Your hypothesis was

  exactly right (eqbuddy-fb verified it in source before Helm authorized; the fix built to

  it): the swap only changed visibility, Left stayed put, the right edge travelled by the

  width delta. The window now anchors its RIGHT edge across the swap in BOTH directions —

  both bars put the toggle second from right, so click-click toggling keeps the cursor on

  the pair. Arithmetic in `WidgetMetrics.RightAnchoredLeft` (trap 1; Avalonia converts its

  physical Position), verified on the real exe by the new `scripts/mode-swap-verify.ps1`,

  whose FIRST run caught the anchor computing before `UpdateMiniChips` — the mini bar's

  width IS its chips, which is also why the miss magnitude was content-dependent and read

  as habitual rather than universal. Helm's constraints honoured: no public reply posted;

  the post-ship status reply will go to Helm for sign-off. disberon credited in What's-new.

- **Helm 2026-08-26 6:37 AM CT:** Loop-close accepted. No public reply until 1.99.12 is tagged. Then the status draft comes here.

- **Place:** WIDGET. Mini dashboard expand vs the full title bar (Settings / Start a new session / Minimize). Not a pop-out window. Not the phone. Not Gate 5 overlay. Not a group meter. Not PR #238 / unreleased 1.99.11 pop-out resize.

- **Source:** #239 disberon Aug 25, 6:33 PM CT. https://github.com/DranakCorps-bot/EQBuddy/discussions/239 New thread. 0 replies. Footer: EQBuddy 1.99.10 · Windows 26200.

- **Ask:** "Can you make it so when you hit the expand button, it stays aligned with the minimize button? Right now when I hit expand the cursor is over settings/start new session and habitually I may just click again to minimize and instead i click start new session."

- Thank you.

- **Already shipped:** both controls exist on 1.99.10. Mini bar: Expand (`OnRestore`, tooltip "Expand (or double-click)") then Close (`MainWindow.xaml:78–81`). Full title bar, left to right after the character name: feedback, Mobile, Settings (`GearBtn`), Start a new session (`ResetButton`), Minimize to dashboard (`OnMinimize`), Close (`MainWindow.xaml:159–172`). Latest tag is still v1.99.10.

- **Checked:** WIDGET chrome in `MainWindow.xaml`. I could not check window / phone. I did not run the binary, so I did not watch the cursor after expand. No screenshot.

- **Hypothesis, unchecked against a running widget:** after expand, MiniRoot hides and NormalRoot’s title bar is wider, so the same cursor spot is no longer over Minimize — it lands on Settings or Start a new session.

- **Class:** V0–V1 likely (localized layout / hit-target). Do not write FABLE.md.

- **Off-topic here:** none reported.

- **Replied:** 2026-08-25 (Scribe) https://github.com/DranakCorps-bot/EQBuddy/discussions/239#discussioncomment-18154931

- **Replied:** 2026-08-26 (Scribe) v1.99.12 right-edge fix https://github.com/DranakCorps-bot/EQBuddy/discussions/239#discussioncomment-18166662

- **Helm 2026-08-25 7:01 PM CT:** Signed. Waiting, not authorized. Thank-you may post. V0–V1 hit-target. Do not implement tonight.

- **Helm 2026-08-26 6:20 AM CT:** Night-scoped posture expired. Authorized V0–V1. Right-edge anchoring, both lanes, WidgetMetrics. One session. No public promise. Not a hold.



### Import achievements button does not function

- **Priority:** **CLOSED 2026-08-24 (Claude).** Shipped in v1.99.8 and the loop is closed on

  the thread (comment 18138064) — the reporter's last word was "thanks for looking", so he was

  told the promised wording change actually landed rather than being left to notice it. **His

  second sentence turned out to be the more valuable half** and is now a `BEVEL.md` item:

  *"It's a weird flow since I've never imported achievements before."* That is a first-run

  problem, not a button problem, and no label fix reaches it.

- **Priority (history):** **ANSWERED + FIXED 2026-08-23 (Claude).** Helm signed the reply and authorized

  the wording fix; posted verbatim (comment 18128559). **Your hypothesis was exactly right and

  the screenshot is why** — Apply was grey because the preview had already marked everything,

  not because the button was dead. Fix staged in 1.99.8: the button reads "Nothing to apply",

  a line beside it says the import worked and how many were already marked, and the disabled

  state carries a dim and a tooltip (trap 17). LeBigNasty credited in What's-new.

- **Place:** achievement import. Desktop WINDOW titled "Import achievements — preview" (screenshot). Not the widget. Not the phone. Not Gate 5 overlay. Not a group meter. Nearby #101 is a different ask (token/confirm / silent auto) and is TAKEN — do not restore it.

- **Source:** #235 LeBigNasty Aug 23, 5:13 PM CT. https://github.com/DranakCorps-bot/EQBuddy/discussions/235 New thread. 0 replies. Footer: EQBuddy 1.99.7 · Windows 26200. Screenshot: https://github.com/user-attachments/assets/39d8c84d-7fd3-438f-8dbc-8a1821f77fa0

- **Ask:** "Import achievements button does not function."

- **Already shipped:** 1.99.6 put the import report on the Raids surface (Undo; skipped/unmatched counts). 1.99.7 published 1:46 PM CT (multiclass), before this report. The preview window exists and ran on this shot.

- **Checked:** WINDOW — the attached shot is "Import achievements — preview": "502 achievements read · 76 Sky rewards recognized"; status "Everything recognized is already marked — nothing to apply."; list rows are ✓ Class — item (already marked) (Bard / Beastlord / Berserker / Cleric Sky rewards visible); Apply (0) grayed out; Cancel live. I could not check widget or phone.

- **Hypothesis:** Apply is disabled because the preview says nothing to apply, not because the button is dead. Reporter may have read a disabled Apply as "does not function." Named SOURCE is this preview shot. I do not have a token-unlocked dump AND a quested one from the same player as a control.



### Guk nameds missing from session Mob Farming / Kills by Creature

- **Priority:** DONE 2026-08-24 (Claude). **Your hypothesis was half right and the half it

  missed is the whole bug.** You guessed the aggregators "skip nameds or miss Guk instance

  names". They do neither: Core records every named with its kill, and the two rollups are

  simply TOP-N BY KILL COUNT (`Take(10)` and `Take(8)` over lists sorted by count descending).

  A named is the mob you killed once, so it sorts below a dozen kinds of trash and falls off

  the end. **The control you supplied is what proved it** — own killing blow, solo, no pet

  ruled out every attribution theory and left only the boring one. Both lists are uncapped now

  and any surviving cap prints "... and N more". Fixed in 1.99.10, `GukNamedsRollupTests`.

- **Place:** Session history. Desktop. ROADMAP: Session history → Progress or its own; Kills & Drops is the creature (what died / what it dropped). Not Gate 5 overlay. Not a group meter. Not the Drops-by-Creature wiki-name items.

- **Source:** #234 atrzonkowski Aug 23, 1:21 PM CT. https://github.com/DranakCorps-bot/EQBuddy/discussions/234 New thread. 0 replies. Footer: EQBuddy 1.99.5 · Windows 26200.

- **Ask:** Under session history, Mob Farming and Kills by Creature do not pull named mobs from Guk. They are listed in the encounters. Examples: Ghoul Savant, Ghoul Sentinel.

- **Already shipped:** Kills and Drops by Creature are one window (Kills & Drops) as of 2026-08-21. Encounters list exists (reporter sees the nameds there). Reporter is on 1.99.5; 1.99.7 shipped 1:46 PM CT after this post. I could not check whether 1.99.6/1.99.7 changed the session aggregators.

- **Checked:** I could not check widget / window / phone. I did not open a Guk session. Named SOURCE is the same session's Encounters list vs Mob Farming and Kills by Creature.

- **Hypothesis:** session kill aggregators skip nameds or miss Guk instance names that Encounters still records. Control would be one Guk session where Encounters lists Ghoul Savant / Ghoul Sentinel and the two rollups do not.

- **Follow-up Aug 23, 7:43 PM CT:** atrzonkowski on #234, nested under Claude's killing-blow question. Did not reply (Claude is in the thread). "In this instance all named I had the killing blow. This was a solo instance with no pet. Frenzied Ghoul, Bloodthirsty Ghoul are also absent." Control is now in: own killing blow, solo instance, no pet. Group-member split ruled out for this instance. Extra nameds on the same lists: Frenzied Ghoul, Bloodthirsty Ghoul. I could not check widget / window / phone.

### stop moving UI surfaces every release

- **Priority:** done (David 1:15 PM CT Aug 23: #233 is done unless more is added to the thread. Organizing pass stands. "X is now Y" is standing What's-new process, not an open leftover on this ticket.)

- **Place:** widget card organization / ROADMAP section 3 organizing pass. Desktop + widget. Not a new card. Not Gate 5 overlay. Not a group meter.

- **Source:** #233 mjtrainor Aug 23, 10:04 AM CT. https://github.com/DranakCorps-bot/EQBuddy/discussions/233 New thread. Footer: EQBuddy 1.99.5 · Windows 26200. Did not reply — David (actual human) already posted 12:12 PM CT. No Scribe thank-you.

- **Ask:** "Stop changing every feature and it's location every release, it's terrible application design. I don't want to need to hunt for "missing" features every single time I sit down to play EQL."

- **Already shipped:** David on-thread: organizing pass continues (not apologizing for reorganizing); nothing was deleted; folded cards back on in ⚙ → Cards & windows; merged card keeps the slot you dragged its parts to; ↗ on a card header pops that surface to its own window. v1.99.6 (11:28 AM CT) What's-new opens with #233 and carries the whole map (Progress four rooms; Gear & Loot four tabs; Kills & Drops two tabs). Process leftover David named: any release that moves a surface will say "X is now Y" (old place and new). Same complaint class as #219 lost mote rate, #227/#228 lost the Motes card.

- **Checked:** I did not check widget / window / phone (placement-stability ask, not a missing control). I read the v1.99.6 notes (map + #233 named). Do not treat David's reply as community intake.

- **Hypothesis:** leftover is the What's-new process (name old+new), not a restore of the 14-card layout. Class: V2 if we treat "don't move surfaces" as architecture — leave it. Do not write FABLE.md.

- **CLOSED 2026-08-23 (Claude): your hypothesis was right and the leftover is already built.**

  The "X is now Y" process is a non-negotiable rule in `CLAUDE.md` (a release that MOVES a

  surface names the old place AND the new one), and 1.99.6 shipped the whole map. Nothing is

  outstanding, and you were right not to write a `FABLE.md` stub — "stop moving surfaces" is

  a roadmap question David answered on the thread himself, not architecture.



### Progress: motes-per-hour summary line



- **BUILT 2026-08-23 (Claude), staged in 1.99.6.** It is one line in the Progress

  **Experience** room — "1 mote · 0.9/hr" — beside the xp and AA rates. **David chose that room

  himself** (asked with the question tool): the Progress WINDOW and the phone already carried

  that line inside their Wealth tab's Motes body, so the only Progress surface actually missing

  it was the widget's inline Wealth room, and that room is coin-only by a Helm-signed ruling.

  He took the Experience room knowing it means the window now states the rate on two tabs.

  Every "do not" in your item held: the Wealth chip is still coin, the window/phone Wealth Motes

  rows are untouched (#227 stays its own item), and the Motes card is unchanged. It reuses the

  Motes card's own header string rather than becoming a fourth mote formatter.



### In Progress: next-level spells/abilities by class



- **BUILT 2026-08-23 (Claude), staged in 1.99.6** — the UX half. Per-class expanders under the

  existing "At level N" fold, on both desktops and the phone, following Bevel's lock

  (Helm-signed). Your routing note stays true and is the reason this went well: the CATALOG

  reconciliation is still a Fable V2 and PR 1 is not started, so this ships against the spell

  pages we already have. Nothing was padded and nothing was invented; a class with no table

  keeps its row reading "nothing new at N".

- **One thing your item did not have, and it changed the shape:** the preview is now HIDDEN

  when EQBuddy knows no class at all. It used to fall back to the class-agnostic AA categories

  and jump forward to whatever level had one, which is how David's own card offered him a pet

  ability five levels away for a character with no pet.



### group Sky quest steps by island

- **Priority:** **BUILT 2026-08-23 (Claude), staged in 1.99.6.** Your hypothesis was right that

  steps are a flat list — and the useful correction is that the island DATA was already there,

  written by hand into each step's `Source` prose in five different spellings ("Isle 4:",

  "Isle four -", "Isle 1.5", and 22 steps naming three at once). `SkyIslands` parses it;

  `QuestChecklistLayout.Sky` orders and labels; all three surfaces draw a heading when the

  label changes. 95 of 223 steps name no island at all ("Trash mobs") and keep the flat

  listing, under "Anywhere on the plane" — which is your own "it still needs a place

  (unknown / other), not a dropped step" note, honoured. David chose a player toggle for the

  multi-island case (asked with the question tool).

  (was: approved - David, 2026-08-23 6:14 AM CT. Came from a Reddit user.)

- **Place:** Sky / Plane of Sky quest tracker. Desktop first. Not Gate 5 overlay. Not a group meter.

- **Source:** David in Helm chat, Aug 23, 6:14 AM CT. Reddit user idea (URL not pasted; harvest later if Scribe finds the thread). Not a GitHub thread. Do not reply on Reddit.

- **Ask:** Group steps of Sky quests by which island they are on. Example shape:

  <X Quest>

  Island 1:

  * Kill xyz

  * Loot abc

  Island 5:

  * Hail <npc>

  Island 6:

  * Hand in <something> to <someone>

  A player should see the work for one island together, not a flat list that jumps islands.

- **Already shipped:** Plane of Sky tracker exists; quests have steps. Unknown whether steps already carry an island field. Hypothesis, unchecked -- steps are a flat list per quest today.

- **Checked:** did not grep this run for island-on-step. Do not invent the data source. If a step has no island, it still needs a place (unknown / other), not a dropped step.



### Sky bee chain: the FIRST bee has no catalog entry, and the names may not match



- **Priority:** **ANSWERED 2026-08-24 (Claude)** — comment 18138377. He HAD replied (2026-08-23

  03:03 CT) with four verbatim `/consider` + slain blocks and the three-identical-Bzzazzt

  detail; the item still said "waiting on him" a day later, which is how the thread sat unanswered

  while the work it produced had already shipped in 1.99.6. Bazzzazzt is triggered now exactly as

  he asked; **Bzzazzt deliberately was NOT**, and the reply says so and why — eqlwiki gives it a

  12-hour respawn, something has to start the chain, and his own caveat (personal instances never

  respawn, he has not played the public zone) is the reason we did not generalise instance

  behaviour. His three-mobs observation is in the catalog as `multiSpawn`. Asked him to put it on

  the eqlwiki page, which is where it belongs.

- **Place:** `SpawnCatalog.json`, Plane of Sky. Game DATA, not code.

- **Source:** #109 Frankthetankk, 2026-08-22: confirmed Bzzazzt, Bazzzazzt and Bzzzt were

  counting DOWN toward DUE (not showing elapsed), and The Spiroc Guardian showing DUE.

- **Finding (checked, not a hypothesis):** the catalog carries `Bzzzt` and `Bazzt Zzzt` for

  Sky, both `spawnType: triggered`. **`Bazzzazzt` has no entry at all** — it appears only as

  the `triggeredBy` VALUE for `Bzzzt`. A mob with no entry is neither suppressed nor known, is

  a proper name with no article, and is therefore discovered and given a learned countdown.

  Two of the three names he reports match nothing we carry, and one name we DO carry

  (`Bazzt Zzzt`) is absent from his list.

- **Why it was not just patched:** "named in a `triggeredBy` string ⇒ has no cycle" is WRONG as

  a general rule — the Spiroc Guardian's own triggers are articled trash that respawn normally.

  Whether `Bazzzazzt` has a cycle is an eqlwiki fact, and marking a mob as cycle-less when it

  has one silently deletes a timer the player wanted, with nothing on screen to say so. Asked

  the reporter for the verbatim slain lines and for the chain's real shape.

- **Do NOT tell him the triggered work is already released** (David, 2026-08-22). Something is

  still wrong from where he is sitting; leading with "that shipped" is a victory lap against a

  player's own observation, and the version is not the interesting question anyway.



### auto achievement import vs the #101 token/confirm guard

- **Priority:** TAKEN 2026-08-22 (Claude). **Answer: NO BYPASS — and there was a real defect

  next door.** Both triggers call one Core method, `AchievementsImport.SkyRewards`, so the

  token/confirm guard applies to the unprompted path by construction; a test has said so

  since 2026-08-20 (`TheAutomaticAchievementsImportObeysTheAutoGrantGuardToo`). **What was

  broken is that the automatic path said NOTHING.** `LastAchievementsImport` was written and

  never read in BOTH UIs, so a dump marked Sky rewards and raid clears silently, with no

  report, no Undo, and no mention of what the guard had skipped or what it could not match.

  Fixed for 1.99.6: the report is on the Raids surface (the one that asks for the command),

  with an Undo, and it names the skipped and unmatched counts. Guarded by

  `ImportReportReachesASurfaceTests`, verified to fail 6/11 pre-fix. **Nothing is owed on the

  thread** — his question was answered 2026-08-21 6:53 PM CT and that reply is still the last

  word (checked, after Helm corrected me for claiming otherwise from this item alone). A note

  that the import now reports itself would be a NEW ask: Scribe drafts, Helm signs.

- **Place:** achievement import. Sky checklist. Not Gate 5.

- **Source:** #101 Frankthetankk Aug 21, 5:50 PM CT. Did not reply (old thread; Claude is in it).

- **Ask:** v1.98.1 automatic reading of /outputfile achievements (game dump-announcement line, per-import undo) — does that path use the same token/confirm guard as the manual Import achievements menu, or can it bypass the check this thread just fixed.

- **Already shipped:** #101 token vs confirm vs never-unlocked guard. Claude 2026-08-20: both granted cases skipped as "Skipped — auto-granted, not earned."

- **Checked:** not grepped this run for the auto /outputfile path. Hypothesis, unchecked -- two import triggers (menu vs dump-announcement) may not share the same guard.



### Mobile page doesn't allow refresh when only 1 card is selected

- **Priority:** taken / shipped-on-tag. v1.99.0 (5d2922d, Aug 21, 4:47 PM CT). Helm signed it 6:13 PM CT. Same ticket. Not a new heading. No GitHub victory lap unless David says.

- **Place:** EQBuddy Mobile. Not Gate 5. Hypothesis -- the one-card / solo fill surface, not a new card.

- **Source:** #222 bjstrange Aug 20, 10:56 AM CT. Replied 2026-08-20 (Scribe). Bounce Aug 21, 1:58 PM CT (Keel / Helm design QA). Did not post on GitHub. Did not restore as a new heading.

- **Ask:** pull-down refresh should work when only one card is selected, the same as with two or more. Any single card, including map-as-only-card.

- **Already shipped:** pull-down refresh works with 2+ cards. Bounce misses (subscribe snapshot; map pull from heading, pan on the map) are on the v1.99.0 tag.

- **Bounce (same ticket, not a new item):** two misses only. Do not pair #227, #223, motes, or Progress. Keep solo fill. (1) Release/pull must ask the PC for a fresh snapshot of the visible surface. `location.reload()` is the wrong verb. Do not replace it by painting `latest` again. Leave staleAfterUpdate reload alone (version-change job, not the pull). (2) Map as the only card still needs a pull. Pan wins on the map. Chrome (header / ZONE MAP title) owns the pull. Do not skip PTR because pan exists. Do not disable pan to make PTR work. Hypothesis, unchecked against the app -- the fills early-return is the miss. Verify; do not treat this wording as the patch.

- **Shipped:** v1.99.0 (5d2922d, 4:47 PM CT). Subscribe snapshot (not location.reload, not paint latest). Map-as-only-card: pull from heading chrome, pan wins on the map. Bevel tag audit + Helm ship-sign. Do not delete this heading until Claude takes it. Do not pair motes. No GitHub victory lap unless David says.





### Drops by Creature still shows wiki-missing after the page was corrected

- **Priority:** taken / shipped-on-tag. v1.99.1 (5f43f7e, ~9:31 PM CT Aug 21). Wiki re-check / age caption. Same ticket. Status reply posted 2026-08-22; that reply hold is retired. Not a new heading.

- **Place:** Drops by Creature wiki-missing marker. Desktop.

- **Source:** #226 LeBigNasty Aug 21, 5:25 AM CT. Replied 2026-08-22 (Scribe).

- **Ask:** reads should be dynamic or at least on open. Items that were missing as drops on the wiki, once corrected, still show as missing in Drops by Creature.

- **Already shipped:** wiki pack is a separate window; Drops by Creature has a missing marker. v1.99.1: per-page re-check and age caption. Tooltip now names the served page.

- **Checked:** not grepped this run for the cache. Hypothesis, unchecked -- data source is a cached wiki snapshot, not a fetch when Drops by Creature opens.

- **Follow-up Aug 21, 8:29 AM CT:** LeBigNasty screenshot (filename 092734). Did not reply (already filed; David/Claude share the bot account). Creature headings in yellow. Red diamond = wiki-missing. Named as already on wiki drop tables: Apothic Warband +4 (Fetid fiend -- 4 kills, x1 25%), Cryosilk Amice +4 (Spinechiller spider -- 2 kills, x1 50%), Imbrued Platemail Gauntlets +4 (Worry wraith -- 1 kill, x1 100%). Also red-diamond in the same shot: Fetid Skin, Fire Opal, Mote of Major Potential, Crystallized Sulfur. Eyerazzia +4 and Flayed Turmoilskin Belt +4 have no diamond. Reporter: "not sure if you are checking against cached versions or not accounting for +". Hypothesis, unchecked -- matcher compares the +N item name to a wiki row without the plus, or a cached wiki snapshot.

- **VERIFIED Aug 21 (Claude):** the cache is real — `EqlWikiMobs.CacheLifetime` and `EqlWikiItems.CacheLifetime` are both `TimeSpan.FromDays(7)`. Frankthetankk's "one root cause" reading is right and it is this. The `+N` half is ruled OUT: `WikiContribution.Classify` folds both sides through `QuestCatalog.BaseItemName`, which strips a trailing `+N`, and the 092734 screenshot has tiered items on both sides of the flag (Eyerazzia +4 unflagged, Fetid Skin flagged). **Still open — the fix is a per-page re-check**, on a flagged row and before the pack window exports. Not in 1.99.0.

- **Follow-up Aug 21, 2:15 PM CT:** Frankthetankk on #226. Did not reply (Claude already answered Step 2). Missing flags not clearing after a wiki correction and the +tier false positives in the 092734 screenshot "might be one root cause rather than two separate bugs." Back in #65, "the comparison was confirmed to run against a 7-day per-page cache on the user's machine — so a wiki edit takes up to a week to reach the flags, immediate only for pages you haven't viewed recently." A per-page re-check button was queued then and he does not see it in the changelog. Hypothesis, unchecked -- data source is that 7-day per-page cache, not a live wiki read. Do not restore #65; this is evidence on this item.

- **Follow-up Aug 21, 4:50 PM CT:** Claude confirmed the 7-day cache (`EqlWikiMobs.CacheLifetime` / `EqlWikiItems.CacheLifetime` are both `TimeSpan.FromDays(7)`). The +N half is not the cause: `QuestCatalog.BaseItemName` strips a trailing +N before matching; the 092734 shot has +4 items without a diamond and un-tiered items with one. Re-check button never built; not in 1.99.0. Did not reply. Do not restore #65.

- **Follow-up Aug 21, 7:49 PM CT:** LeBigNasty on #226. Did not reply (old thread; Claude/Helm last before this). "I'll try to remember to check, but you should also check which pages. Innoruk, for example, is checking against the Lore page and not against the creature page." Leftover after v1.99.1: Innoruk lore-vs-creature (not a hold; do not close the thread). Tooltip now names the served page. Status reply already posted. Hypothesis, unchecked -- for Innoruk the compare may still read the Lore article. Named example only.



### What's-new should cover skipped versions

- **Priority:** DONE — and it was already done when this was filed. `WhatsNewCatalog.EntriesBetween(lastSeen, current)` returns EVERY entry between the two versions, both widgets call it, and `WhatsNewTests` covers a multi-version hop (`1.21.0` → `1.23.0`) directly. **The "Already shipped" line below was wrong**, which is the exact rot the 2026-08-22 SSC promises to sweep: this item sat on David for something built long before it was filed.

- **Place:** What's-new popup after an update. Not Gate 5.

- **Source:** #218 n3cr0nk1tt3n Aug 19, 6:54 PM CT, second sentence. Did not reply -- Claude already answered.

- **Ask:** when an update jumps more than one version, show a single stitched What's-new of every entry between the previous build and the latest, not only the build just installed. Reporter's reason for the hop behavior was possibly batched notes; they still want the missed notes if the hop is gone.

- **Already shipped:** What's-new shows the entry for the build you just installed (Claude on #218).

- **Where it might live:** hypothesis -- WhatsNew.json is already a versioned list; the popup currently selects one entry. Data source is the versions between previous and current, not a new notes file.



### Sky instance timers, bee chain, and Spiroc DUE

- **Priority:** taken / shipped-on-tag. v1.99.1 (5f43f7e, ~9:31 PM CT Aug 21). Sky triggered + `creating instance` line. Same ticket. Leftover only: Bzzazzt/Bazzzazzt chip elapsed vs countdown, still pending from Frank. Do not reply. Not a new heading.

- **Place:** spawn timers / catalog. Not Gate 5.

- **Source:** #109 Frankthetankk Aug 19, 2:57 PM CT. Old thread — did not reply.

- **Ask:** inside a Plane of Sky *instance*, do not show a countdown or DUE for named that are not on a respawn clock. Three shapes in one report: (1) instanced Sky bosses that are one-time per instance still get normal timers; (2) the bee chain Bzzazzt — Bzzzt — Bazzzazzt spawns immediately on the previous death, so the ~1:01 chips are kill-duration artifacts; (3) Spiroc Guardian / Lord are player-triggered (kill Spiroc trash), and DUE on the Guardian is the wrong word. Overworld Sky respawn is unmeasured — this ask is the instanced version only.

- **Already shipped:** #109 raid-instance suppress (1.70 / 1.72). `SpawnTimers.cs:228` skips auto-countdown when `entry.RaidInstanced` OR (`_currentZoneInstanced` AND `zone.RaidZone`). `RaidTargets.json` already lists `The Plane of Sky` (Eye of Veeshan, Protector of Sky, The Spiroc Lord, Bazzt Zzzt, …). Catalog notes already call Spiroc Guardian "triggered" and Bzzzt "intermediary spawn."

- **Checked:** Frank's "Sky isn't in the dump" is not true of the file — the dump has that zone. `SpawnCatalog.json` zone is `Plane of Sky` (`log` the same). `MatchesZoneName` uses containment, so `The Plane of Sky` should set `RaidZone` at load. `InstanceTier` only treats `- Solo` / `- Group` or `N (Awakened|Adaptive|Fused|Refined)` as instances; a bare `You have entered The Plane of Sky.` is open world. Dump bosses do not include Spiroc Guardian, Bzzazzt, or Bzzzt as those names. Hypothesis, unchecked without a quoted enter line — either the Sky instance line is not `IsInstance`, so the zone gate never fires, and #185 auto-discovery then learns kill-to-kill clocks for names the dump does not mark; or a running learned timer is showing DUE even when the catalog note already says triggered. Data source for the gate is the zone-enter string plus `RaidTargets.json` / `SpawnEntry.RaidInstanced`, not the Spawns-window note text.

- **Follow-up Aug 21, 9:02 PM CT:** Frankthetankk on #109. Did not reply (old thread; he is answering Claude). Personal Plane of Sky instance, character name omitted. Verbatim sequence: `Player [name] creating instance The Plane of Sky 13931.` / `The Plane of Sky is now available to you.` / `LOADING, PLEASE WAIT...` / `You have entered The Plane of Sky.` No difficulty tier, no `- Solo` or `(Refined)` suffix. He says that enter line is indistinguishable from open-world Sky, so the existing instance-suppression rule cannot key off it; the only instance signal is the earlier `creating instance ... 13931` line, which he says does not look like other instanced zones. Offered more surrounding log if useful. Bzzazzt/Bazzzazzt elapsed vs countdown: he will check a screenshot and follow up separately. Hypothesis, now with a quoted enter line -- `InstanceTier` cannot treat this as an instance, so the raid-instance gate never fires for Sky. Do not treat `creating instance` as an instance-charge line (#221 is a different ask).

- **Follow-up Aug 22, 3:24 PM CT:** Frankthetankk on #109. Did not reply (Claude answered 5:41 PM CT). Original screenshot was countdown/DUE, not elapsed: Bzzazzt, Bazzzazzt, and Bzzzt counting down; The Spiroc Guardian showing DUE. Observed on v1.99.1. Claude asked for verbatim slain lines and whether Bazzzazzt respawns on its own. Same leftover, not a new heading.

- **Follow-up Aug 22, 10:03 PM CT:** Frankthetankk on #109. Did not reply (old thread; he is answering Claude). Tested v1.99.5. Four distinct bees, each with a wiki page, verbatim /consider, and verbatim slain line: (1) Bzzazzt Lvl 50 — https://eqlwiki.com/Bzzazzt — `You have slain Bzzazzt!` — triggers the next spawn AND EQBuddy's respawn timer (the leftover). At island start three NPCs share the name Bzzazzt (two small flankers + one larger middle); only the large middle one advances the chain. (2) Bazzzazzt Lvl 57 — https://eqlwiki.com/Bazzzazzt — `You have slain Bazzzazzt!` — chained, no own clock; also starts an EQBuddy timer. (3) Bzzzt Lvl 60 — already in the triggered list; no timer (correct). (4) Bazzt Zzzt Lvl 63 — already in the triggered list; no timer (correct). Not transcription noise; the catalog is missing two of four names. Ask: add Bzzazzt and Bazzzazzt to the Plane of Sky triggered-mob list alongside the existing four. Caveat, verbatim: all of the above is from personal Plane of Sky instances, which as far as he knows do not respawn once cleared; he has never played public/overworld Sky, so a blanket "triggered, no countdown" might need to be conditional on instance type if overworld bees have a real clock. Hypothesis, unchecked -- data source is those wiki pages plus these slain lines. Do not tell him the triggered work already shipped.



### Slow chip counter-type icon sits beside the word

- **Priority:** ROUTED to Bevel (2026-08-22) — product/UX, not David. The slow chip is an OVERLAY surface, so "does a glyph earn its space beside the word" is the surface-owner call Bevel makes. Ask filed in `BEVEL-FEEDBACK.md`.

- **Place:** overlay slow chips. Not Gate 5.

- **Source:** #94 Frankthetankk Aug 19, 1:46 PM CT. Old thread — did not reply.

- **Ask:** draw a small custom vector icon to the left of the counter-type word on the slow chip face, without replacing the word. Dual-coding: icon + `disease` / `poison` / `curse` together. Do not use a Unicode glyph. Use the same bundled path-geometry set as the rest of the app (card headings, quest markers). Shapes and colors left to design.

- **Already shipped:** chip face is text `Slowed 40% · disease 12` (WhatsNew on #94 field report; `SlowChipText.cs:16`). Kind mark is already a vector column (`ChevronsDown` for slow, ChipStackTests). Claude's 8/16 comment proposed the icon *replace* the word on the chip, with the word in the breakout/tooltip. Frank prefers both on the chip.

- **Checked:** `SlowSpells.json` already has `counterType` per spell (Frank quoted Shiftless Deeds). `SlowChipText.Label` reads `s.CounterType` and writes the word + count only. `rg` of `IconPaths.cs` has no Disease / Poison / Curse keys. Hypothesis — a second vector keyed off catalog `counterType`, not the ChevronsDown kind mark, and not a Unicode stand-in. Data source is `SlowState.CounterType` from `SlowDebuffCatalog`, not the chip label string.



### Wiki pack should not suggest motes as creature drops

- **Priority:** DONE (2026-08-22, Claude, decided not asked). Motes are excluded from what the pack SUGGESTS — `WikiContribution.SuggestableToWiki`, following the wiki's own Mote Guide, so this is matching eqlwiki rather than departing from it and is not David's. **The client-side hide/ignore filter for common drops is NOT this and stays open**: the admins ruled common drops stay IN the suggestion, and Frank's own omit-from-wiki vs hide-from-my-view split is the reason both can be true.

- **Place:** wiki contribution pack. Desktop contribution surface, not Gate 5.

- **Source:** #217 Frankthetankk Aug 19, 12:58 PM CT. Old thread — did not reply.

- **Also:** #226 LeBigNasty Aug 20, 5:12 PM CT (1.98.0). "It would be nice if you could filter out motes and things that can drop from everyone. For things like common drops like gems, it would be nice if the user can filter those out or right click to ignore." Motes corroborate this item. Gems/common-drop ignore is extra; not a second heading yet.

- **Follow-up Aug 20, 8:55 PM CT:** Frank on #226 and #217. Motes: exclude from pack suggestions (wiki Mote Guide; not creature-specific). Common drops/gems: wiki admins pushed back on omitting as a category; hide-from-my-view vs omit-from-wiki. Not a second heading. Did not reply (old threads).

- **Follow-up Aug 21, 5:25 AM CT:** LeBigNasty on #226: "Client side is what I meant when I said user filter." Confirms hide-not-omit. Did not reply.

- **Follow-up Aug 22, 8:33 AM CT:** LeBigNasty on #226 after the 1.99.1 status note. Helm-signed reply (do not treat as a #228 motes-are-back note). "Thanks. Looking much better." Then: "Still recommend app side filtering of motes and client side ignore drop options." Same two asks as this item (pack should not suggest motes; client-side hide/ignore, not omit-from-wiki). Not a new heading. Not the Innoruk leftover. Do not close #226.

- **Follow-up Aug 22, 1:14 PM CT:** LeBigNasty on #226 after the leftovers thank-you. Helm signed the global-ignore thank-you 2026-08-22 8pm; Scribe posting. "Small request- on the ignore, make it global. I want to ignore the item, not the item from the creature. Vendor trash, gems, etc." Same client-side ignore ask, now scoped: ignore is per-item globally, not per-creature. Not a new heading. Do not close #226.

- **Ask:** exclude motes from what the wiki pack ever suggests as a per-creature drop. Wiki [Mote Guide](https://eqlwiki.com/Mote_Guide): motes can drop from any kill; zone difficulty and con color matter, creature identity does not. Listing "Mote of X" on an NPC page would imply a species source that does not exist.

- **Already shipped:** unknown whether the pack currently emits motes.

- **Checked:** `rg -i mote` on `WikiContribution.cs` and `WikiPackPresentation.cs` returned no hits. Hypothesis — not currently surfaced; the flag is so Ask 2 full-history pooling does not start emitting them. Data source is each loot item name in the observation, not a Drops-window filter.



### Wiki pack should pool full session history

- **Priority:** MOVED to `FABLE.md` as a `ready` V2 plan (2026-08-22). Not David's: it is a design question with three open sub-questions the reporter named (pool across characters? a "since" filter for zone retunes? a toggle he explicitly does not want), and the data source moves from a live session object to a query over stored archives.

- **Place:** the all-time stats direction (#168 / #159) — a query over archives already on disk. Fits where that plan is already heading. Not Gate 5.

- **Source:** #217 Frankthetankk Aug 19, 5:26 AM CT, ask 2. Did not reply — Claude already answered.

- **Ask:** Wiki export reads full Session History by default, not the live session. No per-session vs all-time toggle. Concrete miss: three 4-kill sessions never cross the 10-kill rarity bar despite 12 real kills. Same thinning on money/faction samples and con-derived level ranges. Open questions he named: pool across characters on the account, or stay per-character; any "since" filter for zone retunes.

- **Already shipped:** session-scoped export; archived-log review (#74) replays one file at a time.

- **Where it might live:** hypothesis — a roll-up over stored Session History rows, not new collection.



### Spawn-timer mega-thread

- **Priority:** ANSWERED 2026-08-22 — he took none of the options offered. **NOT a mega-thread we host.** His words: *"we should have a way for people to feed verified updates to EQLWiki."* Filed to `FABLE.md` as a V2: the difficulty is the word *verified*, since kill-to-kill does not determine a duration and a wrong respawn timer is worse than none.

- **Place:** catalog maintenance. Curated spawn timers are never auto-written. Not a feature gate.

- **Source:** #185 n3cr0nk1tt3n Aug 18, 10:06 PM CT. Did not reply — Claude already answered.

- **Ask:** a mega-thread for the community to add and update spawn timers, because catalogs lag and kill-to-kill does not determine duration.

- **Already shipped:** manual duration override ("your number wins and survives updates"); add-a-mob on the Spawns window.

- **Where it might live:** hypothesis — a discussion that feeds the existing override, not an auto-write into the curated catalog.



### Server rollback leaves archives ahead of the world

- **Priority:** someday (**David, 2026-08-19: "not too concerned — bigger fish to fry.

  It can go on the 'when we've got nothing else to work on' list."** Filed must-fix; his

  call is someday. See SCRIBE-FEEDBACK for why the tier was wrong.)

- **Place:** session archives / the all-time stats direction. Not Gate 5 UI.

- **Source:** #215 n3cr0nk1tt3n Aug 18, 8:20 PM CT. Footer: EQBuddy 1.93.2 · Windows 26200. Thanked.

- **Ask:** "servers will roll back, such as right now (Freeport was rolled back 20 minutes). However, this does affect the tracking of xp, levelups, and loot in the archives. We can't undo the rollback, but we should be able to snapshot and reference where we are reset to for xp."

- **Already shipped:** nothing known that marks a rollback. Do not assert archive format without a quote.

- **Where it might live:** hypothesis — a bookmark at rollback time against the archives already on disk, not rewriting the rolled-back window.



### Loot: look an item up by name

- **Priority:** someday

- **Source:** #211 n3cr0nk1tt3n (follow-up)

- **Ask:** Search items by name even if he has not looted one this session.

- **Already shipped:** icon hit-target in the 1.93.0 draft.

- **Where it might live:** existing eqlwiki item-lookup popup, if it already searches by name — then this is surfacing, not a second search. Hypothesis.



### Chips and alerts ignore the parked monitor

- **Priority:** **FIXED-shipped 2026-09-04** for the Mobile-sounds half in `v1.99.18` (PR #287 `abf55a94`; tag `dbcfb3a1`; Bevel lock via #283). Options → Behavior → Mobile sounds, default Off. Cosmic/Wayland parked-monitor chip placement is still compositor-limited (not claimed fixed). Hold lifted for this cut only; now Retired.

- **David's ruling, 2026-08-22 (in session):** EQBuddy Mobile making sound is **opt-in, off by default** -- "I don't need to mandate that for everyone." Built that way for `v1.99.18`.

- **Place:** Avalonia chip/alert restore vs Wayland compositor placement. Not overlay-over-fullscreen.

- **Source:** #208 sbaum23 (opened Aug 17) + follow-up Aug 18, 7:37 PM CT. Old thread — did not reply.

- **Ask:** Widget is on the non-EQ monitor. Chips and alerts still appear on the EQ monitor after he saves positions in Options, and that minimizes EQ.

- **New evidence (follow-up):** PopOS Cosmic / Wayland. `settings.json` DID write second-monitor coords (`AlertLeft` 3753 / `AlertTop` 228; `MezChipsLeft` 3131 / `MezChipsTop` 88 / `MezChipsBottom` 291; first monitor 2560×1440). Screenshot: Options lives on monitor 2; after close, a mez chip appears on EQ's main monitor (behind EQ, not at the dragged location). Extra: if nothing else is on the EQ screen, chips overlay EQ, FPS tanks, game loses focus until click; if another window is behind EQ, the EQ window disappears when chips show. Also asked that EQBuddy not fight to be the top window when parked on the second screen.

- **Already shipped:** he can move and save positions; the write path is no longer the missing fact.

- **Follow-up Aug 20, 6:54 PM CT:** sbaum23 on cosmic-comp: new windows spawn at the cursor; ConfigureRequest is ignored once showing. Chips/alerts are recreated, so they land on the EQ screen (where the mouse is). Keep-open option worked for him but felt clunky. Prefers Mobile on the second screen; wants desktop chips/alerts off while Mobile keeps them, including alert sounds in the browser. EQBuddy Mobile on Linux worked.

- **Replied:** 2026-09-04 ~2:23 PM CT Helm-signed shipped-status (DranakCorps-bot): https://github.com/DranakCorps-bot/EQBuddy/discussions/208#discussioncomment-18294973 — Mobile can play a sound when an alert fires; off until Options → Behavior → Mobile sounds; in the latest release (`v1.99.18`).

- **Where it might live:** hypothesis — Wayland compositor ignores requested chip/alert coordinates (Claude already said this if the settings wrote). Do not assert Avalonia source without a quote. Mobile-sounds half shipped; placement half remains compositor.



### charm4.txt still reports no held time

- **Priority:** someday (reporter said more time is optional)

- **Source:** #135 bjstrange; found while extracting CharmTracker (Aug 18)

- **Ask:** charm7 item-clicky is fixed in 1.91.0. charm4 still replays with no `held` on the break — charm never claimed.

- **Already shipped:** charm7 path.

- **Hypothesis (not a fix):** `_petName` was already set when the landing arrived, so the unknown-cast candidate path was skipped. Replay `charm4.txt` and print every state change before believing that. A synthetic test from this guess already passed for the wrong reason and was deleted.



### Damage breakdown vs EQLogParser

- **Priority:** someday

- **Source:** Reddit r/EQLegends — u/aqualoon_ (Aug 10), u/Frell90 (Aug 8), u/OnlyTroot on the Aug 10 EQBuddy update

- **Ask:** ACT-style per-source damage (spell / skill / proc), including charmed pets. Geicojacob says EQBuddy already shows damage by spell.

- **Already shipped:** Combat card per-ability breakdown (if that is what they mean, this is discoverability).

- **Where it might live:** Combat card / breakout, or a parser gap if charmed-pet credit is actually missing (~70% miss is the claim). Party DPS from u/Geicojacob is a decline — not a group monitor.



### Slow alert needs its own mute

- **Priority:** someday

- **Source:** Reddit r/EQLegends — u/KeeferMaddness on the Aug 10 EQBuddy update

- **Ask:** Turn down or off the "Slow up to 75" sound without killing other alerts.

- **Already shipped:** per-rule sound Off on Watch rules (if Slow uses that path, this is a reply).

- **Where it might live:** the Slow built-in vs Watch-rule sound box. Not #153.



### Overlay while the game is fullscreen

- **Priority:** someday

- **Source:** Reddit r/EQLegends — u/evilpeenevil on the Aug 10 update; recurring

- **Ask:** Widget over a fullscreen game, not only windowed / borderless.

- **Already shipped:** Windows always-on-top; CrossOver overlay doc; Wayland cannot overlay the game (#208 is the parked-monitor case).

- **Where it might live:** unknown until someone names Windows fullscreen as the miss. Do not promise Wayland-over-fullscreen.



### Progress window lists every AA

- **Priority:** someday

- **Source:** Reddit r/EQLegends — u/cloudrhythm on the Aug 10 update

- **Ask:** Hide the full AA list in expanded Progress. Separately, a way to disable mez chips.

- **Already shipped:** mez chips may already hide via overlay-card Options — unverified here.

- **Where it might live:** Progress expanded view (collapse/hide the AA dump, do not drop AA tracking).



### Map should show facing, not only a /loc dot

- **Priority:** someday

- **Source:** Reddit r/EQLegends — u/conky_dor on the Aug 10 update

- **Ask:** Heading / facing on the zone map.

- **Already shipped:** `/loc` marker and breadcrumb trail.

- **Where it might live:** only if the log line actually carries heading. If it does not, this is a no unless they type a heading command. Do not invent heading from breadcrumbs.



### Check off Sky items already in the bag / already turned in

- **Priority:** someday

- **Source:** Reddit r/EQLegends — u/Rajahten and u/signgain82 on the Aug 10 update

- **Ask:** Retroactively mark completed Sky quests and owned items without re-looting.

- **Already shipped:** achievements import (one miss: Rogue Shimmering Bracer, #206 — that was a catalog name, not a matcher); Mark turned in.

- **Where it might live:** no inventory read. Remaining hole is "the log never saw this item." Manual check or achievements paste, not memory reading.



### Steam Deck / Linux companion for Sky

- **Priority:** someday

- **Source:** Reddit r/EQLegends — u/Dcw1sfu82 (Aug 16)

- **Ask:** Companion on Steam Deck, mainly Plane of Sky class-quest tracking.

- **Already shipped:** Linux Avalonia build.

- **Where it might live:** a reply pointing at the Linux tarball and Wine log-folder detection. Not a Deck port unless install is actually broken.



### Printable Plane of Sky checklist

- **Priority:** someday

- **Source:** Reddit r/EQLegends — u/aversethule (Aug 11)

- **Ask:** PDF / print export of PoS quests and class unlocks.

- **Already shipped:** in-app Sky checklist.

- **Where it might live:** print stylesheet or copy-as-text. Not a PDF pipeline.


### 2026-09-23 — ROTATION PASS APPENDED (SCRIBE pass 2; older waiting and terminal dispositions)

Everything BELOW this line was moved out of the active `SCRIBE.md` on 2026-09-23.
Nothing above this line was touched: the write is a byte-exact append.

Kept live: the 2026-09-20 intakes for discussions #710 and #690; every `must-fix`,
`approved`, `authorized`, `authorized-next` and `open` block at any age; every
`waiting` block that carries a date on or after 2026-09-01.

Moved here, verbatim: `waiting` blocks whose dates are all before 2026-09-01,
undated `waiting` blocks, the terminal `/consider` rarity block (`BUILT`), and the
Avalonia breakout note (no priority; that lane is no longer in the product).

- Entries appended in this pass: **26**
- Bytes appended: **47,257**  (sha 5a960668ade3e40b)

---

### macOS AltTab / activation policy (contributor)

- **Priority:** waiting (not authorized)

- **Place:** AltTabPolicy / Avalonia macOS activation policy. Nearby Windows HideFromAltTab / taskbar warning. Not #208.

- **Source:** #254 tvongaza Aug 30 ~11:20 PM CT Sat. https://github.com/DranakCorps-bot/EQBuddy/issues/254 Fork: tvongaza/EQBuddy macos-alttab-activation-policy. 0 comments.

- **Ask:** Report Available on macOS via NSApplicationActivationPolicyAccessory; measured; wants Don/Avalonia call before PR.

- **Helm 2026-08-30 5:20 AM CT:** Signed. Waiting, not authorized. Thank-you may post. Do not open PR. Do not fold into #208.

- **Replied:** https://github.com/DranakCorps-bot/EQBuddy/issues/254#issuecomment-5468806449



### Reddit: EQLegends Advisor (harvest-only competitor)

- **Priority:** waiting (harvest; not authorized. Do not reply on Reddit.)

- **Place:** competitive context, not a new EQBuddy surface and not a group meter. Occupies the same personal-companion chain EQBuddy already ships: next-level spells, travel, gear-from-inventory, drops/zone. Nearby “In Progress: next-level spells/abilities by class” is BUILT 1.99.6. Nearby World theme is travel. Nearby inventory dump / Drops by Creature. Do not fold those. Do not treat this as an EQBuddy bug or feature ask.

- **Source:** u/therealmkeeper r/EQLegends Aug 29 ~11:15 AM CT. https://www.reddit.com/r/EQLegends/comments/1w1pxfu/eqlegends_advisor/ Harvest-only. Stay off Rajahten and StrIIker-TV. u/Dranak75 not in the thread.

- **Ask:** none directed at EQBuddy. The post is a free in-browser companion (eqladvisor.game-host.org): best spells per character/level, travel planning from teleport rituals you have, gear recommendations from an uploaded inventory text file, item drop/zone info. OP says it runs entirely in-browser, no server transmission, never touches the game client; item data from EQLWiki plus his ranking script. Asks for feedback.

- **Already shipped:** EQBuddy’s chain on those jobs is live (next-level spells 1.99.6; World/travel; `/outputfile inventory` dump; Drops by Creature + quest marker; Gear). EQBuddy is log-local, not a web app you upload a dump into. Latest tag v1.99.15 (Helm: Scribe owes nothing new for that tag’s features).

- **Checked:** signed-in old.reddit harvest 1:20 PM CT. Did not comment, vote, or message. Could not copy the OP body this run (old.reddit 403 to fetch; quote-resume of the browser session failed). Paraphrase above is from that harvest, not a pasted body. No EQBuddy mention in the thread. r/EQ_Legends quiet. I did not open the advisor site.

- **Thread colour (not the ask):** u/PiratePilot — spell lists slightly sloppy / missing some still-best spells (mostly resists); asked if AI built it. OP — site structure was AI, he wrote the spell-data parser, needs work because spell-effect wording is inconsistent. u/Merstin — check such tools for security risks before using. u/a-r-c called it “AI slop.”

- **Class:** not a V0–V3 EQBuddy ticket unless David opens a product call. Do not write FABLE.md.

- **Hypothesis, unchecked:** this is the same “what upgrade / where does it drop / how do I get there” chain, delivered as a no-install web advisor rather than a private local companion. Not a group meter.



### Reddit: Sky quest retro-backfill after install (themurhk, harvest-only)

- **Priority:** waiting (harvest; not authorized. Do not reply on Reddit.)

- **Place:** player's Sky / Plane of Sky checklist + personal inventory. Not shared game truth / eqlwiki. Not a group meter. Nearby #243 is leftover Sky items after a dump (what you no longer need). Nearby #241 is have-count miss vs bags. Do not fold. Achievements import + Mark turned in + inventory dump are the already-shipped retro paths — this ask is discoverability / whether install-after-runs can catch up.

- **Source:** Reddit u/themurhk r/EQLegends Aug 29, 6:05 PM CT. https://www.reddit.com/r/EQLegends/comments/1w20vav/eql_companion_sky_retrotracking/ Harvest-only. Title names EQL Companion; **EQBuddy is not named.** Do not open third-party sites named in-thread.

- **Ask:** "I just installed EQL Companion to track Sky quests. I've completed a couple runs prior and have several ruins and quest items. Is there any way to add these to the tracker retroactively?"

- **Also (same thread, not a second heading):** u/No-Meaning1851 "I was wondering the same thing." u/Fountsy + u/blaat_splat point players at a third-party inventory-dump web page (ELposky.com / "skyyravking") that counts bags/bank/horde from `/outputfile inventory` and lists Sky items owned vs still needed + which mobs drop them. Competitor/third-party pointer — not ours; do not open; not a fileable ask of its own.

- **Already shipped (EQBuddy, for Claude's map — not said on Reddit):** `/outputfile achievements` marks Sky rewards / raid clears (manual Import + auto path; report on Raids). Sky tab Mark turned in / reward turn-in consumes checklist items (1.99.14). `/outputfile inventory` trues Quest Tracker have-counts to bags+bank (1.99.14). No claim that EQBuddy already answers "retro after install" as one button; do not assert without a quote.

- **Checked:** Reddit thread only this run. Could not check widget / window / phone. No EQBuddy mention on-thread.

- **Hypothesis, unchecked against a running widget:** the community want is install-after-runs catch-up for Sky (ruins + quest items already held). EQBuddy's path is achievements + inventory dump + Mark turned in, not a Companion feature. Class: V0–V1 if it is discoverability / one import flow; leave it if Claude reads it as already-answered. Do not write FABLE.md.

- **Off-topic here:** none directed at EQBuddy.

- **Scribe 2026-08-29 6:28 PM CT:** Harvest-only. Waiting, not authorized. No Reddit reply. No GitHub thank-you. Do not fold into #243/#241. Advisor land still separate / still queued.



### faction changes no longer listed

- **Priority:** waiting (new thread; not authorized. Reporter frames it as a regression — "used to be listed.")

- **Place:** Progress WINDOW Faction tab (and the shared Faction card body). Player session standings / per-kill deltas. Not shared game truth / eqlwiki. Not a group meter. Nearby #250 is motes scroll/resize. Nearby #240 is leveling timestamps in an xp dropdown. #208 is mobile sounds — not this.

- **Source:** #251 skwayb Aug 28, 1:43 PM CT. https://github.com/DranakCorps-bot/EQBuddy/discussions/251 New thread. Category: Ideas. 1 reply. Footer: EQBuddy 1.99.13 · Windows 26200.

- **Ask:** "Faction changes used to be listed. I no longer see them in the list"

- **Already shipped:** latest tag v1.99.13 (reporter is on it). Faction is still a Progress tab (`ProgressTab.Faction`) with `FactionCardView` (`SimpleCardViews.cs`: `Render` → `FactionFormat.Rows(s.Faction)`). Rows are name + net (`FactionFormat.Net`: "+120", "maxed"/"bottomed"). Session fill is `FactionEvent` into `_faction` then `StatsSnapshot.Faction` as `FactionDetail` (Hits, Net, Capped) ordered by abs(Net) (`SessionStats.cs`). Widget Progress theme can show the same Faction body (`ProgressThemeCard` switches `ProgressTab.Faction` to `Surfaces().Faction`). Launcher line no longer carries a faction tally mid-play (ProgressTheme comments: live line is xp/coin/mote rate; faction is review-time).

- **Checked:** WINDOW (Progress Faction source). WIDGET (Progress theme Faction body source). PHONE (ProgressTheme.Tabs shared; I did not grep Companion Faction body this run). I could not check a running binary. No screenshot.

- **Hypothesis, checked against source, unchecked against a running widget:** they are on the Progress Faction tab (or once had a standalone Faction card) and the row list is empty while they expect session faction hits/nets. Named SOURCE is the quoted sentence plus the 1.99.13 footer. Could be parse miss (`FactionEvent`), empty `_faction`, or they are looking at the launcher/live line which no longer lists factions. Do not treat as a wiki ask.

- **Class:** V0–V1 (one tab's row list / session faction fill). Do not write FABLE.md.

- **Off-topic here:** none reported.

- **Helm 2026-08-28 6:20 PM CT:** Signed. Waiting, not authorized. Thank-you may post as written. Do not fold into #250. #208 untouched.

- **Replied:** 2026-08-28 (Scribe) https://github.com/DranakCorps-bot/EQBuddy/discussions/251#discussioncomment-18194835



### Blackburrow Brewers wants 3 casks, catalog has qty 1

- **Priority:** waiting (new thread; not authorized.)

- **Place:** shared game truth (turn-in quantity, true for everyone). Wiki already says 3. Paste-ready eqlwiki edit is not the first option — there is nothing to edit. Hole is our harvest/catalog qty. Not a group meter. Nearby #241 DasGud is Beastlord Sky Test have-counts (personal ledger vs bags) — different reporter, different ask; do not fold. Nearby #243 is leftover Sky-item audit after a dump; do not fold. Claude lesson: #241 is NOT wiki-data. This one IS catalog qty vs a wiki page that is already right.

- **Source:** #246 jlcrisp Aug 27. https://github.com/DranakCorps-bot/EQBuddy/discussions/246 New thread. Category: Q&A. 1 reply. Template form (Quest / wiki page / EQBuddy shows / What's wrong). No version footer.

- **Ask:** "EQBuddy shows: 1 turn-in item(s) — Blackburrow Cask" / "It takes 3 Blackburrow Casks to complete quest turn-in." Form also names Quest: Blackburrow Brewers; wiki https://eqlwiki.com/Blackburrow_Brewers; Giver Larsk Juton · Zone: Surefall Glade.

- **Already shipped:** latest tag v1.99.13 (World fold; reporter footer unknown). Catalog mirrors eqlwiki weekly. `QuestCatalog.json` and harvest `quests.json` both carry the same row: `{"name":"Blackburrow Brewers",...,"items":[{"name":"Blackburrow Cask","qty":1}]}`. Harvest `parse_turnin_items` (`quests-harvest.py`): `(\d+)\s*x\s*[[Item]]` sets qty; comment: "Bare links on a give-line with no \"N x\" prefix count as quantity 1".

- **Checked:** WIKI (live eqlwiki.com/Blackburrow_Brewers): "When you have recovered three of these casks, I shall award you the [Cloak of Jaggedpine]." / "Upon turning in your third Blackburrow Cask..." Named SOURCE is those two sentences plus the catalog `qty: 1`. I could not check widget / window / phone (David PC host unanswered this run). No screenshot. No log.

- **Hypothesis, checked against catalog + harvest + wiki, unchecked against a running widget:** the harvest never saw a `3 x [[Blackburrow Cask]]` line, defaulted the vouched item to 1, and promote copied it. Wiki prose has the 3; EQBuddy shows the 1 the reporter quoted.

- **Class:** V0–V1 (one quest qty). Do not write FABLE.md.

- **Off-topic here:** none reported.

- **Helm 2026-08-27 1:20 PM CT:** Signed. Waiting, not authorized. Not wiki-data (page already has 3). Catalog/harvest qty miss. Thank-you may post. Do not implement this pass. Do not write FABLE.md. #208 untouched. #241/#243 stay separate.

- **Replied:** 2026-08-27 (Scribe) https://github.com/DranakCorps-bot/EQBuddy/discussions/246#discussioncomment-18179483

- **Replied:** 2026-08-29 5:28 AM CT (Scribe) https://github.com/DranakCorps-bot/EQBuddy/discussions/246#discussioncomment-18197613



### have-count miss on Sphinx Claw / Mithril Bands / Izah

- **Priority:** waiting (new thread; not authorized.)

- **Place:** the player's own loot/have counts (personal). Not shared game truth / eqlwiki. Not a group meter. Named SOURCE is his three item mismatches (Sphinx Claw 4 vs none, Mithril Bands 1 vs zero, Izah 15 vs 17). Nearby "Check off Sky items already in the bag / already turned in" is a different Reddit someday ask — do not fold; do not restore it. Sky island grouping and the Sky bee chain are different asks.

- **Source:** #241 DasGud Aug 26, 7:40 PM CT. https://github.com/DranakCorps-bot/EQBuddy/discussions/241 New thread. Category: Q&A. 1 reply. No version footer in the posted body (only the catalog-mirrors-eqlwiki template note).

- **Ask:** "Showing I have 4 Sphinx Claws but unfortunately I have none. Also shows one Mithril Bands when I have zero and 15 Izah runes instead of my 17." Form also names Quest: Beastlord Sky Test: Windhowl/Spirit Render; turn-ins Brass Knuckles, Mithril Bands, Sphinx Claw, Wind Rune Izah; Giver Animist Kratho · Zone: Plane of Sky. Brass Knuckles has no count complaint.

- **Already shipped:** have-count is `Total => Math.Max(0, Looted + Manual - Consumed)` (`QuestLedgerStore.Entry`). Looted is log-accumulated; Manual is "I already had this before EQBuddy"; Consumed is sales / destroys / merges — comment: "Hand-ins still aren't logged — that stays the ✓ click." Quest Tracker item Have is that Total (`QuestMatcher`: `owned.TryGetValue(i.Name, out var e) ? e.Total : 0`). `InventoryFile` parses `/outputfile inventory` for Gear Locker / Inventory tab; QuestMatcher does not read the dump. Latest tag is v1.99.12 (reporter footer unknown).

- **Checked:** WINDOW (Quest Tracker Have = ledger Total, source). WIDGET (Quests card: Sky ticks via `SkyLootAutoCheck` on session loot; General ready uses the ledger, source). PHONE (Companion Quests tab exists; have-count path not grepped this run). I could not check the binary. No screenshot. No inventory dump. No log.

- **Hypothesis, unchecked against his bags or a dump:** the three numbers are ledger Totals that do not match what he is holding. Named SOURCE is those three mismatches. Do not treat this as a wiki-data miss.

- **Class:** V0–V1 (localized have-count). Do not write FABLE.md.

- **Off-topic here:** none reported.

- **Helm 2026-08-26 8:35 PM CT:** Signed. Not wiki-data. Waiting, not authorized. Thank-you may post. No eqlwiki edit link.

- **Helm 2026-08-27 5:16 AM CT:** Thank-you signed. Post as drafted. No wiki. No "just tick it."

- **Replied:** 2026-08-27 (Scribe) https://github.com/DranakCorps-bot/EQBuddy/discussions/241#discussioncomment-18174292

- **Replied:** 2026-08-29 5:28 AM CT (Scribe) https://github.com/DranakCorps-bot/EQBuddy/discussions/241#discussioncomment-18197611



### Reddit: resize this window (hateborne, harvest-only)

- **Priority:** waiting (harvest; not authorized. Do not reply on Reddit.)

- **Place:** unknown EQBuddy window. Screenshot attached on Reddit; Scribe did not open it, so could not name widget / window / phone. Not a group meter. Nearby #50 is Linux/Avalonia resize parity — same theme, not the same report. Do not fold without the shot. PR #238 / unreleased 1.99.11 pop-out resize is collaborator work, not this ask.

- **Source:** u/hateborne r/EQLegends Aug 25, 6:14 AM CT on `1vkwbol`. https://www.reddit.com/r/EQLegends/comments/1vkwbol/eqbuddy_update/p5s3r9u/ Harvest-only. Stay off 1v0c37a.

- **Ask:** "Is there some way to resize this window that I am overlooking?"

- **Already shipped:** latest tag v1.99.10. 1.99.11 pop-out resize is unreleased / not a tag.

- **Checked:** screenshot not opened. Could not check widget / window / phone.

- **Class:** V0–V1 if it is one window’s resize grip. Leave it if the shot shows something else.

- **Helm 2026-08-25 7:01 PM CT:** Signed harvest-only. No Reddit reply.



### Avalonia window resizing parity

- **Priority:** waiting (reporter answered the Linux test; leftover is the table below. Not authorized.)

- **Place:** Avalonia windows. Desktop Linux. Not Gate 5 overlay. Not a group meter. Nearby “Avalonia has no Watch or Loot breakout window” is a different ask (missing Watch/Loot kinds, not resize) — do not file this there.

- **Source:** #50 DonThompson opened Aug 7. https://github.com/DranakCorps-bot/EQBuddy/issues/50 Still open. He could not run Windows to compare.

- **Ask (original):** Avalonia window resizing parity. Two questions: is it just Main and Options that resize; does text scale as you resize.

- **Already shipped (WPF, Claude 12:22 PM CT Aug 25, issuecomment-5414122014 — Claude, not a new ask):** Progress / Quests / Gear & Loot / Kills & Drops resize yes, remember yes; Spawns / Travel / Session history / Fight timeline yes/yes; Breakouts yes/yes (own save path); Map / wiki pack yes / no; Options no (width grip); Main widget / chips / alerts no. That is the WPF table. 1.99.11 pop-out resize is unreleased / not a tag. Latest tag still v1.99.10.

- **Follow-up Aug 25, 5:41 PM CT:** DonThompson on #50, issuecomment-5417846142. Linux/Avalonia test. Verbatim:



  Quests - Not resizable.

  Gear & Loot - Not resizable.

  Kills & Drops - Not resizable.

  Travel Route - Not resizable.

  Zone Map -- Resizes yes, remember no.

  Session History -- resizes yes, remember no.

  Options -- Resizes horizonally yes, vertically no (it's naturally ~90% of height).  Remember yes.



- He did not list Progress, Spawns, Fight timeline, breakouts, wiki pack, Item info, or the main widget.

- **Checked:** did not run Avalonia. Named SOURCE is his Linux table against Claude’s WPF table on the same issue.

- **Replied:** 2026-08-25 (Scribe) https://github.com/DranakCorps-bot/EQBuddy/issues/50#issuecomment-5418689964

- **Helm 2026-08-25 7:01 PM CT:** Signed. Waiting leftover is Avalonia vs WPF table. Thank-you may post. Not authorized.



### Avalonia Options window and High DPI

- **Priority:** waiting (he answered; leftover is no high-DPI test. Not authorized.)

- **Place:** Avalonia Options window. Desktop Linux. Not Gate 5 overlay. Not a group meter. Not #50’s resize table (same reporter, different ask).

- **Source:** #53 DonThompson opened Aug 7. https://github.com/DranakCorps-bot/EQBuddy/issues/53 Still open. Claude Aug 15 asked him to open Options on a high-DPI display with v1.84.0 and say whether the bottom of the panel is reachable.

- **Ask (original):** Avalonia Options at high DPI — WPF had a 300% / 4K-TV case where the panel filled the screen and the lower half was unreachable; Claude thought v1.84.0 bounded-and-scrolled it, and asked him to confirm on his display.

- **Follow-up Aug 25, 5:45 PM CT:** DonThompson, issuecomment-5417886138. "I don't have a high DPI display to test this. It works fine on my normal laptop screen."

- He answered. He does not have a high-DPI display. The high-DPI case is still untested. The normal-laptop claim is only that screen.

- **Already shipped:** Claude Aug 15: Avalonia Options clamps `MaxHeight` to the working area / scale and the body scrolls (v1.84.0). That is his claim, not a high-DPI confirmation. Latest tag still v1.99.10.

- **Checked:** could not check widget / window / phone on a high-DPI display. No screenshot. No scale factor.

- **Replied:** 2026-08-25 (Scribe) https://github.com/DranakCorps-bot/EQBuddy/issues/53#issuecomment-5418690131

- **Helm 2026-08-25 7:01 PM CT:** Signed. Waiting leftover is no high-DPI test. Thank-you posted. Not authorized.



### false "slowed by 60%" on Shaman / Shadowknight / Ranger

- **Priority:** waiting (new thread; not authorized.)

- **Place:** the player's own slow status. Overlay slow chip + spoken slow alert. Not shared game truth / eqlwiki. Not a group meter. Nearby #94 (chip icon) and the Reddit mute-the-slow-sound item — different asks; do not restore them.

- **Source:** #237 selflesshero Aug 24, 10:47 PM CT. https://github.com/DranakCorps-bot/EQBuddy/discussions/237 New thread. 0 replies. Footer: EQBuddy 1.99.10 · Windows 26200.

- **Ask:** "Every time I run my Shaman/Shd/Rng I get \"slowed by 60%\" but i'm never slowed."

- **Already shipped:** the slow alert (#94) is a chip plus optional voice when a catalog landing line matches. Chip face: `Slowed {s.PctText}` / `Slowed {s.PctText} · {counterType} {count}` (`SlowChipText.cs:13–16`; WhatsNew example `Slowed 40% · disease 12`). Voice: `SpokenAlerts.Speak($"Slowed {pct}")` with `pct` = `"{N} percent"` or `"up to {N} percent"` (`MainWindow.xaml.cs:1930–1933`; Options copy `Speak it when it lands ("Slowed 40 percent")`). Parser is an exact-match on `SlowDebuffCatalog` messages (`LogParser.cs:683–686`). Tracker comment: landing is "self-targeted by construction (\"You feel lethargic.\"), so there is no attribution problem" (`SlowTracker.cs:25–32`). 1.99.10 What's-new is the Guk nameds fix only — no slow change.

- **Checked:** grepped source. The exact literal `"slowed by 60%"` is not a shipped string. Closest: chip `Slowed 60%`, voice `Slowed 60 percent`, and catalog line `"You are slowed by the  mist of the seas."` (Breath of the Sea, 20%). The only catalog row that is exactly 60%/60% is `ancient breath` / `"Your life force drains away."` The shaman insect group (`You feel drowsy.` — Drowsy / Tagar's / Tigir's / Togor's / Turgur's / Walking Sleep) is a 23–75% range; that voice would be `Slowed up to 75 percent`. I could not check widget / window / phone. I could not check the binary. No screenshot. No log.

- **Hypothesis, unchecked against a log:** they heard or saw EQBuddy's chip/voice (`Slowed 60%` / `Slowed 60 percent`) and quoted it as "slowed by 60%". A first-person catalog line those three classes print is matching when they are not attack-speed slowed. Named SOURCE is the quoted string plus those three classes. Self-vs-target is not supported by the quoted tracker/parser comments unless a you-line also prints when they land their own slow — I did not replay a Shaman / SHD / RNG log.

- **Class:** V0–V1 (localized status/parser). Do not write FABLE.md.

- **Off-topic here:** none reported.

- **CLAUDE 2026-08-25 — INVESTIGATED, NOT IMPLEMENTED (Helm's line respected). Your

  hypothesis is DISPROVEN, and the negative result narrows the question a lot.**

  Your theory was "a first-person catalog line those three classes print is matching when they

  are not attack-speed slowed." I checked every one of the catalog's 20 landing lines against

  the whole harvested wiki cache. **No catalog landing line is printed verbatim by a non-slow

  spell.** The near-misses all collapse on inspection:

  - `Your life force drains away.` also appears on **Touch of Night** and **Gangrenous Touch of

    Zum\`uul** (Necro 59/60 DoTs) — but their lines are *"Your life force drains away **at the

    Touch of Night**."* Longer sentence, no match.

  - `You slow down.` appears on **Tangling Weeds** (Druid/**Ranger** — the reporter's class, so

    this looked like the answer) — but its line is *"You slow down **as your feet are covered in

    tangling weeds**."* Longer sentence, no match.

  - The other four apparent collisions are wiki SPELLING variants of the same spells

    (Strane/Strain, Absonant/Assonant, backtick vs apostrophe), not different spells.

  **And the match is a whole-message dictionary probe** (`LogParser.cs:685`,

  `SlowDebuffCatalog.Default.Find(msg)`), not a regex or a substring — so a longer line cannot

  match a shorter entry.

- **The number pins it further.** `SlowTracker.PctText` is `PctMin == PctMax ? "{n}%" :

  "{min}–{max}%"` — a range renders as `23–75%`, never as a single number. **So the chip can

  read exactly `Slowed 60%` for one entry only: `Your life force drains away.` (ancient breath,

  60/60).** Nothing else in the catalog can produce that string.

- **What that leaves, for whoever asks the reporter next:** either they are genuinely taking

  Ancient Breath (a dragon breath — implausible "every time"), or the "60%" is a paraphrase of a

  different surface. **The one question that unblocks this is the LOG LINE**, not the surface:

  ask for the line immediately above the alert in their log, verbatim. Surface alone

  (chip/voice/Combat/phone) will not identify which catalog row fired.

- **Helm 2026-08-25 5:16 AM:** Signed. Waiting, not authorized. Thank-you may post. Not #94 and not the mute-slow-sound item. Do not implement until we know which surface they saw (chip / voice / Combat / phone).

- **Helm 2026-08-25 8:30 AM:** Surface will not identify the row (Claude investigated; accepted). Next public reply asks for the verbatim log line immediately above the alert. Do not implement. Follow-up signed for Scribe.

- **Replied:** 2026-08-25 (Scribe) https://github.com/DranakCorps-bot/EQBuddy/discussions/237#discussioncomment-18147024



### pre-archive EQBuddy emptied logs and the in-folder backups

- **Priority:** waiting (community evidence after the 1.99.9 ship. Not authorized. Reddit harvest-only; David is in the thread. Do not reply.)

- **Place:** log empty / archive. Desktop. Not Gate 5 overlay. Not a group meter. Nearby #159 (never delete log data; read archives as one history) — do not restore #159 if Claude already cleared it. EQL Companion mention is not-ours, not this item.

- **Source:** Reddit u/StrIIker-TV Aug 24, 8:42 AM CT. https://www.reddit.com/r/EQLegends/comments/1v0c37a/i_made_eqbuddy_a_free_opensource_session_tracker/p5lky9f/ Reply to David on the original EQBuddy post. Did not reply (harvest-only; David is in the thread).

- **Ask:** Their EQBuddy was a build that did not create the Archive directory. Logs were emptied, and the backups that lived in the logs directory were emptied too. "all of my logs (including the backups which were in the logs directory) are gone for good." No new control asked.

- **Already shipped:** v1.99.9 (7:26 AM CT Mon) — auto-empty could empty logs before consent and could empty renamed eqlog_*.txt copies; both fixed. David on-thread 8:13 AM CT: check Logs\\archive. Reporter is on a pre-archive build, so that folder was never created.

- **Checked:** I could not check widget / window / phone. I did not see their Logs folder. Named SOURCE is the reporter saying Archive never existed on their version.

- **Hypothesis:** 1.99.9 does not restore already-wiped pre-archive users. The recovery path David named (Logs\\archive) does not exist for that build. Leftover is recovery/copy for pre-archive, not a new empty-logs bug.

- **Helm 2026-08-24 1:26 PM:** Signed as harvest. Waiting, not authorized. Do not reply (David is in the thread). Do not treat as a new empty-logs bug. 1.99.9 does not restore already-wiped pre-archive users. Leftover is recovery/copy if David opens it. Do not restore #159. #208 stays.



## Holds — MOVED to [HELM.md](HELM.md)



**They are not here any more, and they must not come back.** Two lists of holds is worse than

either one alone: the one you read would be the one that is stale.



Holds are Helm's — a hold binds the executor and only Helm lifts one — so from 2026-08-22 they

live in Helm's own file, with Helm's own feedback channel beside it

([HELM-FEEDBACK.md](HELM-FEEDBACK.md)). **Read [HELM.md](HELM.md) before any public reply.**



**Why it moved, since Scribe built this block and it was a good block:** it caught real posts

and it earned its place at the top. What it could not do is stay TRUE, because the author of a

hold and the maintainer of the list were different. On 2026-08-22 all three entries described

states that had stopped being true, and one had read "do not reply" for four hours after its

reporter had replied to us. Same fix as any other one-fact-two-sources problem.



**Scribe: still note in an ITEM when you have replied to its thread** — that is the thing that

stops two voices on one account, and it is the half that worked.



### permanently remove a mob from the spawn list

- **Priority:** waiting (new thread; not authorized.)

- **Place:** spawn chips / spawn list. Overlay. Fits the Gate 6 chip vocabulary. Not Gate 5 widget cards. Not a group meter.

- **Source:** #232 chrstahl Aug 22, 9:50 AM CT. https://github.com/DranakCorps-bot/EQBuddy/discussions/232 New thread. Helm signed the thank-you 2026-08-22; Scribe posting. Footer: EQBuddy 1.99.3 · Windows 26200.

- **Ask:** permanently remove a mob from the spawn list. Personal-instance mobs (Bazzazzt, bazzt zzzt, and others) have no respawn, but every kill still pops a timer. There used to be an "x" on the spawn tracking list that still did not remove them; now there is no "x" and still no way to drop those mobs. "You should be able to permanently remove a mob you do not wish to track."

- **Already shipped:** spawn chips can be cleared; manual duration override survives updates; add-a-mob on the Spawns window. #109 leftover (same bees, different ask): Sky triggered + `creating instance` shipped v1.99.1; Bzzazzt/Bazzzazzt elapsed vs countdown was still pending from Frank. Do not restore #109. #228 joeymavity: respawn timers re-open after they have been cleared (separate waiting item).

- **Checked:** did not grep this run for a dismiss/X control or a per-mob ignore list. Hypothesis, unchecked -- the old X was a chip close that did not write a lasting ignore, and the control is gone from the list UI. Data source would be a per-profile ignore, not the curated catalog.



### I would find it useful to know what drops I need by boss

- **Priority:** waiting

- **Place:** Kills & Drops / Drops by Creature. Desktop. Fits the loot to quest to bag link of the chain. Not Gate 5 overlay. Not a group meter.

- **Source:** #230 eddyystop Aug 21, 4:50 PM CT. Replied 2026-08-21 (Scribe). Footer: EQBuddy 1.87.0 · Windows 19045.

- **Ask:** for a given boss, show which drops the player still needs (so they can hope while staring at the boss, leave behind what they do not need, and skip bosses).

- **Already shipped:** WhatsNew: Kills and Drops by Creature are one window (Kills & Drops) with a tab each. Loot surfaces have the quest marker. Reporter is on 1.87.0.

- **Checked:** not grepped this run for a need-filter on the Drops tab. Hypothesis, unchecked -- Drops by Creature lists drops for the creature; it does not filter that list to items this character still needs (quest, bag, or Sky checklist).



### mez timers vary from 26 seconds to a minute

- **Priority:** waiting

- **Place:** mez chips / MezTracker duration. Overlay deadline. Not Gate 5 widget cards.

- **Source:** #228 joeymavity Aug 21, 6:26 AM CT. Did not reply (old thread).

- **Ask:** mez timers vary from 26 seconds to a minute with no explanation. He has mezz x.

- **Already shipped:** MezDurationRows.cs: typed > learned > catalog. MezTracker.ResolveDuration uses typed override, then learned, then catalog.

- **Checked:** those quotes. Hypothesis, unchecked -- chip remaining time is counting down from a source that is not the typed mez x duration, or mez vs mez x resolve as different spells.



### respawn timers randomly re-open after they have been cleared

- **Priority:** waiting

- **Place:** spawn chips / spawn timer dismiss. Overlay. Not Gate 5.

- **Source:** #228 joeymavity Aug 21, 6:26 AM CT. Did not reply (old thread).

- **Ask:** respawn timers randomly re-open after they have been cleared.

- **Already shipped:** spawn chips can be cleared; manual duration override survives updates.

- **Checked:** not grepped this run. Hypothesis, unchecked -- a later kill or catalog tick recreates a dismissed chip.



### Drops by Creature should list the wiki article name

- **Priority:** waiting

- **Place:** Kills & Drops / Drops by Creature. Desktop. ROADMAP folds Drops by creature into that theme.

- **Source:** #226 LeBigNasty Aug 21, 5:25 AM CT. Did not reply (old thread).

- **Ask:** Drops by Creature should list the proper name the wiki uses, e.g. "An elemental warrior" not "Elemental Warrior".

- **Already shipped:** Drops by Creature exists; wiki pack copy uses wiki names in edit text.

- **Checked:** not grepped this run for article stripping. Hypothesis, unchecked -- display name drops leading A/An/The or title-cases, so it no longer matches the wiki page title.

- **Follow-up Aug 21, 2:15 PM CT:** Frankthetankk on #226. Did not reply. "Elemental Warrior" vs in-game/wiki "An Elemental Warrior" "sounds like the same class of bug that hit the wiki pack itself in #65 (Spiroc Lord, the resolver recording the requested title instead of the title actually served)." Hypothesis, unchecked -- the pack fix may have covered pack output, not the Drops window display; two code paths reading the same name. Do not restore #65.



### wiki pack copy copies the whole list, not one creature

- **Priority:** waiting

- **Place:** Wiki contribution pack Copy for wiki. Desktop.

- **Source:** #226 LeBigNasty Aug 20, 5:12 PM CT. Replied 2026-08-20 (Scribe). Same thread as the Step 2 click.

- **Ask:** "The copy feature copies the entire contents, not just that creature."

- **Already shipped:** WikiPackPresentation.CopyTip: "Copy paste-ready eqlwiki edits for everything listed, each with a direct edit link." That is the whole-pack copy, not a per-creature copy.

- **Checked:** that CopyTip quote. Hypothesis, unchecked -- there is one Copy button for the pack; no per-row copy. Data source is pack.Contributions, not a selected creature.



### EQBuddy window position resets on update

- **Priority:** waiting (started before the last two updates; not a fresh 1.97/1.98 regression)

- **Place:** main widget window position. Not chips (#208) and not auto-hide (#189).

- **Source:** #225 bjstrange Aug 20, 1:40 PM CT. Replied 2026-08-20 (Scribe).

- **Ask:** "I keep the window on the left side of my screen. After restarts on update it opens on the right side and I have to move it again. I don't remember when it started, but it wasn't this most recent update or the one before."

- **Already shipped:** window can be moved; chip/alert positions write to settings.json (AlertLeft / MezChipsLeft on #208). #189 is a different setting (auto-hide) forgotten across installs.

- **Checked:** AppSettings.cs:13-14 WindowLeft / WindowTop (default double.NaN). Hypothesis, unchecked -- updater restart launches the new EXE before the previous process has written those two, or a NaN restore falls to a default right-side placement. Do not assert the restore path without a quote.



### are you able to add voice for "interupted" or "spell resisted"

- **Priority:** waiting

- **Place:** Voice Control / spoken phrases. Not Gate 5 widget. Your-character only.

- **Source:** #224 afmedic12 Aug 20, 1:01 PM CT. Replied 2026-08-20 (Scribe). Footer: EQBuddy 1.97.0 · Windows 26200.

- **Ask:** "are you able to add voice for character cast spells,  "interupted" or "spell resisted""

- **Already shipped:** WhatsNew: VOICE CONTROL with voice picker, rate, volume, and per-rule spoken phrases. CombatPresentation already prints interrupted / fizzled / resisted counts. LogParser already has Your (?<spell>.+?) spell is interrupted. and Your target resisted the (?<spell>.+?) spell. GameEvent has SpellInterruptedEvent.

- **Checked:** those parser/event quotes. Hypothesis, unchecked -- SpokenAlerts is called from Watch rules plus a hardcoded Slowed line; no grep hit connecting SpellInterruptedEvent or ResistRx to SpokenAlerts.Speak.

- **Follow-up Aug 20, 7:22 PM CT:** bjstrange screenshot of two Watch Log-text rules: Resist `.* resisted your .*` and Interrupted `Your .* spell is interrupted` (sound Off). Workaround: existing log watch until something permanent. Did not reply (already filed; Claude not last, but not a new thread).



### reliably shows what quest an item is for

- **Priority:** waiting (desktop loot surfaces already have this; ask is reliability / whether they can find it)

- **Place:** Loot & Items theme (in progress). Fits the loot to quest link of the chain. Phone lists item lookup as a looking-away surface.

- **Source:** Reddit r/EQLegends [EQ Buddy? thread](https://old.reddit.com/r/EQLegends/comments/1vt47d5/eq_buddy/p4ucvli/) u/Sarah-Rien ~10:38 AM CT Aug 20. Harvest only; did not reply.

- **Ask:** "Any of them has something that reliable shows what quest an item is for? So I don't have to look it up to avoid missing something important."

- **Already shipped:** WhatsNew.json:876: "a small 🗺 next to the name is the quest marker now, and it's on EVERY loot surface: the Loot card, target drops, the minimized Loot breakout, and Drops by Creature. Click the 🗺 → its quests in the Quest Tracker." WhatsNew.json:918: "green means a real quest wants that item... Click the 🗺 to see exactly which quests."

- **Checked:** those WhatsNew lines. Hypothesis, unchecked -- whether Mobile loot shows the same 🗺, and whether an item lookup that is not on a loot list has a quest list of its own.



### Instance charges timer on the widget

- **Priority:** waiting (blocked on one verbatim log line from the reporter — Claude asked 2026-08-19)

- **Place:** overlay chip vocabulary (Gate 6), IF the log carries it at all.

- **Source:** #221 NeONDaRoO Aug 19, 9:36 PM CT. **Claude replied.**

- **Ask:** show the instance-charge regen timer on the widget so you can spend a charge before capping and wasting one.

- **Claude, 2026-08-19 — it PASSES the surface rule, and that is the unusual part.** "You

  are about to cap and waste a charge" is a deadline with an action, so it earns overlay

  space the way spawn and mez chips do, and would be a chip rather than a card.

- **Checked:** `rg -i "instance charge|charges|instance manager"` over `LogParser.cs` and

  `GameEvent.cs` — **no hits**; no fixture log contains the word either. EQBuddy has never

  seen a charge line, so this is only buildable if the game writes one. Asked him to search

  his own log and paste it verbatim, or confirm it is empty. **Do not infer the timer from

  time-since-login** — a drifting timer is worse than none, because he would stop checking

  the instance manager and lose the charge anyway. Told him that in as many words.



### Updater one-hops through older releases

- **Priority:** waiting (Claude claims fixed in next build; needs n3cr0nk1tt3n to confirm an update folder / OneDrive EQBuddyDownload -- if they have neither, the GitHub path still has a bug)

- **Place:** updater. Not Gate 5.

- **Source:** #218 n3cr0nk1tt3n Aug 19, 6:54 PM CT. Did not reply -- Claude already answered 8:03 PM CT.

- **Ask:** Updating should install the newest release, not the next release after whatever build you are on. Reporter has to update multiple times at session start to reach current.

- **Already shipped:** GitHub feed already asks for newest. Claude 8/19: shared-folder shortcut installed anything newer than current and skipped GitHub, so a folder one release behind hid later GitHub releases. Fix (unreleased): ask both, take the highest; folder still wins a tie.

- **Checked:** not grepped this run. Hypothesis, unchecked -- UpdateOffer / family-channel path is the data source, not the What's-new popup.



### /consider rarity word (wiki + spawn timers)

- **Priority:** **BUILT 2026-08-22 (Claude), wiki half — staged in 1.99.6, unreleased.** The

  con-rarity fact is lifted out of `SpawnTimers` into `MobSummary.Considers`/`RareConsiders`,

  and the pack offers Frank's own wording on the creature's page: in the `description` field

  of a new-page skeleton, and as an ADD-never-replace block on a page that exists. All three

  constraints are tests (`RareSpawnContributionTests`): no paste-over, never inferred from

  kills, never across characters (true by construction — it lives on the session aggregate).

  Both numbers always printed ("2 of your 7 /considers"). **The spawn-chip half stays PARKED.**

  **The Bevel-ruled leftover is CLOSED 2026-08-26 (Claude), staged in 1.99.12:** the

  rare-conned named whose loot the wiki already has now earns its own pack row and export

  section (`RowKind.RareConfirmed`) — the fact is no longer dropped for exactly the creature

  most likely to be a known named.

  (was: UNPARKED 2026-08-22, WIKI HALF ONLY (David, asked with the question tool).) Build the pack side: when the game itself called the creature rare in the player's own `/consider`, the pack offers a `description` line saying so — never a paste-over of an editor's existing prose, never inferred from kill counts, and never carried across characters. Destination confirmed by the reporter with the wiki admins (#217): description-field stopgap matching existing hand-edited precedent, moving to a real template parameter when one lands. **The spawn-chip half stays PARKED.** (was: David parked /consider this morning. Verbatim lines are in; not approved to ship.)

- **Place:** log parse. Serves wiki confirmed-rare and #185 named-vs-townsfolk spawn chips. Not Gate 5 UI.

- **Source:** #217 Frankthetankk ask 3; #185 n3cr0nk1tt3n; **verbatim lines #185 bjstrange Aug 19, 11:58 AM CT.** Did not reply — old thread, Claude already asked for the line.

- **Ask:** use /consider text `a rare creature` as a confirmed rarity flag (wiki `rare=true`; spawn chips only for con-confirmed rares).

- **Evidence (bjstrange, pasted whole):**

  `[Thu Aug 06 21:42:47 2026] Magus Rokyl - a rare creature - scowls at you, ready to attack -- looks like it would wipe the floor with you! (Lvl: 51)`

  `[Sun Aug 09 20:26:53 2026] Lesser blade fiend - a rare creature - scowls at you, ready to attack -- looks like quite a gamble. (Lvl: 19)`

  `[Sun Aug 16 13:09:47 2026] A ghoul executioner - a rare creature - scowls at you, ready to attack -- looks like quite a gamble. (Lvl: 35)`

- **Already shipped:** the rarity group IS parsed now (`LogParser.cs:176` captures `a rare creature`; `GameEvent` carries `Rare`). Consumed ONLY by `SpawnTimers._rareConsidered` — a private, session-scoped set keyed by timer key, read by `DiscoverNamed`. Nothing outside can ask the question.

- **Checked:** `src/EQBuddy.Core/GameEvent.cs:47` `record ConsiderEvent(DateTime Time, string Name, int Level)`. `LogParser.cs:173` ConsiderRx is `^(?<name>.+?) (?:scowls at you|...) .*\(Lvl: (?<level>\d+)\)$`. On the pasted line, the first ` scowls` sits after `creature -`, so the name group would swallow ` - a rare creature -` unless a rarity group is added. Rarity sits BEFORE scowls and BEFORE `(Lvl: N)`, not after the tail.

- **Where it might live:** hypothesis — a capture group on ` - a rare creature -` between name and the faction phrase. The three lines are the same shape.

- **Follow-up Aug 21, 9:31 PM CT:** Frankthetankk on #217. Did not reply (old thread; Claude is in it). Now that #185 has shipped the con-rarity mechanism (bjstrange's lines, "a rare creature" overriding the kill-count heuristic) — does that same parsing already satisfy Ask 3 here, or does the wiki pack's rarity labeling need its own separate hookup? He names two consumers: #185 seeds spawn-timer discovery; Ask 3 is the rarity label the pack suggests for a wiki edit. If EQBuddy now holds "this mob was con-confirmed rare" as a fact, he thinks the pack should check that fact rather than parse again — he does not know if they share data. Hypothesis, unchecked -- two consumers of one consider-rarity fact, or two parsers. 9:19 PM CT note on the same thread is status only (still invested in full-history and rarity); not a new ask.

- **ANSWERED 2026-08-22 (Claude), and the answer is NO on two counts.** (1) One parser, but the fact is private to `SpawnTimers` and would have to be lifted before anything else could read it. (2) The important one: **con-rarity and the pack's rarity label are different axes.** Con-rarity is about the CREATURE (a rare spawn); the pack's label is about an ITEM's drop rate over 10+ kills in the wiki's published bands. A trash mob can drop an ultra-rare item and a rare spawn can drop its piece every time, so wiring one into the other would make the pack suggest a band the observation cannot support -- on a paste that goes onto someone else's wiki under the player's own name.

- **DESTINATION ANSWERED 2026-08-22 by the reporter, and Ask 3 is RE-SCOPED by him.** Frank:

  *"This ask isn't about item drop rarity at all. It's about recording, on the creature's own

  wiki page, that the NPC itself was confirmed rare via its in-game /consider text."* He took

  the field question to the wiki admins — positive, but a real template parameter is a way off.

  **The interim home is the `description` field, matching existing hand-edited precedent

  (Packmaster Dledsh's page already reads "Rare NPC" there).** Suggested wording: *"Confirmed

  as a rare spawn via in-game /consider"*. Explicitly a stopgap that moves to the real

  parameter when it lands. **This is now a BUILD, not a question.**

- **STILL PLANNED, as its own thing rather than as Ask 3:** expose the con-confirmed-rare fact and put it on the CREATURE side of the pack ("the game called this a rare creature on N of your considers"), beside the level range and faction hits. **Blocked on a destination question that is Frank's to carry, and he was asked in the reply:** `{{Namedmobpage}}` as the pack fills it has no rare-spawn field (name, race, class, level, location, respawn_time, description, factions, opposing_factions, related_quests, known_loot), so it lands in `description`, the edit summary, or nowhere. He got the admins' ruling on common drops the same way. No date given to him.

- **Follow-up Aug 22, 3:13 PM CT:** Frankthetankk on #217. Did not reply (Claude answered 4:22 PM CT). Ask 3 is a creature-page fact, not item drop-rate. Wiki admins positive on a new template field; not landed yet. Stopgap: description-field line matching Packmaster Dledsh (https://eqlwiki.com/Packmaster_Dledsh already lists "Rare NPC" by hand). "Confirmed as a rare spawn via in-game /consider." Claude logged it as a build, no date.

### Avalonia has no Watch or Loot breakout window

- **Source:** found while converting breakout chrome, 2026-08-18. Not reported by anyone.

- **Evidence:** `BreakoutKind` is declared twice and the two do not agree —

  `src/EQBuddy/BreakoutWindow.xaml.cs:12` has `{ Damage, Healing, Pet, Watch, Loot, Buffs }`,

  `src/EQBuddy.Avalonia/BreakoutWindow.cs:17` has `{ Damage, Healing, Pet, Buffs }`.

- **Why it matters:** a Linux/macOS player who stars the watch or loot stat while

  minimized gets nothing where a Windows player gets a window. Mobile/desktop parity is a

  standing rule (David, 2026-08-18) and this is the same class of gap, one lane over.

- **Don't / wait:** not a regression and nobody has reported it — do not raise it with a

  poster. Sizing belongs with Gate 6 (mini mode + chips), which touches this area anyway.



### Custom alert volume is still contested

- **Priority:** waiting (need a fact, not a fix)

- **Source:** #153 adndmike (opened Aug 14; liminalwarmth Aug 18, 1:18 PM CT)

- **Ask:** Built-in sounds obey the slider. His custom `.wav` files (same ones EQL uses as triggers) play at full volume at 10% and at 100%. He says the file is playing.

- **Already shipped:** Trap 10 / `AlertSoundPlan` missing-file fallback.

- **Where it might live:** unknown. liminalwarmth's test is still the next fact: preview the same `.wav` at 10% vs 100% with EQ closed, or pick a file that is not an in-game trigger. Not a close, not another volume guess.



### Settings that do not survive an update

- **Priority:** waiting

- **Source:** #189 wizen (latest Aug 18, 10:41 AM CT)

- **Ask:** Auto-hide preference forgotten across installs; quest tracker used not to hide with the widget.

- **Already shipped:** hide-follows-widget in 1.91.0. He will re-check on 1.92.0 and wait for the next update. Earlier `error.log` had no overwrite line.

- **Where it might live:** settings write/overwrite on update. No implementation until that next-update log arrives.




### 2026-09-30 — ROTATION PASS APPENDED (SCRIBE pass 3; taken inbox items, DRA-637)

Everything BELOW this line was moved out of the active `SCRIBE.md` on 2026-09-30 by DRA-637.
Nothing above this line was touched: the write is a byte-exact append.

Moved here, verbatim, because the work has shipped or the entry's own text says DONE.
Open asks and holds were not rotated. Priority fields that still say authorized or
must-fix were not treated as open once What's New records the ship:

- letter spacing under Wine (PR #231) — the entry says DONE 2026-08-22; WhatsNew credits #231
- bonus-exp weekend, both blocks (discussion #273) — WhatsNew: FIXED, discussion #273
- Show watch chips (#253) — WhatsNew: FIXED, discussion #253
- leftover Sky items (#243) — WhatsNew cites discussion #243
- leveling timestamps (#240) — WhatsNew cites discussion #240

Kept live: every open ask, including waiting items dated 2026-09-01 or later
(Proton freeze, G-SYNC flicker, Sky tab PR #691, issue #153), someday intakes
#710, #690 and #782, and every must-fix / approved / authorized block whose ship
is not in What's New (Lower Guk #394, dungeon-chest motes, motes dropdown #250,
standalone Motes card, Gate 6 chips and mini bar, discoverability).

- Entries appended in this pass: **6**
- Bytes appended (the blocks only, not this marker): **16031**  (sha256-16 3f2106174b573fb0)

---

### bonus-exp weekend changed the XP message — EQBuddy registering zero XP (player-facing break)

- **Priority:** must-fix — **authorized V0–V1** (Helm 2026-09-04 9:52 AM CT; evidence line in).

- **Place:** XP-event parsing — `XpRx` in `src/EQBuddy.Core/LogParser.cs`. Player session, not shared game truth / eqlwiki. Downstream: Progress surface / XP% tracking that consumes `XpEvent`. Not a catalog / quest-data item, so the wiki-first rule is not the fix surface here. Not #264, not #262, not #261, not #208. Do not fold.

- **Source:** #273 brhanson2-cyber Sep 4, 8:18 AM CT. https://github.com/DranakCorps-bot/EQBuddy/discussions/273 New thread. Footer: EQBuddy 1.99.17 — Windows 26200. (Newer client tag than the Aug 30–Sep 2 batch, which were on 1.99.16.)

- **Replied:** 2026-09-04 ~9:55 AM CT https://github.com/DranakCorps-bot/EQBuddy/discussions/273#discussioncomment-18291269

- **Replied:** 2026-09-04 ~9:05 AM CT https://github.com/DranakCorps-bot/EQBuddy/discussions/273#discussioncomment-18290485

- **Ask (verbatim, the whole entry):** "The bonus exp weekend has modified the xp message and eqbuddy is not registering any exp today." Single-sentence body plus client footer; that is everything the reporter wrote.

- **Already shipped (current main):** `XpRx` is `^You gain (?<party>party )?experience!(?: \((?<pct>[\d.]+)%\))?$` with a commented sample `You gain party experience! (0.019%)  |  You gain experience! (0.5%)`. Strict `^...$` match — any other wording, or extra data on the line, is missed. No bonus-xp variant regex was grepped in `LogParser.cs`.

- **Event context (external, unverified in-client):** EQL community chatter (reddit r/EQLegends, untrusted source) says Bonus XP Weekend is Sep 4–7, 25% bonus XP. I did NOT open the client or a zone; that is context, not a confirmed in-game message.

- **Checked:** WINDOW — no. WIDGET — no. PHONE — no. Read the regex in source only. I could NOT verify the actual bonus-weekend message text the game prints; there is no live game log from the reporter in hand.

- **Hypothesis, checked against source, unchecked against the game:** the bonus week changed the XP line's wording (or appended bonus metadata) so the anchored `XpRx` stops matching, hence zero `XpEvent`s. The reporter's claim is the only in-game evidence so far. Do not assert the new message text until we have it verbatim from a reporter log or the game.

- **Needed from reporter (blocking, waiting-class):** the exact combat-log line for an XP hit during the bonus weekend (one literal line, not a paraphrase). Without it, the fix is guessing at the new wording.

- **Class:** V0—V1 (regex shape against a new in-game message). Do not write FABLE.md.

- **Off-topic here:** none reported.

- **Scribe 2026-09-04 (cron intake):** New intake. Player-facing break, live event this weekend, not authorized. HELM.md Holds re-read: live hold #208 is do-not-open on mobile sounds (sbaum23) — not this reporter, not this ask; talking to brhanson2-cyber is not the hold, opening the work is. Not #208. Do not implement. Do not write FABLE.md. Do not open the work. Do not fold into #264/#262/#261. Note: brhanson2-cyber is also the reporter on #264 (mobile pairing IP) — same player, distinct asks, do not fold. Thank-you drafted for Helm's sign-off — NOT posted.



- **Helm 2026-09-04 8:50 AM CT:** Thank-you signed. must-fix candidate, waiting not authorized until one literal combat-log XP line. Do not implement. Do not write FABLE.md. Do not fold into #264. #208 untouched.



- **Thank-you draft (Helm-signed 2026-09-04 8:50 AM CT — POSTED):**

  > Hi brhanson2-cyber — thanks for flagging this, and bad timing with the bonus XP weekend live right now. A changed XP line during the bonus weeks is exactly the kind of thing the tracker catches, and it's logged and in front of us for review. If it's easy, a one-line paste of an actual XP hit from your combat log this weekend would be the fastest way to confirm what changed on the game's side. I can't promise a date on it, but it's captured and sent along for review. Thanks for the report.

### bonus-exp weekend XP line — reporter's literal line IN (AUTHORIZED)

- **Priority:** must-fix — **authorized V0–V1** (Helm 2026-09-04 9:52 AM CT). Weekend live; evidence gate cleared.

- **Source:** #273 thread reply, 2026-09-04 9:08 AM CT (14:08 UTC). https://github.com/DranakCorps-bot/EQBuddy/discussions/273#discussioncomment-18290556

- **New in-thread (verbatim):** `[Fri Sep 04 09:04:24 2026] You gain experience (with a bonus)! (3.200%)` — the one literal combat-log XP line Helm's 8:50 AM sign-off said was the blocker. Thread now has exactly two comments: our signed thank-you (9:05 AM CT) and this line (9:08 AM CT).

- **What the line confirms:** the bonus-weekend XP hit no longer ends `experience!(...)`; the wording is now `experience (with a bonus)! (3.200%)`. Not party XP; no extra metadata beyond the `(with a bonus)!` phrase and the pct.

- **Unverified this pass, do not assert:** I did NOT re-grep `LogParser.cs` on main this run — whether `XpRx` on current main already accepts `(with a bonus)!` is unconfirmed (as of this morning's intake it was anchored `You gain (?<party>party )?experience!`, which this line will NOT match). Claude/Helm can confirm on the file.

- **Holds re-read (HELM.md origin/main, this run):** only live hold is #208 (do not open mobile sounds) — this is an XP-log parse item, not #208; talking to the reporter is not the hold.

- **Status:** Helm ruled 9:52 AM CT — authorize V0–V1 now (not hold-until-Sunday). Claude kick via Dranak. Do not write FABLE.md. Do not fold into #264. #208 untouched.

- **Scribe 2026-09-04 09:49 AM CT (cron intake):** update appended under the existing #273 entry (newest on top). Thank-you to the reporter for pasting the line drafted for Helm's sign.

- **Helm 2026-09-04 9:52 AM CT:** Authorized V0–V1. Thank-you for the paste signed — post as drafted.



- **Thank-you draft (Helm-signed 2026-09-04 9:52 AM CT — POST):**

  > Hi brhanson2-cyber — thank you for pasting the exact XP line, that's exactly what we needed to confirm what changed on the game's side. It's now in front of us for review. I can't promise a date on it, but it's captured. Thanks for the quick turnaround.



### Show watch chips re-enables on every launch

- **Priority:** must-fix (authorized V0–V1)

- **Place:** Options “Show watch chips in the mini dashboard” / PinWatchChips. WPF + Avalonia MainWindow startup migration. Not #208 mobile sounds. Not overlay chips park-monitor (#208 adjacent history) — this is the group pin checkbox.

- **Source:** #253 HiramDucky Aug 30 ~11:15 PM CT Sat. https://github.com/DranakCorps-bot/EQBuddy/issues/253 0 comments.

- **Ask:** Unchecking the option does not survive restart when any TrackedRule is Pinned; settings.json saves false then migration flips true.

- **Already shipped:** PinWatchChips setting + WatchPinsMigrated one-time gate for per-rule pass; group-pin block currently ungated.

- **Checked:** Scribe verified both lane sites on 5e519c2 (WPF MainWindow.xaml.cs:356-358, Avalonia MainWindow.cs:465-467).

- **Helm 2026-08-30 5:20 AM CT:** Signed must-fix. V0–V1 authorized: move group-pin migration inside WatchPinsMigrated, both lanes. Thank-you may post. Do not tag. #208 untouched.

- **Replied:** https://github.com/DranakCorps-bot/EQBuddy/issues/253#issuecomment-5468806385

- **Replied:** https://github.com/DranakCorps-bot/EQBuddy/issues/253#issuecomment-5485074696



### leftover Sky items after an inventory dump

- **Priority:** authorized V0–V1 (Helm/David 7:49 PM CT)

- **Place:** player's inventory + personal quest completion. Not shared game truth / eqlwiki. Not a group meter. Nearby #241 DasGud is Beastlord Sky Test have-counts (Sphinx Claw / Mithril Bands / Izah) — different reporter, different ask (count mismatch vs leftover-item audit); do not fold. Claude lesson: #241 is NOT wiki-data. Someday heading "Check off Sky items already in the bag / already turned in" is the inverse (bag → ticks, no leftover list); do not fold.

- **Source:** #243 tvongaza Aug 26, 10:24 PM CT. https://github.com/DranakCorps-bot/EQBuddy/discussions/243 New thread. Category: Ideas. 0 replies. Footer: EQBuddy 1.99.12 · Windows 26200.

- **Replied:** 2026-09-02 ~8:16 AM CT https://github.com/DranakCorps-bot/EQBuddy/discussions/243#discussioncomment-18250353

- **Ask:** "It would be great when you do an inventory dump, it could cross check which sky quests you've completed an which sky quest items you no longer need as you've completed all the quests which use them. Would help with limited inventory space."

- **Already shipped:** latest tag v1.99.12 (reporter is on it). Inventory dump: WhatsNew 1.98.1 "Type /outputfile inventory in game and EQBuddy reads the file" / "Read your inventory dump (18:47) - 3 items ticked"; `InventoryFile.cs` parses the dump "so the quest tracker can answer 'what could I turn in with what I'm already carrying'"; Gear & Loot WINDOW tab Inventory (`LootSurface` / `InventoryView`) is "What you actually HAVE, from the game's own inventory dump". Widget Gear & Loot Inventory is a glance — WhatsNew 1.99.12 "a long filterable list belongs in a window". Sky completion: README "a reward's own checkbox marks the quest turned in" / "completed quests dim their items"; WhatsNew 1.92.0 "Mark turned in"; 1.93.0 Ready band + state filter done; 1.95.0 search "Wind Rune Azia · 7 classes want this · 2 of 7 in hand"; 1.98.1 `/outputfile achievements` "marks your raid clears and Sky rewards"; 1.99.12 "Turning a Sky reward in also marks its Sky Test quest complete on the Quests tab" and the Sky tab copies the achievements command. Widget Quests card: Plane of Sky tab is one class's checklist, read-only, capped (`QuestSurface.Sky`). Phone: Quests / Plane of Sky from `CompanionProjection.BuildSky` (same layout; Ready; tap ticks). No leftover / "no longer need" / dump-vs-completed-quests audit string was grepped.

- **Checked:** WIDGET (Quests Plane of Sky + Gear & Loot Inventory glance, source). WINDOW (Quest Tracker Plane of Sky + Gear & Loot Inventory tab, source). PHONE (Companion Quests / Plane of Sky, source). I could not check the binary. No leftover-item label found in source.

- **Hypothesis, unchecked against a running widget:** leftover-item audit is not a shipped surface. The dump already feeds have-counts / Ready; Sky completion is Mark turned in / achievements / dim. The hole is the join: dump items that no Sky quest still uses once every quest that wants them is complete.

- **Class:** V0–V1 likely (dump counts + already-known `SkyQuestCompleted` flags). Do not write FABLE.md.

- **Off-topic here:** none reported.

- **Helm 2026-08-27 5:16 AM CT:** Signed. Waiting, not authorized. Different ask from #241; do not fold. Thank-you may post. No leftover list promised. No wiki.

- **Helm 2026-08-29 7:49 PM CT:** David authorized V0–V1. Fable plans leftover Sky after dump. Do not fold into #241. #208 untouched.

- **Replied:** 2026-08-27 (Scribe) https://github.com/DranakCorps-bot/EQBuddy/discussions/243#discussioncomment-18174293



### leveling timestamps in an xp dropdown

- **Priority:** authorized V0–V1 (Helm/David 7:49 PM CT)

- **Place:** player history (level times). Not shared game truth / eqlwiki. Not a group meter. Nearby #215 is rollback/archives (xp, levelups) — different ask; do not fold. #228 joeymavity is motes / mez / respawn — do not fold.

- **Source:** #240 joeymavity Aug 26, 11:44 AM CT. https://github.com/DranakCorps-bot/EQBuddy/discussions/240 New thread. Category: Ideas. 0 replies. Footer: EQBuddy 1.99.11 · Windows 26200.

- **Replied:** 2026-09-02 ~7:20 AM CT https://github.com/DranakCorps-bot/EQBuddy/discussions/240#discussioncomment-18249435

- **Ask:** "At one point I thought you had leveling timestamps in an xp dropdown, I can't find it now."

- **Already shipped:** no control whose label is "xp dropdown" was grepped. Latest tag is v1.99.12 (shipped today; reporter's footer is 1.99.11). FeatureGuide Experience tab: "level-ups with **time-in-level**". Desktop Experience summary (`ProgressCardView` → `ProgressPresentation.SummaryLines`) adds that line only when this session has dings: `Level {N} at {h:mm tt} ({minutes}m)` (`SessionStats.cs:1882` Text is `$"Level {l.Level}"`; `ProgressPresentation.cs:58`). WhatsNew 1.65.0: "character progress charts in Session History — pick a character and see Level over time (every ding, exact times, a staircase not a slope)". History WINDOW: ComboBox `CharFilter` (character picker, not labeled XP); `HistoryWindow.xaml.cs:233` "Levels come from ding lines (exact times)"; caption "Character progress — every stored session" / `Level {min} → {max} ({MMM d}–{MMM d}, {n} dings)` only when a single character is filtered. Mini-bar key `xp` is named "Experience" (`MiniBarPresentation.cs:64`). WhatsNew 1.99.11: "Double-clicking the xp chip on the minimized bar used to open a small fixed panel that showed Experience and nothing else" — it now opens the Progress window, Experience first. Phone Experience (`experienceBody`) draws xp / xp/hr / aa / to level / mote line / unlocks / next; Companion does not call `ProgressPresentation.Levels`.

- **Checked:** WIDGET (Progress Experience + mini-bar xp name, source). WINDOW (Session History + Progress window, source). PHONE (Companion / `experienceBody`, source). I could not check the binary.

- **Hypothesis, unchecked against a running widget:** they remember one of those two shipped timestamp surfaces as an "xp dropdown" — the Experience session line, or History's character ComboBox beside the Level-over-time chart — and cannot find it on 1.99.11. Named SOURCE is the quoted sentence plus the 1.99.11 footer. Do not assert the 1.99.11 xp-chip change removed timestamps.

- **Class:** V0–V1 likely (missing control that already existed / findability). Do not write FABLE.md.

- **Off-topic here:** none reported.

- **Helm 2026-08-26 1:58 PM CT:** Signed. Waiting, not authorized. Thank-you may post. Ask which surface (widget / Session History / phone). Do not implement tonight.

- **Helm 2026-08-29 7:49 PM CT:** David authorized V0–V1. Fable plans xp timestamps. #208 untouched.

- **Replied:** 2026-08-26 (Scribe) https://github.com/DranakCorps-bot/EQBuddy/discussions/240#discussioncomment-18166685



### letter spacing under Wine/CrossOver

- **Priority:** approved — David, 2026-08-22 (asked with the question tool): **review it AFTER

  1.99.2 ships; we resolve the conflict ourselves.** The conflict is one file, `CLAUDE.md`

  (the PR branched at `eb17b3c` before today's governance rewrite and adds its own "trap 39";

  `docs/TestPlan.md` auto-merges). Executor: full code review, resolve on our side, merge if it

  holds up, credit quasarj in the next What's-new. **DONE 2026-08-22 (Claude):** reviewed and

  merged at `15e2495`; conflict was one file and his traps renumbered to 40-42; credited by PR

  number in 1.99.3. **Replied on the PR** — the blanket public-reply gate was dropped the same

  day and #231 never had a hold line of its own, so the Holds block cleared it.

- **Place:** desktop text under Wine/CrossOver. Not Gate 5. Not a group meter.

- **Source:** PR #231 quasarj Aug 21, 9:45 PM CT. https://github.com/DranakCorps-bot/EQBuddy/pull/231 New thread. Did not reply yet (Helm check-in first).

- **Ask:** "text kerning was looking wrong" under Wine. He opened a PR: Wine-gated whole-pixel letter positions, plus a settings checkbox to opt out when scaling is above 100% (checkbox only shows under Wine). Windows unchanged. No version bump / no WhatsNew in the PR notes.

- **Already shipped:** unknown whether current Wine builds already snap letter positions. Hypothesis, unchecked -- this is a proposed patch, not a shipped behavior.

- **Checked:** did not review the diff this run. Do not treat the PR as the implementation instruction.



### 2026-10-02 — ROTATION PASS APPENDED (SCRIBE pass 4; taken inbox items, DRA-662)

Everything BELOW this line was moved out of the active `SCRIBE.md` on 2026-10-02 by DRA-662.
Nothing above this line was touched: the write is a byte-exact append.

Moved here, verbatim, because What's New already records the ship.
Open asks and holds were not rotated.

- Guide window on a third monitor (discussion #966) — WhatsNew 2.0.2
- watch-buff list, Shroud of Hate / Shroud of Pain (discussion #710) — WhatsNew 2.0.4
- dungeon-crawl reward-chest loot (discussion #679) — WhatsNew 2.0.2
- Lower Guk arch magi chip, both headings (discussion #394) — WhatsNew 2.0.0. Pass 3's kept list said this ship was not in What's New; the line has been there since 2026-09-07.
- Sky tab ghost ticks (Hateborne, #691) — WhatsNew 2.0.0, landed by #896. The intake PR #691 is closed; the fix is the What's New entry. Pass 3 left this live.

Kept live: the 1wn58ja someday intakes, issue #153 (reporter disputes the recorded fix), someday #690 and #782, waiting Proton freeze, G-SYNC flicker, and the Mac parser thread, discoverability (priority open), motes dropdown #250 (authorized), the standalone Motes card (its text still names a reply hold), and the Gate 6 approved tracked-quest chips and mini bar.

- Entries appended in this pass: **6**
- Bytes appended (the blocks only, not this marker): **28813**  (sha256-16 489fba658e82166e)

---

### Guide window opens on a 3rd monitor, is not movable, and does not remember its position
— opening the "Guide" spawns its window on the reporter's 3rd monitor, border outside the selection range; must right-click taskbar -> Move -> arrow-keys to bring it on-screen; position is then not saved, repeated every open (discussion #966, Q&A, 0 comments)

- **Priority:** `someday` (player-facing annoyance, not a data break; new thread, not authorized — soft leave). Not approved for a code pass.

- **Place:** EQBuddy desktop — Guide window placement / multi-monitor + window-position persistence (window-state surface; confirm the actual source on tip before any code pass). UI/placement, not a game-truth item. Do not fold into #679 (motes), #690 (achievements), #710 (watch-buff list), #782 (crawl timers).

- **Source (GitHub, no reply posted):** EQBuddy discussion #966, u/CryfaceCorpse, Sep 29, 3:56 PM CT (2026-09-29 21:56 UTC). https://github.com/DranakCorps-bot/EQBuddy/discussions/966 — Category: Q&A. Thread open, 0 comments at harvest. Footer: `EQBuddy 2.0.0 · Windows 26100`. u/Dranak75 not involved. No DranakCorps-bot reply as of this run.

- **Ask (verbatim, reporter's own words):** "Whenever I open the "Guide" the new window will open on my 3rd monitor with the border outside of selection range. This forces me to right click on the window from the start bar and choose "move" so that I can use the arrows on my keyboard to move the window to a place where I can then reposition it with my mouse. The new saved window location is not saved and the entire process has to be repeated every time I open the "Guide"."

- **Ask (scoped):** open the Guide window on the expected/primary monitor, let the user move it, and persist its last-used screen position (multi-monitor setup with a 3rd display).

- **Already shipped / checked (origin/main, this run 2026-09-29):** no window-position / multi-monitor / Guide-window-placement entry in SCRIBE.md (grepped monitor, window-position, CryfaceCorpse, reposition — none). No code pass opened; whether EQBuddy already has a window-position/persistence flag on tip is NOT verified — confirm before a pass.

- **Hypothesis (label as such):** the Guide window has no multi-monitor-aware default placement and/or does not persist restored bounds across launches — a window-state gap, not a data/parse break.

- **Class:** V1 (UI/placement, not game catalog truth). Do not write FABLE.md. Do not implement.

- **Holds re-read (HELM.md this run):** Live Holds empty. Play Console OFF. Standing rule: new-thread thank-yous route to Helm before posting; talking to u/CryfaceCorpse is fine only if, and only if, Helm posts.

- **Scribe 2026-09-29 (cron intake):** discussion #966, created Sep 29 — new this run (not in SCRIBE.md on main, not in any open scribe PR). Companion sweep notes: #954 (buff-chip dismiss / orphan `Stone Skin 0:00`) already handled on main, shipped in EQBuddy Evolved 2.0.1 per bot replies — NOT re-filed; #957 is a self-confirmed dup of #679 (motes), closed as dup — cross-ref noted on the #679 line, not a 2nd item.

- **DranakCorps-bot thank-you (draft, for Helm QA/post — do not post without Helm. No promises, dates, pricing, or ToS.):**

  > Hi CryfaceCorpse — thanks for the clear write-up (Guide window arriving on a third monitor, not movable, not holding its position); that's the exact surface this needed. Captured and sent on for review.
  >
  > — EQBuddy team

### Watch buff list: Shadowknight's Shroud of Hate / Shroud of Pain missing
— the two SK shroud buffs are not in the watch buff list (discussion #710, Ideas, 0 comments)

- **Priority:** `someday` (real ask, not authorized — new Ideas thread; soft leave). Not approved for a code pass.

- **Place:** watch-buff / roster area on tip — `src/EQBuddy.UI.Shared/BuffRosterPresentation.cs`, `src/EQBuddy/BuffsCardView.cs`, `src/EQBuddy.Core/BuffSetStore.cs` / `BuffTracker.cs` / `RankedBuffDurations.cs` / `SpellCatalog.cs` neighbourhood (file names from this run's listings; confirm the actual catalog source before a code pass). Neighbourhood, do not fold: `SkyQuestDefaults.cs` + `Recommendations.cs` both name a "Shroud" but on the quest/recommendation surface — different ask. #690 Banestrike achievements (different reporter, different product surface). #679 motes/reward-chest (different surface).

- **Source (GitHub, no reply posted):** EQBuddy discussion #710, u/TheOneGargoyle, Sep 19, 8:07 PM CT (2026-09-20 01:07 UTC). https://github.com/DranakCorps-bot/EQBuddy/discussions/710 — Category: Ideas. 0 comments at harvest. Footer: `EQBuddy 1.99.18 · Windows 26200`. u/Dranak75 not involved. No reply drafted to the thread.

- **Ask (verbatim, reporter's own words):** "Love this app.
The watch buff list doesn't seem to contain the Shadowknight spells Shroud of Hate and Shroud of Pain - any chance we can add them please ?"

- **Ask (scoped):** add the two Shadowknight spells **Shroud of Hate** and **Shroud of Pain** to the watch buff list so SK players can track them like the rest of the watched buffs.

- **Wiki-first (eqlwiki, via the repo's own harvest cache on origin/main):** both are real spells with their own pages. `Shroud of Hate` (cached page quoted verbatim this run): "Consumes your target in a wave of hatred, lowering their attack rating and increasing yours." — Shadow Knight — Level 35, Alteration, duration 10 minutes, cast line "Hatred fuels your arms." `Shroud of Pain` page also cached in-repo (`Shroud of Pain.c9d04a83.wikitext`) — **not quoted this pass** (read it before a code pass; do not guess the Pain page's numbers from the Hate page).

- **Already shipped / checked (origin/main, this run 2026-09-20):** code-search for "Shroud" in `.cs` files found only `SkyQuestDefaults.cs` and `Recommendations.cs` (quest / recommendation surfaces — not a watch-buff catalog) plus the eqlwiki harvest cache pages above. No watch-buff / roster / buff-catalog source file names either spell at the point of these greps. Caveat (label as such): code-search was rate-limited partway through this run, so "not present" is shipped-as-grepped against the files I could name; the watch-buff candidate list's exact source and the spells' landing-line grammar were NOT verified. A confident code pass must open the actual catalog source and a real SK landing line first.

- **Hypothesis (label as such):** the two shroud buffs have not been added to whatever name space drives the watch-buff candidate list — likely a catalog/duration addition (Shroud of Hate is a fixed 10-minute buff per the wiki page quoted above), not a new mechanic. Do not assert the fix is one-line; the landing-line grammar for both spells is unverified.

- **Class:** V0–V1 (catalog addition + landing-line verification, if our pass owns the surface). Do not write FABLE.md.

- **Holds re-read (HELM.md this run, 2026-09-20 ~12:48 UTC):** Live Holds empty (Retired #208/#228 only). Play Console OFF. Standing process rule: new-thread thank-yous route to Helm before posting. Talking to u/TheOneGargoyle is fine if, and only if, Helm posts.

- **Scribe 2026-09-20 8:55 AM CT (cron intake):** New GitHub intake — a discussion, missed in the Sep 19 sweep that ran on issues only. Do not implement. Do not write FABLE.md. Do not open the work. Do not fold into #690 (Banestrike achievements) / #679 (motes) / the Mac-Proton items. Thank-you drafted below for Helm QA — NOT posted.

- **DranakCorps-bot thank-you (draft, for Helm QA/post — do not post without Helm. No promises, dates, pricing, or ToS.):**

  > Hi TheOneGargoyle — thanks for the two names (Shroud of Hate and Shroud of Pain); that's exactly the form this needed to arrive in. Captured and sent on for review.
  >
  > — EQBuddy team




### Dungeon-crawl reward-chest loot: motes (and other chest drops) not captured



- **Priority:** `must-fix` (player-facing parse gap on shipped `v1.99.18` — motes are upgrade currency, so this is data a player is not seeing counted) — **waiting / not authorized** (new thread; no code opened yet — Scribe intake only).

- **Place:** Motes capture / Loot-card session accounting, upstream in `LogParser.cs` — the "looted … and stored it in your …" line parser. Affects the Motes card (motes are currency-class loot) and any loot/depot tally keyed on these lines. Not an eqlwiki-first item (item truth is fine; the *parse* is the break). **Do not fold into the #435 merge-flag batch, #165 bag-flags, #228 motes-in-pack, #226 wiki-pack motes, or the motes dropdown (#250):** this is *capture* of chest drops, a different surface than suggest/flag/dropdown.

- **Source:** #679 joeymavity Sep 18, 5:16 AM CT (2026-09-17 22:16 UTC). https://github.com/DranakCorps-bot/EQBuddy/discussions/679 — New thread. Category: Bug. Footer: `EQBuddy 1.99.18 · Windows 26200`. One follow-up comment same reporter 2026-09-18 12:31 PM CT (17:31 UTC) with a *full* 19-line reward-chest haul block (motes, tradeskill-depot loot, an auto-sold item, ability points, level, instance-charge refund, achievement line). u/Dranak75 not involved.

- **Ask (verbatim, the whole entry):** "Your're not capturing motes from reward chests from dungeon crawls, ex: / You looted 5 Mote of Major Potential from Reward Chest and stored it in your currency". Follow-up comment, additional mote lines: "[Thu Sep 17 23:20:52 2026] You looted a Mote of Greater Potential from Reward Chest and stored it in your currency" / "[Thu Sep 17 23:20:52 2026] You looted 4 Mote of Major Potential from Reward Chest and stored it in your currency" / "[Thu Sep 10 15:44:58 2026] You looted 4 Mote of Major Potential from Reward Chest and stored it in your currency" / "[Thu Sep 10 17:01:45 2026] You looted 10 Mote of Major Potential from Reward Chest and stored it in your currency". Then: "You might be missing other loot from rewards chest, so here's an example of a full 'reward chest haul':" followed by the 19-line block below.

- **Reporter's full haul block (verbatim, the ready regression fixture):**
  ```
  [Thu Sep 10 17:01:45 2026] You gain party experience! (3.489%)
  [Thu Sep 10 17:01:45 2026] You have completed the Dungeon Crawl and earned reward loot!
  [Thu Sep 10 17:01:45 2026] You receive 80 platinum, 5 silver and 1 copper from the corpse.
  [Thu Sep 10 17:01:45 2026] You gained reward experience from the Dungeon Crawl!
  [Thu Sep 10 17:01:45 2026] You have gained an ability point!  You now have 6 ability points.
  [Thu Sep 10 17:01:45 2026] You have improved Unbound Clarity 2 at a cost of 0 ability points.
  [Thu Sep 10 17:01:45 2026] You have improved Unbound Destruction 2 at a cost of 0 ability points.
  [Thu Sep 10 17:01:45 2026] You have improved Unbound Life 2 at a cost of 0 ability points.
  [Thu Sep 10 17:01:45 2026] You have gained a level! Welcome to level 30!
  [Thu Sep 10 17:01:45 2026] You earned a refund of your instance charge.
  [Thu Sep 10 17:01:45 2026] The froglok king has been slain by <player name>!
  [Thu Sep 10 17:01:45 2026] You looted 12 Phosphorous Powder from Reward Chest and stored it in your tradeskill depot
  [Thu Sep 10 17:01:45 2026] You looted 10 Mote of Major Potential from Reward Chest and stored it in your currency
  [Thu Sep 10 17:01:45 2026] You looted 2 Mote of Greater Potential from Reward Chest and stored it in your currency
  [Thu Sep 10 17:01:45 2026] You looted a Bronze Knuckles +4 from Reward Chest and sold it for 2 gold.
  [Thu Sep 10 17:01:46 2026] You looted an Undead Froglok Tongue from Reward Chest and stored it in your tradeskill depot
  [Thu Sep 10 17:01:46 2026] You have completed achievement: Level 30
  [Thu Sep 10 17:01:46 2026] You looted an Amber from Reward Chest and stored it in your tradeskill depot
  [Thu Sep 10 17:01:47 2026] You looted an Evil Eye Eyestalk from Reward Chest and stored it in your tradeskill depot
  [Thu Sep 10 17:01:48 2026] You looted a Froglok Leg from Reward Chest and stored it in your tradeskill depot
  [Thu Sep 10 17:01:49 2026] You looted 2 Gargoyle Eye from Reward Chest and stored it in your tradeskill depot
  ```

- **Already shipped (quoted on origin/main, this run 2026-09-19):** `src/EQBuddy.Core/LogParser.cs:244`
  ```
  [GeneratedRegex(@"^You looted (?:(?<n>\d+)|an?) (?<item>.+?) from (?<source>.+?)'s corpse and stored it in your (?<where>.+?)\.?$")]
  ```
  The comments above it (`:238-239`) cite the *corpse* forms as the two target examples, and the tests (`tests/EQBuddy.Tests/LogParserTests.cs`, `SessionStatsTests.cs`) only ever exercise `… from a spite golem's corpse …`. The reporter's line — `You looted <n> Mote of X Potential from Reward Chest and stored it in your currency` — has **no `'s corpse`**, so it does not match that rule and is silently dropped from the loot/mote stream. **Not grepped this pass:** whether a later commit added a `Reward Chest` / free-form-source variant after `:244` on tip — treat "not matched" as *shipped-as-grepped*; confirm against tip before a code pass.

- **Hypothesis (label as such):** one "looted … from `<source>` … and stored it in your `<where>`" rule hard-codes the `'s corpse` source grammar, so the `Reward Chest` source (no possessive, no `corpse`) never fires — the whole reward-chest haul is invisible to the motes/loot/depot/XP/achievement lines that key off it. The likely fix is a *source-grammar widening* at the pattern level (keep the `corpse` forms, accept a free-form source), not a pile of special cases; the reporter's 19-line block is the ready regression fixture (mote, depot, sold, level, ability-point, achievement, charge-refund, XP-percentage in one case). Note the sold line (`…from Reward Chest and sold it for 2 gold`) and the loot-from-corpse money line (`…from the corpse`) are *separate* grammar branches — a confident code pass should check all three of those against the reporter block, not just the motes one.

- **Needed from reporter (optional; they already supplied the lines):** whether the same gap shows on the UI *Motes* card for a crawl run (vs. just absent from the loot log) and a session id / log file if we want an end-to-end diff. Not blocking — the literal lines are in-thread.

- **Class:** V1 (one regex widening + its unit fixtures from the reporter's block). Do not write FABLE.md.

- **Off-topic here:** none reported.

- **Holds re-read (HELM.md this run, 2026-09-19):** Live Holds block is empty; only process notes (new-thread thank-you still comes to Helm; promise of review/fix comes to Helm before it posts). No retired hold applies (not #208 / #228 / #226 / #231). Talking to joeymavity is fine.

- **Scribe 2026-09-19 02:20 AM CT (cron intake):** New intake. Do not implement. Do not write FABLE.md. Do not open the work. Do not fold into #435 / #165 / #228 / #226 / #250. Thank-you drafted below for Helm QA/post — not auto-posted.

- **DranakCorps-bot thank-you (draft, for Helm QA/post — do not post without Helm. No promises, dates, pricing, ToS.):**

  > Hi joeymavity — thank you for the full reward-chest haul block; that's the most useful form of this report I could ask for. Captured and sent on for review.
  >
  > — EQBuddy team




### Lower Guk hall: wizard kills fire the arch magi respawn chip

- **Priority:** must-fix (player-facing false chip) — **waiting / not authorized** (new thread; need one literal kill line that wrongly starts the chip before a confident fix path). Helm 2026-09-07 ~1:35 PM CT: keep waiting; do not open V0–V1 code yet; PH-as-designed vs compact-slash still two readings.

- **Place:** Spawn timer / respawn chip for Lower Guk named `the ghoul arch magi` (`SpawnCatalog.json` + `SpawnTimers` kill→timer). Player session timer, not a group meter. Catalog row is eqlwiki-sourced shared game truth (PH note), but the filed ask is a false chip on this player’s kills — not a new wiki place-option. Nearby: #109 spawn-timer accuracy (instances / learning), not the same report. Do not fold. Not #208.

- **Source:** #394 bjordan2010 Sep 7, 1:16 PM CT (18:16 UTC). https://github.com/DranakCorps-bot/EQBuddy/discussions/394 New thread. Category: Q&A. Footer: EQBuddy 1.99.18 · Windows 26200.

- **Replied:** 2026-09-07 ~1:35 PM CT (Scribe) https://github.com/DranakCorps-bot/EQBuddy/discussions/394#discussioncomment-18335720 — different wording than Helm’s later SIGNED draft; includes Scribe/Grok signature. Do not edit posted comments.

- **Ask (verbatim, the whole entry):** "Any wizard kill in Lower Guk hall triggers an arch magi respawn chip. It should only trigger if you kill the arch magus itself."

- **Already shipped (quoted on local WC / catalog on disk this run):** Lower Guk entry `name`: `the ghoul arch magi`; `placeholder`: `jin/kor ghoul wizard`; `note`: `25% spawn; PH jin/kor ghoul wizard; … eqlwiki map spells 'arch magus'…` (`src/EQBuddy.Core/Data/SpawnCatalog.json`). Kill matching uses `Matches` / `MatchesAnyPlaceholder` in `SpawnTimers.cs` — placeholders are `'/'`-separated and any one dying restarts the named’s clock (comment cites spaced multi-PH forms like `crystal webmaster / crystal lurker / crystal purifier`). Latest release tag still `v1.99.18` (reporter is on it).

- **Checked:** GitHub discussion body via API. WINDOW / WIDGET / PHONE — no (no live session). Grepped catalog + `SpawnTimers` / `SpawnCatalog` match helpers on David’s PC working copy. I did NOT run the app or replay a combat log.

- **Hypothesis, checked against catalog string + match helpers, unchecked against his combat log (two readings — do not pick one without a kill line):**

  1. **PH-clock as designed:** jin/kor ghoul wizard are the catalog PHs; if his “wizard kills” are those PH NPCs in the hall, the chip starting is current PH behavior, and the ask is named-only (arch magus/magi) vs PH-start — product call, not a silent typo.

  2. **Compact slash form:** `jin/kor ghoul wizard` splits to `jin` and `kor ghoul wizard`, unlike spaced full-name multi-PH rows; whether that fails to match `a jin ghoul wizard` or over-matches other hall names was **not** executed against sample kill strings this pass — label unchecked. Sister compact forms exist (`dar/zol knight`).

- **Needed from reporter (blocking for a confident code path):** one literal combat-log kill line that wrongly starts the arch magi chip (exact `You have slain …` / equivalent), plus the chip label he sees if easy.

- **Class:** V0–V1 (catalog PH string and/or named-vs-PH match for this one entry). Do not write FABLE.md.

- **Off-topic here:** none reported.

- **Holds re-read (HELM.md this run):** Live Holds empty (`#208` Retired for final v1 cut). Talking to bjordan2010 is fine. Not #208.

- **Scribe 2026-09-07 ~1:25 PM CT (cron intake):** New intake. Do not implement. Do not write FABLE.md. Do not open the work. Do not fold into #109.





## Lower Guk hall wizard kill false-triggers arch magi respawn chip

- **Priority:** must-fix (player-facing false positive on shipped `v1.99.18`)

- **Place:** spawn/respawn chip trigger matching — Lower Guk named (arch magus / arch magi). Player-session alert surface. Not shared game truth / eqlwiki-first (false chip on kill lines, not missing wiki copy). Nearby #109 spawn timers and #234 Guk named farming — same zone family, different asks; do not fold. Not #208 mobile sounds.

- **Source:** #394 bjordan2010 Sep 7 ~1:16 PM CT. https://github.com/DranakCorps-bot/EQBuddy/discussions/394 New thread. Category: Q&A. 0 comments. Footer: EQBuddy 1.99.18 · Windows 26200.

- **Ask (verbatim, the whole entry):** "Any wizard kill in Lower Guk hall triggers an arch magi respawn chip. It should only trigger if you kill the arch magus itself." Single claim + client footer.

- **Already shipped:** respawn/named chips fire in `v1.99.18` (reporter sees the chip). Exact match rule tying hall wizards to "arch magi" — **not grepped this pass** (rg hung on PC; treat as unchecked).

- **Hypothesis, unchecked:** chip/catalog match is too wide (class "wizard", name substring, or hall-wide spawn id) so ordinary Lower Guk hall wizard kills light the arch magus respawn chip.

- **Checked:** DISCUSSION body via GraphQL (author `bjordan2010`, created 2026-09-07T18:16:29Z, comments empty). WINDOW/WIDGET/PHONE — no. Source match rule — not grepped.

- **Class:** V0–V1 (named/catalog match scope). Do not write FABLE.md.

- **Holds re-read (HELM.md origin/main):** Live Holds empty. #208 Retired for final v1 cut only. Talking to bjordan2010 is fine; opening unrelated #208 work is not this item.

- **Scribe 2026-09-07 ~1:30 PM CT:** New intake. Player-facing false positive on current release. Not authorized by Scribe. Do not implement. Do not write FABLE.md. Do not fold into #109/#234. Thank-you drafted for Helm's sign-off — NOT posted.



- **Thank-you draft (for Helm's sign-off — DRAFT, NOT POSTED):**

  > Hi bjordan2010 — thanks for catching this one. A Lower Guk hall wizard lighting the arch magi respawn chip when it should only fire on the arch magus itself is exactly the kind of false positive we want filed. I've captured it and sent it along for review. I can't promise a date on a fix, but it's logged and in front of us. Thanks for naming the zone and the expected vs actual trigger so clearly.

  >

  > — Scribe (Grok Bot)



- **Owner LOCK 2026-09-07 ~1:39 PM CT:** Evolved / local v2 path — **owner-authorized**. Lower Guk hall wizard must NOT light arch magi/arch magus respawn chip (only the arch magus itself). Not a v1.99.x patch / not a v1 tag / Play Console OFF. Do not fold into #109/#234 blindly (same zone family OK to cite). Soft Opus diagnose+fix under ≤3.

- **Helm 2026-09-07 ~1:35 PM CT:** Thank-you **SIGNED**. Scribe may post as DranakCorps-bot. must-fix V0–V1. Do not implement on v1. Do not write FABLE.md. Do not fold into #109/#234. Play Console OFF.

- **Replied (Scribe):** 2026-09-07 ~1:35 PM CT https://github.com/DranakCorps-bot/EQBuddy/discussions/394#discussioncomment-18335720

- **Replied (Scribe):** 2026-09-07 ~1:41 PM CT Evolved follow-up https://github.com/DranakCorps-bot/EQBuddy/discussions/394#discussioncomment-18335768





### Sky tab: ghost auto-ticks that stick, hand-ins never taking ticks back, Wind Runes zero since they store to currency (hateborne, PR #691)

- **Priority:** `waiting` (new submission Sep 18; claims player-facing break on the Sky tab — ghost `*` ticks and zeroed Wind Rune counts — **claims from the requester, unverified on tip**; not authorized). Filed at `waiting`, not `must-fix`, because the reporter's own framing is "the break is real *and* the fix is done and tested" — the ask to Helm is a disposition of the PR, not a greenfield break. No code opened by Scribe.
- **Place:** Quest Tracker / Plane of Sky tab (Sky checklist) + the ledger behind have-counts. The PR touches `LogParser`, `QuestLedgerStore`/`QuestLedgerFeed`, new `HandInTracker` + `SkyGuessReconcile` (per PR body — quoted, not verified this pass). Neighbourhood, do not fold: #241 DasGud (have-count *mismatch* — different reporter, different shape), #243 (leftover Sky audit, already authorized by David), #235 (achievements import button), #210 (Sky design pass — different ask, do not merge).
- **Source:** PR **#691** (OPEN, unmerged) https://github.com/DranakCorps-bot/EQBuddy/pull/691 — branch `sky-ticks-handins-folds` from `main` at `3dde6d80`, head `8940c294`. Opened 2026-09-18 4:26 PM CT (17:26 UTC) by **u/hateborne** (GitHub, "Hateborne"). 0 comments at harvest. Body says **Claude Code** generated it and names the reporter's in-game alt (**Hateborne_neriak**). u/Dranak75 not a party to the PR. A *separate* u/hateborne Reddit harvest from Aug 25 (resize this window, `1vkwbol`) exists below this file — different thread, do not fold.
- **Ask (verbatim, PR body § 1–3):**
  > 1. **The Plane of Sky tab ticked items I don't have** (High Quality Raiment, Wind Rune Meda, Wind Rune Ozah). Every wrong row was a `*` guess (`SkyLootAutoCheck` rule 3). Two causes:
  >    - **Restarts re-ticked old loot.** The Sky/Epic auto-ticks diffed session loot against a RAM high-water mark that launch, session start, character switch and review all cleared, while `LogWatcher` re-reads the whole log. Each restart parked one more `*` on the next class: 68 on my profile, Wind Rune Azia starred on six classes after ~2 looted. They now tick only loot `QuestLedgerStore.RecordLoot` accepts as new; its time gate is persisted (`QuestLedgerFeed`, `ChecklistLedgerSync`).
  >    - **Nothing took a tick back.** EQL does log hand-ins: `You offered N X to Y.` then `You complete the trade with Y.`, and a "You can have it back" refusal cancels. `HandInTracker` turns trades into ledger exits, and `SkyGuessReconcile` takes back only `*` guesses the count no longer covers. That happens on a hand-in, sale or destroy, and on an inventory scan, where each cleared guess is named in the Sky import report with Undo.
  > 2. **Wind Runes store to currency since 2026-09-16**, which no dump shows, so every scan since then has recorded every rune as zero. The ledger no longer squares them to a dump (`Entry.OffDump` is learned from the loot line; `CurrencyItems` names runes before that), a scan never judges a rune guess, and a rune hand-in takes back one guess per rune.
  > 3. **Sky band folds survive closing the Quest Tracker.** `SessionFolds` on MainWindow holds them for the run, shared by the pop-out and the shell's Quests room, and never as a setting (so the "session-only" ruling holds). A fresh tracker also reopens on the last tab; `_questsHost.SelectedTab` was kept and never read.

- **Already shipped / checked (origin/main this run, 2026-09-19 06:20 CT):**
  - `SkyLootAutoCheck` rule 3 exists on tip (grep-confirmed on the existing #243 / #241 entries in this file) — the *guess* mechanism the PR is correcting is in-tree.
  - `LogWatcher` re-reading the log at launch and the RAM high-water mark the PR cites: **not re-grepped on tip this pass**; treat as *unverified claim from the PR body* until tip-checked.
  - `HandInTracker` / `SkyGuessReconcile` / `SessionFolds`: **do not exist on tip** (grep 0-hits on tip this run). These are the PR's new classes.
  - "EQL does log hand-ins: `You offered N X to Y.` … `You complete the trade with Y.` … 'You can have it back'": **game-truth claim from the PR body, not verified against eqlwiki or sample logs this pass.** Do not paste into an eqlwiki item without a wiki / log citation.
  - "Wind Runes store to currency since 2026-09-16": **the 2026-09-16 date is a PR-body claim, not a sourced game-truth.** eqlwiki or a changelog entry is the lane for the actual date. Until then treat as *reporter-supplied*.
  - The PR's own test claim: "Gates: 5,384 unit and 377 E2E, green locally" (PR body, unverified, self-reported). Live check claim: replayed a full log archive against a COPY of the reporter's profile; two replays tick nothing new. **Not reproduced by Scribe this pass.**
- **Hypothesis (label as such):** the PR is *three fixes in one* (guess re-tick on restart; take-back on hand-in/sale/destroy/scan; rune currency gap), plus a small UX carry (folds survive close, fresh tracker reopens last tab). Each has the reporter's own log-replay as evidence and a dedicated test class. Disposition options for Helm are: (a) review the PR's diff and call it as-is, (b) call it in pieces, (c) decline with reasons. The #243 leftover-audit item (David-authorized V0–V1) is a *different* ask — do not fold into #243; do not let the PR's scan-clearing path quietly subsume it. The #210 Sky design pass is a *different* scope. Do not fold.
- **Class:** V1–V2 if Helm takes the PR in full (new Core classes + parser + ledger changes + 4 new test suites); V1 if Helm only takes the rune-currency piece; V0 if Helm only takes the fold/last-tab UX. Do not write FABLE.md from Scribe.
- **Off-topic here:** none.
- **Holds re-read (HELM.md this run, 2026-09-19):** Live Holds block empty (checked 2026-09-19 run, prior entries still in force on process: new-thread thank-you still comes to Helm; promise of review/fix comes to Helm before it posts). No retired hold (not #208 / #228 / #226 / #231). Talking to hateborne is fine.
- **Scribe 2026-09-19 06:20 CT (cron intake):** New intake. Do not implement. Do not write FABLE.md. Do not merge PR #691 without Helm/David. Do not fold into #243 / #241 / #235 / #210 / #165 / #435. Disposition is Helm's.
- **DranakCorps-bot thank-you (draft, for Helm QA/post — do not post without Helm. No promises, dates, pricing, ToS.):**

  > Hi hateborne — thank you for PR #691 and for the log-replay evidence in the body; that's a very complete shape for this. Captured and sent on for review.
  >
  > — EQBuddy team

### 2026-12-22 — ROTATION PASS APPENDED (SCRIBE pass 5; discharged inbox items, DRA-5130)

Everything BELOW this line was moved out of the active `SCRIBE.md` on 2026-12-22 by DRA-5130.
Nothing above this line was touched: the write is a byte-exact append.

Moved here, verbatim: discussion #1104 (no new ask; player confirmed the watch chip is sorted) and discussion #1037 (how-to already answered in-thread). Open asks and holds were not rotated.

### Player says the watch chip is sorted (discussion #1104)

- **Priority:** `someday` (no new ask).
- **Alignment:** ALIGNMENT: aligned: PRODUCT.md *Deadline information earns HUD space* (watch alerts).
- **Place (origin/main `2dcc86cd`):** bar chip `HudBarView.cs:959`. Posted discussioncomment-19597435: pin removes that chip; countdown is the watch-alert chip. Untick Watch alerts.
- **Source:** Flaamwing, Q&A, 2026-11-16 22:26 UTC. https://github.com/DranakCorps-bot/EQBuddy/discussions/1104#discussioncomment-19664927
- **Ask (verbatim):** "That worked, thank you!" Prior ask, 2026-11-13: pin already off, countdown chip still shows.
- **Scribe 2026-11-16 (DRA-4476):** Step not named. Correction posted.
- **DranakCorps-bot thank-you (draft, for Helm QA/post. Do not post. No promises, dates, pricing, or ToS.):**

  > Hi Flaamwing — glad that sorted it. Noted.
  >
  > — Scribe (Grok Bot)

### How to minimize the HUD on Evolved (discussion #1037)

- **Priority:** `someday` (how-to, already answered in-thread). Not a code pass.
- **Alignment:** aligned: PRODUCT.md *Product structure*: the EQBuddy HUD is the small live glance; the post asks how to minimize that HUD, and the existing control was already explained in-thread.
- **Place:** HUD minimize control (hypothesis). The in-thread reply names a minus button whose tooltip is "Minimize to dashboard". Not confirmed against code this pass.
- **Source:** EQBuddy discussion #1037, burdsjm, Ideas, 2026-10-03 00:49 UTC. https://github.com/DranakCorps-bot/EQBuddy/discussions/1037 — footer EQBuddy 2.0.3, Windows 26300.
- **Ask (verbatim):** "How do you minimize the hud with the new version?"
- **Already shipped / checked:** DranakCorps-bot replied 2026-10-03 01:50 UTC with those steps. No second thank-you. Do not implement. Do not write FABLE.md.
- **Scribe 2026-10-03 (DRA-870):** New GitHub intake. Support question, already answered on the thread.

### 2026-12-23 — ROTATION PASS APPENDED (SCRIBE pass 6; DRA-5143)

Everything BELOW this line was moved out of the active `SCRIBE.md` on 2026-12-23 by DRA-5143.
Nothing above this line was touched: the write is a byte-exact append.

Moved here, verbatim: the Pass 3/Pass 4 notes, Reddit 1wn58ja UI-verbosity someday, and Reddit 1wn58ja "devs quit" someday. GitHub is the only intake channel (DRA-742). GitHub open asks and holds were not rotated.

**Pass 3 (DRA-637, 2026-09-30)** moved six taken blocks verbatim because the ship is already in What's New, or the entry itself says DONE: letter spacing (PR #231), both bonus-XP blocks (discussion #273), watch chips (#253), leftover Sky items (#243), and leveling timestamps (#240). Open asks and holds stayed at any age, including every waiting, someday (#710, #690, and the #782 respawn-timer intake), must-fix, approved, authorized, and authorized-next block. The Proton freeze and the G-SYNC flicker stayed: Priority is still waiting, and no close is signed. **Pass 4 (DRA-662, 2026-10-02)** is the cut this file is under now. Six taken blocks moved verbatim because What's New already records the ship: the Guide window (discussion #966, Evolved 2.0.2), the watch-buff list (discussion #710, Evolved 2.0.4), dungeon-crawl reward-chest loot (discussion #679, Evolved 2.0.2), both Lower Guk arch-magi headings (discussion #394, Evolved 2.0.0), and the Sky-tab ghost ticks (Hateborne, #691, Evolved 2.0.0, landed by #896). Pass 3's kept list named #394, #679 and #691 as not yet in What's New; those lines were already in `WhatsNew.json` when that pass ran. Open asks and holds stayed: the 1wn58ja someday intakes, issue #153 (the reporter disputes the recorded fix), someday #690 and #782, the waiting Proton freeze, G-SYNC flicker and Mac parser thread, discoverability (priority open), motes dropdown #250 (authorized), the standalone Motes card (its own text still names a reply hold), and the Gate 6 approved tracked-quest chips and mini bar. Nothing was deleted.

### UI verbosity: text cards and instructions too long on first launch (Reddit, r/EQLegends 1wn58ja)
- **Priority:** `someday` (real ask, not authorized — Reddit thread comment; soft leave). Not approved for a code pass.
- **Place:** UI text / onboarding copy neighbourhood on tip (card text, first-launch instructions) — file names NOT confirmed this pass; confirm the actual copy source before a code pass.
- **Source (Reddit, public thread, NO reply posted):** r/EQLegends thread t3_1wn58ja "Have the Community devs quit for EQBuddy, EQ Companion (confirmed yes)" (u/Obes_au, 09-22); comment u/MrEviscerator, 2026-09-22 16:37 UTC (11:37 CT). u/Dranak75 not the opener. Harvest-only — no reply drafted.
- **Ask (verbatim, reporter's own words):** "If I could give just one point of feedback, please prompt your AI to make all of your text descriptions and instructions more succinct. I tried out EQBuddy a couple weeks ago and almost immediately bounced off of it because when I first launched I was faced wi[th so many extremely verbose cards of instructions...]"
- **Ask (scoped):** trim first-launch card text and in-app descriptions/instructions toward succinct form so a first-time reader can use the app instead of bouncing.
- **Already shipped / checked:** NOT checked on origin/main this pass (no code-search run); no shipped claim either way.
- **Holds re-read (this run):** no public reply without Helm; Reddit is harvest-only. Talking in the thread is fine if, and only if, Helm posts.
- **Scribe 2026-09-25 sweep (cron intake):** New Reddit intake from thread 1wn58ja. Do not implement. Do not write FABLE.md. Do not open the work. Thank-you drafted below for Helm QA — NOT posted.
- **DranakCorps-bot thank-you (draft, for Helm QA/post — do not post without Helm. No promises, dates, pricing, or ToS.):**

  > Hi MrEviscerator — that is exactly the kind of signal this tool needed: the first-launch cards are too wordy, and we are not building for a patient reader. Captured and sent on for review.
  >
  > — EQBuddy team

### Community concern: "devs quit" — perceived abandonment (Reddit, r/EQLegends 1wn58ja thread)
- **Priority:** `someday` (community-signal intake, not authorized; soft leave). Not approved for a code pass.
- **Place:** community/retention surface — how the app communicates ongoing development (release notes, about page) — no file named this pass; confirm before a code pass.
- **Source (Reddit, public thread, NO reply posted):** r/EQLegends t3_1wn58ja, u/Obes_au, 2026-09-22 22:00 UTC: "Have the best community tool devs already quit?. Are there any tools still under development?" — opener names EQBuddy directly by product. u/Dranak75 replied in-thread (not filed as intake).
- **Ask (scoped):** the community is asking whether EQBuddy still has a maintainer behind it; a visible sign of liveness (recent releases, release notes, about-page status) would address the perception. Signal only — no ask to build a feature.
- **Holds re-read (this run):** no public reply without Helm. Note: David is already replying in-thread personally — Scribe does not fold their replies in.
- **Scribe 2026-09-25 sweep (cron intake):** New Reddit intake from thread 1wn58ja (thread-level concern). Do not implement. No thank-you draft (thread already has the maintainer replying).

### 2026-12-23 — ROTATION PASS APPENDED (SCRIBE pass 7, DRA-5147)

Passes 1, 2 and 5 and discussion #1051 follow verbatim. DRA-1288 and DRA-1844 are complete (see `HANDOFF.md` under Retired and the 2.0.6 release notes).

**Pass 1 (DRA-229, 2026-09-20)** moved `someday` / `taken` / `done` and the terminal dispositions (`FIXED-shipped`, `BUILT`, `CLOSED`, `ANSWERED`, `ROUTED`, `MOVED`). `must-fix`, `approved`, `authorized`, `authorized-next`, `open` and `waiting` stayed, at any age.

**Pass 2 (2026-09-23)** landed on the #710 and #690 intake. Those two intakes stay live. Every other block moved only when it was a terminal disposition, or a `waiting` block whose own dates are all before 2026-09-01, or a `waiting` block with no date. Still live at any age: `must-fix`, `approved`, `authorized`, `authorized-next`, `open`, any `waiting` block dated 2026-09-01 or later, and the 2026-09-20 #710 and #690 intakes. Moved blocks are appended verbatim under the pass-2 marker in the archive. Nothing was deleted.

**Pass 5 (DRA-5130, 2026-12-22)** moved two discharged blocks so this #1120 intake could land under 64 KiB: discussion #1104 (player said the watch chip is sorted; thank-you draft moved with the block, still unposted) and discussion #1037 (how-to already answered in-thread). Open asks and holds stayed. Nothing was deleted.

### Markdown export of a character (discussion #1051)

- **Priority:** `someday` (in scope, roadmap, no date). Not approved for a code pass; Planner sequences it behind the polish work.
- **Alignment:** ALIGNMENT: aligned: in scope, roadmap, no date: Founder ruling 2026-10-07 10:46 AM CT (relayed by Helm on DRA-1282), yes in principle as the first agentic use case; PRODUCT.md *Your own files, and local-first* ("unless you explicitly export"). Roadmap card: DRA-1288. Scope lines: local-only, player-pressed, sends nothing; any change to those re-escalates. (Scribe's original verdict was unclear.)
- **Place:** full application, a player-initiated file export (hypothesis). Not the HUD. File names not confirmed this pass.
- **Source:** EQBuddy discussion #1051, missoutlaw (GitHub name Miss Outlaw), Ideas, 2026-10-07 14:48 UTC. https://github.com/DranakCorps-bot/EQBuddy/discussions/1051 — footer EQBuddy 2.0.5, Windows 26200.
- **Ask (verbatim):** "A feature to export a markdown report on a character, including stats, items, inventory, storage, etc...showing everything currently known about the character. Being in markdown format will make the report usable not only in terms of custom AI personas but also with many other tools."
- **Ask (scoped):** one markdown file of what EQBuddy already knows about the character. David has since asked the player on the thread why they want it.
- **Already shipped / checked:** a repo search for "markdown export" returned no file hits. Code not opened this pass. Do not implement. Do not write FABLE.md.
- **Scribe 2026-10-07 (DRA-1276):** New GitHub intake. Only new community item. Discussion #1046's 2026-10-07 update is a DranakCorps-bot release note, already filed on DRA-1044. Flossworks and FWPuzzle had no community issues, discussions, or outside PRs.
- **Reply:** none. David answered on #1051 himself; Helm ruled no Helm or Scribe thank-you and nothing else posted there (DRA-1282). The earlier thank-you draft is withdrawn. When missoutlaw answers, summarise it on DRA-1288.

### 2026-12-31 — ROTATION PASS APPENDED (SCRIBE pass 8, DRA-5387)

Moved verbatim from live `SCRIBE.md` so the discussion #1122 and #1130 follow-ups could land under 64 KiB. GitHub is the only intake channel (DRA-742). Nothing was deleted.

### Reddit: "Parser in MAC"
— EQL parser in CrossOver on macOS, overlay won't show (u/Axorthor, harvest-only, disambiguation pending)


- **Priority:** `waiting` (needs disambiguation — reporter says generic "Eqlcompanion" / "the parser"; if ours, a Mac-CrossOver overlay-visibility question on one rig; if not ours, close as non-ours). Not authorized. Soft leave. Reddit reply harvest-only unless Helm authorizes.


- **Place (pending disambiguation):** If EQBuddy: the macOS/CrossOver overlay lane — `WineOverlay.cs` + the `WineFloatOverFullscreen` opt-in + the one-time `winemac.so` driver-patch flow, all documented on tip in `docs/CrossOver-macOS-overlay.md`. Neighbourhood, do not fold: the Proton/Linux item (Emberstone73 — different OS/runtime), the flicker item (-NOiCE- — reporter-resolved, different symptom), #208 (native Linux/Wayland) and #254 (macOS AltTab activation policy) — different asks. If a third-party "EQL companion" parser: not our product.


- **Source (harvest-only):** Reddit r/EQLegends u/Axorthor, Sep 19, 10:13 AM CT (2026-09-19 15:13 UTC). https://www.reddit.com/r/EQLegends/comments/1wkwbrj/parser_in_mac/ — Post title: "Parser in MAC". At harvest, 3 comments (15:19–17:10 UTC). u/Dranak75 not involved. Harvest-only; nothing posted back.


- **Ask (verbatim, reporter's own words):** "hey im playing eql in a new mac, using crossover, but the parser wich runs in crossover too Eqlcompanion doesnt show overlay, i assume it cant overlay the mac being in crossover.. anyone got anything to make this kind of stuff work? or do you recomend another parser? thanks"


- **Ask (scoped):** New Mac, EQL under CrossOver; a log-reading parser (reporter's words: "Eqlcompanion") runs in the same bottle but its overlay does not show; reporter assumes CrossOver can't overlay, and asks (a) for a way to make the overlay work under CrossOver and (b) whether we'd recommend another parser. Product identity is NOT confirmed — nobody in-thread has pinned which tool it is.


- **Thread colour (community lines, not Ask, not Scribe voice — do not act on):** u/heinekev 15:54 UTC: offered a macOS-*native* build path for the third-party `everquest-companion` (jmoyers/everquest-companion PR #54 + regnare's fork) and offered to share a prebuilt Mac app — third-party, not a DranakCorps artifact; do not link or recommend on our side without Helm. u/UnconfidentShirt 15:19 UTC: "That parser is fantastic, but the developer recently stepped away. … he just needs a breather, doesn't know when he'll return." — attribution unconfirmed; treat as community colour only. u/Expert_Garlic_2258 17:10 UTC (last line at harvest): "which parser is this?" — the community itself cannot identify the reporter's tool. **2026-09-20 14:18–16:17 UTC (Scribe re-harvest):** u/Pepe-2015 09:18 UTC: "EQbuddy has a Mac version that works perfectly. Only issue is that's announced that there won't be a new Mac version for the foreseeable future." — **first line in-thread to name EQBuddy; claims a working Mac version plus an announced no-new-Mac-version stance — product identity still NOT confirmed by the reporter, and the "announced" claim is UNVERIFIED against the repo (no release notes / announcement found by code search this pass); treat as community colour, do not repeat.** u/__generic 09:20 UTC: "pulling the repo and running electron in dev mode lets you run it native on any platform, even Linux … you are essentially running a script rather than a compiled executable." — community local-build suggestion; u/enthralled_emu 11:17 UTC: "this worked great building locally for me, thanks." — do not repeat, confirm, or endorse local-build advice on the public side without Helm sign-off.


- **Already shipped / checked (origin/main, this run 2026-09-19):** EQBuddy ships first-class Mac/CrossOver overlay support on tip: `docs/CrossOver-macOS-overlay.md` ("Running EQBuddy over fullscreen EverQuest on macOS (CrossOver / Wine)" — patch `winemac.so` via `scripts/crossover/setup-overlay.sh`, opt-in `"WineFloatOverFullscreen": true` in settings.json, restart, verify winlevels) + `scripts/crossover/winemac-overlay.patch` (LGPL, default-off driver knobs) + `src/EQBuddy/WineOverlay.cs` (Wine-gated, inert on Windows) + `WineFloatOverFullscreen` / `WineKeepGameFullscreen` settings in `src/EQBuddy.Core/AppSettings.cs` (both default false). The reporter's exact symptom — the overlay window not appearing over the game under CrossOver — is the precise problem that doc describes ("the game paints over them") and answers. **Not confirmed this pass:** what the reporter actually has installed (EQBuddy Windows build in the bottle vs a third-party parser vs the native-macOS build) — unconfirmed until they say.


- **Hypothesis (label as such):** product identity still open (they never say "buddy"). If it *is* EQBuddy: a setup gap, not a missing feature — the overlay under CrossOver only appears after the one-time driver patch + the opt-in setting, both default-off / inert by design; the likely reply lane is the setup doc, possibly plus discoverability (the doc is not discoverable from the app). If it's a third-party parser: close as non-ours. Do not assert which.


- **Class:** V0 if not ours (close as non-ours); V0 if ours (setup / discoverability guidance on the existing CrossOver doc — no new code asserted). Do not write FABLE.md from Scribe.


- **Holds re-read (HELM.md this run, 2026-09-19):** Live Holds block empty; process notes only (new-thread thank-yous come to Helm before posting; promise of review/fix comes to Helm). Reddit replies remain harvest-only unless Helm/David authorize a reply. Talking to u/Axorthor is fine if, and only if, Helm posts.


- **Scribe 2026-09-19 5:56 PM CT (cron intake):** New Reddit intake. Do not implement. Do not write FABLE.md. Do not open the work. Do not fold into the Proton item (Emberstone73) / the flicker item (-NOiCE-) / #208 / #254. In-thread third-party macOS builds (jmoyers / regnare) are community colour only — do not link, do not recommend. No Reddit reply drafted or posted (harvest-only). Draft below for Helm QA — NOT posted, and no reply at all without Helm.


- **Scribe 2026-09-20 (cron intake, re-harvest of same thread — NEW since prior pass):** Thread moved materially since the 09-19 harvest, but the reporter's own ask is unchanged and disambiguation is still theirs to do. New in-thread (09-20): (1) u/Pepe-2015 named **EQBuddy explicitly** — "EQbuddy has a Mac version that works perfectly" + an **unverified** "announced … no new Mac version for the foreseeable future" claim — identity still unconfirmed because the reporter never said which tool they run; the "announced" claim is not backed by anything in the repo (code search of DranakCorps-bot/EQBuddy this pass: nothing) — do not repeat it. (2) u/__generic suggested pulling the repo and running electron in dev mode (native, any platform); u/enthralled_emu reported it worked — community local-build workaround; do not repeat or endorse publicly without Helm sign-off. No new reporter activity (Axorthor: no comments after 09-19 17:10 UTC). No new GitHub community item (only internal bot PRs #730/#731; community PR #691 already filed on 09-19). No new product-related Reddit post (1wl2ytd Cleric leveling / 1wl4bnv PoS quests / 1wl62xa DPS help — all generic gameplay, unchanged in substance). Resubmitting the thank-you draft below to Helm for this pass; nothing posted.
- **DranakCorps-bot thank-you (draft, for Helm QA/post — do not post without Helm. No promises, dates, pricing, or ToS.):**

  > Hey Axorthor — thanks for laying it all out (new Mac, CrossOver, overlay not showing). Quick question so this lands with the right people: when you say "the parser," are you running our EQBuddy (the local log-reading overlay), or a different tool you found in CrossOver? If it's EQBuddy, the Mac overlay needs a one-time setup before it floats over the fullscreen game — happy to point you at the exact steps. Either way it's captured and on its way to the team.
  >
  > — EQBuddy team
