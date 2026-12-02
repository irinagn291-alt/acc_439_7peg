import Foundation

struct Jp6: Codable, Equatable { var x: Double; var y: Double
    func z(_ b: Jp6) -> Double { hypot(x-b.x,y-b.y) }
}
struct V8r: Codable { var x:Double; var y:Double; var r:Double }
struct T4u: Codable { var a:Jp6; var b:Jp6 }
struct N9e: Codable, Identifiable {
 var id:Int; var world:Int; var start:Jp6; var goal:Jp6; var pegs:[V8r]; var gates:[T4u]
 var solution:Double; var hits:Int; var transits:Int; var limit:Int
 var grazing:Bool?
 var order:[Int]?
 var corridor:[Jp6]?
}
struct Y2d { var points:[Jp6]; var breaks:Set<Int>; var won:Bool; var hits:Int; var transits:Int; var accuracy:Double
 var closestIndex:Int; var closestDistance:Double
 var impacts:[Int]

 func divergence(from other:Y2d) -> Int? {
  let shared = min(points.count,other.points.count)
  return (0..<shared).first { points[$0].z(other.points[$0]) >= 12 || breaks.contains($0) != other.breaks.contains($0) }
    ?? (points.count == other.points.count ? nil : shared - 1)
 }
}
enum L7a {
 static func d2(_ l:N9e,_ angle:Double) -> Y2d {
  var p=l.start; let a=angle * .pi/180
  var v=Jp6(x:sin(a)*2.4,y:-cos(a)*2.4)
  var trail=[p], cut=Set<Int>(), hits=0, transits=0, cool=0
  var impacts:[Int]=[]
  let order=l.order ?? [], corridor=l.corridor ?? []
  var grazed=false, nextPeg=0, nextMarker=0
  var closestIndex=0, closestDistance=p.z(l.goal)
  for _ in 0..<l.limit {
   p.x += v.x; p.y += v.y
   if p.x < 10 { p.x=20-p.x;v.x=abs(v.x) }
   if p.x > 310 { p.x=620-p.x;v.x = -abs(v.x) }
   if p.y < 10 { p.y=20-p.y;v.y=abs(v.y) }
   if p.y > 470 { p.y=940-p.y;v.y = -abs(v.y) }
   for (i,n) in l.pegs.enumerated() {
    let dx=p.x-n.x,dy=p.y-n.y,d=hypot(dx,dy),r=n.r+5
    if d < r && d > 0.00001 {
     let nx=dx/d,ny=dy/d,dot=v.x*nx+v.y*ny
     p=Jp6(x:n.x+nx*(r+0.02),y:n.y+ny*(r+0.02))
     if dot < 0 {
      v.x -= 2*dot*nx;v.y -= 2*dot*ny;hits += 1
      impacts.append(trail.count)
      grazed = grazed || -dot < 2.4 * 0.52
      if nextPeg < order.count && i == order[nextPeg] { nextPeg += 1 }
     }
    }
   }
   if cool>0 { cool -= 1 }
   else {
    var did=false
    for g in l.gates {
     for (f,t) in [(g.a,g.b),(g.b,g.a)] where !did {
      if p.z(f)<17 { let s=hypot(v.x,v.y);p=Jp6(x:t.x+v.x/s*24,y:t.y+v.y/s*24);transits += 1;cool=20;cut.insert(trail.count);did=true }
     }
    }
   }
   trail.append(p)
   let distance=p.z(l.goal)
   if distance < closestDistance { closestDistance=distance;closestIndex=trail.count-1 }
   if nextMarker < corridor.count && p.z(corridor[nextMarker]) < 8 { nextMarker += 1 }
   if distance<17 && hits>=l.hits && transits>=l.transits &&
      (l.grazing != true || grazed) && nextPeg == order.count && nextMarker == corridor.count {
    let e=abs((l.goal.x-p.x)*v.y-(l.goal.y-p.y)*v.x)/2.4
    trail.append(l.goal)
    return Y2d(points:trail,breaks:cut,won:true,hits:hits,transits:transits,accuracy:e,closestIndex:closestIndex,closestDistance:min(e,closestDistance),impacts:impacts)
   }
  }
  return Y2d(points:trail,breaks:cut,won:false,hits:hits,transits:transits,accuracy:999,closestIndex:closestIndex,closestDistance:closestDistance,impacts:impacts)
 }
 static func u8(_ moves:Int,_ accuracy:Double) -> Int { moves==1 && accuracy<=8 ? 3 : (moves<=3 ? 2:1) }
}
struct FirstLaunch: Codable {
 var circuit:Int
 var date:Date
 var distance:Double
 var won:Bool
}

