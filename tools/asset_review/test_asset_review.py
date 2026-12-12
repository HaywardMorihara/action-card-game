"""Regression checks for asset review validation and portable gallery output."""
import json
from pathlib import Path
import re
import subprocess
import sys
import tempfile
import unittest

from PIL import Image

SCRIPT = Path(__file__).with_name('asset_review.py')


class AssetReviewTests(unittest.TestCase):
    def setUp(self):
        self.tmp = tempfile.TemporaryDirectory()
        self.root = Path(self.tmp.name)
        self.addCleanup(self.tmp.cleanup)

    def run_tool(self, *args):
        return subprocess.run([sys.executable, str(SCRIPT), '--pack', str(self.root), *args],
                              text=True, capture_output=True, check=False)

    def test_invalid_palette_and_partial_alpha_are_errors(self):
        image = Image.new('RGBA', (16, 16), (99, 198, 77, 255))
        image.putpixel((1, 1), (1, 2, 3, 255))
        image.putpixel((2, 1), (99, 198, 77, 128))
        image.save(self.root / 'invalid.png')
        result = self.run_tool('validate')
        self.assertNotEqual(result.returncode, 0)
        self.assertIn('#010203', result.stdout)
        self.assertIn('partial alpha', result.stdout)

    def test_imports_can_be_required_and_non_grid_art_is_warning(self):
        Image.new('RGBA', (17, 17), (99, 198, 77, 255)).save(self.root / 'single.png')
        result = self.run_tool('validate')
        self.assertEqual(result.returncode, 0)
        self.assertIn('do not align', result.stdout)
        self.assertNotEqual(self.run_tool('validate', '--require-imports').returncode, 0)
        (self.root / 'single.png.import').write_text('placeholder', encoding='utf-8')
        self.assertEqual(self.run_tool('validate', '--require-imports').returncode, 0)

    def test_documented_card_and_player_sizes_are_enforced(self):
        cards = self.root / 'cards'
        characters = self.root / 'characters'
        interactives = self.root / 'interactive_states'
        ui = self.root / 'ui'
        cards.mkdir()
        characters.mkdir()
        interactives.mkdir()
        ui.mkdir()
        for path, size in ((cards / 'fireball.png', (54, 58)),
                           (cards / 'card_template_60x84.png', (120, 84)),
                           (characters / 'player_cast.png', (72, 72)),
                           (interactives / 'playmat_focus.png', (128, 21)),
                           (ui / 'aim_cursor.png', (25, 25))):
            Image.new('RGBA', size, (99, 198, 77, 255)).save(path)
        result = self.run_tool('validate')
        self.assertEqual(result.returncode, 0, result.stdout)
        self.assertNotIn('do not align', result.stdout)
        Image.new('RGBA', (53, 58), (99, 198, 77, 255)).save(cards / 'fireball.png')
        result = self.run_tool('validate')
        self.assertNotEqual(result.returncode, 0)
        self.assertIn('expected 54x58', result.stdout)
        Image.new('RGBA', (54, 58), (99, 198, 77, 255)).save(cards / 'fireball.png')
        Image.new('RGBA', (24, 25), (99, 198, 77, 255)).save(ui / 'aim_cursor.png')
        result = self.run_tool('validate')
        self.assertNotEqual(result.returncode, 0)
        self.assertIn('expected 25x25', result.stdout)

    def test_project_import_metadata_must_bind_to_the_actual_image(self):
        (self.root / 'project.godot').write_text('config_version=5\n', encoding='utf-8')
        image = self.root / 'sample.png'
        Image.new('RGBA', (16, 16), (99, 198, 77, 255)).save(image)
        metadata = self.root / 'sample.png.import'
        metadata.write_text('[deps]\nsource_file="res://wrong.png"\n', encoding='utf-8')
        result = self.run_tool('validate', '--require-imports')
        self.assertNotEqual(result.returncode, 0)
        self.assertIn('does not match res://sample.png', result.stdout)
        metadata.write_text('[deps]\nsource_file="res://sample.png"\n', encoding='utf-8')
        result = self.run_tool('validate', '--require-imports')
        self.assertEqual(result.returncode, 0, result.stdout)

    def test_gallery_embeds_image_and_escapes_script_terminator(self):
        Image.new('RGBA', (16, 16), (99, 198, 77, 255)).save(self.root / 'a<.png')
        output = self.root.parent / 'review.html'
        self.addCleanup(lambda: output.unlink(missing_ok=True))
        result = self.run_tool('gallery', str(output))
        self.assertEqual(result.returncode, 0, result.stderr)
        text = output.read_text(encoding='utf-8')
        payload = re.search(r'<script type="application/json" id="assets">(.*?)</script>', text).group(1)
        self.assertNotIn('<', payload)
        item = json.loads(payload)[0]
        self.assertEqual(item['path'], 'a<.png')
        self.assertTrue(item['data'].startswith('data:image/png;base64,'))

    def test_gallery_defaults_to_documented_frame_sizes(self):
        samples = {
            'cards/fireball.png': ((54, 58), (54, 58)),
            'cards/card_template_60x84.png': ((120, 84), (60, 84)),
            'characters/player_cast.png': ((72, 72), (18, 18)),
            'boss/boss_attack.png': ((400, 80), (80, 80)),
            'card_effects/dark_hole_core.png': ((128, 32), (32, 32)),
            'interactive_states/playmat_saved.png': ((160, 21), (32, 21)),
            'terrain/grass_earth.png': ((128, 384), (16, 16)),
            'area_feedback/thunderbolt_windup.png': ((804, 201), (201, 201)),
            'area_feedback/dark_hole_pull.png': ((235, 235), (235, 235)),
            'area_feedback/dark_hole_core_range.png': ((51, 51), (51, 51)),
            'dark_hole_visual/arms.png': ((1656, 207), (207, 207)),
            'dark_hole_visual/core.png': ((51, 51), (51, 51)),
            'strike/bolt.png': ((195, 105), (65, 105)),
            'strike/impact.png': ((102, 17), (17, 17)),
            'strike/pulse_100.png': ((1206, 201), (201, 201)),
        }
        for path, (size, _) in samples.items():
            target = self.root / path
            target.parent.mkdir(parents=True, exist_ok=True)
            Image.new('RGBA', size, (99, 198, 77, 255)).save(target)
        output = self.root.parent / 'slices.html'
        self.addCleanup(lambda: output.unlink(missing_ok=True))
        result = self.run_tool('gallery', str(output))
        self.assertEqual(result.returncode, 0, result.stderr)
        html = output.read_text(encoding='utf-8')
        payload = re.search(r'<script type="application/json" id="assets">(.*?)</script>', html).group(1)
        items = {item['path']: item for item in json.loads(payload)}
        for path, (_, expected) in samples.items():
            self.assertEqual((items[path]['cell_width'], items[path]['cell_height']), expected, path)

    def test_area_feedback_dimensions_are_enforced(self):
        area = self.root / 'area_feedback'
        area.mkdir()
        samples = {'thunderbolt_windup.png': (804, 201),
                   'dark_hole_pull.png': (235, 235),
                   'dark_hole_core_range.png': (51, 51)}
        for name, size in samples.items():
            Image.new('RGBA', size, (99, 198, 77, 255)).save(area / name)
        result = self.run_tool('validate')
        self.assertEqual(result.returncode, 0, result.stdout)
        self.assertNotIn('do not align', result.stdout)
        Image.new('RGBA', (803, 201), (99, 198, 77, 255)).save(area / 'thunderbolt_windup.png')
        result = self.run_tool('validate')
        self.assertNotEqual(result.returncode, 0)
        self.assertIn('expected 804x201', result.stdout)

    def test_dark_hole_visual_dimensions_are_enforced(self):
        area = self.root / 'dark_hole_visual'
        area.mkdir()
        Image.new('RGBA', (1656, 207), (99, 198, 77, 255)).save(area / 'arms.png')
        Image.new('RGBA', (51, 51), (99, 198, 77, 255)).save(area / 'core.png')
        result = self.run_tool('validate')
        self.assertEqual(result.returncode, 0, result.stdout)
        self.assertNotIn('do not align', result.stdout)
        Image.new('RGBA', (1655, 207), (99, 198, 77, 255)).save(area / 'arms.png')
        result = self.run_tool('validate')
        self.assertNotEqual(result.returncode, 0)
        self.assertIn('expected 1656x207', result.stdout)
        Image.new('RGBA', (1656, 207), (99, 198, 77, 255)).save(area / 'arms.png')
        Image.new('RGBA', (50, 51), (99, 198, 77, 255)).save(area / 'core.png')
        result = self.run_tool('validate')
        self.assertNotEqual(result.returncode, 0)
        self.assertIn('expected 51x51', result.stdout)

    def test_strike_dimensions_are_enforced(self):
        area = self.root / 'strike'
        area.mkdir()
        sizes = {'bolt.png': (195, 105), 'impact.png': (102, 17),
                 'pulse_100.png': (1206, 201)}
        for name, size in sizes.items():
            Image.new('RGBA', size, (99, 198, 77, 255)).save(area / name)
        result = self.run_tool('validate')
        self.assertEqual(result.returncode, 0, result.stdout)
        self.assertNotIn('do not align', result.stdout)
        for name, (width, height) in sizes.items():
            Image.new('RGBA', (width - 1, height), (99, 198, 77, 255)).save(area / name)
            result = self.run_tool('validate')
            self.assertNotEqual(result.returncode, 0)
            self.assertIn(f'expected {width}x{height}', result.stdout)
            Image.new('RGBA', (width, height), (99, 198, 77, 255)).save(area / name)


if __name__ == '__main__':
    unittest.main()
