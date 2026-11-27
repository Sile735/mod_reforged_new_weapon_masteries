# Reforged New Weapon Masteries

A **Battle Brothers** mod for **[Reforged](https://github.com/Battle-Modders/mod-reforged)** that reworks the weapon perk groups so that:

- **one-handed, two-handed and reach weapons** get *different* benefits from the same perks,
- builds can sensibly take **1, 2 or all 3** perks of a group,
- you have to decide **what kind of fighter** you want – a utility stunner, a big basher or an attrition fighter.

Every perk has a **core** effect for everyone plus a **one-handed** rider (tempo: cheap, precise, repeatable)
and a **two-handed** rider (impact: area, big hits). Some two-handed riders only work **from 2 tiles away**,
which makes the Polemace its own playstyle.

Currently reworked: **Mace**.

---

## Mace

| Tier | Perk | Core | One-handed | Two-handed | From 2 tiles (Polemace) |
|---|---|---|---|---|---|
| 2 | **Concussive Strikes** | Head hits **daze** for 1 turn | After your hit leaves a target Dazed or Staggered, your next **Knock Out** on it refunds **1 AP** and has **+15%** stun chance | When **Strike Down / Knock Over** stuns, all **adjacent enemies are dazed** | (shockwave from range) |
| 4 | **Mace Mastery** | 25% less Fatigue, Bear Down, no Polemace adjacency penalty. Stun skills: **85%** instead of always | After you stun, **+10 Melee Defense** until your next turn | Attacks on **controlled** targets ignore **+15%** armor | **Knock Over +10%** stun chance |
| 7 | **Bone Breaker** | Every hit applies **Crushed**: -5 Melee Defense, -5 Initiative per stack for the whole battle – also on stun-immune enemies | Up to **5 stacks**, each also **-3 Fatigue recovery** | Up to **3 stacks**. Hits on controlled targets **always injure**. **+20% damage** vs stun-immune | **+1 extra stack** per hit |

*Controlled* = Dazed, Stunned, Staggered, Rattled, netted, webbed, rooted or sleeping (same as Reforged's Bear Down).

### Builds

| Perks | Build |
|---|---|
| Concussive Strikes only | Polemace in the second row: shockwave dazes from reach |
| Mastery only | Net user / weapon swapper: Bear Down cashes in on allies' control |
| Bone Breaker only | One-handed + shield anchor: stacks Crushed so allies hit more often |
| Concussive + Mastery | **Utility Stunner** (1H + shield): Bash, cheap Knock Out, stun, +10 Melee Defense |
| Mastery + Bone Breaker | **Big Bonk** (2H): armor-ignoring hits and guaranteed injuries on controlled targets |
| Concussive + Bone Breaker | **Attrition Controller**: dazes, Crushed stacks, built for long fights and bosses |
| All three | **Mace Master**: shockwave stuns into injuries and crushed enemies |

---

## Requirements

- Reforged **0.9+** (with its requirements: MSU, Modern Hooks, Dynamic Perks, UPD, …)

## Installation

Download the zip from the latest [release](../../releases) and put it (unextracted) into the game's `data` folder.
Safe to add to or remove from an existing savegame.

---

## Changelog

**0.1.0**
- Mace rework: Concussive Strikes, Mace Mastery, Bone Breaker, new Crushed effect
