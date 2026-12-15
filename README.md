# README

This mod reworks and expands upon the support abilities and passives present in
Battle Brothers Reforged/Hardeneded.

## Compatability

Requires Reforged and Hardened.

## New / Improved Items

All items should be findable in town markets.

### Lute

Stays how it is currently.

### Flute

New item.  Wield in two hands.

Ability 1: Reinvigorate.
7 AP, 25 Fat.
Target an adjacent friendly brother.
For a brother who has already passed their turn, instead make it so that it's
like they waited instead and put them next in the turn order.
If the brother waited, remove the waiting effect and put them next in the turn
order.
Regardless, restore 6 AP to the targeted brother.

### Drums

2h item, use same item that barbarians use.

Ability 1: Hasten
9 AP, 50 Fat.
Give all bros within 3 tiles the adrenaline effect and build 15 Fat on them.
Can only be used once per combat.

Keep "Drums of war" ability.

### Horn

new 1h main hand item, like a war horn to blow.

Ability 1: Hold Steady.
7 AP, 30 Fat.
Give all bros within 3 tiles the hold steady effect from the tactician perk group.

Ability 2: Onslaught.
7 AP, 30 Fat.
Give all bros within 3 tiles the onslaught effect from the tactician perk group.

### Banner

Rally the Troops is now a native skill of the banner.

Gain new ability: Shields Up!
4 AP, 20 Fat.
All bros with the shieldwall skill use it and build 15 Fat.

The banner now has a new "posture" system.
At the start of the round, the posture is "resolute", which has the normal
effect of improving the resolve of all bros in the AoE of the banner.

The banner can switch posture for 3 AP 10 Fat to these options (each presented to the player as a different ability):

1. Aggressive: Cause 2 positive morale checks whenever hitting an enemy.
   If both pass, go up a morale state.
2. Defensive: Cause 2 positive morale checks whenever being missed by an attack.
   If both pass, go up a morale state.

## Perk Group Reworks

Remove the tactician perk group entirely.

## New Perk Groups

Appear on thematic backgrounds (also those from
https://github.com/Suor/battle-brothers-xbe).
Have a chance to appear on other backgrounds as well as appropriate.

### Alchemist

#### T1 Perk: Healer

Bandages now heal all status effects, and can heal wounds that were received
whenever in battle.
They now cost 2 AP to use and also heal 15 health.

#### T4 Perk: Poisoner

Use of any poison item now additionally applies poison on the weapons of all
adjacent bros.
Applying poison only takes 2 AP and 5 Fat.

#### T9 Perk: Master of Fire

All fire effects applied by this character have triple duration (including
setting tiles on fire).
Fire damage is more likely to inflict injuries.

### Musician

#### T1 Perk: Dancing Feet

Use of any musical item skill restores 3 AP.

#### T5 Perk: Musical Mastery

All musical item fatigue costs are reduced by 20%.

Use of a musical skill causes a positive morale check to a randomly selected
affected brother.

<add something else here?>

#### T8 Perk: Aggressive Song

Causes a negative morale check to all enemies in the area of effect of a song.

### Cultist

#### T3 Perk: Blood Sacrifice

Add a new dagger ability "Share Blood" (3 AP 20 Fat) that coats the weapons of all adjacent brothers in blood as if they just got a kill.  Then trigger all "on kill" perks/abilities of those characters and self (like killing frenzy, berzerk, etc.).  When using the skill take 20 hp damage and gain 2 stacks of bleeding.

#### T5 Perk: Deranged Yell

7AP 30 Fat.  Cause a negative morale check to all enemies in a cone shape (similar to the handgonne, but shorter and wider, hitting 2 adjacent targets).

#### T9 Perk: Heartseeker

When killing an enemy, gain 15 melee skill for 3 turns (and dark red eyes).

## Misc Changes

Poison items now have 3 uses before they are consumed (tracked as a number N/3
displayed on the item).

Pots now have 2 uses before they are consumed (tracked in the same way as poison items). 

Using bandages on bros now make their injuries treated if they were applied 2
turns after receiving the injury (up from 1 in hardened).
