# Card Adventure — design direction

Give the player a moment when they find a card and think of a place they want to revisit. They prepare a deck, go back, try their idea, and discover something worth bringing home. This is the adventure that exploration, collection, and combat should support.

## The rhythm of an expedition

The alpha notes describe four feelings. Town and deck editing offer calm. Landmarks and hidden places invite awe. Drawing from your deck and opening a pack create anticipation. Managing a limited hand offers a puzzle. Give each feeling room to happen. A quiet return to a library can be the moment when a player realizes what their last expedition earned them.

Zelda supplied the curiosity-driven map, Pokémon the pleasure of collecting and preparing a party for a journey, and Yu-Gi-Oh’s Duelist Kingdom the delight of an improvised card combination. Studio Ghibli was another creative reference. The region notes value the density of secrets in Breath of the Wild. One practical question for a top-down map is what the player can glimpse *on this screen* that makes them want to see the next one.

There are two kinds of surprise. Drawing asks what option your *chosen deck* will give you in this situation. A pack asks what *new possibility* might join your collection. A deliberately placed card can do something a random reward cannot: reward a specific discovery and give the player a reason to remember where they found it. The alpha considered hidden chests, quests, combat loot, singles, packs, and eventually commissioned cards. Chest randomness and reward frequency remain open.

## Play a card into the world

Time to think matters. Pause when the player raises their hand so they can read the situation, consider their deck and discard pile, and choose a play. Movement, position, enemies, and terrain give the decision consequences once action resumes. A fight can pose the same kind of question as a puzzle: what can I get past with these particular cards, and what will I need to save for later?

Duelist Kingdom suggests an approach to mystery. The card can state a simple effect while the world supplies the implications. The old notes imagine rain clearing pollen, water conducting electricity, and a summoned wall redirecting enemies or blocking projectiles. If players see the interaction once, they should be able to reason about where else it will work. Library lore can record discoveries or hint at an experiment. Finding an unexpected use for a familiar card is a collection reward in its own right.

The proposed economy gives cards their own costs. A card might discard from the hand, consume an ingredient, require equipment, or remove something from play. Nathaniel’s Graceful Charity example captures the appeal: choosing what to discard can be a benefit when another effect retrieves or uses it. Prototype ideas included shuffling a hand back for a fresh five, recovering the bottom cards of the discard pile, and an enemy that adds poison cards until the player heals. These are ideas available for experimentation.

## Prepare, collect, return

The alpha proposed that upgrades come through cards. Some places could require a particular capability, others a better-prepared deck. A library desk served as a place to edit and reshuffle, learn card lore, and commit to a loadout before setting out. The current repo documents playmats for saving and editing. Preserve the preparation decision when evaluating where to offer those services.

The world notes sketch a young card master with a starter deck and a compendium of registered cards. Cards acquire powers from their ink and drawings. Some communities heal and teach with them, others fear them, and some creatures could be loose summons. An unregistered card in a ruin could expand both the collection and the player’s understanding of whoever hid it. Dangerous cards sealed in vaults and a collector hoarding them out of fear are story possibilities. The lore imagines finding a monster’s card nearby, while the alpha deliberately decouples ordinary loot from the defeated enemy. A clue in a creature’s habitat could satisfy both ideas.

The map notes start from familiar places such as Pittsford and imagine seasonal regions, ruins, a map the player can annotate, and landmarks that lead the eye. The art notes propose 16×16 characters, an Endesga-16 palette, subdued backgrounds and foregrounds readable through color and value. Spindle and Moonlighter were visual references. These give artists a starting point. Original art, animation, sound and music can make a reveal feel exciting, a town feel safe, or an enemy’s intention easier to read.

## The draw question

The aim is the cadence of taking turns inside a live world. The alpha proposed that an enemy attack produces a draw pickup, with a hand cap to discourage farming. The prototype retrospective says chasing draw pickups made the opponent’s turn feel unreliable. One player reported 23/25 health, one mandrake root in hand, and no draw within reach. Another felt that spending health to obtain options punished them twice. Others enjoyed the tension of deck-as-health. The alpha explored separate health, even a one-health experiment. The hand pause received repeated positive feedback.

Nathaniel’s current hypothesis is that an enemy *attempting* an attack should create the next draw opportunity. Timing, delivery, and balance are open. A useful comparison would be an automatic draw after a clearly signaled attack attempt versus a pickup after the same event. Try each with a full hand, an unhelpful hand, multiple enemies, and an exploration puzzle with no enemies nearby. Observe whether the player can predict the next opportunity, whether dodging still feels worthwhile, whether waiting around is dominant, and whether an expedition can recover from an unlucky hand. Distinguish an intended return to prepare a better deck from a player merely waiting for something to do.

## A candidate first milestone

Build one complete discovery loop in the existing region. Let the player notice an intriguing obstacle, discover a card elsewhere, prepare a deck at a playmat, and use the new effect on the obstacle to reach a second discovery. Give that effect a second plausible application in an encounter, so the player can invent a use beyond opening the route. Give the team creative ownership of the obstacle, card, encounter, art, and sound.

For a playtest, watch whether someone remembers the earlier location after finding the card, whether they can explain their deck change, and whether their experiment produces a consequence they understand. Verify the route from New Game through the second reward. This is a proposed milestone. The historical alpha scope also included a partial map, one boss, dialogue, more card types, art, and a tutorial. Broader story, a shop, and a full map were longer-term ideas.

## Original design notes

- [Alpha vision, feelings, progression, and scope](https://app.notion.com/p/41f0aa3962c044f58778d10e9a5c532d)
- [Prototype retrospective and playtest feedback](https://app.notion.com/p/8ce3f18450ef42f2841cb732f7a011a0)
- [Card effects and deck ideas](https://app.notion.com/p/f4e3226c15854b039cf2e6a85c67c547)
- [Region and exploration](https://app.notion.com/p/bc3a12f3caa54e53a3cee13f5c59b862)
- [Lore and story ideas](https://app.notion.com/p/eaeeb117d379471f985f7d6d7251db9e)
- [Art direction](https://app.notion.com/p/35f9f58d981440bf8eba0305c3c78be8)
- [Enemy ideas](https://app.notion.com/p/e57105fa86324a0f896d78d1f3b43ccf)
