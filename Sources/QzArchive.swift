import SwiftUI
import WidgetKit
import UserNotifications
import AVFoundation

enum BenchCue:String { case launch, contact, portal, miss, goal }

#if DEBUG && targetEnvironment(simulator)
enum ScreenshotLaunch:String,CaseIterable {
 // Indexed launches use this zero-based order.
 case trajectoryComparison = "trajectory-comparison"
 case workshops
 case weeklyTournament = "weekly-tournament"
 case progress
 case themes
 case savedPuzzleHint = "saved-puzzle-hint"
 case introductionAngle = "introduction-angle"

 static let current:ScreenshotLaunch? = {
  let process=ProcessInfo.processInfo
  let args=process.arguments
  let env=process.environment
  func value(after flag:String)->String? {
   guard let i=args.firstIndex(of:flag),args.indices.contains(i+1) else { return nil }
   return args[i+1]
  }
  if let key=value(after:"-ReviewScreen"),let screen=ScreenshotLaunch(rawValue:key) { return screen }
  guard args.contains("-AppStoreScreenshots") || env["APPSTORE_SCREENSHOTS"] == "1",
        let index=Int(value(after:"-AppStoreScreenshotScreen") ?? env["APPSTORE_SCREENSHOT_SCREEN"] ?? ""),
        ScreenshotLaunch.allCases.indices.contains(index) else { return nil }
  return ScreenshotLaunch.allCases[index]
 }()

 var referenceDate:Date? {
  switch self {
  case .workshops: return F5z.c0.date(from:DateComponents(year:2026,month:1,day:21,hour:12))
  case .weeklyTournament: return F5z.c0.date(from:DateComponents(year:2026,month:11,day:30,hour:12))
  default: return nil
  }
 }

 func demoSave(levels:[N9e],date:Date)->B3k {
  var save=B3k()
  let reflection:[Double]=[-15,-15.5,-4.5,41.5,66.5,8,-42,64]
  let levelsByID=Dictionary(uniqueKeysWithValues:levels.map{($0.id,$0)})
  func shot(_ id:Int,_ angle:Double,day:String?=nil,week:String?=nil) {
   guard let level=levelsByID[id] else { return }
   save.record(id,L7a.d2(level,angle),date:date,day:day,week:week)
  }
  func reflectionSequence(_ count:Int) {
   for (offset,angle) in reflection.prefix(count).enumerated() { shot(offset+1,angle) }
  }
  switch self {
  case .trajectoryComparison:
   shot(1,0)
  case .workshops:
   shot(F5z.daily(date),reflection[0],day:F5z.day(date))
   for (offset,angle) in reflection.prefix(5).enumerated().dropFirst() { shot(offset+1,angle) }
  case .weeklyTournament:
   let week=F5z.day(F5z.monday(date))
   shot(70,-12,week:week)
   shot(73,22,week:week)
   shot(16,56,week:week)
  case .progress:
   shot(1,0)
   reflectionSequence(8)
  case .themes:
   reflectionSequence(5)
   save.theme=1
  case .savedPuzzleHint:
   shot(1,reflection[0])
   _=save.s2(1)
  case .introductionAngle:
   break
  }
  return save
 }
}
#endif

@MainActor final class M8c:ObservableObject {
 @Published var s:B3k
 @Published var permission:UNAuthorizationStatus = .notDetermined
 @Published var notice=""
 let silentQA=ProcessInfo.processInfo.arguments.contains("--silent-qa")
 private var cuePlayers:[BenchCue:AVAudioPlayer]=[:]

 func setSound(_ enabled:Bool) {
  s.soundEnabled=enabled
  if !enabled { cuePlayers.values.forEach { $0.stop() } }
  k7()
 }

