"""Regression checks for package provenance against a real temporary Git repo."""
import subprocess
import sys
import tempfile
import unittest
from zipfile import ZipFile
from pathlib import Path
from package import ROOT, repository_snapshot, untracked_inputs

class PackageSnapshotTests(unittest.TestCase):
    def setUp(self):
        self.tmp = tempfile.TemporaryDirectory()
        self.addCleanup(self.tmp.cleanup)
        self.root = Path(self.tmp.name)
        subprocess.run(['git', 'init', '-q'], cwd=self.root, check=True)
        subprocess.run(['git', 'config', 'user.email', 'test@example.invalid'], cwd=self.root, check=True)
        subprocess.run(['git', 'config', 'user.name', 'Test'], cwd=self.root, check=True)
        (self.root / 'asset.txt').write_text('committed\n')
        subprocess.run(['git', 'add', 'asset.txt'], cwd=self.root, check=True)
        subprocess.run(['git', 'commit', '-qm', 'fixture'], cwd=self.root, check=True)

    def test_clean_head_and_dirty_preview_are_distinguished(self):
        ref, dirty = repository_snapshot(self.root)
        self.assertEqual(len(ref), 40)
        self.assertFalse(dirty)
        (self.root / 'asset.txt').write_text('changed\n')
        with self.assertRaisesRegex(ValueError, 'uncommitted changes'):
            repository_snapshot(self.root)
        preview_ref, dirty = repository_snapshot(self.root, allow_dirty=True)
        self.assertEqual(preview_ref, ref)
        self.assertTrue(dirty)

    def test_untracked_source_is_dirty_but_python_cache_is_not(self):
        cache = self.root / 'scripts' / '__pycache__'
        cache.mkdir(parents=True)
        (cache / 'tool.pyc').write_bytes(b'cache')
        _, dirty = repository_snapshot(self.root)
        self.assertFalse(dirty)
        (self.root / 'new_asset.png').write_bytes(b'source')
        with self.assertRaisesRegex(ValueError, 'uncommitted changes'):
            repository_snapshot(self.root)

    def test_ignored_included_file_cannot_masquerade_as_committed(self):
        (self.root / '.gitignore').write_text('ignored.png\n')
        subprocess.run(['git', 'add', '.gitignore'], cwd=self.root, check=True)
        subprocess.run(['git', 'commit', '-qm', 'ignore fixture'], cwd=self.root, check=True)
        (self.root / 'ignored.png').write_bytes(b'ignored content')
        _, dirty = repository_snapshot(self.root)
        self.assertFalse(dirty)
        self.assertEqual(untracked_inputs(self.root, [Path('asset.txt'), Path('ignored.png')]),
                         [Path('ignored.png')])

    def test_standalone_archive_bundles_runtime_font_initializer(self):
        archive = self.root / 'pack.zip'
        subprocess.run([sys.executable, str(ROOT / 'tools/asset_pack/package.py'),
                        str(archive), '--allow-dirty'], cwd=ROOT, check=True,
                       stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)
        with ZipFile(archive) as pack:
            project = pack.read('project.godot').decode()
            self.assertIn('PackFont="*res://tools/asset_pack/standalone_font.gd"', project)
            self.assertNotIn('theme/custom_font=', project)
            self.assertIn('tools/asset_pack/standalone_font.gd', pack.namelist())
            self.assertIn('tools/asset_pack/check_standalone_font.gd', pack.namelist())
            self.assertIn('assets/art/asset_packs/rpg_asset_pack_v2.0/fonts/yoster-island/yoster.ttf', pack.namelist())

if __name__ == '__main__': unittest.main()