struct WeeklyResult: Codable, Equatable, Comparable {
 var stars:Int
 var shots:Int

 static func < (lhs:Self,rhs:Self) -> Bool {
  lhs.stars == rhs.stars ? lhs.shots > rhs.shots : lhs.stars < rhs.stars
 }
}

struct B3k: Codable {
 var best:[String:Int]=[:]; var usedHints:Set<Int>=[]; var spent=0; var theme=0; var language="system"; var reminders=false
 var days:[String:Int]=[:]; var launches:[String:Int]=[:]
 var soundEnabled:Bool?
 private var firstShots:[String:FirstLaunch]?
 private var unassisted:Set<Int>?
 private var tournaments:[String:[String:WeeklyResult]]?
 private var tournamentLaunches:[String:[String:Int]]?

 var firstLaunches:[FirstLaunch] { (firstShots ?? [:]).values.sorted { ($0.date,$0.circuit) < ($1.date,$1.circuit) } }
 var cleanSolutions:Set<Int> { unassisted ?? Set(best.keys.compactMap(Int.init)).subtracting(usedHints) }
 var hasMedal:Bool { cleanSolutions.count >= 7 }

 func launchCount(_ id:Int, week:String?) -> Int {
  let key=String(id)
  if let week { return tournamentLaunches?[week]?[key] ?? 0 }
  return launches[key] ?? 0
 }

 @discardableResult
 mutating func record(_ id:Int, _ result:Y2d, date:Date, day:String?=nil, week:String?=nil) -> Int {
  let key=String(id), count=launchCount(id,week:week)+1
  let stars=L7a.u8(count,result.accuracy)
  if firstShots?[key] == nil && count == 1 && best[key] == nil && (launches[key] ?? 0) == 0 {
   if firstShots == nil { firstShots=[:] }
   firstShots?[key]=FirstLaunch(circuit:id,date:date,distance:result.closestDistance,won:result.won)
  }
  if result.won {
   if unassisted == nil { unassisted=cleanSolutions }
   if !usedHints.contains(id) { unassisted?.insert(id) }
   w6(id,stars,day)
  }
  if let week {
   if tournamentLaunches == nil { tournamentLaunches=[:] }
   tournamentLaunches?[week,default:[:]][key]=result.won ? 0 : count
   if result.won {
    let candidate=WeeklyResult(stars:stars,shots:count)
    if tournaments == nil { tournaments=[:] }
    let previous=tournaments?[week]?[key]
    if previous.map({ $0 < candidate }) ?? true { tournaments?[week,default:[:]][key]=candidate }
   }
  } else {
   launches[key]=result.won ? 0 : count
  }
  return count
 }

 func weeklyResults(_ week:String) -> [String:WeeklyResult] { tournaments?[week] ?? [:] }

 mutating func retainCleanSolutions() {
  if unassisted == nil { unassisted=cleanSolutions }
 }

