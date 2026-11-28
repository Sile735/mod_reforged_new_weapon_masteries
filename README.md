# Reforged New Weapon Masteries

A **Battle Brothers** mod for **[Reforged](https://github.com/Battle-Modders/mod-reforged)** that reworks the weapon perk groups so that:

- **one-handed and two-handed weapons** get *different* benefits from the same perks,
- builds can sensibly take **1, 2 or all 3** perks of a group,
- you have to decide **what kind of fighter** you want – a utility stunner, a big basher or an attrition fighter.

Every perk has a **core** effect for everyone plus a **one-handed** rider (tempo: cheap, precise, repeatable)
and a **two-handed** rider (impact: area, big hits).

Currently reworked: **Mace**.

---

## Mace

| Tier | Perk | Core | One-handed | Two-handed |
|---|---|---|---|---|
| 2 | **Concussive Strikes** | Head hits **Daze** for 1 turn | Bash and Knock Out cost **1 AP less** against **controlled** targets, and hits against them refund **25%** of the skill's Fatigue cost | When **Strike Down / Knock Over** stuns, **1 random adjacent enemy is Dazed** for 1 turn |
| 4 | **Mace Mastery** | 25% less Fatigue, Bear Down, **100% stun** with Knock Out / Knock Over / Strike Down, no Polemace adjacency penalty (as in Reforged) | After you stun, **+10 Melee Defense** until your next turn | Hits always **Daze** the target for 1 turn |
| 7 | **Bone Breaker** | Every hit adds **Crushed** for the whole battle – also on stun-immune enemies | Up to **5** Crushed stacks, and every hit also adds **Winded** (up to 5) | Up to **3** Crushed stacks. Attacks on **controlled** targets ignore **+15%** more armor |

**New status effects**
- **Crushed:** -5 Melee Defense and -5 Initiative per stack, for the rest of the battle
- **Winded:** -3 Fatigue Recovery per stack, for the rest of the battle; removed when the character uses **Recover**

*Controlled* = Dazed, Stunned, Staggered, Rattled, Netted, Webbed, Rooted, Sleeping, Disarmed or Distracted
(Reforged's Bear Down list plus Disarmed and Distracted). Hover the keyword in any perk tooltip to see the list.

**Executioner** (any weapon): +20% damage against targets that are **injured or Controlled**
(Reforged: injured, Sleeping, Stunned, Netted, Webbed or Rooted).

### Builds

| Perks | Build |
|---|---|
| Concussive Strikes only | Head-hit dazes, cheaper attacks against controlled targets (1H) or shockwave stuns (2H) |
| Mastery only | Guaranteed stuns, and Bear Down cashes in on allies' control (1H); every hit Dazes, so Bear Down is on from the second hit (2H) |
| Bone Breaker only | One-handed + shield anchor: Crushed and Winded stacks so allies hit more often |
| Concussive + Mastery | **Utility Stunner** (1H + shield): stun, +10 Melee Defense, cheaper follow-ups on stunned targets |
| Mastery + Bone Breaker | **Big Bonk** (2H): every hit Dazes, every following hit ignores +15% armor |
| Concussive + Bone Breaker | **Attrition Fighter**: dazes, Crushed and Winded stacks, built for long fights and bosses |
| All three | **Mace Master**: everything above |

---

## Requirements

- Reforged **0.9+** (with its requirements: MSU, Modern Hooks, Dynamic Perks, UPD, …)

## Installation

Download the zip from the latest [release](../../releases) and put it (unextracted) into the game's `data` folder.
Safe to add to or remove from an existing savegame.

---

## Changelog

**0.1.0**
- Executioner: +20% damage against injured or Controlled targets
- Controlled now also includes Disarmed and Distracted
- Mace rework: Concussive Strikes, Mace Mastery, Bone Breaker, new Crushed and Winded effects (with icons)
- Winded is removed when the character uses Recover
