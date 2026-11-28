# Reforged New Weapon Masteries

A **Battle Brothers** mod for **[Reforged](https://github.com/Battle-Modders/mod-reforged)** that reworks the weapon perk groups so that:

- **one-handed and two-handed weapons** get *different* benefits from the same perks,
- builds can sensibly take **1, 2 or all 3** perks of a group,
- you have to decide **what kind of fighter** you want: a utility stunner, a big basher or an attrition fighter.

Every reworked perk has a **core** effect for everyone, plus a **one-handed** rider (tempo: cheap, precise, repeatable)
and a **two-handed** rider (impact: big hits, crowd control).

Currently reworked: **Mace** (Concussive Strikes, Mace Mastery, Bone Breaker) and **Executioner**.

> All perk descriptions are rewritten in game. Hover **Controlled**, **Crushed**, **Winded** or any effect name in a
> perk tooltip to see exactly what it does.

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
| **Crushed** | −5 Melee Defense, −5 Initiative | Rest of the battle | Up to 5 stacks from one-handed maces, 3 from two-handed maces |
| **Winded** | −3 Fatigue Recovery | Rest of the battle | Up to 5 stacks, one-handed maces only. **Removed when the character uses Recover** |

Both show a small icon above the character's HP bar, and the icon flashes each time a stack is added.

### Builds

| Perks | Build |
|---|---|
| Concussive Strikes only | Head-hit dazes, cheaper attacks on Controlled targets (1H) or shockwave dazes when stunning (2H) |
| Mastery only | Guaranteed stuns and Bear Down (1H); every hit Dazes, so Bear Down is on from the second hit (2H) |
| Bone Breaker only | One-handed + shield anchor: Crushed and Winded stacks so allies hit more often |
| Concussive + Mastery | **Utility Stunner** (1H + shield): stun, +10 Melee Defense, cheaper follow-ups on stunned targets |
| Mastery + Bone Breaker | **Big Bonk** (2H): every hit Dazes, every following hit ignores +15% armor |
| Concussive + Bone Breaker | **Attrition Fighter**: dazes, Crushed and Winded stacks, built for long fights and bosses |
| All three | **Mace Master**: everything above |

---

## Controlled

A character is **Controlled** while affected by any of these effects:

**Dazed, Stunned, Staggered, Rattled, Netted, Webbed, Rooted, Sleeping, Disarmed** or **Distracted**.

This is Reforged's Bear Down list plus Disarmed and Distracted. It is used by the reworked Mace perks and by
Executioner. Reforged's Bear Down itself keeps its own list.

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
- **Tooltips:** all perk descriptions are rewritten; Controlled, Crushed, Winded and every listed effect can be hovered.

## Requirements

- Reforged **0.9+** (with its requirements: MSU, Modern Hooks, Dynamic Perks, UPD, …)

## Installation

Download the zip from the latest [release](../../releases) and put it (unextracted) into the game's `data` folder.
Safe to add to or remove from an existing savegame.

---

## Changelog

**0.1.0** – first release
- Mace rework: Concussive Strikes, Mace Mastery, Bone Breaker
- New Crushed and Winded effects, with their own icons above the HP bar; Winded is removed by Recover
- Mace Mastery (1H): +10 Melee Defense after stunning, shown in the effect row with a flash on the stun
- Mace Mastery (2H): hits always Daze; Bone Breaker (2H): +15% armor ignore against Controlled targets
- Concussive Strikes (1H): AP discount with a correct AP preview and skill selection
- "Controlled" hover keyword; Disarmed and Distracted count as Controlled
- Executioner: +20% damage against injured or Controlled targets
