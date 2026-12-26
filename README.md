# Reforged New Weapon Masteries

A **Battle Brothers** mod for **[Reforged](https://github.com/Battle-Modders/mod-reforged)** that reworks the weapon perk groups so that:

- **one-handed and two-handed weapons** get *different* benefits from the same perks,
- builds can sensibly take **1, 2 or all 3** perks of a group,
- you have to decide **what kind of fighter** you want: a utility stunner, a big basher or an attrition fighter.

Every reworked perk has a **core** effect for everyone, plus a **one-handed** rider (tempo: cheap, precise, repeatable)
and a **two-handed** rider (impact: big hits, crowd control).

Currently reworked: **Mace** (Concussive Strikes, Mace Mastery, Bone Breaker), **Hammer** (Rattle, Hammer Mastery,
Ironbreaker), **Dagger** (Between the Ribs, Dagger Mastery, Swift Stabs, plus Deathblow), **Axe** (Dismantle), **Cleaver**
(Cleaver Mastery, Mauler, with new Mauler injuries) and **Executioner**. The **Estoc** (two-handed dagger) counts as a Northern Dagger, two fencing swords are renamed, and the Rapier gains Reach.

> All perk descriptions are rewritten in game. Hover **Controlled**, **Northern Daggers**, **Crushed**, **Winded**,
> **Steadfast** or any effect name in a perk tooltip to see exactly what it does.

---

## Mace

| Tier | Perk | Core | One-handed | Two-handed |
|---|---|---|---|---|
| 2 | **Concussive Strikes** | Head hits against **Controlled** targets always **stun** for 1 turn | Bash and Knock Out cost **1 AP less** against **Controlled** targets, and hits on them refund **25%** of the skill's Fatigue cost | When **Strike Down / Knock Over** stuns, or when you **kill** an enemy in melee range (Polemace too, but not from 2 tiles), the enemy adjacent to it that is **closest to you is always Dazed** for 1 turn, and **all others adjacent to it** must pass a **Resolve check**, with a penalty of **25% of your Resolve**, or be Dazed too. Enemies without morale (most undead) always fail it |
| 4 | **Mace Mastery** | 25% less Fatigue, Bear Down, **100% stun** with Knock Out / Knock Over / Strike Down | After you stun, **+10 Melee Defense** until your next turn | Hits always **Daze** the target for 1 turn |
| 7 | **Bone Breaker** | Every hit adds **Crushed** (up to **5** stacks), also on stun-immune enemies | Every hit also adds **Winded** (up to 5) | A **hit to the head applies 3** Crushed stacks at once. Attacks on **Controlled** targets ignore **+15%** more armor |

### What changed compared to Reforged

| Perk | Reforged | This mod |
|---|---|---|
| **Concussive Strikes** | Head hits stun (2H), or daze (1H) and stun an already dazed target | Head hits stun Controlled targets, for everyone; separate 1H tempo and 2H shockwave riders |
| **Mace Mastery** | 25% less Fatigue, Bear Down, 100% stun, no Polemace penalty | Same core without the Polemace part, plus the 1H Melee Defense and 2H Daze riders |
| **Bone Breaker** | Chance (1H 50%, 2H 100%) to inflict an injury on stunned, netted, webbed, rooted or sleeping targets | No injury mechanic; Crushed and Winded stacks instead, 2H armor ignore against Controlled targets |

### New status effects

| Effect | Per stack | Duration | Notes |
|---|---|---|---|
| **Crushed** | −5 Melee Skill, −5 Initiative | Rest of the battle | Up to 5 stacks; a two-handed head hit applies 3 at once. **Removed when the character uses Recover** |
| **Winded** | −3 Fatigue Recovery | Rest of the battle | Up to 5 stacks, one-handed maces only. **Removed when the character uses Recover** |

Both show a small icon above the character's HP bar, and the icon flashes each time a stack is added.

### Builds

| Perks | Build |
|---|---|
| Concussive Strikes only | Head-hit stuns on Controlled targets, cheaper attacks on them (1H) or shockwave dazes on stuns and kills (2H) |
| Mastery only | Guaranteed stuns and Bear Down (1H); every hit Dazes, so Bear Down is on from the second hit (2H) |
| Bone Breaker only | One-handed + shield anchor: Crushed and Winded stacks so the enemy hits less often and tires |
| Concussive + Mastery | **Utility Stunner** (1H + shield): stun, +10 Melee Defense, cheaper follow-ups on stunned targets |
| Mastery + Bone Breaker | **Big Bonk** (2H): every hit Dazes, every following hit ignores +15% armor |
| Concussive + Bone Breaker | **Attrition Fighter**: stuns on Controlled targets, Crushed and Winded stacks, built for long fights and bosses |
| All three | **Mace Master**: everything above |

---

## Hammer

The hammer breaks heavy armor. Every hit plants your feet, the armor skills plant them twice as deep, and the armor
you crush loads up **Follow Through**, quick extra blows.

| Tier | Perk | Effect |
|---|---|---|
| 3 | **Rattle** | Hammer hits apply **Rattled** (−3 Reach), **up to 2 stacks**, until the end of the target's next turn. Each hammer attack that hits, including attacks of opportunity and **Rebuke** counterattacks, grants **Steadfast** (−5% damage taken per stack, up to **6** stacks, **each stack lasting 2 turns** on its own). **Destroy Armor** and **Demolish Armor** grant **2** stacks instead of 1. |
| 4 | **Hammer Mastery** | 25% less Fatigue; Destroy Armor and Demolish Armor deal **+33%** armor damage and apply **Dented Armor**; **Shatter +5%** chance to hit; 2-tile hammer skills that cost 6 AP cost **5** ([Reach masteries](#reach-masteries)). **Two-handed:** gain **Pummel** |
| 6 | **Ironbreaker** (replaces Deep Impact) | Counts the armor damage you deal with hammers during the battle, also with attacks of opportunity and **Rebuke** counterattacks (not with Follow Through itself). Every **120** of it grants a charge of **Follow Through**; the rest carries over to the next hit, and one big hit can grant several. Each new charge rings out with a bell. Charges stack and last until the end of the battle. |

### Follow Through (new skill, Ironbreaker)

| AP | Fatigue | Range | Effect |
|---|---|---|---|
| **1** one-handed, **3** two-handed | 5 | the hammer's (2 for the Polehammer and Halberd) | The hammer's main attack, exactly: **Hammer**, **Smite** (with its +20 damage and Stagger), **Batter** or **Sunder**, with the same damage, armor ignore, hit modifiers and sounds. If the target's **shield** stops it, it still **Staggers** and **knocks them back** one tile. Needs and spends one charge. |

Follow Through's own hits count as hammer hits like any other (they grant Steadfast and apply Rattled), but they don't
count towards the next charge. Its tooltip shows the charges and the progress to the next one. While you have charges, Ironbreaker shows
in the effect row with the count.

### What changed compared to Reforged

| Perk | Reforged | This mod |
|---|---|---|
| **Rattle** | Hits apply Rattled (−3 Reach) until the end of the target's turn | Rattled stacks twice; new Steadfast self-buff |
| **Hammer Mastery** | Shatter +5%, Pummel for two-handed hammers | Kept; the 6 AP 2-tile hammer skills (Demolish Armor) cost 5 |
| **Deep Impact → Ironbreaker** | An extra Deep Impact attack that weakens the target | Hammer armor damage charges Follow Through, a cheap copy of the hammer's main attack (1 AP one-handed, 3 AP two-handed, 5 Fatigue) that still smashes through shields |

### New status effect

| Effect | Per stack | Duration | Notes |
|---|---|---|---|
| **Steadfast** | −5% damage taken | 2 of the character's turns, per stack: each gain has its own timer, and at 6 stacks new ones replace the oldest | Up to 6 stacks (−30%). Every hammer attack that hits counts, also attacks of opportunity and Rebuke counterattacks during the enemies' turns |
## Dagger

The only two-handed dagger is the Estoc, so instead of one-handed / two-handed riders the rework supports four playstyles:
the early-game **Puncturer**, the **Duelist** with a shield, the **Assassin** who darts in and out, and the
**finisher** who sets up a Controlled target (for example with a mace) and swaps to a Qatal.

**Northern Daggers** = Knife, Dagger, Rondel Dagger, Named Dagger, Obsidian Dagger and the **Estoc** (the base game's
two-handed dagger, and its named version). Qatal Daggers and the Sword/Dagger hybrids (Notched Blade, Reforged's
Ancient Sword) don't count. Hoverable in game.

| Tier | Perk | Effect |
|---|---|---|
| 1 | **Between the Ribs** | Unchanged: **+10% damage** and **+10% armor penetration** per ally next to a surrounded target. **New:** **Puncture** costs **4 less Fatigue** per ally next to the target, never below **5**. |
| 4 | **Dagger Mastery** | Unchanged: 25% less Fatigue; Stab, Puncture, Deathblow and the Estoc's Perforate and Skewer cost 1 AP less (now listed in the tooltip). **Changed:** dagger attacks **always ignore all Reach Advantage**, attacks of opportunity included (Reforged: only against targets acting after you this round). **New:** **Stab** (Northern Daggers and the Estoc) and **Swift Stab** are more effective against armor the faster you are than your target: **+1% armor penetration and +1% damage to armor** for every **3 points of Initiative** you have over it (current Initiative on both sides; no cap, no penalty if you are slower). |
| 7 | **Swift Stabs** | After you hit an enemy with **any weapon**, your dagger attacks against it cost **1 AP less** (min 2) for the rest of the turn. **A miss doesn't end it.** Swapping to a dagger after the hit keeps it. Lost when the target dies, when you attack another target, put away your dagger, use any other skill, wait or end your turn. **Northern Daggers gain Swift Stab.** |

"Ally next to the target" counts like surrounding: allies standing next to the target other than you, not counting
stunned allies or allies holding a ranged weapon.

### Swift Stab (new skill)

| | |
|---|---|
| **Cost** | 4 AP, 20 Fatigue. Dagger Mastery lowers the Fatigue (15) but not the AP; Swift Stabs' discount lowers the AP (3) |
| **Target** | An enemy exactly 2 tiles away. Only usable while **no enemy is next to you**, and not while Rooted |
| **Effect** | Dash next to the target, ignoring Zone of Control, and strike with Stab's damage; **50% of it ignores armor** (Stab: 20%) |
| **Hit** | Dash back to your starting tile, ignoring Zone of Control |
| **Miss** | You stay next to the target |
| **Counter** | Spearwall and similar effects can push you back before you strike, as with Lunge |

### Deathblow (Qatal Daggers)

**+33% damage** and **+20% armor ignore** against every **Controlled** target. Vanilla only counted Dazed, Stunned,
Sleeping, Netted, Webbed and Rooted; Staggered, Rattled, Disarmed and Distracted now count too.

### Ghostlike (Knave)

The dash of **Swift Stab** and of the fencing swords' **Lunge** counts as movement for Ghostlike: dash next to a
surrounded enemy and the strike already gets Ghostlike's +25% damage and +20% armor ignore. Weapons above Reach 4
(the Rapier, the Estoc) still don't get Ghostlike's damage bonus, as in Reforged.

### How each dagger plays (9 AP, Dagger Mastery + Swift Stabs)

| Playstyle | Turn |
|---|---|
| Assassin (Northern Dagger) | Swift Stab hits (back) → Swift Stab hits (back): 4 + 3 AP, ends the turn out of melee |
| Assassin, after a miss | Swift Stab misses (stuck) → Stab hits → Stab: 4 + 3 + 2 AP |
| Duelist | Stab hits → Stab → Stab → Stab: 3 + 2 + 2 + 2 AP |
| Mace → Qatal | Bash hits (Dazes) → free swap → Deathblow → Deathblow: 4 + 2 + 2 AP |
| Qatal on a Controlled target | Deathblow hits → Deathblow → Deathblow → Deathblow: 3 + 2 + 2 + 2 AP |
| Puncturer, 2 allies next to the target | Puncture × 3 with a Rondel: 7 Fatigue each instead of 15 (without Mastery: 2 × 12 instead of 20) |

---

## Axe

The Axe group stays as Reforged made it, with one addition to **Dismantle** (T2):

**Smash Shield** (Reforged's name for Split Shield) used **with an axe** deals **25% more damage to shields** and
inflicts **25% more Fatigue** on the target. Rounded down; the skill's tooltip shows the boosted numbers.

| Axe | Shield damage and Fatigue | Hits to break a Heater (150) | Kite (200) |
|---|---|---|---|
| Hatchet | 8 → 10 | 19 → 15 | 25 → 20 |
| Handaxe, Crude Axe | 12 → 15 | 13 → 10 | 17 → 14 |
| Fighting Axe, Head Splitter | 16 → 20 | 10 → 8 | 13 → 10 |
| Bardiche, Longaxe | 24 → 30 | 7 → 5 | 9 → 7 |
| Woodcutter's Axe | 30 → 37 | 5 → 5 | 7 → 6 |
| Greataxe, Heavy Rusty Axe | 36 → 45 | 5 → 4 | 6 → 5 |
| Man Splitter | 42 → 52 | 4 → 3 | 5 → 4 |

The Axehammer (Hammer/Axe) counts as an axe.

---

## Cleaver

The cleaver mangles: Bleeding piles up hit after hit, and **Mauler** turns a deep enough pile into gruesome injuries
that nothing else in the game inflicts.

| Tier | Perk | Effect |
|---|---|---|
| 2 | **Sanguinary** | Unchanged: the first 2 fatalities during your turn restore **3 AP** each |
| 4 | **Cleaver Mastery** | Unchanged except: cleaver hits **no longer apply an extra Bleeding stack**. Still 25% less Fatigue, Bloodlust, half Disarm penalty, Gouge injury threshold |
| 6 | **Mauler** | Cleaver hits apply **2 extra Bleeding stacks** (Reforged: 1). When your cleaver hit leaves the target at **6**, **9** or **12+** Bleeding stacks, it suffers a random **Mauler injury** it does not have yet. Replaces Reforged's 33% injury chance at 3+ stacks. **Whips** gain **Flog**: lash one of your own brothers for 1–3 damage that ignores armor and **3 Bleeding stacks** (they never cause a morale check), and a morale check to rise to **Steady** with **75%** of your Resolve as a bonus. 4 AP, 10 Fatigue, 1–3 tiles |

Bleeding stacks only land on hits that deal at least 6 damage to Hitpoints.

### Mauler injuries

Only Mauler inflicts these. All three scale with the character's **Bleeding stacks** and do nothing without Bleeding.
They are normal temporary injuries: characters immune to injuries ignore them, and your
own brothers need days to heal them.

| Injury | Effect | Heals in |
|---|---|---|
| **Severed Collarbone** | **−2% Melee Skill** and **−2% Melee Defense** per Bleeding stack on the character (−16% when inflicted at 8 stacks, −20% at 10). No effect without Bleeding | 5–7 days |
| **Open Neck Wound** | In battle: loses **1 Hitpoint per 10 Bleeding stacks** at the end of every turn (rounded) and takes **+2% damage per Bleeding stack** from hits to the head (+20% at 10) | 3–5 days |
| **Severe Lacerations** | **−1 per 2 Bleeding stacks** (−5 at 10) to Hitpoints, Maximum Fatigue, Resolve, Initiative, Melee Skill, Ranged Skill, Melee Defense and Ranged Defense | 4–6 days |

---

## Ranged

**Hybridization** moves from the Throwing group (tier 3) to the **Ranged Combat** group at **tier 1**, works with every
ranged weapon.

| | Reforged | Now |
|---|---|---|
| Melee Skill and Melee Defense | +10% of base Ranged Skill | Same |
| Throwing attacks | +20% of current Melee Skill as chance to hit | Same |
| Bow, crossbow and firearm attacks | – | **+10%** of current Melee Skill as chance to hit, against targets up to **4 tiles** away |
| Free weapon swap, once per turn | To or from a throwing weapon | To or from **any ranged weapon** |

Brothers recruited before the update keep their old perk tree layout; new ones get the new one.

**Bloodletter's Reach**, the legendary quiver, is a bigger quiver: it holds **20** arrows instead of 10.

### Throwing

| Tier | Perk | Effect |
|---|---|---|
| 3 | **Heavy Hand** (new) | Throwing attacks deal **+1% damage per 5 Melee Skill**. Unlocks **Heavy Throw** for every throwing weapon except slings |
| 4 | Throwing Mastery | Unchanged (Reforged) |
| 5 | Opportunist | Unchanged (Reforged) |

**Heavy Throw** (new skill): the weapon's own throw (same accuracy, range and ammo) for **6 AP** and **25 Fatigue**,
with **+20% armor penetration** on top of the weapon's own, and on a hit a chance to **knock the target back 1 tile**:
**2× your Melee Skill minus the target's Ranged Defense** (almost always), then a second roll at **1× your Melee
Skill minus their Ranged Defense** to knock it back one more tile. The target flies **along the line of the throw**:
to the free tile behind it closest to that line, never more than 60° off it (never sideways), and a second push keeps
to the same line. If a knockback finds no room (every such tile taken or too high), the target is **Dazed** instead,
and one enemy blocking the way is **Staggered**: the one best in line behind the target, else a random one of the
others. Works with javelins, throwing axes, bolas and
throwing spears (not slings); a throwing spear is thrown away, and Heavy Throw aims at the target even behind a shield,
unlike the spear's own throw. No enemy gets Heavy Hand.

---

## Fencing swords

The fencing swords are the one-handed **Rapier** and the two-handed **Estoc**, plus their named versions. The base
game's one-handed Fencing Sword is renamed the **Rapier**. Since Reforged 0.10.0 the Estoc is Reforged's two-handed
fencing sword, with Sword Thrust, Skewer and Riposte.

The **Rapier** (and the Named Rapier) has **Reach 5**, up from 4, the same as the Estoc.

### Fencing sword attacks

Fencing swords hit as surely as they cut deep. On every fencing sword, for everyone who wields one:

| | Reforged | Now |
|---|---|---|
| **Sword Thrust** chance to hit | 0% | **+10%** |
| **Lunge** chance to hit | −10% | **+10%** |
| **Sword Thrust**, **Lunge**, **Riposte** Fatigue | – | **20% less** |

Enemies with fencing swords attack at +0%, as before.

### Fencer

Fencer is no longer a perk you roll or pick. It sits in the **Sword** group at **tier 7**, next to En Garde, and is
always greyed out. **Sword Mastery** grants it while you hold a fencing sword, and the tree lights it up.

It does what Reforged's Fencer does, added to the swords' own bonuses above without counting anything twice:

| | Fencer |
|---|---|
| **Perforate** | You gain the Perforate skill |
| Fatigue | **Skewer**, **Perforate** and the sword's other skills build up **20% less** Fatigue, like Sword Thrust, Lunge and Riposte |
| Chance to hit | **Skewer** gains **+10%**, like Sword Thrust and Lunge |

The Fencer special perk group is gone. Brothers who picked Fencer in an older save get the perk point back once.
The Old Swordmaster keeps their own Fencer.

### Passing Step

Sword Mastery's **Passing Step** is unlocked by a successful sword attack against an **adjacent** enemy, with any
damage type (Reforged: a cutting attack). Fencing swords, a Swordstaff's Prong used up close and the Ancient Sword's
Stab now work too. **Lunge** opens it after landing its strike.

### Tempo: Strike First

While **Riposte** is active, an adjacent enemy who attacks you in melee may be struck first:

**Chance = your Initiative + 10 − the attacker's Initiative**, from 0% up to **95%**.

The numbers are the current Initiative of both sides, as shown in battle (after armor weight, Fatigue and Tempo stacks).
On a success your counter-attack lands before their attack. If it kills them, their attack never happens. If not, they
still attack, and a miss gives no second counter-attack. Rolled once per attack, against its main target. Enemies
with Tempo and Riposte use it too.

Rarely works for slow, heavily armored brothers; an Initiative build (light armor, Skirmisher, Tempo stacks) makes it
reliable against all but the fastest enemies.

---

## Reach masteries

Reforged's Polearm Mastery lowers every 2-tile skill costing **6 AP** to **5 AP** on *any* two-handed melee weapon.
Now each mastery does this for its own reach weapons only:

| Mastery | Weapons |
|---|---|
| **Polearm Mastery** | Polearms only (Pike, Billhook, Warscythe, Swordlance, Halberd ...) |
| **Axe Mastery** | Longaxe, Poleaxe, Halberd |
| **Cleaver Mastery** | Voulge |
| **Hammer Mastery** | Polehammer, Halberd (Demolish Armor costs **5**) |
| **Mace Mastery** | Polemace |
| **Spear Mastery** | Spetum, Warfork, Swordstaff |
| **Flail Mastery** | Censer of the Diviner (Strike and Castigate cost **5**) |

**No double dipping:** a weapon of several classes (the Halberd is a Polearm, Axe and Hammer) gets the discount
only once, however many of its masteries the character has.
Poleflails are unaffected: their 2-tile skills already cost 5 AP.

### Reach weapons up close

Attacking an **adjacent** target with a 2-tile weapon skill always has **−15% chance to hit**. In Reforged, each weapon
mastery removes this penalty for its own weapons; here **no mastery does** (Polearm, Axe, Cleaver, Flail, Hammer, Mace,
Spear). This also goes for enemies. The one exception: **Spearwall** attacks never have it with
**Spear Mastery**. Reforged's separate **Crowded** penalty is unchanged.

---

## Controlled

A character is **Controlled** while affected by any of these effects:

**Dazed, Stunned, Staggered, Rattled, Netted, Webbed, Rooted, Sleeping, Disarmed** or **Distracted**.

This is Reforged's Bear Down list plus Disarmed and Distracted. The same list is used everywhere: the Mace perks,
**Bear Down**, Executioner and **Deathblow**.

## Between the Eyes

| | Reforged | Now |
|---|---|---|
| Skill cost | 2 AP | **1 AP** |
| Weapons | Melee weapons | Melee **and ranged** weapons (bows, crossbows, firearms, throwing weapons) |
| Next attack | Melee: +50% of Melee Skill as chance to hit the head, ×1.5 head damage | Same for melee; **ranged attacks: +50% of Ranged Skill**, ×1.5 head damage |

## Cheap Trick

The **Cheap Trick** skill builds **5 Fatigue** (Reforged: 10). Still costs 0 AP.

## Hook

**Hook** (Billhook, Hooked Blade) can also pull an **ally** 2 tiles away. The ally is always hooked (no hit roll), lands next to you and is **Staggered**, but never takes damage, not even from a drop.

---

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
- **Ironbreaker:** while you have Follow Through charges, the perk icon shows in the effect row and above the character's
  head, with the number of charges. It flashes when a charge is gained, and the combat log says so.
- **Steadfast:** shown in the effect row and above the HP bar, flashes when a stack is added.
- **Swift Stabs:** while the discount is on, the perk shows in the effect row, naming the enemy it applies to.
  Hovering that enemy with a dagger attack shows the discounted AP cost; the skill bar keeps the normal cost.
- **Between the Ribs:** hovering a target with Puncture shows the reduced Fatigue cost.
- **Follow Through charge sound:** an impact with a ringing bell whenever Ironbreaker grants a charge.
- **Tooltips:** all perk descriptions are rewritten; Controlled, Crushed, Winded, Steadfast and every listed effect can
  be hovered.

## Credits

- The dash-in, strike, dash-back idea behind **Swift Stab** comes from the "Hit and Run" perk of Darxo's
  [Hardened](https://github.com/Darxo/Hardened). The code here is written from vanilla's Lunge.

## Requirements

- Reforged **0.9+** (with its requirements: MSU, Modern Hooks, Dynamic Perks, UPD, …)

## Installation

Download the zip from the latest [release](../../releases) and put it (unextracted) into the game's `data` folder.
Safe to add to or remove from an existing savegame.

---

## Changelog

**0.5.3** – Reforged 0.10.0: Estoc and Fencer
- For Reforged 0.10.0, which replaced its own two-handed fencing sword with the base game's Estoc: the Épée name is gone, the two-handed fencing sword is the Estoc
- Fencer (still granted by Sword Mastery while holding a fencing sword) now does what Reforged's Fencer does: gain Perforate; Skewer, Perforate and the sword's other skills build up 20% less Fatigue; Skewer gains +10% chance to hit. Nothing counts twice with the swords' own bonuses on Sword Thrust, Lunge and Riposte
- Fencer no longer lowers AP costs with the Rapier or gives Lunge 1 more tile

**0.5.2** – Flail Mastery: the reach discount
- Flail Mastery now lowers 2-tile flail skills that cost 6 AP to 5 AP, like the other reach masteries: the Censer of the Diviner's Strike and Castigate. No double dipping, as for the others

**0.5.1** – Strike First in the combat log
- With Compact Combat Log (0.7.5 or later), "strikes first" is part of the counter-attack's line; hover it for the chance and roll. Without it, the log line stays as before

**0.5.0** – Tempo: Strike First
- Tempo: while Riposte is active, you may strike first when an adjacent enemy attacks you in melee (your Initiative + 10 − theirs, up to 95%). If your counter-attack kills them, their attack never lands

**0.4.32** – Crushed and Recover
- Crushed is removed when the character uses Recover, like Winded

**0.4.31** – Bone Breaker
- Bone Breaker, two-handed: Crushed now goes up to **5** stacks, the same as one-handed (was 3)
- Bone Breaker, two-handed: a hit to the head applies **3** stacks of Crushed at once (was all of them); other hits apply 1
- Shorter Bone Breaker and Crushed tooltips

**0.4.30** – Crash fix
- Fixed a crash to desktop when a hammer blow killed its target and gained a Follow Through charge at the same time

**0.4.29** – Concussive Strikes and Resolve
- Concussive Strikes (two-handed): the Resolve check against the area daze now has a penalty of **25% of your Resolve**, so a brave mace user dazes more enemies

**0.4.28** – Concussive Strikes shockwave
- Concussive Strikes (two-handed): the daze on stuns and melee range kills is now an area effect. The enemy adjacent to the target that is closest to you is always Dazed, all others adjacent to it must pass a Resolve check or be Dazed too

**0.4.27** – Reach weapons up close, Concussive Strikes
- Concussive Strikes: hits to the head against Controlled targets always stun; other head hits no longer daze. Two-handed: killing an enemy in melee range also dazes 1 random enemy adjacent to it. This daze, and the one from two-handed stuns, now picks enemies next to you first
- Weapon masteries no longer remove the −15% chance to hit adjacent targets with 2-tile weapon skills (Polearm, Axe, Cleaver, Flail, Hammer, Mace and Spear Mastery; enemies too), except for Spearwall attacks with Spear Mastery. The AP discount of the reach masteries stays

**0.4.26** – Fencing swords, Fencer, Passing Step
- Fencing swords: Sword Thrust and Lunge +10% chance to hit (Reforged: −20%), Sword Thrust, Lunge and Riposte 20% less Fatigue
- Fencer: granted by Sword Mastery while holding a fencing sword, shown greyed out in the Sword group (tier 7) and never picked; keeps −1 AP (Rapier) and +1 Lunge range (Épée). Its special perk group is gone; older picks are refunded
- Passing Step: unlocked by a successful sword attack against an adjacent enemy, any damage type; works after Lunge

**0.4.25** – Flog, Hook on allies
- Hook (Billhook, Hooked Blade) can also pull an ally: always hooked, Staggered, never damaged
- Mauler: whips gain **Flog**: lash one of your own brothers for 1–3 damage that ignores armor and 3 Bleeding stacks (they never cause a morale check), and a morale check to rise to Steady with 75% of your Resolve as a bonus (4 AP, 10 Fatigue, 1–3 tiles)

**0.4.24** – Follow Through
- Follow Through now strikes exactly like the hammer's main attack: **Hammer**, **Smite** (+20 damage and Stagger on a hit), **Batter** or **Sunder** (Halberd, +20 damage). Same damage, armor ignore, hit modifiers, injuries and sounds; only the cost stays 1 / 3 AP and 5 Fatigue

**0.4.23** – Bloodletter's Reach icon
- The quiver looks fuller: more arrows packed in, centered in the opening and clear of the rim, with the rim's sides in front of them like the original

**0.4.22** – Bloodletter's Reach
- Bloodletter's Reach holds **20** arrows (was 10), with a new icon: the same quiver, bigger, with two more arrows in it

**0.4.21** – Follow Through
- Follow Through's own hits no longer count towards Ironbreaker's charges

**0.4.20** – Follow Through, Mace Mastery
- Ironbreaker: **Full Force is replaced by Follow Through**, a regular hammer hit for **1 AP** with one-handed hammers and **3 AP** with two-handed ones, **5 Fatigue**. Same charges as before (one per 120 hammer armor damage). Like Full Force, a blow stopped by a shield still Staggers and knocks the target back. No more bonus damage, all-AP spending or Stagger on a hit
- Mace Mastery: the two-handed bonus is back: every hit **Dazes** the target for 1 turn

**0.4.19** – Mace Mastery, Full Force cost
- Mace Mastery: the two-handed bonus (hits always Daze) is removed. Cudgel already dazes on every hit, and Mace Mastery's stuns outlast a 1-turn daze, so it did next to nothing
- Full Force costs **3 AP and 20 Fatigue** with every hammer (was the hammer's own AP, 4 / 6, and 25 Fatigue)
- Full Force's bonus damage depends on the hammer: **15** one-handed, **20** Polehammer and Halberd, **30** other two-handed hammers (was 25 for all). The perk tooltip just says it deals bonus damage; the skill's tooltip shows the number for the hammer it is on

**0.4.18** – Heavy Throw knockback direction
- Heavy Throw knocks the target back along the line of the throw: to the free tile behind it closest to that line, never more than 60° off it. Before, a throw from range on a slanted line could push the target almost sideways, and a second push could bend further away
- The enemy staggered when the way is blocked is the one best in line behind the target

**0.4.17** – Full Force cost, Steadfast timers
- Full Force costs the hammer's own AP: 4 one-handed, 6 two-handed; 2-tile hammers get their mastery's 6 → 5 discount
- Steadfast: each stack expires on its own after 2 turns; new stacks no longer renew the old ones (one hit per turn holds 2 stacks, not 6). At 6 stacks, new ones replace the oldest. The tooltip shows how many expire next turn

**0.4.16** – Hammer Mastery cleanup
- Hammer Mastery: the separate Demolish Armor −1 AP is folded into the 2-tile discount (it never stacked with it). Demolish Armor still costs 5

**0.4.15** – Full Force costs 4 AP
- Full Force costs **4 AP** (was 1) + all remaining AP; the +8% per AP counts from the AP left after the 4 (9 AP: ×1.40)

**0.4.14** – Full Force redesign
- Full Force no longer grows with the armor damage dealt. It now costs **1 AP + all remaining AP** (25 Fatigue) and deals
  **(weapon damage + 25) × (1 + 8% per extra AP)**
- Always Staggers on a hit; a miss stopped by the target's shield Staggers and knocks them back
- Hovering a target with Full Force previews all AP spent; the tooltip shows the damage for your current AP
- Charges unchanged: one per 120 hammer armor damage
- Hammer Mastery: Staggered from two-handed hammers no longer lasts 1 extra turn

**0.4.13** – Hammer redo
- Rattle: Destroy Armor and Demolish Armor grant 2 Steadfast stacks on every hit, no armor break needed
- Steadfast: up to **6** stacks (was 4), lasts **2 turns** (was until your next turn), renewed whenever stacks are gained
- Hammer Mastery: Pummel for two-handed hammers and Shatter +5% are back
- Ironbreaker reworked: counts the armor damage dealt with hammers during the battle; every 120 of it grants a charge
  of the new **Full Force** strike (3 AP, 25 Fatigue, weapon damage + 25% of that armor damage). Charges stack until
  the end of the battle. Full Force lands with a heavy slam, dust and a camera quake. The AP discount, the break damage and Fur Padding's protection from it are gone
- Full Armor Break is gone: no perk depends on breaking a whole armor piece any more

**0.4.12** – Heavy Throw accuracy fix
- Fixed: Heavy Throw ignored its weapon's throw accuracy, both the bonus to hit and the penalty per tile of distance.
  It was too inaccurate up close and far too accurate at long range. It now hits exactly as often as the normal throw

**0.4.11** – Attacks of opportunity fix
- Fixed: daggers (Stab) and one-handed maces (Bash) often skipped their attacks of opportunity, and free attacks
  from perks such as Rebuke and Follow Up, when the character had few Action Points or high Fatigue left. Bug since 0.3.0

**0.4.10** – Dagger Mastery: speed beats armor
- Dagger Mastery: Stab (Northern Daggers and the Estoc) and Swift Stab get +1% armor penetration and +1% damage to
  armor for every 3 points of Initiative you have over the target. No cap; nothing if the target is as fast or faster.
  The bonus shows when hovering a target. Puncture and Skewer are unchanged

**0.4.9** – Estoc and Swift Stabs
- Swift Stabs' discount now also covers the Estoc's Stab, Perforate and Skewer (with Dagger Mastery: 3 / 4 / 4 AP
  against the enemy you just hit), so two Skewers or two Perforates fit in one turn
- Dagger Mastery's tooltip now lists Perforate and Skewer (they always got its 1 AP discount)

**0.4.8** – Swift Stab pierces armor
- Swift Stab: 50% of its damage ignores armor (was the weapon's own: 20% on one-handed Northern Daggers, 45% on the Estoc)

**0.4.7** – Heavy Throw for all throwing weapons
- Heavy Throw now works with every throwing weapon except slings: also bolas and throwing spears
  (a throwing spear is thrown away, and Heavy Throw aims at the target even behind a shield)

**0.4.6** – Cheap Trick and Bone Breaker
- Cheap Trick builds 5 Fatigue (was 10)
- Bone Breaker, two-handed: a hit to the head applies all 3 stacks of Crushed at once

**0.4.5** – Between the Eyes
- Between the Eyes costs 1 AP (was 2) and works with ranged weapons too: ranged attacks gain 50% of Ranged Skill as
  chance to hit the head (melee keeps 50% of Melee Skill)

**0.4.4** – Heavy Throw tweaks
- Under-the-hood tweaks to Heavy Throw

**0.4.3** – Heavy Throw follow-up
- Heavy Throw: after a knockback, a second roll (1× Melee Skill minus Ranged Defense) to knock the target back one more tile
- Heavy Throw: if a knockback finds no room, the target is Dazed instead, and one enemy blocking the way is Staggered
- Fixed: Heavy Throw's tooltip did not show
- Heavy Throw's icon has the same button frame as the other skills

**0.4.2** – Heavy Hand moves to tier 3
- Heavy Hand is now tier 3 of the Throwing group (was tier 1), where Hybridization used to be

**0.4.1** – Hybridization and Heavy Hand
- Hybridization moves from Throwing (tier 3) to Ranged Combat (tier 1) and works with every ranged weapon: bows,
  crossbows and firearms get +10% of Melee Skill as chance to hit within 4 tiles; the free swap works with any ranged weapon
- New Throwing tier 1 perk **Heavy Hand**: +1% throwing damage per 5 Melee Skill, and the new **Heavy Throw** skill
  for javelins and throwing axes (6 AP, 25 Fatigue, +20% armor penetration, knockback on hit)
- Compatibility: works with Bombs Reforged's Throwing group, and loads after Okrane's Nutty Balance so Deathblow keeps
  NWM's Controlled rule

**0.4.0** – Reach masteries
- Polearm Mastery's 2-tile discount (6 AP skills cost 5) now only works with polearms
- Axe, Cleaver, Hammer, Mace and Spear Mastery give the same discount to their own reach weapons (Longaxe, Poleaxe,
  Halberd, Voulge, Polehammer, Polemace, Spetum, Warfork, Swordstaff). A weapon of several classes gets it only once
- Hammer Mastery's Demolish Armor −1 AP does not stack with it: Demolish Armor costs 5 on the Polehammer and Halberd

**0.3.10** – Mauler thresholds
- Mauler injuries now come at 6 / 9 / 12 Bleeding stacks, down from 8 / 16 / 24

**0.3.9** – Mauler injuries scale with Bleeding
- Open Neck Wound and Severe Lacerations now scale with the character's Bleeding stacks, like Severed Collarbone.
  Their old values are now the values at 10 stacks: 1 damage per turn and +20% head damage; −5 to every attribute

**0.3.8** – Cleaver
- Cleaver Mastery no longer applies an extra Bleeding stack
- Mauler: cleaver hits apply 2 extra Bleeding stacks; at 8 / 16 / 24 Bleeding stacks the target suffers a random
  Mauler injury (Severed Collarbone, Open Neck Wound, Severe Lacerations). Replaces the 33% injury chance

**0.3.7** – Ironbreaker
- Break damage raised to 25% of the armor damage dealt, up from 20%
- The discounted follow-up now also covers Smite and the Polehammer's Batter

**0.3.6** – Ironbreaker
- Every full armor break drives the blow through: the wearer takes 20% of the armor damage dealt as extra damage,
  ignoring armor (×1.5 on a head break)
- Additional Fur Padding on body armor absorbs it

**0.3.5** – Rapier
- The Rapier now has Reach 5, up from 4

**0.3.4** – Estoc fix
- The Estoc now gets Swift Stab only with the Swift Stabs perk, like every other Northern Dagger

**0.3.3** – Estoc and weapon names
- The Estoc (two-handed dagger) always has Swift Stab; all dagger perks work with it
- Renamed: Reforged's Estoc is now the Épée, the Fencing Sword is now the Rapier
- Cleaner Hammer Mastery tooltip line

**0.3.2** – Hammer
- Hammer Mastery: Staggered inflicted by two-handed hammers lasts 1 extra turn

**0.3.1** – Axe
- Dismantle: Smash Shield with an axe deals 25% more damage to shields and 25% more Fatigue

**0.3.0** – Dagger rework
- Between the Ribs: Puncture costs 4 less Fatigue per ally next to the target (never below 5)
- Dagger Mastery: dagger attacks always ignore all Reach Advantage, attacks of opportunity included
- Swift Stabs: after a hit with any weapon, dagger attacks against that enemy cost 1 AP less (min 2) for the rest of
  the turn; a miss no longer ends it, and swapping to a dagger after the hit keeps it
- New **Swift Stab** skill for Northern Daggers (Knife, Dagger, Rondel, Named and Obsidian Dagger): dash at an enemy
  2 tiles away, strike, and dash back on a hit. Own icon
- Deathblow: its bonus works against every Controlled target
- Ghostlike: the dash of Swift Stab and Lunge counts as movement
- New hoverable **Northern Daggers** keyword
- Under the hood: the target-dependent cost system behind Concussive Strikes' AP discount is now shared
  (nwm/cost_target.nut); the mace discount works as before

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
