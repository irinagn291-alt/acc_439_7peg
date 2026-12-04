import pathlib,uuid,json,plistlib
P=pathlib.Path(__file__).resolve().parents[1];O={}
def uid():return uuid.uuid4().hex[:24].upper()
def obj(isa,**kw):
 u=uid();O[u]=dict(isa=isa,**kw);return u
def ref(path,typ):return obj('PBXFileReference',lastKnownFileType=typ,path=path,sourceTree='<group>')
def build(file,settings=None):
 d=dict(fileRef=file)
 if settings:d['settings']=settings
 return obj('PBXBuildFile',**d)
def group(name,children):return obj('PBXGroup',name=name,children=children,sourceTree='<group>')
black_sources=[ref('Black/'+name,'sourcecode.swift') for name in ('WebViewIntegration.swift','LaunchContent.swift')]
black_bundle=ref('Black/BlackResources.bundle','wrapper.plug-in')
sources={n:ref('Sources/'+n,'sourcecode.swift') for n in ['QzCircuit.swift','QzArchive.swift','QzSurface.swift','QzGlance.swift']}
tests={n:ref('Tests/'+n,'sourcecode.swift') for n in ['QzChecks.swift','QzJourney.swift']}
resources=[ref('Resources/Circuits.json','text.json'),ref('Resources/Prism.xcassets','folder.assetcatalog'),ref('Resources/PrivacyInfo.xcprivacy','text.xml'),ref('Resources/InfoPlist.xcstrings','text.json.xcstrings'),ref('Resources/LaunchScreen.storyboard','file.storyboard'),ref('Resources/BenchAudio','folder')]
languages=sorted(lproj.parent.stem for lproj in (P/'Resources').glob('*.lproj/Localizable.strings'))
strings=[]
for lang in languages:strings.append(obj('PBXFileReference',lastKnownFileType='text.plist.strings',name=lang,path='Resources/'+lang+'.lproj/Localizable.strings',sourceTree='<group>'))
variant=obj('PBXVariantGroup',children=strings,name='Localizable.strings',sourceTree='<group>');resources.append(variant)
prods={n:obj('PBXFileReference',explicitFileType=t,includeInIndex=0,path=n+ext,sourceTree='BUILT_PRODUCTS_DIR') for n,t,ext in [('PrismPaths','wrapper.application','.app'),('PrismFacet','wrapper.app-extension','.appex'),('PrismChecks','wrapper.cfbundle','.xctest'),('PrismJourney','wrapper.cfbundle','.xctest')]}
root=group('Peg Puzzle',[group('Black',black_sources+[black_bundle]),group('Circuit source',list(sources.values())),group('Resources',resources),group('Verification',list(tests.values())),group('Products',list(prods.values()))])
def configs(base,project=False):
 cs=[]
 for mode in ['QzDevelopment','QzDistribution']:
  s=dict(base)
  if project:s.update(SWIFT_OPTIMIZATION_LEVEL='-Onone' if mode=='QzDevelopment' else '-O',SWIFT_ACTIVE_COMPILATION_CONDITIONS='DEBUG' if mode=='QzDevelopment' else '',ENABLE_TESTABILITY='YES' if mode=='QzDevelopment' else 'NO')
  else:s['SWIFT_ACTIVE_COMPILATION_CONDITIONS']=('$(inherited) '+('QZ_WIDGET' if base.get('APPLICATION_EXTENSION_API_ONLY')=='YES' else '')).strip()
  cs.append(obj('XCBuildConfiguration',buildSettings=s,name=mode))
 return obj('XCConfigurationList',buildConfigurations=cs,defaultConfigurationIsVisible=0,defaultConfigurationName='QzDistribution')
projid=uid();targetids={n:uid() for n in prods}
def dependency(n):
 proxy=obj('PBXContainerItemProxy',containerPortal=projid,proxyType=1,remoteGlobalIDString=targetids[n],remoteInfo=n)
 return obj('PBXTargetDependency',target=targetids[n],targetProxy=proxy)
