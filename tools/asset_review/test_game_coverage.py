"""Check that pack card art stays aligned with the game's registered cards."""
import re
import unittest
from pathlib import Path
from PIL import Image

ROOT = Path(__file__).resolve().parents[2]
PACK = ROOT / 'assets/art/asset_packs/rpg_asset_pack_v2.0/expansion/cards'
REGISTRY = ROOT / 'card_game/cards/CardDictionary.gd'
TEMPLATE = ROOT / 'card_game/card/card.png'

@unittest.skipUnless(REGISTRY.is_file(), 'game checkout is not included in the standalone pack')
class GameCardCoverage(unittest.TestCase):
    def test_every_registered_card_has_compatible_art(self):
        text = REGISTRY.read_text(encoding='utf-8').split('const _cards_directory', 1)[0]
        ids = re.findall(r'^\s*"([a-z0-9_]+)"\s*:', text, re.MULTILINE)
        self.assertTrue(ids, 'could not find any registered card IDs')
        for card_id in ids:
            with self.subTest(card=card_id):
                path = PACK / (card_id + '.png')
                self.assertTrue(path.is_file(), f'missing illustration for {card_id}')
                with Image.open(path) as image:
                    self.assertEqual(image.size, (54, 58))

    def test_card_template_matches_current_game(self):
        self.assertEqual((PACK / 'card_template_60x84.png').read_bytes(), TEMPLATE.read_bytes())

if __name__ == '__main__': unittest.main()
