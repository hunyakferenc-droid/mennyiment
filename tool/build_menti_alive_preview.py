"""Build the explicit unapproved-media review variant in an isolated tracked tree.
Never edits the working pubspec, copies secrets or approves clips. REVIEW has a separate Android sandbox.
"""
import argparse,hashlib,json,os,shutil,subprocess,tarfile,tempfile
from pathlib import Path


from menti_beta_android import prepare_review_android, ensure_committed_source
from menti_review_media import prepare_review_media

root=Path(__file__).resolve().parents[1]
p=argparse.ArgumentParser();p.add_argument('--platform',choices=['web','apk'],required=True);p.add_argument('--output',type=Path,required=True);p.add_argument('--studio',action='store_true',help='Build the 18-look Animation Studio');p.add_argument('--universe',action='store_true',help='Enable the Menti Universe home REVIEW');p.add_argument('--daily',action='store_true',help='Enable Mai Menti in the home REVIEW');p.add_argument('--home',action='store_true',help='Build actual home reactions and Fitness Club');p.add_argument('--device', help='Run native REVIEW integration tests instead of producing a distributable');p.add_argument('--flutter',default='flutter');p.add_argument('--integration-test',choices=['integration_test/android_upgrade_read_test.dart','integration_test/mai_menti_device_test.dart','integration_test/menti_universe_device_test.dart']);a=p.parse_args()
if a.universe and not a.home:raise SystemExit('Universe REVIEW requires --home.')
if a.daily and not a.home:raise SystemExit('Mai Menti requires --home.')
if a.integration_test and (not a.device or not a.home):raise SystemExit('Custom native read verification requires --home and --device.')
try:ensure_committed_source(root)
except ValueError as error:raise SystemExit(str(error))
resolved_flutter=shutil.which(a.flutter)
if resolved_flutter is None:raise SystemExit('Flutter SDK not found. Add Flutter bin to PATH or use --flutter; the ready Web ZIP needs no SDK or Python.')
a.flutter=resolved_flutter
build_env={k:v for k,v in os.environ.items() if not k.startswith("MENNYIMENT_")}
a.output=a.output.resolve()
if a.output.exists() and any(a.output.iterdir()):raise SystemExit('Output must be empty; existing files are preserved.')
source=subprocess.check_output(['git','rev-parse','HEAD'],cwd=root,text=True).strip()
with tempfile.TemporaryDirectory(prefix='mennyiment-alive-review-')as directory:
 work=Path(directory)
 process=subprocess.Popen(['git','archive','HEAD'],cwd=root,stdout=subprocess.PIPE)
 with tarfile.open(fileobj=process.stdout,mode='r|')as archive:archive.extractall(work,filter='data')
 if process.wait()!=0:raise SystemExit('Could not archive source')
 catalog,additions=prepare_review_media(work,studio=a.studio or a.home)
 pubspec=work/'pubspec.yaml';text=pubspec.read_text(encoding='utf-8')
 version=next(line.removeprefix('version: ').strip() for line in text.splitlines() if line.startswith('version: '))
 # Only full-look posters and existing offline font licenses are needed here.
 # The normal application's full asset manifest remains untouched.
 review_assets=['assets/menti_life/catalog.json','assets/images/menti_complete/',
                'assets/fonts/roboto/LICENSE.txt','assets/fonts/roboto/README.md',
                'assets/fonts/menti_emoji/OFL.txt']+additions
 if a.home:
  review_assets=[line.strip()[2:] for line in text.split('  assets:\n',1)[1].splitlines() if line.strip().startswith('- assets/')] + additions
 text=text.split('  assets:\n',1)[0]+'  assets:\n'+''.join('    - '+x+'\n'for x in review_assets)
 pubspec.write_text(text,encoding='utf-8')
 prepare_review_android(work, studio=a.studio or a.home, home=a.home)
 subprocess.run([a.flutter,'pub','get'],cwd=work,env=build_env,check=True)
 universe=['--dart-define=MENTI_UNIVERSE_REVIEW=true'] if a.universe else []
 if a.device:
  if a.platform!='apk': raise SystemExit('Device integration requires apk platform')
  defines=['--dart-define=MENTI_DAILY_REVIEW=true'] if a.daily else []
  subprocess.run([a.flutter,'test',(a.integration_test or ('integration_test/menti_home_review_test.dart' if a.home else 'integration_test/menti_beta_review_test.dart')),'-d',a.device,'--dart-define=MENTI_ALIVE_REVIEW=true',*defines,*universe,'--no-pub','--no-uninstall','--no-dds','--reporter','expanded'],cwd=work,env=build_env,check=True)
  raise SystemExit(0)
 command=[a.flutter,'build',a.platform,'--target',('tool/menti_home_review.dart' if a.home else 'tool/menti_animation_studio.dart' if a.studio else 'tool/menti_alive_preview.dart'),'--dart-define=MENTI_ALIVE_REVIEW=true','--no-pub']
 command.extend(universe)
 if a.daily: command.append('--dart-define=MENTI_DAILY_REVIEW=true')
 command+=['--no-web-resources-cdn','--no-wasm-dry-run']if a.platform=='web'else['--debug']
 subprocess.run(command,cwd=work,env=build_env,check=True)
 a.output.mkdir(parents=True,exist_ok=True)
 built=work/('build/web'if a.platform=='web'else'build/app/outputs/flutter-apk')
 if a.platform=='web':
  shutil.copytree(built,a.output,dirs_exist_ok=True)
  for name in ['INDITAS.cmd','INDITAS.ps1']:shutil.copyfile(work/'tool/windows'/name,a.output/name)
 else:
  shutil.copyfile(built/'app-debug.apk',a.output/'app-debug.apk')
  (a.output/'app-debug.apk.sha256').write_text(hashlib.sha256((a.output/'app-debug.apk').read_bytes()).hexdigest()+'  app-debug.apk\n')
 shutil.copyfile(work/('docs/menti-identity-universe/atadas-hu.md' if a.universe and version.startswith('5.') else 'docs/menti-life-complete/atadas-hu.md' if a.universe else 'docs/play-3.3/kiprobalas-hu.md' if a.home else 'docs/menti-animation-studio/kiprobalas-hu.md' if a.studio else 'docs/menti-beta/kiprobalas-hu.md'),a.output/'OLVASDEL-REVIEW.txt')
 if a.universe:
  for name in ('menti-universe','menti-life-41','menti-life-complete','menti-life','menti-identity-universe'):
   if not (work/'docs'/name).is_dir(): continue
   shutil.copytree(work/'docs'/name,a.output/'utmutatok'/name)
  shutil.copyfile(work/'docs/play-internal-3.8-hu.md',a.output/'utmutatok/play-internal-3.8-hu.md')
 (a.output/'build-info.txt').write_text(f'source_commit={source}\nversion={version}\nvariant={"universe-review" if a.universe else "home-review" if a.home else "developer-preview"}\napplication_id=com.example.mennyiment.review\napproved_media={len(json.loads((work/'assets/menti_life/catalog.json').read_text())['clips'])}\nreview_media={len(catalog["clips"])}\nurl=http://127.0.0.1:7357\n')
print('Isolated developer preview built:',a.output)
