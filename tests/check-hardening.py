import importlib.util,json,os,shutil,stat,subprocess,tempfile,unittest,zipfile,tarfile,io
from pathlib import Path
ROOT=Path(__file__).resolve().parents[1]
spec=importlib.util.spec_from_file_location('ext',ROOT/'scripts/validate-extension.py')
mod=importlib.util.module_from_spec(spec);spec.loader.exec_module(mod)
class Hardening(unittest.TestCase):
 def run_plan(self,*flags):
  r=subprocess.run(['bash',str(ROOT/'install.sh'),'--dry-run',*flags],capture_output=True,text=True)
  self.assertEqual(r.returncode,0,r.stderr)
  return [x.removeprefix('Would run: ') for x in r.stdout.splitlines() if x.startswith('Would run: ')]
 def test_profiles(self):
  self.assertEqual(self.run_plan(),['shortcuts','keyboard','desktop','terminal','btop'])
  self.assertEqual(self.run_plan('--full'),['shortcuts','keyboard','desktop','terminal','browser','store','blur','clipboard','tiling','btop','lockscreen'])
  self.assertEqual(self.run_plan('--minimal','--cleanup','--low-effects'),['shortcuts','keyboard','desktop','terminal','btop','low-effects','cleanup'])
  self.assertEqual(self.run_plan('--terminal','--shortcuts','--terminal'),['shortcuts','terminal'])
  self.assertEqual(self.run_plan('--cleanup'),['cleanup'])
  self.assertEqual(self.run_plan('--doctor'),['doctor'])
  self.assertEqual(self.run_plan('--native-gtk4'),['shortcuts','keyboard','desktop','terminal','btop'])
  self.assertEqual(self.run_plan('--dev'),['shortcuts','keyboard','desktop','terminal','btop','dev'])
  self.assertEqual(self.run_plan('--auto-menu'),['shortcuts','keyboard','desktop','terminal','btop'])
  self.assertEqual(self.run_plan('--dev'),['shortcuts','keyboard','desktop','terminal','btop','dev'])
  self.assertEqual(self.run_plan('--dev','--blur'),['shortcuts','keyboard','desktop','terminal','blur','btop','dev'])
 def test_dev_module_packages(self):
  import re
  s=(ROOT/'scripts/dev.sh').read_text()
  m=re.search(r'dev_apt=\(([^)]*)\)',s)
  self.assertIsNotNone(m,'dev_apt list not found')
  packages=m.group(1).split()
  self.assertEqual(len(packages),len(set(packages)),'duplicate dev package')
  for p in packages:self.assertRegex(p,r'^[a-z0-9][a-z0-9+.-]*$')
 def test_reject_flags(self):
  for args in [('--full','--minimal'),('--gtk4','--native-gtk4'),('--bogus',)]:
   self.assertNotEqual(subprocess.run(['bash',str(ROOT/'install.sh'),'--dry-run',*args],capture_output=True).returncode,0)
 def test_dry_run_no_mutation(self):
  with tempfile.TemporaryDirectory() as d:
   env=dict(os.environ,HOME=d);subprocess.run(['bash',str(ROOT/'install.sh'),'--dry-run','--full'],env=env,check=True,capture_output=True)
   self.assertEqual(list(Path(d).iterdir()),[])
 def test_zip(self):
  with tempfile.TemporaryDirectory() as d:
   p=Path(d)/'x.zip'
   with zipfile.ZipFile(p,'w') as z:z.writestr('metadata.json',json.dumps({'uuid':'test@example','shell-version':['46']}));z.writestr('extension.js','')
   self.assertEqual(mod.validate(p,'46','test@example'),'test@example')
   for major,uuid in [('50','test@example'),('46','wrong')]:
    with self.assertRaises(ValueError):mod.validate(p,major,uuid)
   with zipfile.ZipFile(p,'a') as z:z.writestr('../escape','x')
   with self.assertRaises(ValueError):mod.validate(p,'46')
 def test_zip_symlink(self):
  with tempfile.TemporaryDirectory() as d:
   p=Path(d)/'x.zip';i=zipfile.ZipInfo('link');i.create_system=3;i.external_attr=(stat.S_IFLNK|0o777)<<16
   with zipfile.ZipFile(p,'w') as z:z.writestr(i,'/etc/passwd')
   with self.assertRaises(ValueError):mod.validate(p,'46')
 def test_backup_paths(self):
  with tempfile.TemporaryDirectory() as d:
   h=Path(d)/'home';h.mkdir();b=Path(d)/'backup';b.mkdir();(h/'safe').mkdir();(h/'safe'/'file').write_text('before');(h/'link').symlink_to(h/'safe')
   script='set -eu; source "$1"; backup_path safe/file; backup_path safe/file; backup_path safe/absent; ! backup_path ../escape; ! backup_path link/file'
   subprocess.run(['bash','-c',script,'_',str(ROOT/'scripts/common.sh')],env=dict(os.environ,HOME=str(h),BACKUP=str(b)),check=True,capture_output=True)
   self.assertEqual((b/'files/safe/file').read_text(),'before');self.assertEqual((b/'managed-paths').read_text().splitlines(),['safe/file','safe/absent'])
 def test_restore_yes(self):
  with tempfile.TemporaryDirectory() as d:
   h=Path(d)/'home';s=h/'.local/state/davooojkk-assets';b=s/'backup-ABCDEFGH';(b/'files').mkdir(parents=True)
   (b/'files/.bashrc').write_text('original\n');(b/'managed-paths').write_text('.bashrc\n');(b/'absent-files').write_text('');(b/'snapshot-ready').write_text('')
   (h/'.bashrc').write_text('modified\n')
   bindir=Path(d)/'bin';bindir.mkdir();f=bindir/'fc-cache';f.write_text('#!/bin/bash\nexit 0\n');f.chmod(0o755)
   r=subprocess.run(['bash',str(ROOT/'restore.sh'),str(b),'--yes'],capture_output=True,text=True,input='',env=dict(os.environ,HOME=str(h),PATH=f'{bindir}:{os.environ["PATH"]}'))
   self.assertEqual(r.returncode,0,r.stderr)
   self.assertEqual((h/'.bashrc').read_text(),'original\n')
 def test_rollback_automatic(self):
  with tempfile.TemporaryDirectory() as d:
   p=Path(d);repo=p/'repo';(repo/'scripts').mkdir(parents=True)
   shutil.copy(ROOT/'install.sh',repo/'install.sh');shutil.copy(ROOT/'restore.sh',repo/'restore.sh')
   for f in ('common.sh','btop.sh'):shutil.copy(ROOT/'scripts'/f,repo/'scripts'/f)
   # A module that changes a managed file and then fails must be reverted by the automatic rollback.
   (repo/'scripts/btop.sh').write_text('echo changed > "$HOME/.config/btop/btop.conf"\nfalse\n')
   h=p/'home';(h/'.config/btop').mkdir(parents=True);(h/'.config/btop/btop.conf').write_text('original\n')
   b=p/'bin';b.mkdir()
   stubs={'sudo':'[[ ${1:-} == -n ]] && shift; exec "$@"','apt-get':'exit 0','apt-mark':'echo manual','dconf':'exit 0','fc-cache':'exit 0','gnome-shell':'echo "GNOME Shell 50.1"','dpkg-query':'echo "install ok installed"'}
   for name,body in stubs.items():(b/name).write_text(f'#!/bin/bash\n{body}\n');(b/name).chmod(0o755)
   env=dict(os.environ,HOME=str(h),PATH=f'{b}:{os.environ["PATH"]}',XDG_CURRENT_DESKTOP='ubuntu:GNOME',DBUS_SESSION_BUS_ADDRESS='unix:path=/nonexistent')
   r=subprocess.run(['bash',str(repo/'install.sh'),'--btop'],capture_output=True,text=True,input='',env=env)
   out=r.stdout+r.stderr
   self.assertNotEqual(r.returncode,0,out)
   self.assertIn('Automatic rollback complete',out)
   self.assertNotIn('Another installation/restore is running',out)
   self.assertEqual((h/'.config/btop/btop.conf').read_text(),'original\n')
 def test_cursor_tar_large_allowed(self):
  with tempfile.TemporaryDirectory() as d:
   p=Path(d);dest=p/'dest';dest.mkdir();tar=p/'ok.tar.gz';chunk=b'\0'*(8*1024*1024)
   # Stored (compresslevel=0) so the ratio guard stays quiet while the total exceeds the old 256 MiB cap.
   with tarfile.open(tar,'w:gz',compresslevel=0) as t:
    for i in range(33):
     info=tarfile.TarInfo(f'f{i}');info.size=len(chunk);t.addfile(info,io.BytesIO(chunk))
   subprocess.run(['python3',str(ROOT/'scripts/extract-cursor.py'),str(tar),str(dest)],check=True)
   self.assertEqual(len(list(dest.iterdir())),33)
 def test_trap_ignores_subshells(self):
  with tempfile.TemporaryDirectory() as d:
   p=Path(d);repo=p/'repo';(repo/'scripts').mkdir(parents=True)
   shutil.copy(ROOT/'install.sh',repo/'install.sh');shutil.copy(ROOT/'restore.sh',repo/'restore.sh')
   for f in ('common.sh','btop.sh'):shutil.copy(ROOT/'scripts'/f,repo/'scripts'/f)
   # A failing command substitution must not trigger the rollback trap.
   (repo/'scripts/btop.sh').write_text('echo "$(false)"\necho ok > "$HOME/ok"\n')
   h=p/'home';h.mkdir();b=p/'bin';b.mkdir()
   stubs={'sudo':'[[ ${1:-} == -n ]] && shift; exec "$@"','apt-get':'exit 0','apt-mark':'echo manual','dconf':'exit 0','fc-cache':'exit 0','gnome-shell':'echo "GNOME Shell 50.1"','dpkg-query':'echo "install ok installed"'}
   for name,body in stubs.items():(b/name).write_text(f'#!/bin/bash\n{body}\n');(b/name).chmod(0o755)
   env=dict(os.environ,HOME=str(h),PATH=f'{b}:{os.environ["PATH"]}',XDG_CURRENT_DESKTOP='ubuntu:GNOME',DBUS_SESSION_BUS_ADDRESS='unix:path=/nonexistent')
   r=subprocess.run(['bash',str(repo/'install.sh'),'--btop'],capture_output=True,text=True,input='',env=env)
   out=r.stdout+r.stderr
   self.assertEqual(r.returncode,0,out)
   self.assertTrue((h/'ok').exists(),out)
   self.assertNotIn('Rolling back',out)
 def test_grub_menu_config(self):
  s=(ROOT/'config/99-z-davooojkk-dualboot.cfg').read_text()
  self.assertIn('GRUB_TIMEOUT_STYLE=menu',s)
  self.assertIn('GRUB_DISABLE_OS_PROBER=false',s)
 def test_probe_other_os(self):
  with tempfile.TemporaryDirectory() as d:
   p=Path(d);b=p/'bin';b.mkdir();h=p/'home';h.mkdir();backup=p/'backup';backup.mkdir()
   stubs={'sudo':'exec "$@"','apt-get':'exit 0','apt':'exit 0'}
   for name,body in stubs.items():(b/name).write_text(f'#!/bin/bash\n{body}\n');(b/name).chmod(0o755)
   env=dict(os.environ,PATH=f'{b}:{os.environ["PATH"]}',BACKUP=str(backup))
   probe='source "$1"; probe_other_os'
   (b/'os-prober').write_text('#!/bin/bash\necho "/dev/sda1@/EFI/Microsoft/Boot/bootmgfw.efi:Windows Boot Manager:Windows:chain"\n');(b/'os-prober').chmod(0o755)
   r=subprocess.run(['bash','-c',probe,'_',str(ROOT/'scripts/common.sh')],capture_output=True,text=True,env=env)
   self.assertEqual(r.returncode,0,r.stderr); self.assertIn('Windows',r.stdout)
   self.assertIn('Windows',(backup/'os-prober.txt').read_text())
   (b/'os-prober').write_text('#!/bin/bash\nexit 0\n')
   r=subprocess.run(['bash','-c',probe,'_',str(ROOT/'scripts/common.sh')],capture_output=True,text=True,env=env)
   self.assertEqual(r.returncode,1,r.stderr)
   (b/'os-prober').unlink()
   # Simulate APT installing os-prober during detection: a PATH without the real os-prober.
   b3=p/'bin3';b3.mkdir()
   shutil.copy(b/'sudo',b3/'sudo'); shutil.copy(b/'apt-get',b3/'apt-get')
   os.symlink(shutil.which('timeout') or '/usr/bin/timeout',b3/'timeout')
   os.symlink(shutil.which('chmod') or '/bin/chmod',b3/'chmod')
   (b3/'apt-get').write_text(f'#!/bin/bash\nprintf "#!/bin/bash\\necho /dev/sda2:Windows:x:efi\\n" > {b3}/os-prober && chmod +x {b3}/os-prober\n')
   (b3/'apt-get').chmod(0o755)
   env3=dict(os.environ,PATH=str(b3),BACKUP=str(backup))
   r=subprocess.run(['/bin/bash','-c',probe,'_',str(ROOT/'scripts/common.sh')],capture_output=True,text=True,env=env3)
   self.assertEqual(r.returncode,0,r.stderr); self.assertIn('Windows',r.stdout)
 def test_settings_files(self):
  for f in sorted((ROOT/'config').glob('*-settings.txt')):
   for n,line in enumerate(f.read_text().splitlines(),1):
    if not line or line.startswith('#'): continue
    parts=line.split('|')
    self.assertIn(len(parts),(2,3),f'{f.name}:{n}: {line}')
    self.assertTrue(all(parts),f'{f.name}:{n}: empty field')
 def test_cleanup_declined(self):
  with tempfile.TemporaryDirectory() as d:
   p=Path(d);(p/'apt-get').write_text('#!/bin/bash\necho "$*" >> "$CALLS"\n');(p/'sudo').write_text('#!/bin/bash\necho sudo >> "$CALLS"; exit 99\n')
   for f in p.iterdir():f.chmod(0o755)
   env=dict(os.environ,PATH=str(p)+':'+os.environ['PATH'],STATE=d,CALLS=str(p/'calls'))
   subprocess.run(['bash','-c','set -eu; source "$1"; source "$2"','_',str(ROOT/'scripts/common.sh'),str(ROOT/'scripts/cleanup.sh')],input='n\n',text=True,env=env,check=True,capture_output=True)
   self.assertEqual((p/'calls').read_text().splitlines(),['-s autoremove'])
 def test_cursor_tar_escape(self):
  with tempfile.TemporaryDirectory() as d:
   p=Path(d);dest=p/'dest';dest.mkdir();tar=p/'bad.tar.gz'
   with tarfile.open(tar,'w:gz') as t:
    info=tarfile.TarInfo('../outside');info.size=1;t.addfile(info,io.BytesIO(b'x'))
   r=subprocess.run(['python3',str(ROOT/'scripts/extract-cursor.py'),str(tar),str(dest)],capture_output=True)
   self.assertNotEqual(r.returncode,0);self.assertFalse((p/'outside').exists())
 def test_cleanup_shared_dependency(self):
  with tempfile.TemporaryDirectory() as d:
   p=Path(d);(p/'project-installed-sassc').touch()
   (p/'apt-get').write_text('#!/bin/bash\necho "$*" >> "$CALLS"\nif [[ $* == *sassc* ]]; then printf "Remv sassc\\nRemv other-app\\n"; fi\n')
   (p/'dpkg-query').write_text('#!/bin/bash\nprintf "install ok installed\\n"\n')
   (p/'sudo').write_text('#!/bin/bash\necho sudo >> "$CALLS"; exit 99\n')
   for name in ('apt-get','dpkg-query','sudo'):(p/name).chmod(0o755)
   env=dict(os.environ,PATH=str(p)+':'+os.environ['PATH'],STATE=d,CALLS=str(p/'calls'))
   subprocess.run(['bash','-c','set -eu; source "$1"; source "$2"','_',str(ROOT/'scripts/common.sh'),str(ROOT/'scripts/cleanup.sh')],input='n\n',text=True,env=env,check=True,capture_output=True)
   self.assertNotIn('sudo',(p/'calls').read_text());self.assertIn('sassc',(p/'calls').read_text())
if __name__=='__main__':unittest.main()
