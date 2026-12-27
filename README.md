# Supportive Bros

A Battle Brothers overhaul add-on that reworks and expands support items, company banner tactics, consumables, and specialized support perk groups for **Reforged** and **Hardened**.

An overview of this mod and some others I've been working on can be found at https://www.youtube.com/watch?v=g02Lj_zP2b8.  This might be outdated as I change things.

## Motivation

While working on https://github.com/kovasap/mod_balanced_backgrounds, I realized that there are many generated characters that do not natively have good combat stats (mAtk, mDef, rAtk).
In mod_balanced_backgrounds this is worse than vanilla, as all backgrounds in that mod enforce some balanced stat strengths/weaknesses, but this is true in vanilla too.

Instead of relegating all these characters to the "never hire" pile, I thought they may find a place in a support role instead of as a tank or damage dealer.
This mod is my exploration of what these support roles could look like.  

## Compatibility & Requirements

- **Required**:
  - [MSU](https://github.com/MSUTeam/MSU) (`>= 1.2.6`)
  - [Dynamic Perks](https://github.com/Battle-Modders/mod_dynamic_perks) (`>= 0.5.0`)
  - [Battle Brothers Reforged](https://github.com/Battle-Modders/mod-reforged)
  - [Hardened](https://github.com/Darxo/Hardened)
- **Optional (Built-in Support)**:
  - [Expanded Backgrounds & Events (XBE)](https://github.com/Suor/battle-brothers-xbe) — thematic XBE backgrounds automatically receive tailored perk group chances.
  - [Balanced Backgrounds](https://github.com/kovasap/mod_balanced_backgrounds) — queues cleanly after Balanced Backgrounds.

### Building

Run `./zip_mod.sh` to package `mod_supportive_bros.zip`, then drop the zip file into your Battle Brothers `data/` directory.

---

## New & Improved Items

All musical instruments (**Lute**, **Flute**, **Drums**, and **War Horn**) can be found in both northern and southern town marketplaces.

### Lute *(2H Musical Instrument)*

- **Play Battle Song** *(kept from Hardened)*: 5 AP, 20 Fat, 4-tile radius stacking Resolve buff.
- **Energizing Earworm** *(6 AP, 30 Fat, 4-tile radius, not usable while engaged in melee)*:
  - All non-fleeing, non-stunned allied brothers within 4 tiles gain **Energizing Earworm**, reducing the Fatigue cost of their next ability by **-10 Fatigue**.
- Both skills fully integrate with all **Musician** perks (Dancing Feet, War Song, One Man Band, Musical Mastery, and Aggressive Song).

### Flute *(New 2H Musical Instrument)*

A carved wooden two-handed flute (`280` crowns, `-2` Max Fatigue) sold in town markets.

- **Reinvigorate** *(7 AP, 25 Fat, Range 1, not usable while engaged in melee)*:
  - Targets an adjacent allied brother (non-fleeing, non-stunned).
  - **If the brother already ended their turn**: treats them as if they had waited instead (applies Hardened's *Waiting* effect) and moves them **next in the turn order**.
  - **If the brother waited**: removes the *Waiting* effect and moves them **next in the turn order**.
  - **Always**: restores **6 AP** (up to their max AP) to the targeted brother.
- **Distracting Dirge** *(7 AP, 20 Fat, 4-tile radius, not usable while engaged in melee)*:
  - All enemies within 4 tiles suffer **-10 Melee Skill** and **-10 Ranged Skill** for **2 turns**.

### Drums *(2H Musical Instrument — Barbarian Drum)*

Uses the player-equipable Barbarian Drum from Hardened.

- **Drums of War** *(kept from Hardened)*: Recovers Fatigue based on Initiative and wakes sleeping allies within 5 tiles. Fully integrates with **Musician** perks.
- **Hasten** *(9 AP, 50 Fat, 3-tile radius, once per combat, not usable while engaged in melee)*:
  - Grants the **Adrenaline** effect to all non-fleeing, non-stunned allied brothers within 3 tiles (including self; allies who have not acted yet this round keep Adrenaline for next round).
  - Builds **15 Fatigue** on each affected brother.

### War Horn *(New 1H Mainhand Musical Instrument)*

A one-handed bronze-banded war horn (`350` crowns, `-2` Max Fatigue) that can be paired with a shield or offhand item, sold in town markets.

- **Hold Steady** *(7 AP, 30 Fat, 3-tile radius, not usable while engaged in melee)*:
  - Grants Hardened's **Hold Steady** effect (`effects.rf_hold_steady`, 2 rounds) to all valid allied brothers within 3 tiles.
- **Onslaught** *(7 AP, 30 Fat, 3-tile radius, not usable while engaged in melee)*:
  - Grants Hardened's **Onslaught** effect (`effects.rf_onslaught`, 2 rounds) to all valid allied brothers within 3 tiles.

### Company Banner

The player's battle standard receives native rallying and a pure-toggle **Posture** system:

- **Rally the Troops** *(native skill)*: Automatically granted while wielding the Banner (without duplicating the skill if the brother also has the perk).
- **Banner Posture System** *(pure toggles — once switched, a posture stays active until you switch to another posture)*:
  - **Resolute** *(default at combat start; toggleable for 3 AP, 10 Fat)*: Provides the standard Banner AoE Resolve aura (`+10%` of bannerman's Resolve to allies within 4 tiles).
  - **Aggressive** *(3 AP, 10 Fat)*: Replaces the Resolute Resolve bonus until switched. All brothers within 4 tiles roll **2 positive morale checks** whenever hitting an enemy; if **both pass**, they go up a morale state.
  - **Defensive** *(3 AP, 10 Fat)*: Replaces the Resolute Resolve bonus until switched. All brothers within 4 tiles roll **2 positive morale checks** whenever being missed by an enemy attack; if **both pass**, they go up a morale state.

---

## Perk Group Reworks

- **Tactician Removed**: The **Tactician** perk group (`pg.rf_tactician`) is removed completely from player perk trees. Its iconic effects (*Hold Steady* and *Onslaught*) now live on the **War Horn**.
- **Shield Perk Group — New T6 Perk: Shields Up!**:
  - Unlocks the **Shields Up!** active skill (**4 AP, 20 Fat**, requires an equipped Shield).
  - Every living, non-fleeing, non-stunned allied brother who has the **Shieldwall** skill and is armed with a shield (and not already in Shieldwall) immediately activates **Shieldwall** and builds **15 Fatigue**.

---

## New Special Perk Groups

Three new **Special Perk Groups** have been added. As Special Perk Groups, they roll independently of standard Shared/Weapon/Armor slots and do not consume a Shared perk group slot.

*(Note: Battle Brothers / Reforged / Hardened perk trees have 7 tiers, so high-tier perks map to Tiers 6 and 7.)*

### Alchemist

| Tier | Perk | Effect |
| :--- | :--- | :--- |
| **T1** | **Battle Medic** | Bandages cost **2 AP**, can be used even while you or the target are **Engaged in Melee**, restore **15 HP**, and cure **Bleeding**, **Poison**, and **Acid** effects. |
| **T2** | **Perfumer** | Unlocks the **Smelling Salts** active skill (**3 AP, 15 Fat**, Range 1, once per turn, up to **2 uses per battle**): removes **Stunned**, **Dazed**, **Staggered**, **Chilled**, and **Sleeping** from an adjacent ally and restores **15 Fatigue**. |
| **T4** | **Poisoner** | Applying any poison item costs only **2 AP and 5 Fat**, and additionally coats the weapons of **all adjacent allied brothers** with the same poison. |
| **T6** | **Rejuvenating Formula** | Unlocks the **Rejuvenating Formula** active skill (**5 AP, 15 Fat**, Range 0–1, **once per battle**, usable even while engaged in melee): heals **60%–100%** of maximum HP on self or an adjacent ally and lets them ignore all injuries for **3 turns**. |
| **T7** | **Master of Fire** | All fire effects applied by this character have **triple duration** (e.g., Fire Pots and Flaming Arrows burn for **6 rounds** instead of 2). Fire damage dealt by this character (including burning tiles they created) has a **33% lower injury threshold**, making burn injuries much more likely. |

### Musician

| Tier | Perk | Effect |
| :--- | :--- | :--- |
| **T1** | **Dancing Feet** | Using any musical instrument skill (Lute, Flute, Drums, or War Horn) restores **3 AP**. |
| **T2** | **Quick Hands** | Standard Quick Hands perk — makes swapping between musical instruments and weapons effortless. |
| **T4** | **War Song** | After using any musical instrument skill, gain **+15 Melee Skill for 2 turns**. |
| **T5** | **One Man Band** | Unlocks **+2 Bag Slots** and lets you play musical instruments directly from your bag slots without switching to them (visually swapping to the instrument briefly during the song, then back to your equipped gear). |
| **T6** | **Musical Mastery** | Reduces Fatigue cost of all musical instrument skills by **20%**, increases their AoE radius by **+1 tile**, and triggers a **positive morale check** on one randomly selected affected ally whenever a musical skill is used. |
| **T7** | **Aggressive Song** | Using a musical instrument skill triggers a **negative morale check** (Mental Attack) on up to **2 randomly selected enemies** within the skill's AoE. |

### Cultist

| Tier | Perk | Effect |
| :--- | :--- | :--- |
| **T3** | **Blood Sacrifice** | Unlocks the **Share Blood** dagger skill (**3 AP, 20 Fat**). The user takes **20 direct HP damage** and gains **2 stacks of Bleeding**, coating the weapons of all adjacent brothers (and self) in blood as if they just scored a kill, and triggering all **on-kill perks and abilities** (Killing Frenzy, Berserk, Heartseeker, Battle Flow, etc.) for adjacent brothers and self. *(Off-turn allies with unspent Berserk receive `+4 AP` immediately if waiting, or on their next turn.)* |
| **T3** | **Menacing** | Reforged/Hardened Menacing perk (`+10` Threat), enhanced to also inflict **-15 Melee Skill** on adjacent enemies whose morale is below Steady. |
| **T5** | **Deranged Yell** | Unlocks the **Deranged Yell** active skill (**7 AP, 30 Fat**, Range 1). Unleashes a short, wide 5-tile cone (2 adjacent tiles in front + 3 tiles directly behind them) triggering a **negative morale check** (Mental Attack) on every enemy inside. |
| **T5** | **Fearsome** | Standard Fearsome perk — pairs with Menacing and Deranged Yell to shatter enemy morale. |
| **T7** | **Heartseeker** | Whenever this character kills an enemy, they gain **+15 Melee Skill for 3 turns** and **glowing dark red eyes** for the duration. |

---

## Background Perk Group Chances

Each Special Perk Group has a **base chance** on unlisted backgrounds, multiplied by background affinity (`Guaranteed` = 100%, `Excluded` = 0%). Backgrounds marked *(XBE)* come from [Expanded Backgrounds & Events](https://github.com/Suor/battle-brothers-xbe).

### Alchemist *(Base Chance: 3%)*

| Likelihood | Chance | Vanilla / Reforged Backgrounds | XBE Backgrounds |
| :--- | :--- | :--- | :--- |
| **Guaranteed** | `100%` | Anatomist, Beast Slayer, Witchhunter | Druid, Herbalist, Surgeon |
| **High** | `24%` | Assassin (Northern & Southern), Historian, Monk, Ratcatcher | Cook, Gardener, Painter, Torturer |
| **Moderate** | `12%` | Apprentice, Houndmaster, Hunter, Killer on the Run, Poacher | Atilliator, Bounty Hunter, Cartographer, Leper, Locksmith |
| **Base** | `3%` | All other backgrounds not listed below | All other XBE backgrounds not listed below |
| **Excluded** | `0%` | Barbarian, Wildman | — |

### Musician *(Base Chance: 3%)*

| Likelihood | Chance | Vanilla / Reforged Backgrounds | XBE Backgrounds |
| :--- | :--- | :--- | :--- |
| **Guaranteed** | `100%` | Belly Dancer, Juggler, Minstrel | — |
| **High** | `24%` | Adventurous Noble, Barbarian, Eunuch, Gambler, Pimp | Barkeep, Con Artist, Folk Hero, Painter, Pirate |
| **Moderate** | `12%` | Apprentice, Messenger, Peddler, Servant, Squire, Vagabond, Wildman | Cobbler, Dissenter, Drifter, Outlander, Roofer |
| **Base** | `3%` | All other backgrounds not listed below | All other XBE backgrounds not listed below |
| **Excluded** | `0%` | Converted Cultist, Cultist, Flagellant, Monk Turned Flagellant | Hangman, Torturer |

### Cultist *(Base Chance: 2%)*

| Likelihood | Chance | Vanilla / Reforged Backgrounds | XBE Backgrounds |
| :--- | :--- | :--- | :--- |
| **Guaranteed** | `100%` | Converted Cultist, Cultist, Flagellant, Monk Turned Flagellant | Hangman, Torturer |
| **High** | `20%` | Butcher, Crucified, Executioner, Gravedigger, Graverobber, Killer on the Run, Pacified Flagellant | Berserker, Druid, Leper |
| **Moderate** | `8%` | Anatomist, Assassin (Northern & Southern), Barbarian, Beggar, Cripple, Ratcatcher, Wildman | Dissenter, Outlander, Surgeon |
| **Base** | `2%` | All other backgrounds not listed below | All other XBE backgrounds not listed below |
| **Excluded** | `0%` | Adventurous Noble, Crusader, Monk, Old Paladin, Paladin, Regent in Absentia, Witchhunter | Paladin Commander |

---

## Misc Changes

- **Multi-Use Poisons (`N/3`)**: Goblin Poison and Poisoned Oil (Spider Poison) now have **3 uses** before being consumed, displayed as `N/3` on the item icon. Partial items scale proportionally in sell value and cannot be refilled with repair tools.
- **Multi-Use Pots & Flasks (`N/2`)**: **Fire Pot**, **Flash Pot**, **Smoke Pot**, **Gravedust Pot** (Reforged), **Acid Flask**, and **Flask of Blessed Water** now have **2 uses** before being consumed (both when thrown from offhand and when slung from the bag via Reforged), displayed as `N/2` on the item icon. Partial pots cannot be refilled by tools or ammunition.
- **Bandage Treatment Window**: Bandages now treat temporary injuries applied up to **2 rounds** after receiving the injury (up from `1` round in Hardened).
