# Card Adventure — design direction

Give the player a moment when they find a card and think of a place they want to revisit. They prepare a deck, go back, try their idea, and discover something worth keeping. This is the adventure that exploration, collection, and combat should support.

Explore, solve problems with the cards you packed, and discover new cards. When a find gives you an idea for a different deck, a library is a place to regroup before heading out again.

## The rhythm of an expedition

The alpha notes describe four feelings. Town and deck editing offer calm. Landmarks and hidden places invite awe. Drawing from your deck and opening a pack create anticipation. Managing a limited hand offers a puzzle. Give each feeling room to happen. A quiet return to a library can be the moment when a player realizes what their last expedition earned them.

The alpha proposed that upgrades come through cards. Some places could require a particular capability, others a better-prepared deck. A library desk served as a place to edit and reshuffle, learn card lore, and commit to a loadout before setting out. The current repo documents playmats for saving and editing. Preserve the preparation decision when evaluating where to offer those services.

## The decisions on one trip

| Beat | What the player is thinking | What the game must communicate |
| --- | --- | --- |
| Build a deck | “I remember the flooded steps. What can I spare to take this new card?” | Show the collection, equipped deck, and relevant effects at a calm place to prepare. |
| Adventure | “I can see something across there. I wonder how to reach it.” | Stage recognizable landmarks, visible leads, and a route the player can remember. |
| Solve a problem | “I could spend this now, but I might need it beyond the bend.” | Pause on opening the hand. Keep threats, targets, terrain, and remaining options legible. |
| Get a card | “I wanted that! Where else could I use it?” | Distinguish a permanent addition to the collection from drawing a card already packed for this trip. |
| Retreat and edit | “I have enough to try a different approach.” | Let the player recognize a way back and understand which finds they keep. At the playmat, make the change and set out again. |

A retreat is a useful strategic choice while a threat is still alive. Some encounters can commit the player to a fight, but locking every exit until all enemies die makes retreat impossible as a general strategy. A new area can reward knowledge, positioning, preparation, or a clever combination. Reserve an exact-card gate for places where the player has an understandable way to find and equip that card.

## A turn inside real-time action

1. The enemy signals and attempts an attack. The player can anticipate it, move, or defend. A miss still counts.
2. After the attempt, the enemy leaves a recognizable draw pickup. Its position gives the player a choice about approaching now or dealing with the threat first.
3. Collecting the drop grants a draw from the equipped deck's live draw pile. Defeating the enemy and taking damage are both unnecessary. A draw changes the hand for this trip. Finding a new card expands the collection for future trips.
4. The player can raise their hand, pause, inspect options, and choose a play. Once action resumes, the world resolves its consequences.

For a first trial, let collection draw one card immediately. Banking a draw for later is an open variation. Telegraph the end of an attack, the appearance of the drop, and the card entering the hand as distinct events. A first-time player who dodges the first attack should be able to tell what earned the next play.

**Existing implementation.** The base monster currently spawns its chance-based pickup in its defeat handler. Picking it up already requests one draw when the player can draw. Mosswood Trail also offers a conditional empty-hand refill and gates its village exit on clearing the monsters. These provide a starting point and two important differences from the expedition design. [Monster](../world/entities/monsters/Monster.gd) · [Draw pickup](../world/pickups/DrawPickup.gd) · [Mosswood Trail](../world/areas/first_level/FirstLevel.gd)

**Tuning questions.** What counts as one attempt for a multi-hit attack? Can a drop land somewhere unreachable? What happens with a full hand or exhausted pile? Can a player circle one harmless enemy to stockpile drops? What options remain at a puzzle with no enemy nearby? Test those situations before choosing caps, expiry, refill rules, or draw storage. A cap was an alpha idea. The cost of chasing pickups was a prototype finding.

## Where tension belongs

Keep player health independent of deck size. The prototype made drawing consequential but some players experienced it as paying for relief twice. One had 23/25 health and one mandrake root in hand, with no draw available. Others liked the urgency. Preserve that finding for a future, explicitly scoped experiment. For the current game, look for tension in spending the last useful card, reaching for an exposed draw, choosing what to leave at the library, and deciding when to regroup at a library. A decision is interesting when the player can explain why either choice was worth considering.

## Designing cards that invite experiments

Begin with a simple action in the world. Give it observable properties that other cards, enemies, or terrain can use. A summoned wall occupies space: it can stop a projectile, funnel an enemy, or give the player time to reach a pickup. A second use discovered by the player makes a familiar card feel valuable again. Consistent results give players grounds for their next theory. Library notes, environmental clues and optional inspection can teach properties a player missed.

