# EQL Wiki AA Harvest Report

Harvested: 2026-08-06 from https://eqlwiki.com/wiki/Alternate_Advancement (MediaWiki API)

## Discovery route

- `list=embeddedin` for Template:AApage / Template:AAPage / Template:AA: **empty**
- `list=categorymembers` for Category:Alternate Advancement / Category:AAs: **empty**
- `list=search` for "Alternate Advancement": **1 hit** - the single page `Alternate Advancement` (pageid 56762, 38,550 bytes)

**eqlwiki has no per-AA pages.** The whole catalog is 19 uniform wikitables (`Name / Ranks / Cost / Description`) on that one page, sectioned as General, Archetype, one table per class (16 classes), and Special. This report parses those tables.

## Totals

- **Total abilities: 158**
  - General: 34
  - Archetype: 39
  - Class: 85
  - Per class: Bard 7, Beastlord 6, Berserker 4, Cleric 6, Druid 3, Enchanter 2, Magician 5, Monk 7, Necromancer 6, Paladin 7, Ranger 4, Rogue 6, Shadow Knight 6, Shaman 4, Warrior 7, Wizard 5

Cost and effect numbers are slash-separated per rank exactly as the wiki gives them; `?` means the wiki itself doesn't know the value (unconfirmed ranks). Nothing is invented.

## AAs with DURATION / TIMING effects

Keyword scan (case-insensitive) of effect text for: duration, extend, mesmeri, charm, root, snare, lull, buff, tick, recast, reuse, faster, haste, regen.
**31 abilities matched.** Exact effect sentences quoted; per-rank numbers pulled from each quoted sentence.

### Adamant Will (General; 4 rank(s), cost 2/4/6/9)
*Requirements: Level 1.*

- Keywords `mesmeri, charm`:
  > This passive ability grants you an additional 20/40/60/80% chance to resist charm, and 15/30/45/60% chance to resist mesmerization spells.
  - Per-rank numbers: 20/40/60/80%; 15/30/45/60%

### Circular Breathing (General; 8 rank(s), cost 2/3/4/5/6<br><small>Ranks 1–5</small>)
*Requirements: Level 1.*

- Keywords `regen`:
  > Ranks 1–4<br>This passive ability increases your endurance regeneration by 1/2/3/4 point(s).
  - Per-rank numbers: 1/2/3/4

### Energetic Attunement (General; 10 rank(s), cost 5/?/?/?/?/?/?/?/?/?)
*Requirements: Level 51/?/?/?/?/?/?/?/?/?.*

- Keywords `regen`:
  > This passive ability increases the maximum that your health regeneration can be increased with items by 2 point.

### Innate Regeneration (General; 7 rank(s), cost 1/1/1/2/3/5/5)
*Requirements: Level 1.*

- Keywords `regen`:
  > This passive ability increases your health regeneration by 1/2/3/4/5/6/7 point(s).
  - Per-rank numbers: 1/2/3/4/5/6/7

### Permanent Illusion (General; 1 rank(s), cost 5)
*Requirements: Level 1.*

- Keywords `duration, extend`:
  > This passive ability extends the duration of your beneficial illusion spells to 16.6 hours and allows them to persist when zoning.

### Quick Buff (General; 1 rank(s), cost 5)
*Requirements: Level 1.*

- Keywords `lull`:
  > It does not cast lull or pacify spells.

### Healing Adept (Archetype; 6 rank(s), cost 2/4/6/8<br><small>Ranks 1–4</small>)
*Requirements: Level 1.*

- Keywords `duration`:
  > Ranks 1–3<br>This passive ability increases the effectiveness of your instant-duration healing spells by 2/5/10%.
  - Per-rank numbers: 2/5/10%

### Healing Gift (Archetype; 6 rank(s), cost 2/4/6/8<br><small>Ranks 1–4</small>)
*Requirements: Level 1.*

- Keywords `duration`:
  > Ranks 1–3<br>This passive ability grants your instant-duration healing spells a 3%/6%/10% chance to score an exceptional heal.
  - Per-rank numbers: 3%/6%/10%

### Mass Group Buff (Archetype; 1 rank(s), cost 9)
*Requirements: Level 50.*

- Keywords `buff`:
  > This ability, when activated, doubles the mana cost of your next spell or ability that can be affected by the Mass Group Buff and causes it to land on all allies within the spell's radius.

### Mental Clarity (Archetype; 8 rank(s), cost 2/3/4/5/6/?/?/?)
*Requirements: Level 1.*

- Keywords `regen`:
  > This passive ability increases your mana regeneration by 1 points per rank.

### Pet Affinity (Archetype; 1 rank(s), cost 2)
*Requirements: level 1.<br>NOTE: This AA is not required for Quick Buff to affect your pet for single-target spells. This AA is required for "group" spells to affect your pet. Requirements: Level 1.*

