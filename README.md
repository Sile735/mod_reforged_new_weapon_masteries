# Reforged New Weapon Masteries

A **Battle Brothers** mod for **[Reforged](https://github.com/Battle-Modders/mod-reforged)** that reworks the weapon perk groups so that:

- **one-handed and two-handed weapons** get *different* benefits from the same perks,
- builds can sensibly take **1, 2 or all 3** perks of a group,
- you have to decide **what kind of fighter** you want: a utility stunner, a big basher or an attrition fighter.

Every reworked perk has a **core** effect for everyone, plus a **one-handed** rider (tempo: cheap, precise, repeatable)
and a **two-handed** rider (impact: big hits, crowd control).

Currently reworked: **Mace** (Concussive Strikes, Mace Mastery, Bone Breaker), **Hammer** (Rattle, Hammer Mastery,
Ironbreaker) and **Executioner**.

> All perk descriptions are rewritten in game. Hover **Controlled**, **Crushed**, **Winded**, **Steadfast** or any
> effect name in a perk tooltip to see exactly what it does.

---

## Mace

| Tier | Perk | Core | One-handed | Two-handed |
|---|---|---|---|---|
| 2 | **Concussive Strikes** | Head hits **Daze** for 1 turn | Bash and Knock Out cost **1 AP less** against **Controlled** targets, and hits on them refund **25%** of the skill's Fatigue cost | When **Strike Down / Knock Over** stuns, **1 random adjacent enemy is Dazed** for 1 turn |
| 4 | **Mace Mastery** | 25% less Fatigue, Bear Down, **100% stun** with Knock Out / Knock Over / Strike Down, no Polemace adjacency penalty | After you stun, **+10 Melee Defense** until your next turn | Hits always **Daze** the target for 1 turn |
| 7 | **Bone Breaker** | Every hit adds **Crushed** for the whole battle, also on stun-immune enemies | Up to **5** Crushed stacks, and every hit also adds **Winded** (up to 5) | Up to **3** Crushed stacks. Attacks on **Controlled** targets ignore **+15%** more armor |

### What changed compared to Reforged

| Perk | Reforged | This mod |
|---|---|---|
| **Concussive Strikes** | Head hits stun (2H), or daze (1H) and stun an already dazed target | Head hits daze for everyone; separate 1H tempo and 2H shockwave riders |
| **Mace Mastery** | 25% less Fatigue, Bear Down, 100% stun, no Polemace penalty | Same core, plus the 1H Melee Defense and 2H Daze riders |
| **Bone Breaker** | Chance (1H 50%, 2H 100%) to inflict an injury on stunned, netted, webbed, rooted or sleeping targets | No injury mechanic; Crushed and Winded stacks instead, 2H armor ignore against Controlled targets |

### New status effects

| Effect | Per stack | Duration | Notes |
|---|---|---|---|
| **Crushed** | −5 Melee Skill, −5 Initiative | Rest of the battle | Up to 5 stacks from one-handed maces, 3 from two-handed maces |
| **Winded** | −3 Fatigue Recovery | Rest of the battle | Up to 5 stacks, one-handed maces only. **Removed when the character uses Recover** |

Both show a small icon above the character's HP bar, and the icon flashes each time a stack is added.

### Builds

| Perks | Build |
|---|---|
| Concussive Strikes only | Head-hit dazes, cheaper attacks on Controlled targets (1H) or shockwave dazes when stunning (2H) |
| Mastery only | Guaranteed stuns and Bear Down (1H); every hit Dazes, so Bear Down is on from the second hit (2H) |
| Bone Breaker only | One-handed + shield anchor: Crushed and Winded stacks so the enemy hits less often and tires |
| Concussive + Mastery | **Utility Stunner** (1H + shield): stun, +10 Melee Defense, cheaper follow-ups on stunned targets |
| Mastery + Bone Breaker | **Big Bonk** (2H): every hit Dazes, every following hit ignores +15% armor |
| Concussive + Bone Breaker | **Attrition Fighter**: dazes, Crushed and Winded stacks, built for long fights and bosses |
| All three | **Mace Master**: everything above |

---

## Hammer

Two-handed hammers were already the strongest hammers. The rework makes **one-handed hammers** and the **Polehammer**
worth playing without making two-handed hammers stronger. It does this without separate one-handed / two-handed
riders: the rules themselves favor weapons that attack often and use Destroy Armor or Demolish Armor.

A **Full Armor Break** = a hammer hit takes a head or body armor piece with at least **150 maximum durability** down to 0.
That covers noble footmen and up, orc warriors, Fallen Knights and Heroes, the heavier Ancient Dead, brigand
marauders and leaders - but not common brigands, goblins, militia or beasts (whose toughness is not an armor item).
Lighter pieces, and pieces that were already at 0, don't count. It plays its own sound (an impact with a ringing bell).
In game, "Full Armor Break" can be hovered in the Rattle and Ironbreaker tooltips.

| Tier | Perk | Effect |
|---|---|---|
| 3 | **Rattle** | Hammer hits apply **Rattled** (−3 Reach), **up to 2 stacks**, until the end of the target's next turn. Each hammer attack that hits, including attacks of opportunity and **Rebuke** counterattacks, grants **Steadfast** (−5% damage taken per stack, up to **4** stacks, until your next turn). A full armor break with **Destroy Armor** or **Demolish Armor** grants **2** stacks instead of 1. |
| 4 | **Hammer Mastery** | 25% less Fatigue; Destroy Armor and Demolish Armor deal **+33%** armor damage and apply **Dented Armor**; **Demolish Armor costs 1 AP less**; no Polehammer adjacency penalty |
| 6 | **Ironbreaker** (replaces Deep Impact) | After a full armor break, your next **Batter** (not the Polehammer's), **Destroy Armor**, **Demolish Armor**, **Shatter**, **Pummel** or **Split Shield** costs **3 AP less**, deals **50%** damage and builds **50%** Fatigue. Once per turn. Also triggers on attacks of opportunity and **Rebuke** counterattacks; the discount then waits for your next turn. Two-handed hammers gain **Pummel**, and **Shatter** gets **+5%** chance to hit. |

### What changed compared to Reforged

| Perk | Reforged | This mod |
|---|---|---|
| **Rattle** | Hits apply Rattled (−3 Reach) until the end of the target's turn | Rattled stacks twice; new Steadfast self-buff |
| **Hammer Mastery** | Also Shatter +5% and Pummel for two-handed hammers | Shatter +5% and Pummel moved to Ironbreaker; Demolish Armor −1 AP |
| **Deep Impact → Ironbreaker** | An extra Deep Impact attack that weakens the target | Armor breaks make the next hammer skill cheaper; Pummel and Shatter +5% for two-handed hammers |

### New status effect

| Effect | Per stack | Duration | Notes |
|---|---|---|---|
| **Steadfast** | −5% damage taken | Until the character's next turn | Up to 4 stacks. Every hammer attack that hits counts, also attacks of opportunity and Rebuke counterattacks during the enemies' turns |

### How each hammer plays (9 AP)

| Weapon | Typical breaking turn | Steadfast |
|---|---|---|
| One-handed (Warhammer, Military Pick, Pickaxe) | Batter → Destroy Armor breaks → Batter for **1 AP** (half damage) = **3 hits** | 4 stacks (−20%) |
| Polehammer | Demolish Armor (5 AP) breaks → Demolish Armor for **2 AP** | 3 stacks |
| Two-handed (Two-Handed Hammer, Mallet, Skull Hammer) | Smite breaks → Shatter or Pummel for **3 AP** (half damage, full knockback / stagger) | 1 stack |

Smite is never discounted, so two-handed hammers gain control, not damage.

---

## Controlled

A character is **Controlled** while affected by any of these effects:

**Dazed, Stunned, Staggered, Rattled, Netted, Webbed, Rooted, Sleeping, Disarmed** or **Distracted**.

This is Reforged's Bear Down list plus Disarmed and Distracted. The same list is used everywhere: the Mace perks,
**Bear Down** and Executioner.

## Executioner

**+20% damage** against targets that are **injured or Controlled**, with any weapon.

Reforged only counts injured, Sleeping, Stunned, Netted, Webbed and Rooted targets, so Dazed, Staggered, Rattled,
Disarmed and Distracted targets now count as well.

---

## In game

- **Mace Mastery (1H):** while the +10 Melee Defense is active, the Mastery icon shows in the character's effect row
  and above their head, with a tooltip line about the bonus. It flashes when the stun lands, and the combat log says so.
- **AP preview:** hovering a Controlled enemy with Bash or Knock Out shows the discounted AP cost. With only enough AP
  for the discounted cost, you can still select the skill, and only Controlled enemies are valid targets.
- **Ironbreaker:** while the discount is ready, the perk icon shows in the effect row and above the character's head,
  with a tooltip line. It flashes when the armor breaks, and the combat log says so. The discounted AP cost shows on the
  skill bar.
- **Steadfast:** shown in the effect row and above the HP bar, flashes when a stack is added.
- **Armor break sound:** every full break of a 150+ armor piece by a character with Rattle or Ironbreaker.
- **Tooltips:** all perk descriptions are rewritten; Controlled, Crushed, Winded, Steadfast and every listed effect can
  be hovered.

## Requirements

- Reforged **0.9+** (with its requirements: MSU, Modern Hooks, Dynamic Perks, UPD, …)

## Installation

Download the zip from the latest [release](../../releases) and put it (unextracted) into the game's `data` folder.
Safe to add to or remove from an existing savegame.

---

## Changelog

**0.2.6**
- **Bear Down** now works against every **Controlled** target, so Disarmed and Distracted count too (one list everywhere)
- Controlled and Full Armor Break hover texts rewritten for players: shorter, with flavor

**0.2.5**
- Crushed (Bone Breaker): **−5 Melee Skill** per stack instead of −5 Melee Defense (still −5 Initiative)

**0.2.4**
- Ironbreaker tooltip shortened: the attacks of opportunity / Rebuke rule now lives in the **Full Armor Break**
  hover text

**0.2.3**
- Full Armor Break threshold lowered from 200 to **150** maximum durability, so the hammer perks also work in
  mid-game fights (noble footmen, standard bearers, Reforged squires / heralds / marauders, elite Ancient Dead)
- Armor break sound: about 5 dB louder, played a bit louder in game and 250 ms after the hit so it no longer
  overlaps the regular hit sound

**0.2.2**
- Rattle: Steadfast is now also gained from hammer hits during the enemies' turns: attacks of opportunity and
  Rebuke counterattacks
- Ironbreaker: breaks from attacks of opportunity and Rebuke counterattacks count too; the discount then waits for
  your next turn (free attacks never use it up or get halved)

**0.2.1**
- New hoverable **Full Armor Break** keyword in the Rattle and Ironbreaker tooltips, explaining exactly what counts
  (200+ maximum durability, reduced to 0); the threshold is highlighted in the perk texts

**0.2.0** – Hammer rework
- Rattle: Rattled stacks up to 2 times; new Steadfast self-buff (−5% damage taken per stack, up to 4), 2 stacks on a
  full armor break with Destroy / Demolish Armor
- Hammer Mastery: Demolish Armor costs 1 AP less; Pummel and Shatter +5% moved to Ironbreaker
- Deep Impact replaced by **Ironbreaker**: a full armor break makes the next hammer skill this turn cost 3 AP less at
  50% damage and Fatigue (not Smite or the Polehammer's Batter); two-handed hammers gain Pummel and Shatter +5%
- New armor break sound, Steadfast and Ironbreaker icons with flashes

**0.1.0** – first release
- Mace rework: Concussive Strikes, Mace Mastery, Bone Breaker
- New Crushed and Winded effects, with their own icons above the HP bar; Winded is removed by Recover
- Mace Mastery (1H): +10 Melee Defense after stunning, shown in the effect row with a flash on the stun
- Mace Mastery (2H): hits always Daze; Bone Breaker (2H): +15% armor ignore against Controlled targets
- Concussive Strikes (1H): AP discount with a correct AP preview and skill selection
- "Controlled" hover keyword; Disarmed and Distracted count as Controlled
- Executioner: +20% damage against injured or Controlled targets