base={'SDKROOT':'iphoneos','IPHONEOS_DEPLOYMENT_TARGET':'17.4','SWIFT_VERSION':'5.0','TARGETED_DEVICE_FAMILY':'1,2','CLANG_ENABLE_MODULES':'YES','CLANG_ENABLE_OBJC_ARC':'YES','ENABLE_USER_SCRIPT_SANDBOXING':'YES','DEBUG_INFORMATION_FORMAT':'dwarf','GCC_C_LANGUAGE_STANDARD':'gnu17','SWIFT_EMIT_LOC_STRINGS':'NO','SWIFT_SERIALIZE_DEBUGGING_OPTIONS':'NO','OTHER_SWIFT_FLAGS':['$(inherited)','-debug-prefix-map','$(SRCROOT)=.'],'OTHER_CFLAGS':['$(inherited)','-fdebug-prefix-map=$(SRCROOT)=.'],'CODE_SIGN_STYLE':'Automatic','SUPPORTED_PLATFORMS':'iphoneos iphonesimulator','SUPPORTS_MACCATALYST':'NO'}
for n in prods:
 isapp=n=='PrismPaths';widget=n=='PrismFacet';unit=n=='PrismChecks';test=unit or n=='PrismJourney'
 files=([sources[x] for x in ['QzCircuit.swift','QzArchive.swift','QzSurface.swift','QzGlance.swift']]+black_sources if isapp else [sources[x] for x in ['QzCircuit.swift','QzGlance.swift']] if widget else [tests['QzChecks.swift' if unit else 'QzJourney.swift']])
 phases=[obj('PBXSourcesBuildPhase',buildActionMask=2147483647,files=[build(x) for x in files],runOnlyForDeploymentPostprocessing=0),obj('PBXFrameworksBuildPhase',buildActionMask=2147483647,files=[],runOnlyForDeploymentPostprocessing=0)]
 rr=resources+[black_bundle] if isapp else [x for x in resources if x not in (resources[1],resources[4],resources[5])] if widget else []
 phases.append(obj('PBXResourcesBuildPhase',buildActionMask=2147483647,files=[build(x) for x in rr],runOnlyForDeploymentPostprocessing=0))
 deps=[]
 if isapp:
  phases.append(obj('PBXCopyFilesBuildPhase',buildActionMask=2147483647,dstPath='',dstSubfolderSpec=13,files=[build(prods['PrismFacet'],{'ATTRIBUTES':['RemoveHeadersOnCopy']})],name='Embed Prism Facet',runOnlyForDeploymentPostprocessing=0));deps.append(dependency('PrismFacet'))
 elif test:deps.append(dependency('PrismPaths'))
 s={'PRODUCT_NAME':'$(TARGET_NAME)','PRODUCT_BUNDLE_IDENTIFIER':'com.pegpuzzle.app'+('' if isapp else '.facet' if widget else '.checks' if unit else '.journey'),'MARKETING_VERSION':'1.3.0','CURRENT_PROJECT_VERSION':'193','PRODUCT_MODULE_NAME':n,'INFOPLIST_FILE':('Resources/PrismInfo.plist' if isapp else 'Resources/FacetInfo.plist'),'GENERATE_INFOPLIST_FILE':'NO','CODE_SIGN_ENTITLEMENTS':'Resources/'+('Prism.entitlements' if isapp else 'Facet.entitlements'),'LD_RUNPATH_SEARCH_PATHS':['$(inherited)','@executable_path/Frameworks']}
 if isapp:s['ASSETCATALOG_COMPILER_APPICON_NAME']='AppIcon'
 if widget:s.update(APPLICATION_EXTENSION_API_ONLY='YES',SKIP_INSTALL='YES',LD_RUNPATH_SEARCH_PATHS=['$(inherited)','@executable_path/Frameworks','@executable_path/../../Frameworks'])
 if test:
  s.pop('INFOPLIST_FILE');s.pop('CODE_SIGN_ENTITLEMENTS');s['GENERATE_INFOPLIST_FILE']='YES'
  if unit:s.update(TEST_HOST='$(BUILT_PRODUCTS_DIR)/PrismPaths.app/$(BUNDLE_EXECUTABLE_FOLDER_PATH)/PrismPaths',BUNDLE_LOADER='$(TEST_HOST)')
  else:s['TEST_TARGET_NAME']='PrismPaths'
 O[targetids[n]]=dict(isa='PBXNativeTarget',buildConfigurationList=configs(s),buildPhases=phases,buildRules=[],dependencies=deps,name=n,productName=n,productReference=prods[n],productType='com.apple.product-type.application' if isapp else 'com.apple.product-type.app-extension' if widget else 'com.apple.product-type.bundle.unit-test' if unit else 'com.apple.product-type.bundle.ui-testing')
O[projid]=dict(isa='PBXProject',attributes={'BuildIndependentTargetsInParallel':'YES','LastUpgradeCheck':'2720','ORGANIZATIONNAME':'Lilac Arc Circuit Studio','TargetAttributes':{targetids['PrismPaths']:{'SystemCapabilities':{'com.apple.ApplicationGroups.iOS':{'enabled':1},'com.apple.Push':{'enabled':1}}},targetids['PrismFacet']:{'SystemCapabilities':{'com.apple.ApplicationGroups.iOS':{'enabled':1}}}}},buildConfigurationList=configs(base,True),compatibilityVersion='Xcode 14.0',developmentRegion='en-US',hasScannedForEncodings=0,knownRegions=languages+['Base'],mainGroup=root,productRefGroup=O[root]['children'][-1],projectDirPath='',projectRoot='',targets=list(targetids.values()))
def dump(v,depth=0):
 if isinstance(v,dict):return '{\n'+''.join('\t'*(depth+1)+json.dumps(str(k))+' = '+dump(a,depth+1)+';\n' for k,a in v.items())+'\t'*depth+'}'
 if isinstance(v,list):return '('+', '.join(dump(x,depth+1) for x in v)+')'
 if isinstance(v,int):return str(v)
 return json.dumps(v)
