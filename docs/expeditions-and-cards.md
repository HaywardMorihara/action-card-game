# Expeditions and card play

## The decisions on one trip

| Beat | What the player is thinking | What the game must communicate |
| --- | --- | --- |
| Build a deck | “I remember the flooded steps. What can I spare to take this new card?” | Show the collection, equipped deck, and relevant effects at a calm place to prepare. |
| Adventure | “I can see something across there. I wonder how to reach it.” | Stage recognizable landmarks, visible leads, and a route the player can remember. |
| Solve a problem | “I could spend this now, but I might need it beyond the bend.” | Pause on opening the hand. Keep threats, targets, terrain, and remaining options legible. |
| Get a card | “I wanted that! Where else could I use it?” | Distinguish a permanent addition to the collection from drawing a card already packed for this trip. |
| Retreat and edit | “I have enough to try a different approach.” | Let the player recognize a way back and understand what they bring home. At the playmat, make the change and set out again. |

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

Keep player health independent of deck size. The prototype made drawing consequential but some players experienced it as paying for relief twice. One had 23/25 health and one mandrake root in hand, with no draw available. Others liked the urgency. Preserve that finding for a future, explicitly scoped experiment. For the current game, look for tension in spending the last useful card, reaching for an exposed draw, choosing what to leave at the library, and deciding when to head home. A decision is interesting when the player can explain why either choice was worth considering.

## Designing cards that invite experiments

Begin with a simple action in the world. Give it observable properties that other cards, enemies, or terrain can use. A summoned wall occupies space: it can stop a projectile, funnel an enemy, or give the player time to reach a pickup. A second use discovered by the player makes a familiar card feel valuable again. Consistent results give players grounds for their next theory. Library notes, environmental clues and optional inspection can teach properties a player missed.

Costs can be effects in their own right. Graceful Charity is the reference for a discard that becomes useful in the right deck. Choosing cards to discard matters if another card retrieves them or gains power from the discard pile. An equipment requirement, consuming an ingredient, or removing a card for the expedition can support different decks. Leave room for mobility, evasion, summoning, and hand manipulation alongside direct damage. Judge a new card by what decisions or combinations it adds.

## Two kinds of anticipation

The next draw asks whether the deck you built will give you an answer *now*. The player influenced the odds at preparation time and can improvise with what arrives. A pack asks what new possibility will join the collection. A reveal deserves enough time and clarity to recognize that possibility. Authored finds serve a third purpose: a dangerous card sealed in a vault is a reason to explore that particular place. Use deliberate placement for an essential traversal ability so an unlucky pack cannot stall the adventure. Shops offering singles, packs, or commissioned cards remain later possibilities.