Costs can be effects in their own right. Graceful Charity is the reference for a discard that becomes useful in the right deck. Choosing cards to discard matters if another card retrieves them or gains power from the discard pile. An equipment requirement, consuming an ingredient, or removing a card for the expedition can support different decks. Leave room for mobility, evasion, summoning, and hand manipulation alongside direct damage. Judge a new card by what decisions or combinations it adds.

## Two kinds of anticipation

The next draw asks whether the deck you built will give you an answer *now*. The player influenced the odds at preparation time and can improvise with what arrives. A pack asks what new possibility will join the collection. A reveal deserves enough time and clarity to recognize that possibility. Authored finds serve a third purpose: a dangerous card sealed in a vault is a reason to explore that particular place. Use deliberate placement for an essential traversal ability so an unlucky pack cannot stall the adventure. Shops offering singles, packs, or commissioned cards remain later possibilities.


Prototype ideas included shuffling a hand back for a fresh five, recovering the bottom cards of the discard pile, and an enemy that adds poison cards until the player heals. These are ideas available for experimentation.

## What to borrow from each inspiration

| Inspiration | Design lesson | An application for this world |
| --- | --- | --- |
| Zelda, especially Breath of the Wild and Tears of the Kingdom | Curiosity can set the destination. Common world properties let a player improvise. | Frame a landmark from the safe path. Let an effect the player learns there also work during a fight. |
| Pokémon | A collection carries memories. Preparing for a particular journey gives the collection a purpose. | Seeing a creature in the field gives the player a lead on a card. Visiting a library gives them a reason to change their deck. |
| Yu-Gi-Oh, especially Duelist Kingdom | Exciting draws, expressive decks, and surprising combinations make players feel inventive. | Give a familiar effect a second use the player can discover. Teach enough about both objects that a player might predict the interaction. |
| Studio Ghibli | A touchstone for the mood of the world. | One possible interpretation is to linger on an ordinary use of card magic in town before showing the same power somewhere unsettling. |
| Spindle and Moonlighter | Pixel-art references in the visual notes. | Test silhouette, color, and foreground readability at actual play size. |

## Places people remember

The region notes start with familiar geography, including Pittsford as inspiration for a starting area. They imagine permanent autumn, spring flowers, riverlands, dark caves, and ruins. A small map can feel expansive when one screen offers a glimpse of the next mystery. Consider how the player will describe a place on returning: “the flooded stairs below the orange trees” gives them more to remember than a generic blocked exit. A map the player can mark up was one proposed way to support this pleasure.

## Art, music, and polish

The visual starting point is simple 16×16 characters, a limited Endesga-16 palette, and soft shapes. Separate figures from terrain through value and color. Use a heavier outline where readability needs it. The original card-face idea favored illustration and mystery. Support that with a way to inspect what a card is known to do while the hand is paused.

Give the team freedom to create original sprites, animations, effects, music, and sound. The music notes do not prescribe a score. As a starting exercise, pick one moment and give it a recognizable sound: quiet at the desk, the warning before an attack, the arrival of a draw pickup, or the reveal of a permanent find. A familiar draw cue can teach the combat rhythm while a different reveal gives collecting its own identity. Test whether each event is readable with sound muted as well.

## Scope and direction

The aim is a world worth spending years making and exploring. The alpha notes describe a personal project where trying ideas is part of the pleasure. Give the team freedom to invent places, card effects, characters, art, music, and small moments of polish. Keep an idea when it improves an actual choice or experience. Cut or revise even a favorite idea if players consistently miss the experience it was meant to create.

The original alpha included a partial map, one boss, dialogue, more card types, art, and a tutorial. The shop, full map, and broader story were longer-term ambitions.

See the [numbered milestones](milestones/) for playable goals and [world and story](world-and-story.md) for the setting, registry, and collector.

## Original design notes

- [Alpha vision, feelings, progression, and scope](https://app.notion.com/p/41f0aa3962c044f58778d10e9a5c532d)
- [Prototype retrospective and playtest feedback](https://app.notion.com/p/8ce3f18450ef42f2841cb732f7a011a0)
- [Card effects and deck ideas](https://app.notion.com/p/f4e3226c15854b039cf2e6a85c67c547)
- [Region and exploration](https://app.notion.com/p/bc3a12f3caa54e53a3cee13f5c59b862)
- [Lore and story ideas](https://app.notion.com/p/eaeeb117d379471f985f7d6d7251db9e)
- [Art direction](https://app.notion.com/p/35f9f58d981440bf8eba0305c3c78be8)
- [Enemy ideas](https://app.notion.com/p/e57105fa86324a0f896d78d1f3b43ccf)
- [Player art notes](https://app.notion.com/p/cfb694dcaeea43e6986e31c42418ba12)
