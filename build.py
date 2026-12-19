import zipfile, re, pathlib, json, os
prop = open('module.prop').read()
v = re.search(r'^version=(.*)$', prop, re.M).group(1)
code = int(re.search(r'^versionCode=(.*)$', prop, re.M).group(1))
repo = os.environ.get('REPO', 'Bouteillepleine/GameHyperModeUnlock')
files = ['module.prop','common.sh','flags.conf','customize.sh','post-fs-data.sh','service.sh','action.sh','uninstall.sh','coldstart.sh','sliders.sh',
         'webroot/index.html','META-INF/com/google/android/update-binary','META-INF/com/google/android/updater-script']
for f in files:
    assert b'\r' not in open(f,'rb').read(), f
out = pathlib.Path('dist') / f'GameHyperModeUnlock_{v}.zip'
out.parent.mkdir(exist_ok=True)
for old in out.parent.glob('*.zip'): old.unlink()
with zipfile.ZipFile(out, 'w', zipfile.ZIP_DEFLATED) as z:
    for f in files: z.write(f, f)
base = f'https://github.com/{repo}/releases/download/{v}'
(pathlib.Path('dist') / 'update.json').write_text(json.dumps(
    {'version': v, 'versionCode': code, 'zipUrl': f'{base}/{out.name}', 'changelog': f'{base}/changelog.md'}, indent=2) + '\n')
print(out)
