# Slow-debuff catalog report

- 32 slow spells across 21 landing lines (4 lines shared by several spells)
- cures: Curse ×3, Disease ×7, Poison ×8
- AA cures: Purify Soul, Purify Body, Purge Poison

## Shared landing lines (alert shows the range)

- 'Strands of solid music bind your body.': Largo's Assonant Binding, Largo's Melodic Binding
- 'You feel drowsy.': Drowsy, Tagar's Insects, Tigir's Insects, Togor's Insects, Turgur's Insects, Walking Sleep
- 'You feel your muscles lock.': Paralyzing Poison I, Paralyzing Poison II, Paralyzing Poison III
- 'You slow down.': Forlorn Deeds, Languid Pace, Shiftless Deeds, Tepid Deeds

## Excluded

- Aura of Marr: beneficial — a self-chosen tradeoff buff, not an attack
- Impassivity: heals its target — a Torpor-family tradeoff buff, not an attack
- Nonchalance: heals its target — a Torpor-family tradeoff buff, not an attack
- Rejuvenation: beneficial — a self-chosen tradeoff buff, not an attack
- Shackle of Bone: no cast-on-you message on the wiki page — nothing to match
- Shackle of Spirit: no cast-on-you message on the wiki page — nothing to match
- Stoicism: heals its target — a Torpor-family tradeoff buff, not an attack
- Torpor: beneficial — a self-chosen tradeoff buff, not an attack

## Verification notes

- Landing lines are wiki msg_cast_on_you fields verbatim; in-game text wins
  if they differ. Field reports welcome (#94 — Frankthetankk offered).
- 'You are slowed by the  mist of the seas.' carries the wiki's double space
  verbatim — verify against a real log line before trusting the match.
