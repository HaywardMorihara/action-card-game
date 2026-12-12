"""Read-only decoded-pixel and literal-reference inventory checks."""
import tempfile
import unittest
from pathlib import Path
from unittest.mock import patch
from PIL import Image
from texture_inventory import PACK, inventory


class TextureInventoryTests(unittest.TestCase):
    def setUp(self):
        self.tmp = tempfile.TemporaryDirectory()
        self.addCleanup(self.tmp.cleanup)
        self.root = Path(self.tmp.name)
        self.pack = self.root / PACK
        self.pack.mkdir(parents=True)
        (self.root / 'world').mkdir()

    def image(self, path, size, color, **options):
        path.parent.mkdir(parents=True, exist_ok=True)
        Image.new('RGBA', size, color).save(path, **options)

    def test_exact_decoded_pixels_and_dimensions_not_names_or_encoded_bytes(self):
        self.image(self.root / 'world/a.png', (2, 2), (1, 2, 3, 255), compress_level=0)
        self.image(self.pack / 'other.png', (2, 2), (1, 2, 3, 255), compress_level=9)
        self.image(self.pack / 'wrong_size.png', (1, 4), (1, 2, 3, 255))
        (self.root / 'world/Scene.tscn').write_text('[ext_resource path="res://world/a.png"]')
        rows = inventory(self.root)
        self.assertEqual(rows[0]['status'], 'exact')
        self.assertEqual(rows[0]['dimensions'], [2, 2])
        self.assertEqual(rows[0]['exact_matches'], [(PACK / 'other.png').as_posix()])
        self.assertEqual(rows[0]['consumers'], ['world/Scene.tscn'])

    def test_adaptations_are_labeled_and_missing_and_dynamic_refs_are_not_covered(self):
        self.image(self.root / 'world/a.png', (1, 1), (255, 0, 0, 255))
        self.image(self.pack / 'replacement.png', (1, 1), (0, 255, 0, 255))
        (self.root / 'world/Uses.gd').write_text('var a="res://world/a.png"\nvar missing="res://world/missing.png"\nvar dynamic="res://world/%s.png" % name\n')
        (self.root / 'world/Stale.tscn').write_text('[ext_resource type="Texture2D" uid="uid://abc" path="res://world/missing.png"]')
        with patch('texture_inventory.ADAPTATIONS', {'world/a.png': ('replacement.png', 'not a match')}):
            rows = inventory(self.root)
        by_path = {r['texture']: r for r in rows}
        self.assertEqual(by_path['world/a.png']['status'], 'adaptation')
        self.assertEqual(by_path['world/missing.png']['status'], 'missing_source')
        self.assertIn('world/Stale.tscn', by_path['world/missing.png']['consumers'])
        # String templates are not evidence of the runtime-computed image.
        self.assertEqual(by_path['world/%s.png']['status'], 'dynamic')
        self.assertNotIn('world/concrete.png', by_path)


if __name__ == '__main__':
    unittest.main()
