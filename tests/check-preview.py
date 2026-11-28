from pathlib import Path
import subprocess, sys, tempfile, unittest
from PIL import Image
ROOT=Path(__file__).resolve().parents[1]

class PreviewTests(unittest.TestCase):
    def test_default_and_optional_modules(self):
        def dry(*flags):
            s=subprocess.check_output(['bash',str(ROOT/'install.sh'),'--dry-run',*flags],text=True)
            return [line.split(': ',1)[1] for line in s.splitlines() if line.startswith('Would run: ')]
        self.assertEqual(dry(),['desktop','terminal','browser','store','keyboard','blur','clipboard','tiling','btop'])
        self.assertEqual(dry('--plymouth','--btop','--blur','--finish','--btop'),['blur','btop','plymouth','finish'])
        self.assertEqual(dry('--browser'),['browser'])
        self.assertEqual(dry('--keyboard'),['keyboard'])
        self.assertEqual(dry('--keyboard','--desktop','--keyboard'),['desktop','keyboard'])
    def test_keyboard_merge(self):
        import importlib.util
        spec=importlib.util.spec_from_file_location('keyboard', ROOT/'scripts/keyboard.py')
        module=importlib.util.module_from_spec(spec)
        spec.loader.exec_module(module)
        expected=[('xkb','latam'),('xkb','br'),('xkb','us'),('ibus','example')]
        self.assertEqual(module.merge_sources([('xkb','us'),('xkb','br'),('ibus','example')]), expected)
        self.assertEqual(module.merge_sources(expected), expected)
        self.assertEqual(module.merge_sources([]), expected[:2])
    def test_spinner_derivative(self):
        with tempfile.TemporaryDirectory() as d:
            p=Path(d)
            (p/'spinner.plymouth').write_text('[Plymouth Theme]\nName=Spinner\nDescription=Original\nModuleName=two-step\n[two-step]\nImageDir=/usr/share/plymouth/themes/spinner\nBackgroundStartColor=0x000000\nBackgroundEndColor=0x000000\nUseFirmwareBackground=false\n')
            Image.new('RGBA',(16,16),(255,255,255,123)).save(p/'animation-0001.png')
            Image.new('RGBA',(16,16),(200,100,50,255)).save(p/'password.png')
            original=(p/'password.png').read_bytes()
            subprocess.check_call([sys.executable,str(ROOT/'scripts/plymouth-assets.py'),d])
            self.assertIn('ModuleName=two-step',(p/'davooojkk-blackpink.plymouth').read_text())
            self.assertIn('BackgroundStartColor=0x09090B',(p/'davooojkk-blackpink.plymouth').read_text())
            self.assertEqual(Image.open(p/'animation-0001.png').getpixel((0,0)),(255,128,191,123))
            self.assertEqual(original,(p/'password.png').read_bytes())
            self.assertEqual(Image.open(p/'watermark.png').size,(520,110))
    def test_bad_plugin_refused(self):
        with tempfile.TemporaryDirectory() as d:
            (Path(d)/'spinner.plymouth').write_text('ModuleName=script\n')
            self.assertNotEqual(subprocess.run([sys.executable,str(ROOT/'scripts/plymouth-assets.py'),d],capture_output=True).returncode,0)
if __name__=='__main__': unittest.main()