 func cue(_ cue:BenchCue) {
  #if DEBUG && targetEnvironment(simulator)
  if ScreenshotLaunch.current != nil { return }
  #endif
  guard s.soundEnabled != false else { return }
  // The simulator remains silent while the event timestamps are retained for offline mixing.
  if silentQA {
   #if DEBUG
   let log=URL.documentsDirectory.appending(path:"BenchSoundEvents.jsonl")
   let row=["cue":cue.rawValue,"epoch":Date().timeIntervalSince1970] as [String:Any]
   if let data=try? JSONSerialization.data(withJSONObject:row) {
    var line=data;line.append(10)
    if let handle=try? FileHandle(forWritingTo:log) {
     defer { try? handle.close() }
     _=try? handle.seekToEnd()
     try? handle.write(contentsOf:line)
    } else { try? line.write(to:log) }
   }
   #endif
   return
  }
  guard UIApplication.shared.applicationState == .active else { return }
  if let player=cuePlayers[cue] {
   player.currentTime=0
   player.play()
  } else if let url=Bundle.main.url(forResource:cue.rawValue,withExtension:"wav",subdirectory:"BenchAudio"),
            let player=try? AVAudioPlayer(contentsOf:url) {
   try? AVAudioSession.sharedInstance().setCategory(.ambient,mode:.default)
   cuePlayers[cue]=player
   player.play()
  }
 }
 var now:Date {
  #if DEBUG && targetEnvironment(simulator)
  if let date=ScreenshotLaunch.current?.referenceDate { return date }
  #endif
  #if DEBUG
  if let raw=ProcessInfo.processInfo.environment["PEG_QA_TIME"],let seconds=Double(raw) {
   return Date(timeIntervalSince1970:seconds)
  }
  #endif
  return Date()
 }
 let levels:[N9e]
 private let file:URL
 init(){
  let levels=F5z.load()
  self.levels=levels
  file=URL.documentsDirectory.appending(path:"LilacArc.json")
  #if DEBUG && targetEnvironment(simulator)
  if let capture=ScreenshotLaunch.current {
   s=capture.demoSave(levels:levels,date:capture.referenceDate ?? Date())
   return
  }
  #endif
  if let d=try? Data(contentsOf:file),let p=try? JSONDecoder().decode(B3k.self,from:d) {s=p} else {s=F5z.read()}
  #if DEBUG
  if ProcessInfo.processInfo.arguments.contains("--fresh-proof") {s=B3k();k7()}
  #endif
 }
 var lang:String {F5z.locale(s)}
 var formatLocale:Locale { Locale(identifier:lang) }
 func whole(_ value:Int)->String { value.formatted(.number.locale(formatLocale)) }
 func decimal(_ value:Double)->String { value.formatted(.number.precision(.fractionLength(1)).locale(formatLocale)) }
 func t(_ key:String)->String {F5z.text(key,lang)}
 func k7(){
  #if DEBUG && targetEnvironment(simulator)
  if ScreenshotLaunch.current != nil { return } // The demo save stays in memory.
  #endif
  do {let d=try JSONEncoder().encode(s);try d.write(to:file,options:.atomic);UserDefaults(suiteName:F5z.group)?.set(d,forKey:F5z.key);WidgetCenter.shared.reloadAllTimelines()}
  catch {notice=t("save_error")}
 }
 func e3() async {
  #if DEBUG && targetEnvironment(simulator)
  if ScreenshotLaunch.current != nil { return }
  #endif
  permission=await UNUserNotificationCenter.current().notificationSettings().authorizationStatus
  if !silentQA && s.reminders && (permission == .authorized || permission == .provisional) {await q8()}
 }
 func t5() async {
  #if DEBUG && targetEnvironment(simulator)
  if ScreenshotLaunch.current != nil { return }
  #endif
  do {
   let allowed=try await UNUserNotificationCenter.current().requestAuthorization(options:[.alert,.sound])
   s.reminders=allowed;k7();await e3()
  } catch {notice=t("notification_error")}
 }
 func h4(){
  #if DEBUG && targetEnvironment(simulator)
  if ScreenshotLaunch.current != nil { return }
  #endif
  s.reminders=false;UNUserNotificationCenter.current().removeAllPendingNotificationRequests();k7()
 }
 func q8() async {
  guard !silentQA else { return }
  let c=UNUserNotificationCenter.current();c.removeAllPendingNotificationRequests()
  let daily=UNMutableNotificationContent();daily.title=F5z.appName;daily.body=t("daily_ready");daily.sound = .default;daily.userInfo=["route":"daily"]
  var d=DateComponents();d.calendar=F5z.c0;d.hour=9;d.minute=0
  do {try await c.add(UNNotificationRequest(identifier:"prism.daily",content:daily,trigger:UNCalendarNotificationTrigger(dateMatching:d,repeats:true)))
  } catch {notice=t("notification_error")}
 }
 func record(_ id:Int,_ result:Y2d,day:String?,week:String?) -> Int {
  let count=s.record(id,result,date:now,day:day,week:week)
  k7()
  return count
 }
 func s2(_ id:Int)->Bool {let a=s.s2(id);if a {k7()};return a}
 func language(_ a:String){s.language=a;k7();Task{await e3()}}
 func v8(_ n:Int){guard s.earned>=F5z.themeThresholds[n] else{return};s.theme=n;k7()}
}
final class U1s:NSObject,UIApplicationDelegate,UNUserNotificationCenterDelegate {
 func application(_ application:UIApplication,didFinishLaunchingWithOptions launchOptions:[UIApplication.LaunchOptionsKey:Any]?=nil)->Bool {
  #if DEBUG && targetEnvironment(simulator)
  if ScreenshotLaunch.current != nil { return true }
  #endif
  UNUserNotificationCenter.current().delegate=self;return true
 }
 func userNotificationCenter(_ center:UNUserNotificationCenter,didReceive response:UNNotificationResponse,withCompletionHandler completionHandler:@escaping ()->Void){
  let route=response.notification.request.content.userInfo["route"] as? String ?? "worlds"
  UserDefaults(suiteName:F5z.group)?.set(route,forKey:"qz.pending.route")
  DispatchQueue.main.async {NotificationCenter.default.post(name:Notification.Name("QzRoute"),object:route)};completionHandler()
 }
 func userNotificationCenter(_ center:UNUserNotificationCenter,willPresent notification:UNNotification,withCompletionHandler completionHandler:@escaping (UNNotificationPresentationOptions)->Void){completionHandler(ProcessInfo.processInfo.arguments.contains("--silent-qa") ? [.banner] : [.banner,.sound])}
}