- Keywords `buff`:
  > Requirements: level 1.<br>NOTE: This AA is not required for Quick Buff to affect your pet for single-target spells.

### Spell Casting Deftness (Archetype; 3 rank(s), cost 2/4/6)
*Requirements: level 1. Requirements: Level 1.*

- Keywords `duration`:
  > This passive ability reduces the cast time of beneficial spells that have a duration and an initial cast time of at least 3 seconds by 10/25/50%.
  - Per-rank numbers: 10/25/50%

### Spell Casting Reinforcement (Archetype; 4 rank(s), cost 2/4/6/8)
*Requirements: Level 1.*

- Keywords `duration`:
  > This passive ability increases the duration of beneficial spells that you cast by 5/15/30/50%.
  - Per-rank numbers: 5/15/30/50%

### Thief's Intuition (Archetype; 4 rank(s), cost 3/6/9/15)
*Requirements: Level 1.*

- Keywords `reuse`:
  > This passive ability reduces the reuse time of your Sense Traps and Disarm Traps skills by 1/3/5/5 seconds.<br><br>Final rank: grants a chance to innately sense traps when near them.
  - Per-rank numbers: 1/3/5/5

### Reaching Notes (Bard; 6 rank(s), cost 2/4/6<br><small>Ranks 1–3</small>)
*Requirements: Level 1.*

- Keywords `extend`:
  > This toggleable ability extends the radius of your beneficial area songs by 10/15/25%.
  - Per-rank numbers: 10/15/25%

### Hobble of Spirits (Beastlord; 1 rank(s), cost 5)
*Requirements: Level 30.*

- Keywords `snare`:
  > This ability, when activated, grants your pet's melee attacks a chance (with a 150% bonus) to trigger Hobble of Spirits Snare I which reduces its target's movement speed by 40% for 24 seconds.
- Keywords `duration, buff`:
  > This buff has a permanent duration and a 3 second cast time.

### Paragon of Spirit (Beastlord; 1 rank(s), cost 6)
*Requirements: Level 50.*

- Keywords `regen`:
  > Paragon of Spirit I, when activated, shares your natural attunement with all group members within a 200 foot radius, increasing health regeneration by 200 points and mana regeneration by 80 points for 0:00:36.

### Enhanced Root (Druid; 1 rank(s), cost 5)
*Requirements: Level 1.*

- Keywords `root`:
  > This passive ability reduces the chance that an NPC target entangled by your root spells will break free when struck by a non-melee attack by 50%.

### Tricksters Misdirection (Enchanter; 1 rank(s), cost 9)
*Requirements: Level 50.*

- Keywords `buff`:
  > When triggered, casts Tricksters Misdirection, a defensive proc buff lasting 1 minute, with 1 charge.

### Unbound Clarity (Enchanter; 3 rank(s), cost 0)
*Requirements: Level 12/30/50.*

- Keywords `regen`:
  > This passive increases the Enchanters mana regeneration by 2/4/6 points.
  - Per-rank numbers: 2/4/6

### Companion's Fury (Magician; 1 rank(s), cost 6)
*Requirements: Level 15.*

- Keywords `haste`:
  > Frenzied Burnout I increases your pet's armor class by 75 points, overhaste by 15%, strength by 20 points, attack power by 200 points, chance to perform a flurry of attacks on a successful double attack by 5%, and accuracy by 10%.

### Purify Body (Monk; 4 rank(s), cost 9/9/?/?)
*Requirements: Level 15.*

- Keywords `charm`:
  > Purification I, when activated, instantly cures you of up to 20 detrimental effects (excluding charm, fear, resurrection, and revival sickness).

### Rapid Feign (Monk; 3 rank(s), cost 3/6/9)
*Requirements: Level 17.*

- Keywords `reuse`:
  > This passive ability reduces the reuse time of your Feign Death skill by 1/3/5 second(s).
  - Per-rank numbers: 1/3/5

### Unbound Alacrity (Monk; 3 rank(s), cost 0)
*Requirements: Level 12/30/50.*

- Keywords `haste`:
  > Gives a passive 3/6/10% increase in your current and maximum haste value.
  - Per-rank numbers: 3/6/10%

### Dead Mesmerization (Necromancer; 1 rank(s), cost 3)
*Requirements: Level 40.*

- Keywords `mesmeri`:
  > Dead Mesmerization I, when activated, mesmerizes up to 12 level 59 or lower undead creatures within a 35 foot radius of your target for 0:00:36.

### Unbound Lethality (Rogue; 4 rank(s), cost 0<br><small>Ranks 1–3</small>)
*Requirements: Level 12/30/50.*