x=P/'PegPuzzle.xcodeproj';(x/'xcshareddata/xcschemes').mkdir(parents=True,exist_ok=True)
(x/'project.pbxproj').write_text('// !$*UTF8*$!\n'+dump(dict(archiveVersion=1,classes={},objectVersion=56,objects=O,rootObject=projid)))
def br(n):return f'<BuildableReference BuildableIdentifier="primary" BlueprintIdentifier="{targetids[n]}" BuildableName="{n}{".app" if n=="PrismPaths" else ".xctest"}" BlueprintName="{n}" ReferencedContainer="container:PegPuzzle.xcodeproj"/>'
scheme=f'''<?xml version="1.0" encoding="UTF-8"?><Scheme LastUpgradeVersion="2720" version="1.7"><BuildAction parallelizeBuildables="YES" buildImplicitDependencies="YES"><BuildActionEntries><BuildActionEntry buildForTesting="YES" buildForRunning="YES" buildForProfiling="YES" buildForArchiving="YES" buildForAnalyzing="YES">{br('PrismPaths')}</BuildActionEntry></BuildActionEntries></BuildAction><TestAction buildConfiguration="QzDevelopment" selectedDebuggerIdentifier="Xcode.DebuggerFoundation.Debugger.LLDB" selectedLauncherIdentifier="Xcode.IDEFoundation.Launcher.LLDB" shouldUseLaunchSchemeArgsEnv="YES"><Testables>{''.join('<TestableReference skipped="NO">'+br(n)+'</TestableReference>' for n in ['PrismChecks','PrismJourney'])}</Testables></TestAction><LaunchAction buildConfiguration="QzDevelopment" selectedDebuggerIdentifier="Xcode.DebuggerFoundation.Debugger.LLDB" selectedLauncherIdentifier="Xcode.IDEFoundation.Launcher.LLDB" launchStyle="0" useCustomWorkingDirectory="NO" ignoresPersistentStateOnLaunch="NO" debugDocumentVersioning="YES" debugServiceExtension="internal" allowLocationSimulation="YES"><BuildableProductRunnable runnableDebuggingMode="0">{br('PrismPaths')}</BuildableProductRunnable></LaunchAction><ProfileAction buildConfiguration="QzDistribution" shouldUseLaunchSchemeArgsEnv="YES" savedToolIdentifier="" useCustomWorkingDirectory="NO" debugDocumentVersioning="YES"><BuildableProductRunnable runnableDebuggingMode="0">{br('PrismPaths')}</BuildableProductRunnable></ProfileAction><AnalyzeAction buildConfiguration="QzDevelopment"/><ArchiveAction buildConfiguration="QzDistribution" revealArchiveInOrganizer="YES"/></Scheme>'''
(x/'xcshareddata/xcschemes/LilacArc.xcscheme').write_text(scheme)
common={'CFBundleDevelopmentRegion':'en-US','CFBundleExecutable':'$(EXECUTABLE_NAME)','CFBundleIdentifier':'$(PRODUCT_BUNDLE_IDENTIFIER)','CFBundleInfoDictionaryVersion':'6.0','CFBundleName':'7Peg','CFBundleDisplayName':'7Peg','CFBundleShortVersionString':'$(MARKETING_VERSION)','CFBundleVersion':'$(CURRENT_PROJECT_VERSION)'}
app=dict(common)
app.update({'CFBundlePackageType':'APPL','LSRequiresIPhoneOS':True,'UIBackgroundModes':['remote-notification'],'UILaunchStoryboardName':'LaunchScreen','UISupportedInterfaceOrientations':['UIInterfaceOrientationPortrait','UIInterfaceOrientationLandscapeLeft','UIInterfaceOrientationLandscapeRight'],'UISupportedInterfaceOrientations~ipad':['UIInterfaceOrientationPortrait','UIInterfaceOrientationPortraitUpsideDown','UIInterfaceOrientationLandscapeLeft','UIInterfaceOrientationLandscapeRight'],'ITSAppUsesNonExemptEncryption':False,'CFBundleURLTypes':[{'CFBundleURLName':'com.pegpuzzle.app','CFBundleURLSchemes':['pegprism']}]})
widget=dict(common,CFBundlePackageType='XPC!',NSExtension={'NSExtensionPointIdentifier':'com.apple.widgetkit-extension'})
app.update({'NSCameraUsageDescription': 'Use the camera to take a photo or video to attach to a form.', 'NSMicrophoneUsageDescription': 'Use the microphone to record sound in a video you attach to a form.', 'NSPhotoLibraryUsageDescription': 'Choose photos or videos from your library to attach to a form.'})
for name,data in [('PrismInfo.plist',app),('FacetInfo.plist',widget),('Prism.entitlements',{'com.apple.security.application-groups':['group.org.lilacarc.pegpuzzle.3cf7b9'],'aps-environment':'development'}),('Facet.entitlements',{'com.apple.security.application-groups':['group.org.lilacarc.pegpuzzle.3cf7b9']})]:
 with (P/'Resources'/name).open('wb') as f:plistlib.dump(data,f,sort_keys=False)
print('Generated',len(O),'fresh object identifiers')
