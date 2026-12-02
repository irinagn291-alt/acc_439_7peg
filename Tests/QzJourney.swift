import XCTest
import UIKit

final class QzJourney:XCTestCase {
 @MainActor func testFirstRunPhysicsAndPersistence() throws {
  let app=XCUIApplication()
  launch(app,reset:true)
  XCTAssertTrue(app.buttons["level-1"].waitForExistence(timeout:10))
  shot("01-workshops")
  app.buttons["level-1"].tap()
  XCTAssertTrue(app.buttons["launch"].waitForExistence(timeout:5))
  shot("02-level")
  app.buttons["launch"].tap()
  XCTAssertTrue(app.staticTexts["failure"].waitForExistence(timeout:10))
  shot("03-miss")
  app.buttons["retry"].tap()
  app.buttons["angle-minus-10"].tap()
  for _ in 0..<10 { app.buttons["angle-minus"].tap() }
  XCTAssertEqual(app.staticTexts["angle-value"].label,"-15.0°")
  XCTAssertTrue(app.descendants(matching:.any).matching(identifier:"compare").firstMatch.exists)
  shot("04-comparison")
  app.buttons["launch"].tap()
  XCTAssertTrue(app.staticTexts["success"].waitForExistence(timeout:10))
  shot("05-success")
  app.buttons["hint"].tap()
  app.buttons["apply-hint"].tap()
  XCTAssertTrue(app.buttons["launch"].waitForExistence(timeout:5))
  app.buttons["hint"].tap()
  XCTAssertTrue(app.staticTexts["solution-angle"].waitForExistence(timeout:5))
  app.buttons["Done"].tap()
  app.buttons["back-worlds"].tap()
  app.terminate()
  launch(app)
  XCTAssertTrue(app.buttons["level-2"].waitForExistence(timeout:5))
  XCTAssertTrue(app.buttons["level-2"].isEnabled)
  shot("20-home-after-solve-en-US")
  let lastInstrument=app.buttons["workshop-6"]
  let dock=app.tabBars.firstMatch
  for _ in 0..<6 {
   if lastInstrument.isHittable && (!dock.exists || lastInstrument.frame.maxY<=dock.frame.minY+2) { break }
   app.swipeUp()
  }
  XCTAssertTrue(lastInstrument.isHittable)
  if dock.exists { XCTAssertLessThanOrEqual(lastInstrument.frame.maxY,dock.frame.minY+2) }
  shot("21-instrument-map-en-US")
  lastInstrument.tap()
  let selected=app.staticTexts["active-workshop-title"]
  XCTAssertTrue(selected.waitForExistence(timeout:5))
  XCTAssertEqual(selected.label,"Combinations")

  tapTab("Progress",in:app)
  XCTAssertTrue(app.staticTexts["accuracy-detail"].waitForExistence(timeout:5))
  shot("06-progress")
  tapTab("Workshops",in:app)
  app.buttons["tournament"].tap()
  XCTAssertTrue(app.buttons["weekly-0"].waitForExistence(timeout:5))
  for workshop in 0..<7 {
   let row=app.buttons["weekly-\(workshop)"]
   if !row.isHittable { app.swipeUp() }
   XCTAssertTrue(row.waitForExistence(timeout:5))
  }
  shot("07-tournament")
 }

 @MainActor func testDateRollsOverWithoutLosingCompletedPuzzle() throws {
  let app=XCUIApplication()
  var calendar=Calendar(identifier:.gregorian)
  calendar.timeZone = .current
  // 21 January 2026 maps to the first circuit under the original calendar rule.
  let day=try XCTUnwrap(calendar.date(from:DateComponents(year:2026,month:1,day:21,hour:12)))
  launch(app,reset:true,date:day)
  app.buttons["daily"].tap()
  XCTAssertTrue(app.navigationBars["Daily puzzle 1"].waitForExistence(timeout:5))
  app.buttons["angle-minus-10"].tap()
  for _ in 0..<10 { app.buttons["angle-minus"].tap() }
  app.buttons["launch"].tap()
  XCTAssertTrue(app.staticTexts["success"].waitForExistence(timeout:10))
  app.terminate()
  launch(app,date:calendar.date(byAdding:.day,value:1,to:day))
  XCTAssertTrue(app.buttons["level-2"].waitForExistence(timeout:5))
  XCTAssertTrue(app.buttons["level-2"].isEnabled)
  app.buttons["daily"].tap()
  XCTAssertTrue(app.navigationBars["Daily puzzle 8"].waitForExistence(timeout:5))
  app.terminate()
  launch(app,date:day)
  XCTAssertTrue(app.buttons["daily"].waitForExistence(timeout:5))
  XCTAssertTrue(app.buttons["daily"].label.contains("Completed"))
 }