- Keywords `duration`:
  > Ranks 1–3<br>Gives a passive 10/15/20% bonus to the duration of all poisons.
  - Per-rank numbers: 10/15/20%

### Virulent Paralysis (Shaman; 3 rank(s), cost 3/?/?)
*Requirements: Level 51/?/?.*

- Keywords `root`:
  > This ability, when activated, pushes your target backwards then roots them in place for up to 1 minute 12 seconds with a 10 point resist modifier and a 2 second cast time.

### Living Shield (Warrior; 2 rank(s), cost 2/?)
*Requirements: Level 51/?.*

- Keywords `duration, extend`:
  > This passive ability extends the duration of your /shield ability by 12 seconds.

### Warriors Endurance (Warrior; 1 rank(s), cost 6)
*Requirements: Level 30.*

- Keywords `regen`:
  > This passive ability increases your hit point regeneration rate by 1% of your maximum health per 6 seconds.

### Improved Familiar (Wizard; 2 rank(s), cost 6/8)
*Requirements: Level 45.*

- Keywords `regen`:
  > Improved Familiar I, which when activated, triggers Summon Improved Familiar I, the physical manifestation of your familiar, increases the damage dealt by your critical direct damage spells by 3%, the casting levels of your spells by 9, your cold, disease, fire, magic, and poison resistances by 25 points, your mana regeneration by 6 points, your maximum mana by 200 points, and allows you to see invisible creatures.

### Strong Root (Wizard; 1 rank(s), cost 5)
*Requirements: Level 35.*

- Keywords `root`:
  > This ability, when activated, roots your target in place for up to 48 seconds with a 300 point resist modifier and a 2 second cast time.

## Unparseable rows

