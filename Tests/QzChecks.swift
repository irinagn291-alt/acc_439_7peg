import XCTest
@testable import PrismPaths

final class QzChecks:XCTestCase {
 func testEveryBundledCircuitHasDeterministicSolution() throws {
  let levels=F5z.load()
  XCTAssertEqual(Set(levels.map(\.id)),Set(1...112))
  XCTAssertEqual(levels.count,112)
  let encoder=JSONEncoder()
  encoder.outputFormatting=[.sortedKeys]
  let geometries=try levels.map { level in
   try encoder.encode([encoder.encode(level.start),encoder.encode(level.goal),
                       encoder.encode(level.pegs),encoder.encode(level.gates)])
  }
  XCTAssertEqual(Set(geometries).count,112)
  for world in 0..<7 { XCTAssertEqual(levels.filter{$0.world==world}.count,16) }
  for l in levels {
   XCTAssertEqual(l.solution,(l.solution*2).rounded()/2)
   XCTAssertTrue((-175...175).contains(l.solution))
   if l.world==1 { XCTAssertEqual(l.grazing,true) }
   if [4,6].contains(l.world) { XCTAssertEqual(Set(l.order ?? []).count,2) }
   if l.world==5 { XCTAssertEqual(l.corridor?.count,2) }
   if [3,6].contains(l.world) { XCTAssertGreaterThan(l.transits,0) }
   let t=L7a.d2(l,l.solution),other=L7a.d2(l,l.solution)
   XCTAssertTrue(t.won,"Unsolved circuit \(l.id)")
   XCTAssertGreaterThanOrEqual(t.hits,l.hits)
   XCTAssertGreaterThanOrEqual(t.transits,l.transits)
   XCTAssertLessThanOrEqual(t.accuracy,8,"Three-star solution \(l.id)")
   XCTAssertEqual(t.impacts.count,t.hits)
   XCTAssertTrue(t.impacts.allSatisfy{t.points.indices.contains($0)})
   XCTAssertEqual(t.impacts,other.impacts)
   XCTAssertEqual(t.points,other.points)
   XCTAssertEqual(t.accuracy,other.accuracy)
   XCTAssertTrue(t.points.allSatisfy{$0.x.isFinite && $0.y.isFinite && $0.x>=5 && $0.x<=315 && $0.y>=5 && $0.y<=475})
   if l.transits>0 {XCTAssertFalse(t.breaks.isEmpty)}
  }
 }

 func testHintCurrencyAndMedal() throws {
  let levels=F5z.load(),date=Date()
  var save=B3k()
  XCTAssertFalse(save.s2(2))
  for l in levels.prefix(8) {
   if l.id==2 { XCTAssertTrue(save.s2(2));XCTAssertTrue(save.s2(2)) }
   save.record(l.id,L7a.d2(l,l.solution),date:date)
  }
  XCTAssertEqual(save.earned,24)
  XCTAssertEqual(save.spent,2)
  XCTAssertEqual(save.cleanSolutions.count,7)
  XCTAssertTrue(save.hasMedal)
  XCTAssertTrue(save.s2(1))
  let copy=try JSONDecoder().decode(B3k.self,from:JSONEncoder().encode(save))
  XCTAssertTrue(copy.hasMedal)
  XCTAssertEqual(copy.cleanSolutions,save.cleanSolutions)
  XCTAssertEqual(copy.usedHints,[1,2])
 }