 var earned:Int { best.values.reduce(0,+) }
 var available:Int { max(0,earned-spent) }
 mutating func w6(_ id:Int,_ stars:Int,_ day:String?=nil) {
  best[String(id)]=max(best[String(id)] ?? 0,stars)
  if let day { days[day]=max(days[day] ?? 0,stars) }
 }
 mutating func s2(_ id:Int) -> Bool {
  if usedHints.contains(id) { return true }
  guard available>=2 else { return false }
  retainCleanSolutions();spent += 2;usedHints.insert(id);return true
 }
}
enum F5z {
 static let appName="7Peg"
 static var c0:Calendar {var c=Calendar(identifier:.gregorian);c.timeZone = .autoupdatingCurrent;return c}
 static let group="group.org.lilacarc.pegpuzzle.3cf7b9"
 static let key="qz.prism.archive.3"
 static let worldKeys=(0..<7).map { "workshop_\($0)" }
 static let thresholds=[0,12,24,36,48,60,72]
 static let themeKeys=["t0","t1","t2","t3"]
 static let themeThresholds=[0,15,35,65]
 static func load() -> [N9e] {
  guard let u=Bundle.main.url(forResource:"Circuits",withExtension:"json"), let d=try? Data(contentsOf:u), let v=try? JSONDecoder().decode([N9e].self,from:d) else { return [] };return v
 }
 static func read(_ defaults:UserDefaults?=UserDefaults(suiteName:group)) -> B3k {
  guard let d=defaults?.data(forKey:key),let s=try? JSONDecoder().decode(B3k.self,from:d) else {return B3k()};return s
 }
 static func day(_ date:Date=Date()) -> String {
  let c=c0.dateComponents([.year,.month,.day],from:date)
  return String(format:"%04d-%02d-%02d",c.year ?? 2026,c.month ?? 1,c.day ?? 1)
 }
 static func daily(_ date:Date=Date()) -> Int {
  let c=c0.dateComponents([.year,.month,.day],from:date)
  return ((c.year ?? 0)*367+(c.month ?? 0)*31+(c.day ?? 0)*7)%40+1
 }
 static func monday(_ date:Date) -> Date {
  var calendar=c0
  calendar.firstWeekday=2
  calendar.minimumDaysInFirstWeek=4
  return calendar.dateInterval(of:.weekOfYear,for:date)?.start ?? calendar.startOfDay(for:date)
 }
 static func weekLevels(_ date:Date, _ levels:[N9e]) -> [N9e] {
  let calendar=c0, start=monday(date)
  let anchor=calendar.date(from:DateComponents(year:2026,month:1,day:5)) ?? start
  let week=(calendar.dateComponents([.day],from:anchor,to:start).day ?? 0)/7
  return worldKeys.indices.compactMap { world in
   let entries=levels.filter { $0.world == world }
   guard !entries.isEmpty else { return nil }
   let offset=(week+world*3)%entries.count
   return entries[(offset+entries.count)%entries.count]
  }
 }
 static func open(_ world:Int,_ s:B3k) -> Bool { s.earned>=thresholds[world] }
 static func unlocked(_ l:N9e,_ levels:[N9e],_ s:B3k) -> Bool {
  if s.best[String(l.id)] != nil { return true }
  guard open(l.world,s),let i=levels.firstIndex(where:{$0.id==l.id}) else{return false}
  return i == 0 || levels[i-1].world != l.world || s.best[String(levels[i-1].id)] != nil
 }
 static let languageOptions:[(code:String,name:String)] = [
  ("en-US","English (US)"), ("en-GB","English (UK)"), ("en-CA","English (Canada)"),
  ("fr-CA","Français (Canada)"), ("en-AU","English (Australia)"), ("de-DE","Deutsch"),
  ("fr-FR","Français (France)"), ("it-IT","Italiano"), ("nl-NL","Nederlands"),
  ("ja-JP","日本語"), ("ko-KR","한국어"), ("sv-SE","Svenska"), ("da-DK","Dansk"),
  ("nb-NO","Norsk bokmål"), ("fi-FI","Suomi"), ("zh-Hant","繁體中文"), ("ar-SA","العربية"),
  ("pt-BR","Português (Brasil)"), ("es","Español")
 ]

 static func resolveLanguage(_ requested:String?,region:String?=nil) -> String {
  let tag=(requested ?? "").replacingOccurrences(of:"_",with:"-").lowercased()
  let parts=tag.split(separator:"-")
  let country=parts.dropFirst().first(where:{ $0.count==2 })?.uppercased() ?? region?.uppercased()
  switch parts.first {
  case "en":
   let english=["GB":"en-GB","CA":"en-CA","AU":"en-AU"]
   return english[country ?? ""] ?? "en-US"
  case "de": return "de-DE"
  case "fr": return country=="CA" ? "fr-CA":"fr-FR"
  case "it": return "it-IT"
  case "nl": return "nl-NL"
  case "ja": return "ja-JP"
  case "ko": return "ko-KR"
  case "sv": return "sv-SE"
  case "da": return "da-DK"
  case "nb","no": return "nb-NO"
  case "fi": return "fi-FI"
  case "ar": return "ar-SA"
  case "pt": return "pt-BR"
  case "es": return "es"
  case "zh" where parts.contains("hant") || ["TW","HK","MO"].contains(country ?? ""):
   return "zh-Hant"
  default: return "en-US"
  }
 }
 static func locale(_ s:B3k) -> String {
  s.language=="system"
   ? resolveLanguage(Locale.preferredLanguages.first,region:Locale.autoupdatingCurrent.region?.identifier)
   : resolveLanguage(s.language)
 }
 static func text(_ key:String,_ lang:String?=nil) -> String {
  let code=lang.map { resolveLanguage($0) } ?? locale(read())
  let base=Bundle.main.path(forResource:"en-US",ofType:"lproj").flatMap(Bundle.init(path:))
  let localized=Bundle.main.path(forResource:code,ofType:"lproj").flatMap(Bundle.init(path:))
  return (localized ?? base ?? .main).localizedString(forKey:key,value:key,table:"Localizable")
 }
}