- [Special AAs] cells=['Banestrike', '2', '4', '7% & rankIV-10%', 'This passive ability improves the base damage of your melee attacks and the power of your damaging and healing abilities by 2/4/7/10%. Complete Slayer achievements to progress this ability. Requirements: Level 1.']
- [Special AAs] cells=['Class Reincarnation: Bard', '3', '6', '9', 'This passive ability increases your movement speed by 3%.', "Fading Memories: escape from NPCs up to 5 levels above you, become last on rampage lists, and gain permanent invisibility (Evader's Invisibility)"]
- [Special AAs] cells=['Class Reincarnation: Beastlord', '3', '6', '9', "This passive ability reduces your pet's attack delay by 3%", 'Bestial Fury: +100% pet proc rate for 30s']
- [Special AAs] cells=['Class Reincarnation: Berserker', '3', '6', '9', 'This passive ability reduces your endurance costs by 3%.', 'Blood Scar: gives a Blood Rune equal to 66% of your missing HP, which can go over your cap']
- [Special AAs] cells=['Class Reincarnation: Cleric', '2', '4', '6', 'This passive ability reduces the mana cost of all healing spells by 2%.', 'Divine Wrath: +50% damage and −50% cast time on any Cleric/Paladin-usable DD']
- [Special AAs] cells=['Class Reincarnation: Druid', '2', '4', '6', 'This passive ability reduces the cast time of all spells by 2%.', "Nature's Revenge: +100% damage on your thorn damage shields for 30s"]
- [Special AAs] cells=['Class Reincarnation: Enchanter', '3', '6', '9', 'This passive ability reduces the mana cost of any non-damaging detrimental spell by 3%.', 'Rune of Acceleration: next 2 spells cast instantly (2 min)']
- [Special AAs] cells=['Class Reincarnation: Magician', '3', '6', '9', 'This passive ability increases the damage of your pets by 3%', "Summoner's Rune: fully restores pet HP, mana and endurance and cures it (range 300)"]
- [Special AAs] cells=['Class Reincarnation: Monk', '2', '4', '6', 'This passive ability increases your chance to dodge by 2%.', 'Perfect Self: cures all detrimental effects and heals 50% of max HP']
- [Special AAs] cells=['Class Reincarnation: Necromancer', '2', '4', '6', 'This passive ability reduces the cost of damage over time spells by 2%.', 'Defiled Rune: spells cost HP instead of mana for 30s']
- [Special AAs] cells=['Class Reincarnation: Paladin', '3', '6', '9', 'This passive ability increases the effectiveness of incoming instant duration healing spells by 3%.', "Healing Touch: heals a friendly target, or an enemy's target, for 50% of max HP (range 100). Not in the description: a recourse that appears to give you 10% of your mana, capped at 1M"]
- [Special AAs] cells=['Class Reincarnation: Ranger', '3', '6', '9', 'This passive ability increases your chance to hit by 3%.', 'Perfect Technique: double hit chance and 100% strikethrough for 24s']
- [Special AAs] cells=['Class Reincarnation: Rogue', '3', '6', '9', 'This passive ability increases the damage of activated skill abilities by 3%. This applies to Backstab, Bash, Cleave, Dragon Punch, Eagle Strike, Flying Kick, Frenzy, Kick, Reave, Round Kick, Smite, and Tiger Claw.', 'Preparation: instantly restores 20% HP and endurance.']
- [Special AAs] cells=['Class Reincarnation: Shadow Knight', '3', '6', '9', 'This passive ability increases the damage of your casted instant duration lifetap spells by 3%.', 'Drain Touch: spends 50% of current HP and deals 100% of it as damage (range 200)']
- [Special AAs] cells=['Class Reincarnation: Shaman', '3', '6', '9', 'This passive ability reduces the mana cost of all beneficial spells that do not contain a heal component by 3%.', 'Judgement: if your DoTs left on the target would deal more than its remaining HP, they all land at once (range 200)']
- [Special AAs] cells=['Class Reincarnation: Warrior', '2', '4', '6', 'This passive ability reduces incoming melee damage by 2%.', 'Thrash: 4 primary-hand combat rounds on everything within 40 ft']
- [Special AAs] cells=['Class Reincarnation: Wizard', '2', '4', '6', 'This passive ability reduces the mana cost of direct damage spells by 2%.', 'Rune of Twincast: twincasts your next 2 DD spells (2 min window)']
- [Special AAs] cells=['Race Reincarnation: Barbarian', '3%', '6%', '9%', 'This passive ability reduces incoming cold damage by 3%.']
- [Special AAs] cells=['Race Reincarnation: Dark Elf', '3', '6', '9', 'This passive ability reduces incoming fire damage by 3%.']
- [Special AAs] cells=['Race Reincarnation: Dwarf', '10', '20', '30', 'This passive ability increases your chance to resist fear spells by 10%.']
- [Special AAs] cells=['Race Reincarnation: Erudite', '+2 Mana gen', '+4 Mana gen', '+6 Mana gen', 'This passive ability increases your mana regeneration by 2.']
- [Special AAs] cells=['Race Reincarnation: Froglok', '+1 HP gen + 10% Jump Power', '+2 HP gen + 20% Jump Power', '+3 HP gen + 30% Jump Power', 'This passive ability will increase your jump power by 10% and your hitpoint regeneration by 1.']
- [Special AAs] cells=['Race Reincarnation: Gnome', '10%', '20', '30', 'This passive ability grants you an additional 10% chance to resist charm and mesmerization spells.']
- [Special AAs] cells=['Race Reincarnation: Half Dark Elf', '10%', '20', '30', 'This passive ability will increase the range of your tracking and map awareness by 10%.']
- [Special AAs] cells=['Race Reincarnation: Half Elf', '3', '6', '9', 'This passive ability increases your base stat caps and all resists by 3.']
- [Special AAs] cells=['Race Reincarnation: Halfling', '15%', '30', '45', '| This passive ability will mitigate the effects of any negative movement speed effect by 15%.']
- [Special AAs] cells=['Race Reincarnation: High Elf', '3', '6', '9', 'This passive ability reduces incoming magic damage by 3%.']
- [Special AAs] cells=['Race Reincarnation: Human', '5', '10', '15', 'This passive ability increases your base stat caps by 5.']
- [Special AAs] cells=['Race Reincarnation: Iksar', '+2 HP Gen +5 AC', '+4 HP Gen +10 AC', '+6 HP Gen +15 AC', 'This passive ability increases your hitpoint regeneration by 2 and your base armor class by 5.']
- [Special AAs] cells=['Race Reincarnation: Kerran', '+2 END gen +10 Safe Fall', '+4 END gen  +20 Safe Fall', '+6 END gen  +30 Safe Fall', 'This passive ability will increase your endurance regeneration by 2 and grants an additional 10 points to your Safe Fall skill.']
- [Special AAs] cells=['Race Reincarnation: Ogre', '10%', '20%', '30%', 'This passive ability increases your chance to resist any stun by 10%.']
- [Special AAs] cells=['Race Reincarnation: Troll', '+3 HP gen', '+6 HP gen', '+9 HP gen', 'This passive ability increases your hitpoint regeneration by 3.']
- [Special AAs] cells=['Race Reincarnation: Wood Elf', '10', '20', '30', 'This passive ability will increase the range of your spells and ranged attacks by 10 units.']
- [Special AAs] cells=['Reincarnation: Class Completionist', '1', '2', '3', 'This passive ability increases the damage of your melee by 1%. You can raise your rank in this ability by completing all Class Reincarnations.']
- [Special AAs] cells=['Reincarnation: Race Completionist', '1', '?', '?', 'This passive ability increases your maximum hitpoints by 1%. You can raise your rank in this ability by completing all Race Reincarnations. Requirements: Level 1.']
