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


if __name__ == '__main__':
    unittest.main()
