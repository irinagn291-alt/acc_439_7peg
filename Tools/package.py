import pathlib,zipfile,hashlib,json
P=pathlib.Path(__file__).resolve().parents[1]
files=[]
for dirname in ['Sources','Resources','Tests','Tools','Store','PegPuzzle.xcodeproj']:
 files.extend(p for p in (P/dirname).rglob('*') if p.is_file() and not any(s in ['__pycache__','xcuserdata','.DS_Store'] for s in p.parts))
files.extend(P/n for n in ['README.md','REPORT.md'])
files.extend(P/'QA'/n for n in ['AppleReferences.md','IconPrompt.txt','StaticAudit.json','PhysicsProof.json','ArchiveAudit.json','BundleLocales.json','SimulatorSigning.md'])
with zipfile.ZipFile(P/'7Peg-Source.zip','w',zipfile.ZIP_DEFLATED,compresslevel=9) as z:
 for p in sorted(files):z.write(p,p.relative_to(P))
archive=P/'Build/PegPuzzle.xcarchive'
with zipfile.ZipFile(P/'7Peg-iOS-unsigned.zip','w',zipfile.ZIP_DEFLATED,compresslevel=9) as z:
 for p in sorted(archive.rglob('*')):
  if p.is_file():z.write(p,pathlib.Path('PegPuzzle.xcarchive')/p.relative_to(archive))
manifest={p.name:hashlib.sha256(p.read_bytes()).hexdigest() for p in [P/'7Peg-Source.zip',P/'7Peg-iOS-unsigned.zip']}
(P/'QA/DeliverySHA256.json').write_text(json.dumps(manifest,indent=2))
print(json.dumps(manifest,indent=2))