 @MainActor func testArabicAndTraditionalChinese() {
  let app=XCUIApplication()
  launch(app,language:"ar-SA",reset:true)
  XCTAssertTrue(app.buttons["daily"].waitForExistence(timeout:8))
  XCTAssertTrue(app.buttons["daily"].label.contains("لغز اليوم"))
  app.buttons["level-1"].tap()
  XCTAssertTrue(app.buttons["launch"].waitForExistence(timeout:5))
  XCTAssertEqual(app.buttons["launch"].label,"أطلق")
  shot("08-arabic")
  app.terminate()
  launch(app,language:"zh-Hant")
  XCTAssertTrue(app.buttons["daily"].waitForExistence(timeout:8))
  XCTAssertTrue(app.buttons["daily"].label.contains("每日謎題"))
  app.buttons["daily"].tap()
  XCTAssertTrue(app.buttons["launch"].waitForExistence(timeout:5))
  XCTAssertEqual(app.buttons["launch"].label,"發射")
  shot("09-traditional-chinese")
 }

 @MainActor func testLandscapeAndLargestTextKeepAngleControlsReachable() {
  verifyLandscapeAndLargestText(in:XCUIApplication())
 }

 @MainActor private func verifyLandscapeAndLargestText(in app:XCUIApplication) {
  launch(app,reset:true,extra:["-UIPreferredContentSizeCategoryName","UICTContentSizeCategoryAccessibilityXXXL"])
  XCTAssertTrue(app.buttons["daily"].waitForExistence(timeout:8))
  let first=app.buttons["level-1"]
  for _ in 0..<4 where !first.isHittable { app.swipeUp() }
  XCTAssertTrue(first.isHittable)
  first.tap()
  XCUIDevice.shared.orientation = .landscapeLeft
  defer { XCUIDevice.shared.orientation = .portrait }
  let scroll=app.scrollViews.firstMatch
  let angle=app.buttons["angle-plus-10"]
  XCTAssertTrue(angle.waitForExistence(timeout:5))
  for _ in 0..<4 where !angle.isHittable {
   let start=scroll.coordinate(withNormalizedOffset:CGVector(dx:0.5,dy:0.8))
   let end=scroll.coordinate(withNormalizedOffset:CGVector(dx:0.5,dy:0.3))
   start.press(forDuration:0.05,thenDragTo:end,withVelocity:.slow,thenHoldForDuration:0.05)
  }
  XCTAssertTrue(angle.isHittable)
  XCTAssertGreaterThanOrEqual(angle.frame.minX,scroll.frame.minX-1)
  XCTAssertLessThanOrEqual(angle.frame.maxX,scroll.frame.maxX+1)
  angle.tap()
  XCTAssertEqual(app.staticTexts["angle-value"].label,"10.0°")
  shot(UIDevice.current.userInterfaceIdiom == .pad ? "10-ipad-landscape-large-text":"10-iphone-landscape-large-text")
 }

 @MainActor func testMorphOnboardingHandsOffToLiveDial() {
  let app=XCUIApplication()
  launch(app,intro:true,extra:["--reset-intro-qa"])
  let title=app.staticTexts["intro-title"]
  XCTAssertTrue(title.waitForExistence(timeout:8))
  XCTAssertEqual(title.label,"A peg catches the light")
  shot("11-intro-peg")
  let art=app.descendants(matching:.any).matching(identifier:"intro-optic").firstMatch
  XCTAssertTrue(art.waitForExistence(timeout:5))
  XCTContext.runActivity(named:"Forward morph") { _ in morph(art,backwards:false) }
  XCTAssertEqual(title.label,"Follow the beam")
  shot("12-intro-beam")
  XCTContext.runActivity(named:"Slow reverse morph") { _ in morph(art,backwards:true) }
  XCTAssertEqual(title.label,"A peg catches the light")
  app.buttons["intro-next"].tap()
  app.buttons["intro-back"].tap()
  XCTAssertEqual(title.label,"A peg catches the light")
  app.buttons["intro-next"].tap()
  XCTContext.runActivity(named:"Beam bends into the dial") { _ in morph(art,backwards:false) }
  XCTAssertEqual(title.label,"Set your angle")
  let introAim=app.descendants(matching:.any).matching(identifier:"intro-aim").firstMatch
  XCTAssertTrue(introAim.waitForExistence(timeout:5))
  let tip=app.staticTexts["intro-angle"]
  adjustDial(introAim)
  let startingAngle=tip.label
  XCTAssertNotEqual(startingAngle,"0.0°")
  shot("13-intro-dial")
  app.buttons["intro-next"].tap()
  let aim=app.descendants(matching:.any).matching(identifier:"aim").firstMatch
  XCTAssertTrue(aim.waitForExistence(timeout:8))
  XCTAssertTrue(app.navigationBars["Puzzle 1"].exists)
  XCTAssertEqual(app.staticTexts["angle-value"].label,startingAngle)
  adjustDial(aim)
  XCTAssertNotEqual(app.staticTexts["angle-value"].label,startingAngle)
  shot("14-intro-live-dial")
 }

