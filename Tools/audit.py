# coding: utf-8
import argparse,pathlib,re,json,plistlib,hashlib
P=pathlib.Path(__file__).resolve().parents[1]
parser=argparse.ArgumentParser()
parser.add_argument("--app",type=pathlib.Path,help="Verify the built .app and embedded widget")
args=parser.parse_args()
result={}
tier=['en-US','en-GB','en-CA','fr-CA','en-AU','de-DE','fr-FR','it-IT','nl-NL','ja-JP','ko-KR','sv-SE','da-DK','nb-NO','fi-FI']
langs=sorted(p.parent.stem for p in (P/'Resources').glob('*.lproj/Localizable.strings'))
assert set(tier+['zh-Hant','ar-SA','es','pt-BR'])<=set(langs)
sets=[]
for l in langs:
 text=(P/'Resources'/f'{l}.lproj/Localizable.strings').read_text()
 keys=re.findall(r'^"([^"]+)" =',text,re.M)
 assert len(set(keys))==len(keys),(l,"Duplicate keys")
 sets.append(set(keys))
assert all(s==sets[0] for s in sets)
result['locales']=langs;result['tier_1']=tier;result['localized_keys']=len(sets[0])
text='\n'.join(p.read_text() for p in (P/'Sources').glob('*.swift'))
keys=set(re.findall(r'(?:\.t|t)\("([a-z_]+)"\)',text));assert keys<=sets[0],keys-sets[0]
result['missing_literal_translation_keys']=[]
prod=list((P/'Sources').glob('*.swift'));tests=list((P/'Tests').glob('*.swift'));assert len(prod)+len(tests)<=6
result['production_swift_files']=len(prod);result['test_swift_files']=len(tests)
check=[*(P/'Sources').glob('*'),*(P/'Resources').glob('*.plist'),P/'PegPuzzle.xcodeproj/project.pbxproj']
for p in check:
 assert not re.search(r'/Users/|[\w.+-]+@[\w.-]+\.[a-z]{2,}',p.read_text()),str(p)
result['source_machine_traces']=False
pbx=(P/'PegPuzzle.xcodeproj/project.pbxproj').read_text();ids=set(re.findall(r'"([A-F0-9]{24})" = \{',pbx))
others=0
for other in P.parents[1].glob('*/*/*.xcodeproj/project.pbxproj'):
 if other==P/'PegPuzzle.xcodeproj/project.pbxproj':continue
 content=other.read_text(errors='replace');shared=ids&set(re.findall(r'\b[A-F0-9]{24}\b',content));assert not shared,(str(other),shared)
 assert 'com.pegpuzzle.app' not in content,str(other);others+=1
result['unique_pbx_objects']=len(ids);result['other_projects_compared']=others
levels=json.loads((P/'Resources/Circuits.json').read_text())
assert len(levels)==112 and {l['id'] for l in levels}==set(range(1,113))
geometry={json.dumps([l[k] for k in ('start','goal','pegs','gates')],sort_keys=True) for l in levels}
assert len(geometry)==112
result['bundled_levels']=112
result['world_level_counts']=[sum(l['world']==i for l in levels) for i in range(7)]
assert result['world_level_counts']==[16]*7
for name in ['PrismInfo.plist','FacetInfo.plist','Prism.entitlements','Facet.entitlements','PrivacyInfo.xcprivacy']:
 with (P/'Resources'/name).open('rb') as f:plistlib.load(f)
result['plist_validation']='passed'
result['bank_sha256']=hashlib.sha256((P/'Resources/Circuits.json').read_bytes()).hexdigest()
if args.app:
 canonical="7Peg"
 locales=langs
 verified_resources={}
 verified={}
 for bundle in (args.app,args.app/'PlugIns/PrismFacet.appex'):
  info=plistlib.loads((bundle/'Info.plist').read_bytes())
  assert info['CFBundleDevelopmentRegion']=='en-US',(bundle,info['CFBundleDevelopmentRegion'])
  assert info['CFBundleName']==canonical,(bundle,info['CFBundleName'])
  assert info['CFBundleDisplayName']==canonical,(bundle,info['CFBundleDisplayName'])
  resource_ids=sorted(entry['id'] for entry in json.loads((bundle/'Circuits.json').read_bytes()))
  assert resource_ids==list(range(1,113)),bundle
  base=plistlib.loads((bundle/'en-US.lproj'/'Localizable.strings').read_bytes())
  verified_resources[info['CFBundleIdentifier']]={}
  for code in locales:
   table=plistlib.loads((bundle/f'{code}.lproj'/'InfoPlist.strings').read_bytes())
   assert table['CFBundleDisplayName']==canonical,(bundle,code,table)
   copy=plistlib.loads((bundle/f'{code}.lproj'/'Localizable.strings').read_bytes())
   assert set(copy)==set(base)==sets[0],(bundle,code,set(copy)^set(base))
   critical=[f'workshop_{i}' for i in range(7)]+[f'workshop_rule_{i}' for i in range(7)]
   assert all(copy[key] and copy[key]!=key for key in critical),code
   assert all(isinstance(value,str) and value.strip() for value in copy.values()),(bundle,code)
   identical=[]
   if code.split('-')[0]!='en':
    # These are legitimate shared terms in the translated tables, including the canonical name.
    shared={'hints','privacy','version','widgets','ok','workshop_1'}
    identical=sorted(key for key in copy if copy[key]==base[key])
    assert not set(identical)-shared,(bundle,code,set(identical)-shared)
   verified_resources[info['CFBundleIdentifier']][code]={'keys':len(copy),'workshop_content_keys':len(critical),'puzzle_ids':len(resource_ids),'shared_terms_with_en_us':identical}
   assert canonical in copy['widget_explain'] and 'Peg Puzzle' not in copy['widget_explain'],(bundle,code)
  verified[info['CFBundleIdentifier']]={code:canonical for code in locales}
 import wave
 for cue in ('launch','contact','portal','miss','goal'):
  with wave.open(str(args.app/'BenchAudio'/f'{cue}.wav'),'rb') as audio:
   assert audio.getnchannels()==1 and audio.getframerate()==44100 and audio.getsampwidth()==2
   assert 0<audio.getnframes()<44100
 app_info=plistlib.loads((args.app/'Info.plist').read_bytes())
 assert app_info["UILaunchStoryboardName"]=="LaunchScreen"
 storyboard=args.app/'LaunchScreen.storyboardc'
 assert any(canonical.encode() in p.read_bytes() for p in storyboard.glob('*.nib'))
 assert not (args.app/'Watch').exists()
 name_values={p.stem:json.loads(p.read_bytes())['name'] for p in (P/'Store').glob('*.json')}
 assert all(name==canonical for name in name_values.values()),name_values
 brand={'display_name':canonical,'code_points':[ord(c) for c in canonical],
        'compiled_bundles':verified,'native_launch_screen':canonical,
        'watch_target':False,'store_source_names':name_values}
 localization={'base_language':'en-US','tier_1':tier,'all_packaged_locales':langs,
               'compiled_bundles':verified_resources,'puzzle_ids':list(range(1,113))}
 (P/'QA'/'TierLocalization.json').write_text(json.dumps(localization,indent=2)+'\n')
 (P/'QA'/'CanonicalName.json').write_text(json.dumps(brand,indent=2)+'\n')
(P/'QA/WorkshopStaticAudit.json').write_text(json.dumps(result,indent=2)+'\n')
print(json.dumps(result,indent=2))