 func testLegacyArchiveAndCalendarChanges() throws {
  let old=Data(#"{"best":{"1":3,"2":2},"usedHints":[2],"spent":2,"theme":0,"language":"en","reminders":false,"days":{"2026-01-03":2},"launches":{"3":2}}"#.utf8)
  var save=try JSONDecoder().decode(B3k.self,from:old)
  XCTAssertNil(save.soundEnabled)
  save.soundEnabled=false
  XCTAssertEqual(save.best,["1":3,"2":2])
  XCTAssertEqual(save.cleanSolutions,[1])
  XCTAssertEqual(save.launchCount(3,week:nil),2)
  let calendar=F5z.c0
  let sunday=try XCTUnwrap(calendar.date(from:DateComponents(year:2026,month:12,day:6,hour:23,minute:59)))
  let monday=sunday.addingTimeInterval(60)
  XCTAssertNotEqual(F5z.day(sunday),F5z.day(monday))
  XCTAssertNotEqual(F5z.daily(sunday),F5z.daily(monday))
  let levels=F5z.load()
  XCTAssertNotEqual(F5z.weekLevels(sunday,levels).map(\.id),F5z.weekLevels(monday,levels).map(\.id))
  XCTAssertEqual(Set(F5z.weekLevels(monday,levels).map(\.world)),Set(0..<7))
  for date in [sunday,monday] {
   let l=try XCTUnwrap(levels.first { $0.id == F5z.daily(date) })
   save.record(l.id,L7a.d2(l,l.solution),date:date,day:F5z.day(date))
  }
  let copy=try JSONDecoder().decode(B3k.self,from:JSONEncoder().encode(save))
  XCTAssertEqual(copy.soundEnabled,false)
  XCTAssertEqual(copy.days,"2026-01-03 2026-12-06 2026-12-07".split(separator:" ").reduce(into:[:]) {
   $0[String($1)] = $1 == "2026-01-03" ? 2:3
  })
  XCTAssertEqual(copy.best["1"],3)
 }

 func testFirstAccuracyAndWeeklyRecords() throws {
  let level=try XCTUnwrap(F5z.load().first)
  let miss=L7a.d2(level,0), win=L7a.d2(level,level.solution)
  XCTAssertFalse(miss.won)
  XCTAssertTrue(win.won)
  XCTAssertNotNil(win.divergence(from:miss))
  XCTAssertNil(win.divergence(from:win))
  let date=Date(), week="2026-11-30"
  var save=B3k()
  XCTAssertEqual(save.record(level.id,miss,date:date),1)
  XCTAssertEqual(save.record(level.id,miss,date:date,week:week),1)
  XCTAssertEqual(save.launchCount(level.id,week:nil),1)
  XCTAssertEqual(save.record(level.id,win,date:date,week:week),2)
  XCTAssertEqual(save.weeklyResults(week),["1":WeeklyResult(stars:2,shots:2)])
  save.record(level.id,win,date:date,week:week)
  XCTAssertEqual(save.weeklyResults(week),["1":WeeklyResult(stars:3,shots:1)])
  XCTAssertTrue(save.weeklyResults("2026-12-07").isEmpty)
  XCTAssertEqual(save.firstLaunches.count,1)
  XCTAssertEqual(save.firstLaunches.first?.distance,miss.closestDistance)
  XCTAssertEqual(save.firstLaunches.first?.won,false)
 }

 func testRatingsAndRequiredContacts() throws {
  XCTAssertEqual(L7a.u8(1,0),3)
  XCTAssertEqual(L7a.u8(1,9),2)
  XCTAssertEqual(L7a.u8(3,0),2)
  XCTAssertEqual(L7a.u8(4,0),1)
  var l=try XCTUnwrap(F5z.load().first)
  l.hits=999
  XCTAssertFalse(L7a.d2(l,l.solution).won)
  l.hits=1
  l.order=[999]
  XCTAssertFalse(L7a.d2(l,l.solution).won)
  l.order=nil
  l.corridor=[Jp6(x:-100,y:-100)]
  XCTAssertFalse(L7a.d2(l,l.solution).won)
 }

 func testTierLanguageResolution() {
  let tier=["en-US","en-GB","en-CA","fr-CA","en-AU","de-DE","fr-FR","it-IT","nl-NL",
            "ja-JP","ko-KR","sv-SE","da-DK","nb-NO","fi-FI"]
  for code in tier {
   XCTAssertEqual(F5z.resolveLanguage(code),code)
   XCTAssertNotNil(Bundle.main.path(forResource:code,ofType:"lproj"))
   for key in ["intro_start","daily","tournament_rules","workshop_rule_5","widget_description"] {
    XCTAssertNotEqual(F5z.text(key,code),key)
   }
  }
  let aliases=["de":"de-DE","fr":"fr-FR","it":"it-IT","ja":"ja-JP","ko":"ko-KR",
               "no_NO":"nb-NO","zh_Hant_TW":"zh-Hant","ar":"ar-SA","pt":"pt-BR","es-MX":"es"]
  for (input,expected) in aliases { XCTAssertEqual(F5z.resolveLanguage(input),expected) }
  for unsupported in ["ru-RU","tr-TR","zh-Hans","xx"] {
   XCTAssertEqual(F5z.resolveLanguage(unsupported),"en-US")
  }
  XCTAssertEqual(F5z.resolveLanguage(nil),"en-US")
  XCTAssertEqual(F5z.resolveLanguage("en",region:"CA"),"en-CA")
  XCTAssertEqual(F5z.resolveLanguage("fr",region:"CA"),"fr-CA")
  XCTAssertNotEqual(F5z.text("distance","en-GB"),F5z.text("distance","en-US"))
  XCTAssertNotEqual(F5z.text("daily_nine","en-AU"),F5z.text("daily_nine","en-US"))
 }

 func testCanonicalBundleNameAndTranslatedWidgetCopy() throws {
  let exact="7Peg"
  XCTAssertEqual(Array(F5z.appName.utf8),Array(exact.utf8))
  XCTAssertEqual(Bundle.main.infoDictionary?["CFBundleDisplayName"] as? String,exact)
  XCTAssertEqual(Bundle.main.infoDictionary?["CFBundleName"] as? String,exact)
  for language in F5z.languageOptions.map(\.code)+["en","de","fr","it"] {
   let folder=try XCTUnwrap(Bundle.main.path(forResource:language,ofType:"lproj"))
   let strings=URL(fileURLWithPath:folder).appending(path:"InfoPlist.strings")
   let value=try PropertyListSerialization.propertyList(from:Data(contentsOf:strings),format:nil)
   let name=try XCTUnwrap((value as? [String:String])?["CFBundleDisplayName"])
   XCTAssertEqual(Array(name.utf8),Array(exact.utf8),language)
   XCTAssertTrue(F5z.text("widget_explain",language).contains(exact),language)
   XCTAssertFalse(F5z.text("widget_explain",language).contains("Peg Puzzle"),language)
  }
 }

 func testAllRequestedLocalizationsResolve() {
  for language in ["en-GB","en-US","zh-Hant","ar-SA"] {
   XCTAssertNotNil(Bundle.main.path(forResource:language,ofType:"lproj"))
   for key in ["daily","launch","hint_rules","privacy_text","tournament","medal","accuracy_title",
               "compare_legend","widget_description","intro_title_0","intro_title_1","intro_title_2","intro_start"] + F5z.worldKeys + (0..<7).map({"workshop_rule_\($0)"}) {
    XCTAssertNotEqual(F5z.text(key,language),key)
   }
  }
  XCTAssertEqual(F5z.text("launch","ar-SA"),"أطلق")
  XCTAssertEqual(F5z.text("launch","zh-Hant"),"發射")
  XCTAssertNotEqual(F5z.text("distance","en-GB"),F5z.text("distance","en-US"))
 }
}