 @MainActor func testSkippingIntroStaysDismissedAfterRelaunch() {
  let app=XCUIApplication()
  launch(app,intro:true,extra:["--reset-intro-qa"])
  XCTAssertTrue(app.buttons["intro-skip"].waitForExistence(timeout:8))
  app.buttons["intro-skip"].tap()
  XCTAssertTrue(app.buttons["daily"].waitForExistence(timeout:8))
  app.terminate()
  launch(app,intro:true)
  XCTAssertTrue(app.buttons["daily"].waitForExistence(timeout:8))
  XCTAssertFalse(app.buttons["intro-skip"].exists)
 }

 @MainActor func testTierScreensFollowDeviceLanguage() {
  let app=XCUIApplication()
  for (language,daily,fire,file) in [
   ("de-DE","Tagesrätsel","Start","18-tier-de-DE"),
   ("ja-JP","今日のパズル","発射","19-tier-ja-JP")
  ] {
   launch(app,language:language,reset:true)
   let dailyButton=app.buttons["daily"]
   XCTAssertTrue(dailyButton.waitForExistence(timeout:8))
   XCTAssertTrue(dailyButton.label.contains(daily))
   dailyButton.tap()
   let launchButton=app.buttons["launch"]
   XCTAssertTrue(launchButton.waitForExistence(timeout:5))
   XCTAssertEqual(launchButton.label,fire)
   app.buttons["angle-plus-10"].tap()
   XCTAssertEqual(app.staticTexts["angle-value"].label,language=="de-DE" ? "10,0°":"10.0°")
   shot(file)
   app.terminate()
  }
  launch(app,language:"ru-RU",reset:true)
  XCTAssertTrue(app.buttons["daily"].waitForExistence(timeout:8))
  XCTAssertTrue(app.buttons["daily"].label.contains("Daily puzzle"))
 }

 @MainActor func testVisibleCanonicalBrandAndWidgets() {
  let app=XCUIApplication()
  launch(app)
  XCTAssertTrue(app.navigationBars["7Peg"].waitForExistence(timeout:8))
  tapTab("Settings",in:app)
  let settingsBrand=app.staticTexts["brand-settings"]
  for _ in 0..<4 where !settingsBrand.isHittable { app.swipeUp() }
  XCTAssertEqual(settingsBrand.label,"7Peg")
  shot("15-brand-settings")
  let gallery=app.descendants(matching:.any)
   .matching(NSPredicate(format:"label == %@","Preview your widgets")).firstMatch
  for _ in 0..<3 where !gallery.isHittable { app.swipeDown() }
  XCTAssertTrue(gallery.waitForExistence(timeout:5))
  gallery.tap()
  let widgetBrand=app.staticTexts["brand-widget"]
  for _ in 0..<5 where !widgetBrand.isHittable { app.swipeUp() }
  XCTAssertEqual(widgetBrand.label,"7Peg")
  shot("16-brand-widget")

  XCUIDevice.shared.press(.home)
  let launcher=XCUIApplication(bundleIdentifier:"com.apple.springboard")
  let icon=launcher.icons["7Peg"]
  for _ in 0..<2 where !icon.isHittable { launcher.swipeLeft() }
  if icon.isHittable {
   XCTAssertEqual(icon.label,"7Peg")
   shot("17-brand-home")
  }
 }

 @MainActor private func adjustDial(_ aim:XCUIElement) {
  if !aim.isHittable { XCUIApplication().scrollViews.firstMatch.swipeUp() }
  let start=aim.coordinate(withNormalizedOffset:CGVector(dx:0.66,dy:0.55))
  let end=aim.coordinate(withNormalizedOffset:CGVector(dx:0.46,dy:0.55))
  start.press(forDuration:0.10,thenDragTo:end,withVelocity:.slow,thenHoldForDuration:0.15)
 }

 @MainActor private func morph(_ art:XCUIElement,backwards:Bool) {
  let start=art.coordinate(withNormalizedOffset:CGVector(dx:backwards ? 0.26:0.74,dy:0.51))
  let end=art.coordinate(withNormalizedOffset:CGVector(dx:backwards ? 0.73:0.27,dy:0.51))
  start.press(forDuration:0.18,thenDragTo:end,withVelocity:.slow,thenHoldForDuration:0.4)
 }

 @MainActor private func tapTab(_ title:String,in app:XCUIApplication) {
  let tab=app.descendants(matching:.any).matching(NSPredicate(format:"label == %@",title)).firstMatch
  XCTAssertTrue(tab.waitForExistence(timeout:5))
  tab.tap()
 }

 @MainActor private func launch(_ app:XCUIApplication,language:String="en-US",reset:Bool=false,date:Date?=nil,intro:Bool=false,extra:[String]=[]) {
  app.launchArguments=["--silent-qa","-AppleLanguages","(\(language))","-AppleLocale",language.replacingOccurrences(of:"-",with:"_")]+(reset ? ["--fresh-proof"]:[])+(intro ? []:["--skip-intro-qa"])+extra
  app.launchEnvironment["PEG_QA_TIME"]=date.map{String($0.timeIntervalSince1970)}
  app.launch()
 }

 @MainActor private func shot(_ name:String) {
  let attachment=XCTAttachment(screenshot:XCUIScreen.main.screenshot())
  attachment.name=name
  attachment.lifetime = .keepAlways
  add(attachment)
 }
}
