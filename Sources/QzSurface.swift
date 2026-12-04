import SwiftUI
import Charts

private let rq9=Color(red:23/255,green:18/255,blue:35/255)
private let bv8=Color(red:139/255,green:92/255,blue:246/255)
private let jn3=Color(red:244/255,green:114/255,blue:182/255)
private func xq4(_ n:Int)->Color {[bv8,Color.cyan,jn3,Color.orange][min(max(n,0),3)]}

/// The bench, glass, markings and circuit drawings share the same workshop materials.
private enum Optics {
 struct Material {
  var edge:Color
  var coating:Color
  var glass:Color
 }

 static let desk=Color(red:0.065,green:0.080,blue:0.084)
 static let plate=Color(red:0.101,green:0.122,blue:0.128)
 static let ink=Color(red:0.965,green:0.945,blue:0.884)
 static let muted=Color(red:0.666,green:0.723,blue:0.715)
 static let rule=Color(red:0.233,green:0.288,blue:0.290)
 static let brass=Color(red:1,green:0.708,blue:0.389)
 static let beam=Color(red:0.392,green:0.970,blue:0.843)
 static func themeAccent(_ theme:Int,standard:Color)->Color {
  theme==0 ? standard:xq4(theme)
 }
 static let materials:[Material] = [
  .init(edge:beam,coating:Color(red:0.078,green:0.160,blue:0.163),glass:Color(red:0.227,green:0.749,blue:0.681)),
  .init(edge:brass,coating:Color(red:0.170,green:0.122,blue:0.082),glass:Color(red:0.928,green:0.560,blue:0.236)),
  .init(edge:Color(red:0.675,green:0.800,blue:1),coating:Color(red:0.110,green:0.137,blue:0.200),glass:Color(red:0.333,green:0.568,blue:0.910)),
  .init(edge:Color(red:0.822,green:0.686,blue:1),coating:Color(red:0.150,green:0.106,blue:0.190),glass:Color(red:0.607,green:0.353,blue:0.866)),
  .init(edge:Color(red:1,green:0.665,blue:0.664),coating:Color(red:0.181,green:0.108,blue:0.115),glass:Color(red:0.886,green:0.404,blue:0.490)),
  .init(edge:Color(red:0.844,green:0.924,blue:0.513),coating:Color(red:0.133,green:0.164,blue:0.091),glass:Color(red:0.584,green:0.729,blue:0.280)),
  .init(edge:Color(red:0.645,green:0.908,blue:0.953),coating:Color(red:0.100,green:0.153,blue:0.181),glass:Color(red:0.336,green:0.652,blue:0.835))
 ]
}

private struct PlateDiagram:View {
 var kind:Int

 var body:some View {
  Canvas { context,size in
   let edge=Optics.materials[kind].edge
   let unit=min(size.width/72,size.height/46)
   let anchor=CGPoint(x:size.width/2-36*unit,y:size.height/2-23*unit)
   func point(_ x:CGFloat,_ y:CGFloat)->CGPoint { CGPoint(x:anchor.x+x*unit,y:anchor.y+y*unit) }
   func trace(_ coords:[CGPoint],_ dashed:Bool=false) {
    guard let start=coords.first else{return}
    var path=Path()
    path.move(to:start)
    path.addLines(coords)
    context.stroke(path,with:.color(edge.opacity(dashed ? 0.52:0.88)),
                   style:StrokeStyle(lineWidth:max(1,unit),dash:dashed ? [3*unit,2*unit]:[]))
   }
   func lens(_ x:CGFloat,_ y:CGFloat,_ radius:CGFloat,_ number:Int?=nil) {
    let center=point(x,y),r=radius*unit
    let ring=Path(ellipseIn:CGRect(x:center.x-r,y:center.y-r,width:2*r,height:2*r))
    context.fill(ring,with:.color(Optics.desk))
    context.stroke(ring,with:.color(edge),lineWidth:max(0.7,unit))
    if let number { context.draw(Text(number.formatted()).font(.system(size:7*unit,design:.monospaced)).foregroundStyle(edge),at:center) }
   }
   switch kind {
   case 0:
    trace([point(10,36),point(34,12),point(61,32)])
    lens(34,12,5);lens(61,32,4)
   case 1:
    trace([point(8,33),point(34,23),point(64,12)])
    trace([point(8,22),point(64,22)],true)
    lens(34,31,8)
   case 2:
    trace([point(9,38),point(25,11),point(43,32),point(61,12)])
    lens(25,11,5);lens(43,32,5);lens(61,12,4)
   case 3:
    trace([point(9,35),point(24,28)])
    trace([point(49,16),point(63,9)])
    trace([point(24,28),point(49,16)],true)
    lens(24,28,8);lens(49,16,8)
   case 4:
    trace([point(9,34),point(24,15),point(44,30),point(63,12)])
    lens(24,15,7,1);lens(44,30,7,2)
   case 5:
    trace([point(12,30),point(62,11)],true)
    trace([point(14,39),point(64,20)],true)
    trace([point(13,34),point(63,15)])
    lens(30,28,4);lens(46,22,4)
   default:
    trace([point(9,36),point(23,13),point(34,27)])
    trace([point(34,27),point(50,20)],true)
    trace([point(50,20),point(63,10)])
    lens(23,13,6,1);lens(34,27,6);lens(50,20,6)
   }
  }.accessibilityHidden(true)
 }
}

private struct InstrumentGlass:View {
 var index:Int

 var body:some View {
  Canvas { c,s in
   let material=Optics.materials[index]
   let px=s.width/2,py=s.height/2
   let radius=min(s.width,s.height)*0.46
   let twin=[2,3,6].contains(index)
   let centres=twin ? [-radius*0.46,radius*0.46] : [0.0]
   for offset in centres {
    let cx=px+offset
    let r=twin ? radius*0.72:radius
    func disk(_ factor:Double)->Path {
     let diameter=r*2*factor
     return Path(ellipseIn:CGRect(x:cx-diameter/2,y:py-diameter/2,width:diameter,height:diameter))
    }
    c.fill(disk(1),with:.radialGradient(Gradient(colors:[material.glass.opacity(0.23),Optics.desk,material.coating]),
       center:CGPoint(x:cx-r*0.22,y:py-r*0.28),startRadius:0,endRadius:r))
    for scale in [1.0,0.84,0.55] {
     c.stroke(disk(scale),with:.color(material.edge.opacity(scale==1 ? 0.42:0.21)),lineWidth:1)
    }
    for tick in 0..<18 {
     let angle=Double(tick)*Double.pi/9
     var mark=Path()
     mark.move(to:CGPoint(x:cx+cos(angle)*r*0.89,y:py+sin(angle)*r*0.89))
     mark.addLine(to:CGPoint(x:cx+cos(angle)*r*0.98,y:py+sin(angle)*r*0.98))
     c.stroke(mark,with:.color(material.edge.opacity(tick.isMultiple(of:3) ? 0.44:0.21)),lineWidth:0.7)
    }
   }
  }.accessibilityHidden(true)
 }
}

@main struct A6w:App {
 @StateObject private var v=M8c()
 @UIApplicationDelegateAdaptor(U1s.self) var r
 var body:some Scene {
  WindowGroup {
   LaunchContent {
    root.environmentObject(v).environment(\.locale,v.formatLocale).environment(\.layoutDirection,v.lang == "ar-SA" ? .rightToLeft : .leftToRight).preferredColorScheme(.dark).tint(Optics.themeAccent(v.s.theme,standard:Optics.beam))
   }
  }
 }

 @ViewBuilder private var root:some View {
  #if DEBUG && targetEnvironment(simulator)
  if let capture=ScreenshotLaunch.current {
   C4q(capture:capture,levels:v.levels,date:v.now)
    .transaction { $0.animation=nil; $0.disablesAnimations=true }
  } else {
   C4q()
  }
  #else
  C4q()
  #endif
 }
}
private struct X7v:Identifiable {
 let circuit:N9e
 var day:String? = nil
 var week:String? = nil
 var initialAngle:Double=0
 #if DEBUG && targetEnvironment(simulator)
 var capture:ScreenshotLaunch? = nil
 #endif
 var id:String { "\(circuit.id)|\(day ?? "")|\(week ?? "")" }
}
struct C4q:View {
 @EnvironmentObject var v:M8c
 @Environment(\.scenePhase) var phase
 @State private var tab=0
 @State private var chosen:X7v?
 @State private var now=Date()
 @State private var hints=false
 @State private var expandedWorkshop=0
 @Environment(\.horizontalSizeClass) private var mapWidth
 @Environment(\.accessibilityReduceMotion) private var mapReduceMotion
 @AppStorage("peg.hasSeenIntroduction") private var hasSeenIntroduction=false
 @State private var showingIntroduction=false
 @State private var startAfterIntroduction:Double?
 #if DEBUG && targetEnvironment(simulator)
 private enum WorkshopDestination:Hashable { case tournament }
 @State private var workshopPath:[WorkshopDestination]=[]
 @State private var workshopCapturePosition:String?
 @State private var initialIntroductionAngle:Double?

 init(capture:ScreenshotLaunch,levels:[N9e],date:Date) {
  _now=State(initialValue:date)
  switch capture {
  case .trajectoryComparison,.savedPuzzleHint:
   if let puzzle=levels.first(where:{$0.id==1}) {
    _chosen=State(initialValue:X7v(circuit:puzzle,initialAngle:-15,capture:capture))
   }
  case .weeklyTournament:
   _workshopPath=State(initialValue:[.tournament])
  case .progress:
   _tab=State(initialValue:3)
  case .themes:
   _tab=State(initialValue:1)
  case .introductionAngle:
   _showingIntroduction=State(initialValue:true)
   _initialIntroductionAngle=State(initialValue:-15)
  case .workshops:
   _workshopCapturePosition=State(initialValue:"daily-card")
  }
 }
 #endif

 init() {}

 var body:some View {
  TabView(selection:$tab){
   workshopNavigation
    .tabItem{Label(v.t("worlds"),systemImage:"circle.hexagongrid.fill")}.tag(0)
   NavigationStack{E0v().navigationTitle(v.t("themes"))}.tabItem{Label(v.t("themes"),systemImage:"paintpalette.fill")}.tag(1)
   NavigationStack { progress.navigationTitle(v.t("progress")) }
    .tabItem{Label(v.t("progress"),systemImage:"chart.bar.xaxis")}.tag(3)
   NavigationStack{settings.navigationTitle(v.t("settings"))}.tabItem{Label(v.t("settings"),systemImage:"slider.horizontal.3")}.tag(2)
  }.background(rq9).fullScreenCover(item:$chosen){a in NavigationStack{K5n(cover:a).id(a.id).environmentObject(v)}}
   .fullScreenCover(isPresented:$showingIntroduction,onDismiss:finishIntroduction) {
    introduction.environmentObject(v).interactiveDismissDisabled()
   }
   .sheet(isPresented:$hints){H2j().environmentObject(v)}
   .task {
    #if DEBUG && targetEnvironment(simulator)
    if ScreenshotLaunch.current != nil { return }
    #endif
    now=v.now
    if let pending=UserDefaults(suiteName:F5z.group)?.string(forKey:"qz.pending.route") { route(pending) }
    else { presentFirstIntroduction() }
    await v.e3()
   }
   .onReceive(Timer.publish(every:60,on:.main,in:.common).autoconnect()){_ in now=v.now}
   .onReceive(NotificationCenter.default.publisher(for:.NSCalendarDayChanged)){_ in now=v.now}
   .onChange(of:phase){_,p in if p == .active {now=v.now;Task{await v.e3()}}}
   .onNativeURL{u in route(u.host ?? "worlds")}
   .onReceive(NotificationCenter.default.publisher(for:Notification.Name("QzRoute"))){n in route(n.object as? String ?? "worlds")}
   .alert(v.t("attention"),isPresented:Binding(get:{!v.notice.isEmpty},set:{if !$0 {v.notice=""}})){Button(v.t("ok")){v.notice=""}} message:{Text(v.notice)}
 }
 @ViewBuilder private var workshopNavigation:some View {
  #if DEBUG && targetEnvironment(simulator)
  if ScreenshotLaunch.current == .weeklyTournament {
   NavigationStack(path:$workshopPath) {
    workshopRoot.navigationDestination(for:WorkshopDestination.self) { _ in
     tournamentDestination
    }
   }
  } else {
   NavigationStack { workshopRoot }
  }
  #else
  NavigationStack { workshopRoot }
  #endif
 }
 private var workshopRoot:some View {
  map.navigationTitle(F5z.appName).navigationBarTitleDisplayMode(.inline)
   .toolbar {
    ToolbarItem(placement:.topBarTrailing) {
     Button { hints=true } label: {
      Label("\(v.whole(v.s.available))",systemImage:"star.fill").foregroundStyle(jn3)
     }.accessibilityLabel(v.t("hints")).accessibilityIdentifier("wallet")
    }
   }
 }
 @ViewBuilder private var introduction:some View {
  #if DEBUG && targetEnvironment(simulator)
  if let angle=initialIntroductionAngle {
   MorphIntroduction(captureAngle:angle,complete:completeIntroduction)
  } else {
   MorphIntroduction(complete:completeIntroduction)
  }
  #else
  MorphIntroduction(complete:completeIntroduction)
  #endif
 }
 private func completeIntroduction(_ angle:Double?) {
  #if DEBUG && targetEnvironment(simulator)
  if ScreenshotLaunch.current == nil { hasSeenIntroduction=true }
  #else
  hasSeenIntroduction=true
  #endif
  startAfterIntroduction=angle
  showingIntroduction=false
 }
 private func presentFirstIntroduction() {
  #if DEBUG
  if ProcessInfo.processInfo.arguments.contains("--skip-intro-qa") { return }
  if ProcessInfo.processInfo.arguments.contains("--reset-intro-qa") { hasSeenIntroduction=false }
  #endif
  if !hasSeenIntroduction && chosen==nil { showingIntroduction=true }
 }
 private func finishIntroduction() {
  #if DEBUG && targetEnvironment(simulator)
  if ScreenshotLaunch.current == .introductionAngle { initialIntroductionAngle=nil }
  #endif
  guard let angle=startAfterIntroduction else{return}
  startAfterIntroduction=nil
  tab=0
  expandedWorkshop=0
  if let first=v.levels.first { chosen=X7v(circuit:first,initialAngle:angle) }
 }

 func route(_ a:String){
  #if DEBUG && targetEnvironment(simulator)
  if ScreenshotLaunch.current != nil { return }
  #endif
  UserDefaults(suiteName:F5z.group)?.removeObject(forKey:"qz.pending.route")
  tab=a=="themes" ? 1:0
  if a=="daily" { showingIntroduction=false;openDaily() }
 }
 private func openDaily() {
  let date=v.now
  now=date
  if let level=v.levels.first(where:{$0.id==F5z.daily(date)}) {
   chosen=X7v(circuit:level,day:F5z.day(date))
  }
 }
 private var map:some View {
  ScrollViewReader { reader in
   #if DEBUG && targetEnvironment(simulator)
   if isCompactWorkshopCapture {
    ScrollView {
     mapContent(reader:reader)
    }.scrollPosition(id:$workshopCapturePosition,anchor:.top)
     .accessibilityIdentifier("workshop-map")
   } else {
    standardMap(reader:reader)
   }
   #else
   standardMap(reader:reader)
   #endif
  }.background(Optics.desk)
   .toolbarBackground(Optics.desk,for:.tabBar)
   .toolbarBackground(.visible,for:.tabBar)
 }

 private func standardMap(reader:ScrollViewProxy)->some View {
  ScrollView {
   mapContent(reader:reader)
  }.accessibilityIdentifier("workshop-map")
   .safeAreaInset(edge:.bottom,spacing:0) {
    if mapWidth == .compact {
     Color.clear.frame(height:62)
      .background(Optics.desk.ignoresSafeArea(.container,edges:.bottom))
      .accessibilityHidden(true).allowsHitTesting(false)
    }
   }
 }

 private func mapContent(reader:ScrollViewProxy)->some View {
  let content=VStack(alignment:.leading,spacing:17) {
   Text(v.t("find_path")).font(.system(.largeTitle,design:.serif).weight(.medium))
    .foregroundStyle(Optics.ink).accessibilityAddTraits(.isHeader)
   #if DEBUG && targetEnvironment(simulator)
   if isCompactWorkshopCapture {
    dailyPlate.id("daily-card")
   } else {
    dailyPlate
   }
   #else
   dailyPlate
   #endif
   HStack {
    Text("\(v.t("solved"))  \(v.whole(v.s.best.count))/\(v.whole(v.levels.count))")
    Spacer()
    Label("\(v.whole(v.s.earned))",systemImage:"star.fill").foregroundStyle(Optics.brass)
   }.font(.system(.footnote,design:.monospaced))
   activeWorkshop(expandedWorkshop).id("active-workshop")
   NavigationLink { tournamentDestination } label: {
    HStack(spacing:12) {
     Image(systemName:"flag.checkered").foregroundStyle(Optics.brass)
     Text(v.t("tournament")).font(.headline)
     Spacer()
     Image(systemName:"chevron.forward").font(.caption)
    }.padding(14).contentShape(Rectangle())
     .background(Optics.plate,in:RoundedRectangle(cornerRadius:10))
   }.buttonStyle(.plain).accessibilityIdentifier("tournament")
   Text(v.t("worlds")).font(.system(.title2,design:.serif)).accessibilityAddTraits(.isHeader)
   LazyVGrid(columns:[GridItem(.adaptive(minimum:132,maximum:220),spacing:11)],spacing:11) {
    ForEach(F5z.worldKeys.indices,id:\.self) { index in
     workshopInstrument(index) {
      expandedWorkshop=index
      withAnimation(mapReduceMotion ? nil : .easeInOut(duration:0.26)) {
       reader.scrollTo("active-workshop",anchor:.top)
      }
     }
    }
   }
  }
  #if DEBUG && targetEnvironment(simulator)
  let layout=content.scrollTargetLayout(isEnabled:isCompactWorkshopCapture)
  #else
  let layout=content
  #endif
  return layout.padding(.horizontal,18).padding(.bottom,18).padding(.top,13)
   .frame(maxWidth:980).frame(maxWidth:.infinity)
 }

 #if DEBUG && targetEnvironment(simulator)
 private var isCompactWorkshopCapture:Bool {
  ScreenshotLaunch.current == .workshops && mapWidth == .compact
 }
 #endif

 private func activeWorkshop(_ index:Int)->some View {
  let material=Optics.materials[index]
  let levels=v.levels.filter{$0.world==index}
  let available=levels.filter{F5z.unlocked($0,v.levels,v.s)}
  return VStack(alignment:.leading,spacing:9) {
   HStack(alignment:.top,spacing:13) {
    VStack(alignment:.leading,spacing:5) {
     Text(v.t(F5z.worldKeys[index])).font(.system(.title2,design:.serif).weight(.semibold))
      .foregroundStyle(Optics.ink).accessibilityAddTraits(.isHeader)
      .accessibilityIdentifier("active-workshop-title")
     Text(v.t("workshop_rule_\(index)")).font(.footnote).foregroundStyle(Optics.muted)
    }.frame(maxWidth:.infinity,alignment:.leading)
    ZStack {
     InstrumentGlass(index:index).frame(width:68,height:56)
     PlateDiagram(kind:index).frame(width:66,height:48)
    }.accessibilityHidden(true)
   }
   if available.isEmpty {
    Text("\(v.t("need_stars")) \(v.whole(F5z.thresholds[index]))")
     .font(.subheadline).foregroundStyle(material.edge)
   } else {
    LazyVGrid(columns:[GridItem(.adaptive(minimum:45,maximum:68),spacing:7)],alignment:.leading,spacing:7) {
     ForEach(levels) { level in puzzleCell(level,material:material) }
    }
   }
  }.padding(13).background(material.coating.opacity(0.61),in:RoundedRectangle(cornerRadius:13))
   .overlay { RoundedRectangle(cornerRadius:13).strokeBorder(material.edge.opacity(0.38)).allowsHitTesting(false) }
 }

 private func workshopInstrument(_ index:Int,select:@escaping ()->Void)->some View {
  let material=Optics.materials[index]
  let levels=v.levels.filter{$0.world==index}
  let open=F5z.open(index,v.s)
  let solved=levels.filter{v.s.best[String($0.id)] != nil}.count
  let selected=expandedWorkshop==index
  return Button(action:select) {
   VStack(alignment:.leading,spacing:5) {
    ZStack {
     InstrumentGlass(index:index)
     PlateDiagram(kind:index).frame(maxWidth:99)
    }.frame(height:74).frame(maxWidth:.infinity)
     .overlay(alignment:.topTrailing) {
      Image(systemName:selected ? "checkmark.circle.fill" : open ? "circle" : "lock")
       .font(.caption).foregroundStyle(material.edge).padding(5)
     }.accessibilityHidden(true)
    Text(v.t(F5z.worldKeys[index])).font(.system(.headline,design:.serif).weight(.semibold))
     .foregroundStyle(Optics.ink).fixedSize(horizontal:false,vertical:true)
    Text(open ? "\(v.t("solved")) \(v.whole(solved))/\(v.whole(levels.count))" :
     "\(v.t("need_stars")) \(v.whole(F5z.thresholds[index]))")
     .font(.system(.caption2,design:.monospaced)).foregroundStyle(material.edge)
     .fixedSize(horizontal:false,vertical:true)
   }.padding(9).frame(maxWidth:.infinity,alignment:.leading).contentShape(Rectangle())
    .background(material.coating.opacity(selected ? 0.94:0.55),in:RoundedRectangle(cornerRadius:11))
    .overlay { RoundedRectangle(cornerRadius:11).strokeBorder(material.edge.opacity(selected ? 0.85:0.27))
      .allowsHitTesting(false) }
  }.buttonStyle(.plain).accessibilityAddTraits(selected ? .isSelected:[])
   .accessibilityIdentifier("workshop-\(index)")
 }

 private var dailyPlate:some View {
  let status=v.t(v.s.days[F5z.day(now)] == nil ? "ready":"completed")
  return Button { openDaily() } label: {
   ZStack(alignment:.leading) {
    PlateDiagram(kind:6).frame(maxWidth:260).frame(maxWidth:.infinity,alignment:.trailing)
     .opacity(0.65).allowsHitTesting(false)
    HStack {
     VStack(alignment:.leading,spacing:9) {
      Label(v.t("daily"),systemImage:"sun.max").font(.system(.caption,design:.monospaced).weight(.medium))
       .foregroundStyle(Optics.brass)
      Text("\(v.t("level")) \(v.whole(F5z.daily(now)))").font(.system(.title2,design:.serif).weight(.medium))
      Text(status).font(.footnote).foregroundStyle(Optics.muted)
     }
     Spacer(minLength:12)
     Image(systemName:"arrow.up.forward").font(.body.weight(.medium))
      .padding(12).background(Optics.desk,in:Circle())
    }.padding(17)
   }.frame(minHeight:102)
    .foregroundStyle(Optics.ink)
    .background(Optics.plate,in:RoundedRectangle(cornerRadius:12))
    .overlay { RoundedRectangle(cornerRadius:12).strokeBorder(Optics.rule) }
  }.buttonStyle(.plain)
   .accessibilityLabel("\(v.t("daily")), \(v.t("level")) \(v.whole(F5z.daily(now))), \(status)")
   .accessibilityIdentifier("daily")
 }

 private func puzzleCell(_ level:N9e,material:Optics.Material)->some View {
  let active=F5z.unlocked(level,v.levels,v.s)
  let stars=v.s.best[String(level.id)] ?? 0
  return Button { chosen=X7v(circuit:level) } label: {
   VStack(spacing:4) {
    if active { Text(v.whole(level.id)).font(.system(.callout,design:.monospaced).weight(.medium)) }
    else { Image(systemName:"lock").font(.caption) }
    HStack(spacing:3) {
     ForEach(0..<3) { i in Circle().fill(i<stars ? material.edge : Optics.rule).frame(width:3,height:3) }
    }.accessibilityHidden(true)
   }.frame(maxWidth:.infinity,minHeight:49)
    .foregroundStyle(active ? Optics.ink : Optics.muted)
    .background(active ? material.coating:Optics.desk,in:RoundedRectangle(cornerRadius:7))
    .overlay { RoundedRectangle(cornerRadius:7).strokeBorder(active ? material.edge.opacity(0.58):Optics.rule) }
  }.buttonStyle(.plain).disabled(!active)
   .accessibilityLabel("\(v.t("level")) \(v.whole(level.id)), \(v.t("stars")) \(v.whole(stars))")
   .accessibilityIdentifier("level-\(level.id)")
 }
 private var tournamentDestination:some View { tournament.navigationTitle(v.t("tournament")) }
 private var tournament:some View {
  let week=F5z.monday(now)
  let weekKey=F5z.day(week)
  let results=v.s.weeklyResults(weekKey)
  let previousWeek=F5z.c0.date(byAdding:.day,value:-7,to:week) ?? week
  let previous=v.s.weeklyResults(F5z.day(previousWeek))
  return benchPage {
   VStack(alignment:.leading,spacing:9) {
    Text(week.formatted(.dateTime.day().month().year().locale(v.formatLocale)))
     .font(.system(.title,design:.serif)).foregroundStyle(Optics.ink)
    Text(v.t("tournament_rules")).foregroundStyle(Optics.muted)
   }
   VStack(alignment:.leading,spacing:12) {
    Text(v.t("this_week")).font(.system(.headline,design:.monospaced)).foregroundStyle(Optics.brass)
    score(Array(results.values))
   }.padding(16).frame(maxWidth:.infinity,alignment:.leading)
    .background(Optics.plate,in:RoundedRectangle(cornerRadius:10))
   VStack(spacing:0) {
    ForEach(F5z.weekLevels(now,v.levels)) { level in
     Button { chosen=X7v(circuit:level,week:weekKey) } label: {
      HStack(spacing:11) {
       PlateDiagram(kind:level.world).frame(width:62,height:39)
       Text(v.t(F5z.worldKeys[level.world])).font(.system(.headline,design:.serif))
       Spacer(minLength:5)
       VStack(alignment:.trailing,spacing:3) {
        Text("\(v.t("level")) \(v.whole(level.id))")
        if let result=results[String(level.id)] {
         Text("\(v.t("stars")) \(v.whole(result.stars)) · \(v.t("moves")) \(v.whole(result.shots))")
        }
       }.font(.system(.caption,design:.monospaced)).foregroundStyle(Optics.muted)
      }.padding(.vertical,9).contentShape(Rectangle())
     }.buttonStyle(.plain).accessibilityIdentifier("weekly-\(level.world)")
     Rectangle().fill(Optics.rule).frame(height:1)
    }
   }
   VStack(alignment:.leading,spacing:9) {
    Text(v.t("last_week")).font(.system(.headline,design:.monospaced)).foregroundStyle(Optics.muted)
    score(Array(previous.values))
   }
  }
 }

 private func benchPage<Content:View>(@ViewBuilder _ content:()->Content)->some View {
  ScrollView {
   VStack(alignment:.leading,spacing:22,content:content)
    .frame(maxWidth:730).padding(22).frame(maxWidth:.infinity)
  }.background(Optics.desk).foregroundStyle(Optics.ink)
 }

 private func score(_ results:[WeeklyResult]) -> some View {
  ViewThatFits(in:.horizontal) {
   HStack { scoreLabels(results) }
   VStack(alignment:.leading) { scoreLabels(results) }
  }.monospacedDigit()
 }

 private func scoreLabels(_ results:[WeeklyResult]) -> some View {
  Group {
   Label("\(v.t("solved")) \(v.whole(results.count))/\(v.whole(7))",systemImage:"checkmark.circle")
   Label("\(v.t("stars")) \(v.whole(results.reduce(0){$0+$1.stars}))",systemImage:"star")
   Label("\(v.t("moves")) \(v.whole(results.reduce(0){$0+$1.shots}))",systemImage:"scope")
  }
 }

 private var progress:some View {
  let samples=Array(v.s.firstLaunches.suffix(12))
  return benchPage {
   VStack(alignment:.leading,spacing:12) {
    Label(v.t("medal"),systemImage:v.s.hasMedal ? "medal.fill":"medal")
     .font(.system(.title2,design:.serif)).foregroundStyle(Optics.brass)
    Text(v.t(v.s.hasMedal ? "medal_earned":"medal_rule")).foregroundStyle(Optics.muted)
    HStack(spacing:8) {
     ForEach(0..<7) { i in
      Capsule().fill(i<v.s.cleanSolutions.count ? Optics.brass:Optics.rule).frame(height:5)
     }.accessibilityHidden(true)
     Text("\(v.whole(min(7,v.s.cleanSolutions.count)))/\(v.whole(7))").font(.system(.caption,design:.monospaced))
    }
   }.padding(16).background(Optics.plate,in:RoundedRectangle(cornerRadius:10))
   VStack(alignment:.leading,spacing:14) {
    Text(v.t("accuracy_title")).font(.system(.title2,design:.serif))
    Text(v.t(samples.isEmpty ? "accuracy_empty":"accuracy_explain"))
     .font(.footnote).foregroundStyle(Optics.muted).accessibilityIdentifier("accuracy-detail")
    if !samples.isEmpty {
     Chart(samples,id:\.circuit) { sample in
      BarMark(x:.value(v.t("level"),v.whole(sample.circuit)),y:.value(v.t("distance"),sample.distance))
       .foregroundStyle(sample.won ? Optics.beam:Optics.brass)
       .accessibilityLabel("\(v.t("level")) \(v.whole(sample.circuit))")
       .accessibilityValue("\(v.t(sample.won ? "completed":"try_again")), \(v.decimal(sample.distance))")
     }
     .chartYScale(domain:0...max(17,samples.map(\.distance).max() ?? 17))
     .chartXAxis(.hidden)
     .frame(height:170).padding(12).background(Optics.plate,in:RoundedRectangle(cornerRadius:10))
     ForEach(samples.reversed(),id:\.circuit) { sample in
      HStack {
       Label("\(v.t("level")) \(v.whole(sample.circuit))",systemImage:sample.won ? "checkmark.circle":"scope")
       Spacer()
       Text(v.decimal(sample.distance))
      }
     }
    }
   }
  }
 }

 private var settings:some View {
  Form{
   Section(v.t("language")) {
    let language=Binding(get:{v.s.language=="system" ? "system":v.lang},set:{v.language($0)})
    Picker(v.t("language"),selection:language) {
     Text(v.t("system")).tag("system")
     ForEach(F5z.languageOptions,id:\.code) { option in
      Text(verbatim:option.name).tag(option.code)
     }
    }.accessibilityIdentifier("language")
   }
   Toggle(v.t("sound_effects"),isOn:Binding(get:{v.s.soundEnabled ?? true},set:v.setSound))
    .accessibilityIdentifier("sound-effects")
   Section(v.t("reminders")){
    Text(v.t("reminder_explain"))
    if v.permission == .denied {Label(v.t("denied"),systemImage:"bell.slash");Button(v.t("open_settings")){if let u=URL(string:UIApplication.openSettingsURLString){UIApplication.shared.open(u)}}}
    else if v.s.reminders {Toggle(v.t("daily_nine"),isOn:Binding(get:{v.s.reminders},set:{if !$0 {v.h4()}}))}
    else {Button(v.t("enable_reminders")){Task{await v.t5()}}.accessibilityIdentifier("enable-reminders")}
   }
   Section(v.t("widgets")){NavigationLink(v.t("widget_gallery")){Z3y().navigationTitle(v.t("widgets"))}}
   Section(v.t("how")){Button(v.t("intro_replay")){showingIntroduction=true};Text(v.t("instructions"));Text(v.t("rating_rules"));Text(v.t("portal_rules"))}
   Section(v.t("privacy")){Label(v.t("offline"),systemImage:"wifi.slash");Text(v.t("privacy_text"));Text(verbatim:F5z.appName).font(.footnote).foregroundStyle(.secondary).accessibilityIdentifier("brand-settings")}
  }.scrollContentBackground(.hidden).background(rq9)
 }
}
struct E0v:View {
 @EnvironmentObject var v:M8c
 var body:some View {
  ScrollView{LazyVGrid(columns:[GridItem(.adaptive(minimum:260))],spacing:18){ForEach(0..<4,id:\.self){i in
   let open=v.s.earned>=F5z.themeThresholds[i]
   let swatch=Optics.themeAccent(i,standard:Optics.beam)
   Button {v.v8(i)}label:{VStack(alignment:.leading,spacing:16){
    ZStack{RoundedRectangle(cornerRadius:22).fill(swatch.opacity(0.14));Canvas{c,s in
     for r in 0..<3 {for col in 0..<5 {let x=CGFloat(col)*s.width/6+s.width/6,y=CGFloat(r)*32+30;c.fill(Path(ellipseIn:CGRect(x:x-5,y:y-5,width:10,height:10)),with:.color(swatch))}}
     c.stroke(Path(ellipseIn:CGRect(x:s.width-68,y:94,width:32,height:32)),with:.color(jn3),lineWidth:4)
     c.fill(Path(ellipseIn:CGRect(x:32,y:15,width:15,height:15)),with:.color(.white))
    }}.frame(height:150)
    HStack{Text(v.t(F5z.themeKeys[i])).font(.title3.bold());Spacer();Image(systemName:v.s.theme==i ? "checkmark.circle.fill":(open ? "circle":"lock.fill")).foregroundStyle(swatch)}
    Text(open ? v.t(v.s.theme==i ? "selected":"select_theme"):"\(F5z.themeThresholds[i]) \(v.t("earned_stars"))").font(.subheadline).foregroundStyle(.secondary)
   }.padding(18).background(.white.opacity(0.035),in:RoundedRectangle(cornerRadius:25))}.buttonStyle(.plain).disabled(!open).accessibilityIdentifier("theme-\(i)")
  }}.padding(22).frame(maxWidth:1100).frame(maxWidth:.infinity)}.background(rq9)
 }
}
struct H2j:View {
 @EnvironmentObject var v:M8c
 @Environment(\.dismiss) var dismiss
 var body:some View {NavigationStack{VStack(alignment:.leading,spacing:24){Image(systemName:"lightbulb.max.fill").font(.system(size:54)).foregroundStyle(jn3);Text(v.t("hint_intro")).font(.title2.bold());Text(v.t("hint_rules")).foregroundStyle(.secondary);Label("\(v.t("available_stars")): \(v.whole(v.s.available))",systemImage:"star.fill").font(.title3).foregroundStyle(jn3);Text(v.t("no_farming")).font(.subheadline).foregroundStyle(.secondary);Spacer()}.padding(28).background(rq9).navigationTitle(v.t("hints")).toolbar{ToolbarItem(placement:.confirmationAction){Button(v.t("done")){dismiss()}}}}}
}
struct K5n:View {
 let l:N9e;let dayKey:String?;let weekKey:String?
 @EnvironmentObject var v:M8c
 @Environment(\.dismiss) var dismiss
 @Environment(\.accessibilityReduceMotion) var reduced
 @Environment(\.dynamicTypeSize) private var textSize
 @State private var angle:Double
 @State private var trace:Y2d?
 @State private var previous:Y2d?
 @State private var compare=false
 @State private var start=Date()
 @State private var running=false
 @State private var done=false
 @State private var attempts=0
 @State private var hint=false
 @State private var alert=false
 @State private var task:Task<Void,Never>?
 fileprivate init(cover:X7v) {
  l=cover.circuit
  dayKey=cover.day
  weekKey=cover.week
  _angle=State(initialValue:cover.initialAngle)
  #if DEBUG && targetEnvironment(simulator)
  if cover.capture == .trajectoryComparison {
   _previous=State(initialValue:L7a.d2(cover.circuit,0))
   _compare=State(initialValue:true)
  } else if cover.capture == .savedPuzzleHint {
   _hint=State(initialValue:true)
  }
  #endif
 }

 private var material:Optics.Material { Optics.materials[l.world] }

 var body:some View {
  GeometryReader { geo in
   let wide=geo.size.width>geo.size.height && geo.size.width>650
   Group {
    if wide {
     HStack(spacing:16) {
      board
      ScrollView { panel(controlsFirst:textSize.isAccessibilitySize) }
       .accessibilityIdentifier("angle-panel").frame(width:min(400,geo.size.width*0.47))
     }.padding(14).frame(maxWidth:.infinity,maxHeight:.infinity)
    } else {
     ScrollView {
      VStack(spacing:0) {
       board.frame(height:min(690,max(252,geo.size.height*0.52)))
       panel(controlsFirst:false)
      }.frame(maxWidth:620).padding(10)
       .background(Optics.plate,in:RoundedRectangle(cornerRadius:19))
       .overlay { RoundedRectangle(cornerRadius:19).strokeBorder(Optics.rule).allowsHitTesting(false) }
       .padding(.horizontal,13).padding(.bottom,12)
       .frame(maxWidth:.infinity)
     }.scrollBounceBehavior(.basedOnSize).accessibilityIdentifier("angle-panel")
    }
   }
  }.background(Optics.desk).navigationTitle("\(v.t(dayKey != nil ? "daily":"level")) \(v.whole(l.id))").navigationBarTitleDisplayMode(.inline)
   .toolbar {
    ToolbarItem(placement:.topBarLeading) { Button(v.t("worlds")) { dismiss() }.accessibilityIdentifier("back-worlds") }
    ToolbarItem(placement:.topBarTrailing) {
     Button { hint=true } label: { Image(systemName:"lightbulb") }
      .accessibilityLabel(v.t("hints")).accessibilityIdentifier("hint")
    }
   }
   .onAppear { attempts=v.s.launchCount(l.id,week:weekKey) }
   .onDisappear { task?.cancel() }
   .sheet(isPresented:$hint) { hintSheet }
   .alert(v.t("need_more"),isPresented:$alert) {
    Button(v.t("ok"),role:.cancel) {}
   } message: { Text(v.t("earn_hint")) }
 }
 private var duration:Double {reduced ? 0.15:min(5,max(0.8,Double(trace?.points.count ?? 1)/180))}
 private var board:some View {
  let overlay = compare ? previous : nil
  let current = trace ?? (overlay == nil ? nil : L7a.d2(l,angle))
  let split = overlay.flatMap { old in current?.divergence(from:old) }
  return GeometryReader{geo in
   TimelineView(.animation(paused:!running)){clock in
    let fraction=running ? min(1,clock.date.timeIntervalSince(start)/duration):1
    R7b(l:l,angle:angle,theme:v.s.theme,trace:trace,fraction:fraction,solution:v.s.usedHints.contains(l.id) ? L7a.d2(l,l.solution):nil,
        comparison:overlay,currentAim:trace == nil ? current : nil,split:running ? nil : split)
   }.contentShape(Rectangle()).gesture(DragGesture(minimumDistance:0).onChanged{g in
    guard !running && !done else{return}
    let x=g.location.x/geo.size.width*320-l.start.x,y=l.start.y-g.location.y/geo.size.height*480
    angle=min(175,max(-175,(atan2(x,y)*180/Double.pi*2).rounded()/2))
   })
  }.aspectRatio(320/480,contentMode:.fit).frame(maxWidth:600,maxHeight:.infinity)
   .accessibilityElement(children:.ignore).accessibilityLabel("\(v.t("board")), \(v.t("required_hits")) \(v.whole(l.hits)), \(v.t("required_portals")) \(v.whole(l.transits))")
 }
 private func panel(controlsFirst:Bool)->some View {
  VStack(spacing:8) {
   if controlsFirst { angleControls }
   benchReadout
   if previous != nil && !running {
    Button { compare.toggle() } label: {
     HStack(spacing:8) {
      Image(systemName:compare ? "checkmark.circle.fill":"circle")
      Text(v.t("compare"))
      Spacer()
      if compare {
       BeamSample(color:Optics.brass,dashed:true).frame(width:24,height:8)
       BeamSample(color:Optics.beam,dashed:false).frame(width:24,height:8)
      }
     }.font(.footnote.weight(.medium)).frame(minHeight:33).contentShape(Rectangle())
    }.buttonStyle(.plain).foregroundStyle(Optics.ink).accessibilityIdentifier("compare")
     .accessibilityValue(Text(compare ? v.t("selected"):""))
    if compare {
     Text(v.t("compare_legend")).font(.caption2).foregroundStyle(Optics.muted)
      .frame(maxWidth:.infinity,alignment:.leading)
    }
   }
   AngleDial(angle:$angle,color:Optics.themeAccent(v.s.theme,standard:material.edge),label:v.t("angle"))
    .frame(height:92).disabled(running || done).opacity(running ? 0.62:1)
   if !controlsFirst { angleControls }
   HStack(spacing:8) {
    Button { releaseControl() } label: {
     Label(v.t(done ? "retry":"launch"),systemImage:done ? "arrow.counterclockwise":"arrow.up.right")
      .font(.headline.weight(.semibold)).multilineTextAlignment(.center)
      .frame(maxWidth:.infinity,minHeight:47).padding(.horizontal,10)
      .foregroundStyle(Optics.desk).background(material.edge,in:RoundedRectangle(cornerRadius:9))
    }.buttonStyle(.plain).disabled(running).opacity(running ? 0.55:1)
     .accessibilityIdentifier(done ? "retry":"launch")
    if done && trace?.won == true {
     Button(v.t("done")) { dismiss() }.buttonStyle(.bordered).accessibilityIdentifier("complete")
    }
   }
  }.padding(10)
 }

 private var angleControls:some View {
   ViewThatFits(in:.horizontal) {
    HStack(spacing:6) {
     decreaseButtons
     Spacer(minLength:4)
     angleReadout
     Spacer(minLength:4)
     increaseButtons
    }
    VStack(spacing:5) {
     angleReadout
     HStack(spacing:16) {
      angleButton(-10,"minus","angle_less_large","angle-minus-10")
      angleButton(10,"plus","angle_more_large","angle-plus-10")
     }
     HStack(spacing:16) {
      angleButton(-0.5,"minus.circle.fill","angle_less","angle-minus")
      angleButton(0.5,"plus.circle.fill","angle_more","angle-plus")
     }
    }
   }.environment(\.layoutDirection,.leftToRight).disabled(running || done)
 }

 private var benchReadout:some View {
  VStack(alignment:.leading,spacing:4) {
   if done,let result=trace {
    HStack(alignment:.firstTextBaseline,spacing:8) {
     Text(v.t(result.won ? "beautiful":"try_again"))
      .font(.system(.title3,design:.serif).weight(.semibold))
      .foregroundStyle(result.won ? Optics.beam:Optics.brass)
      .accessibilityIdentifier(result.won ? "success":"failure")
     Spacer(minLength:0)
     if result.won {
      Text(String(repeating:"★",count:L7a.u8(attempts,result.accuracy)))
       .foregroundStyle(Optics.brass)
     }
    }
    if !result.won {
     Text("\(v.t("distance"))  \(v.decimal(result.closestDistance))")
      .font(.system(.caption,design:.monospaced)).foregroundStyle(Optics.muted)
    } else {
     Text("\(v.t("moves"))  \(v.whole(attempts))  ·  \(v.t("reflections"))  \(v.whole(result.hits))")
      .font(.system(.caption,design:.monospaced)).foregroundStyle(Optics.muted)
    }
   } else {
    HStack(alignment:.center,spacing:8) {
     PlateDiagram(kind:l.world).frame(width:38,height:25)
     Text(v.t(F5z.worldKeys[l.world])).font(.system(.headline,design:.serif)).foregroundStyle(Optics.ink)
     Spacer(minLength:4)
     Text(requirementCounts).font(.system(.caption2,design:.monospaced)).foregroundStyle(material.edge)
    }
    Text(v.t("workshop_rule_\(l.world)")).font(.caption).foregroundStyle(Optics.muted)
   }
  }.frame(maxWidth:.infinity,alignment:.leading)
   .padding(.bottom,6).overlay(alignment:.bottom) { Rectangle().fill(Optics.rule).frame(height:1) }
 }

 private var requirementCounts:String {
  if l.transits>0 { return "\(v.whole(l.hits)) ↗  ·  \(v.whole(l.transits)) ◌" }
  return "\(v.whole(l.hits)) ↗"
 }

 private func releaseControl() {
  if done {
   let won=trace?.won == true
   previous=trace
   trace=nil
   done=false
   if won { attempts=0 } else { compare=true }
  } else {
   fire()
  }
 }
 private var angleReadout:some View {
  Text(v.decimal(angle)+"°")
   .font(.system(.title3,design:.monospaced).weight(.medium))
   .foregroundStyle(Optics.ink).fixedSize()
   .accessibilityIdentifier("angle-value")
 }
 private var decreaseButtons:some View {
  HStack(spacing:4) {
   angleButton(-10,"minus","angle_less_large","angle-minus-10")
   angleButton(-0.5,"minus.circle.fill","angle_less","angle-minus")
  }
 }
 private var increaseButtons:some View {
  HStack(spacing:4) {
   angleButton(0.5,"plus.circle.fill","angle_more","angle-plus")
   angleButton(10,"plus","angle_more_large","angle-plus-10")
  }
 }
 private func angleButton(_ delta:Double,_ icon:String,_ label:String,_ id:String) -> some View {
  Button { angle=min(175,max(-175,angle+delta)) } label: {
   Group {
    if abs(delta)==10 { Text(delta < 0 ? "−10°":"+10°").font(.subheadline.monospacedDigit()) }
    else { Image(systemName:icon).font(.title2) }
   }.fixedSize()
    .frame(minWidth:44,minHeight:44)
    .foregroundStyle(Optics.ink)
    .background(Optics.plate,in:RoundedRectangle(cornerRadius:7))
    .overlay { RoundedRectangle(cornerRadius:7).strokeBorder(Optics.rule).allowsHitTesting(false) }
    .contentShape(Rectangle())
  }.buttonStyle(.plain).accessibilityLabel(v.t(label)).accessibilityIdentifier(id)
 }
 private var hintSheet:some View {
  NavigationStack{ScrollView{VStack(alignment:.leading,spacing:22){Image(systemName:"point.topleft.down.curvedto.point.bottomright.up").font(.system(size:48)).foregroundStyle(jn3);Text(v.t("hint_intro")).font(.title2.bold());Text(v.t("hint_rules"));Label("\(v.t("available_stars")): \(v.whole(v.s.available))",systemImage:"star.fill").foregroundStyle(jn3)
   if v.s.usedHints.contains(l.id){Text("\(v.t("solution_angle")): \(v.decimal(l.solution)+"°")").font(.title3).accessibilityIdentifier("solution-angle")}
   Button(v.t(v.s.usedHints.contains(l.id) ? "apply_hint":"unlock_hint")){
    if v.s2(l.id){angle=l.solution;hint=false;trace=nil;done=false}else{hint=false;alert=true}
   }.buttonStyle(.borderedProminent).disabled(running).accessibilityIdentifier("apply-hint")
   Text(v.t("no_farming")).font(.footnote).foregroundStyle(.secondary);Spacer()
  }.padding(26)}.background(rq9).navigationTitle(v.t("hints")).toolbar{ToolbarItem(placement:.confirmationAction){Button(v.t("done")){hint=false}}}}
 }
 private func fire(){
  guard !running else{return}
  let result=L7a.d2(l,angle)
  trace=result
  attempts=v.record(l.id,result,day:dayKey,week:weekKey)
  #if DEBUG && targetEnvironment(simulator)
  if ScreenshotLaunch.current != nil {
   done=true
   return
  }
  #endif
  running=true;done=false;start=Date()
  let wait=duration
  let clock=ContinuousClock()
  let origin=clock.now
  v.cue(.launch)
  task=Task { @MainActor in
   let impacts=Dictionary(Set(result.impacts).map{($0,BenchCue.contact)},uniquingKeysWith:{first,_ in first})
   let portals=result.breaks.map{($0,BenchCue.portal)}
   let events=impacts.merging(portals,uniquingKeysWith:{_,portal in portal}).sorted{$0.key<$1.key}
   var lastCue=0.0
   do {
    if !reduced {
     for (index,cue) in events {
      let offset=Double(index+1)/Double(result.points.count)*wait
      guard offset-lastCue>=0.045 && wait-offset>=0.045 else {continue}
      try await clock.sleep(until:origin.advanced(by:.seconds(offset)))
      try Task.checkCancellation()
      v.cue(cue)
      lastCue=offset
     }
    }
    try await clock.sleep(until:origin.advanced(by:.seconds(wait)))
    try Task.checkCancellation()
   } catch { return }
   running=false;done=true
   v.cue(result.won ? .goal:.miss)
   if result.won && !v.silentQA { UINotificationFeedbackGenerator().notificationOccurred(.success) }
  }
 }
}
struct R7b:View {
 let l:N9e;let angle:Double;let theme:Int;let trace:Y2d?;let fraction:Double;let solution:Y2d?
 let comparison:Y2d?;let currentAim:Y2d?;let split:Int?

 var body:some View {
  let material=Optics.materials[l.world]
  let glass=Optics.themeAccent(theme,standard:material.glass)
  return Canvas { c,s in
   let sx=s.width/320,sy=s.height/480
   func pt(_ p:Jp6)->CGPoint { CGPoint(x:p.x*sx,y:p.y*sy) }
   func circle(_ p:Jp6,_ r:Double)->Path {
    Path(ellipseIn:CGRect(x:(p.x-r)*sx,y:(p.y-r)*sy,width:r*2*sx,height:r*2*sy))
   }
   func line(_ a:CGPoint,_ b:CGPoint,_ color:Color,width:Double=1) {
    var path=Path();path.move(to:a);path.addLine(to:b)
    c.stroke(path,with:.color(color),lineWidth:width)
   }
   func beam(_ t:Y2d,_ count:Int,_ color:Color,dashed:Bool=false,live:Bool=false) {
    guard count>1 else{return}
    var path=Path();path.move(to:pt(t.points[0]))
    for i in 1..<min(count,t.points.count) {
     if t.breaks.contains(i) { path.move(to:pt(t.points[i])) }
     else { path.addLine(to:pt(t.points[i])) }
    }
    if live { c.stroke(path,with:.color(color.opacity(0.20)),lineWidth:5.5) }
    c.stroke(path,with:.color(color),style:StrokeStyle(lineWidth:live ? 2.4:1.55,
             lineCap:.round,dash:dashed ? [5,4]:[]))
   }
   for x in stride(from:10,to:320,by:10) {
    for y in stride(from:10,to:480,by:10) {
     let major=x.isMultiple(of:40) && y.isMultiple(of:40)
     c.fill(circle(Jp6(x:Double(x),y:Double(y)),major ? 0.9:0.31),
      with:.color((major ? material.edge:Optics.ink).opacity(major ? 0.22:0.11)))
    }
   }
   let field=CGRect(x:9*sx,y:9*sy,width:302*sx,height:462*sy)
   c.stroke(Path(roundedRect:field,cornerRadius:4),with:.color(material.edge.opacity(0.16)),lineWidth:0.9)
   for tick in stride(from:20,through:460,by:10) {
    let length:CGFloat=tick.isMultiple(of:40) ? 5:2
    let y=Double(tick)*sy
    line(CGPoint(x:9*sx,y:y),CGPoint(x:9*sx+length,y:y),material.edge.opacity(0.35),width:0.65)
    line(CGPoint(x:311*sx-length,y:y),CGPoint(x:311*sx,y:y),material.edge.opacity(0.30),width:0.65)
   }
   if let solution { beam(solution,solution.points.count,.white.opacity(0.36),dashed:true) }
   if let comparison { beam(comparison,comparison.points.count,Optics.brass,dashed:true) }
   if let currentAim { beam(currentAim,currentAim.points.count,Optics.beam,live:true) }
   if trace==nil && currentAim==nil {
    let preview=L7a.d2(l,angle)
    beam(preview,min(66,preview.points.count),material.edge.opacity(0.60),dashed:true)
   }
   for gate in l.gates {
    for (p,n) in [(gate.a,"A"),(gate.b,"B")] {
     c.fill(circle(p,16),with:.color(material.coating))
     c.stroke(circle(p,15),with:.color(material.edge),style:StrokeStyle(lineWidth:1.45,dash:[2.5,2.5]))
     c.stroke(circle(p,10),with:.color(material.edge.opacity(0.55)),lineWidth:0.8)
     c.draw(Text(n).font(.system(size:10*sx,weight:.semibold,design:.monospaced)).foregroundStyle(material.edge),at:pt(p))
    }
   }
   c.stroke(circle(l.goal,21),with:.color(Optics.brass.opacity(0.18)),lineWidth:4)
   c.stroke(circle(l.goal,17),with:.color(Optics.brass),lineWidth:1.6)
   c.stroke(circle(l.goal,13),with:.color(Optics.brass.opacity(0.46)),lineWidth:0.75)
   let goal=pt(l.goal)
   line(CGPoint(x:goal.x-4,y:goal.y),CGPoint(x:goal.x+4,y:goal.y),Optics.brass.opacity(0.8),width:0.7)
   line(CGPoint(x:goal.x,y:goal.y-4),CGPoint(x:goal.x,y:goal.y+4),Optics.brass.opacity(0.8),width:0.7)
   for peg in l.pegs {
    let p=Jp6(x:peg.x,y:peg.y)
    let top=pt(Jp6(x:p.x-peg.r*0.52,y:p.y-peg.r*0.60))
    c.fill(circle(Jp6(x:p.x+1.6,y:p.y+2.6),peg.r+1.2),with:.color(.black.opacity(0.64)))
    c.fill(circle(p,peg.r),with:.radialGradient(Gradient(stops:[
     .init(color:Optics.ink,location:0),.init(color:glass,location:0.34),
     .init(color:glass.opacity(0.56),location:0.61),.init(color:Optics.desk,location:1)
    ]),center:top,startRadius:0,endRadius:peg.r*1.95*sx))
    c.stroke(circle(p,peg.r),with:.color(material.edge.opacity(0.65)),lineWidth:0.8)
    c.stroke(circle(p,peg.r*0.7),with:.color(.white.opacity(0.22)),lineWidth:0.6)
    c.fill(circle(Jp6(x:p.x-peg.r*0.31,y:p.y-peg.r*0.42),max(1.0,peg.r*0.15)),with:.color(.white.opacity(0.83)))
   }
   if let corridor=l.corridor,let first=corridor.first,let last=corridor.last {
    let dx=last.x-first.x,dy=last.y-first.y,length=max(1,hypot(dx,dy))
    for sign in [-1.0,1.0] {
     let ox=sign*9*dy/length,oy = -sign*9*dx/length
     line(pt(Jp6(x:first.x+ox,y:first.y+oy)),pt(Jp6(x:last.x+ox,y:last.y+oy)),material.edge.opacity(0.66))
    }
    for p in corridor {
     c.stroke(circle(p,8),with:.color(material.edge),style:StrokeStyle(lineWidth:1,dash:[2,2]))
    }
   }
   for (i,index) in (l.order ?? []).enumerated() where l.pegs.indices.contains(index) {
    let peg=l.pegs[index],p=Jp6(x:peg.x,y:peg.y)
    c.fill(circle(p,peg.r*0.62),with:.color(Optics.desk))
    c.draw(Text("\(i+1)").font(.system(size:9*sx,weight:.semibold,design:.monospaced)).foregroundStyle(material.edge),at:pt(p))
   }
   let ball:Jp6
   if let trace {
    let n=max(1,min(trace.points.count,Int(Double(trace.points.count)*fraction)))
    beam(trace,n,Optics.beam,live:true)
    if fraction<1,let hit=trace.impacts.last(where:{$0<n}) {
     let lifetime=max(5,trace.points.count/32)
     let age=Double(n-1-hit)/Double(lifetime)
     if age<1 {
      let spark=trace.points[hit]
      let inner=4+age*7
      for spoke in 0..<8 {
       let direction=Double(spoke) * Double.pi/4
       func endpoint(_ radius:Double)->CGPoint {
        pt(Jp6(x:spark.x+cos(direction)*radius,y:spark.y+sin(direction)*radius))
       }
       line(endpoint(inner),endpoint(inner+4),material.edge.opacity(0.82*(1-age)),width:1.2)
      }
     }
    }
    ball=trace.points[n-1]
   } else { ball=l.start }
   if let split,let current=trace ?? currentAim,current.points.indices.contains(split) {
    let p=current.points[split]
    c.stroke(circle(p,7),with:.color(Optics.ink),lineWidth:1.2)
    let center=pt(p)
    line(CGPoint(x:center.x+7*sx,y:center.y),CGPoint(x:center.x+11*sx,y:center.y),Optics.ink)
   }
   if fraction>=1,let trace,!trace.won {
    let miss=trace.points[trace.closestIndex]
    c.stroke(circle(miss,7),with:.color(Optics.brass),style:StrokeStyle(lineWidth:1.1,dash:[2,2]))
    line(pt(miss),goal,Optics.brass.opacity(0.32),width:0.75)
   }
   c.fill(circle(ball,11),with:.radialGradient(Gradient(colors:[Optics.beam.opacity(0.40),.clear]),center:pt(ball),startRadius:0,endRadius:11*sx))
   c.fill(circle(ball,4),with:.color(Optics.ink))
   if trace==nil { c.stroke(circle(l.start,9),with:.color(material.edge.opacity(0.65)),lineWidth:0.9) }
  }.background(LinearGradient(colors:[material.coating,Optics.desk,Optics.desk],startPoint:.topLeading,endPoint:.bottomTrailing))
   .clipShape(RoundedRectangle(cornerRadius:13))
   .overlay { RoundedRectangle(cornerRadius:13).strokeBorder(Optics.rule).allowsHitTesting(false) }
 }
}

private struct BeamSample:View {
 var color:Color
 var dashed:Bool
 var body:some View {
  Canvas { c,s in
   var line=Path()
   line.move(to:CGPoint(x:0,y:s.height/2));line.addLine(to:CGPoint(x:s.width,y:s.height/2))
   c.stroke(line,with:.color(color),style:StrokeStyle(lineWidth:2,lineCap:.round,dash:dashed ? [3,3]:[]))
  }.accessibilityHidden(true)
 }
}

private struct AngleDial:View {
 @Binding var angle:Double
 var color:Color
 var label:String
 var identifier:String="aim"
 @Environment(\.isEnabled) private var enabled
 @Environment(\.locale) private var locale

 var body:some View {
  GeometryReader { geo in
   let width=geo.size.width,height=geo.size.height
   let center=CGPoint(x:width/2,y:height*1.67)
   let radius=min(width*0.92,height*1.36)
   let sweepRatio=min(0.68,max(0,(width/2-9)/max(1,radius)))
   let visible=clamp(asin(sweepRatio)*180 / Double.pi,18...43)
   Canvas { c,s in
    func point(_ degrees:Double,_ r:Double)->CGPoint {
     let rad=degrees*Double.pi/180
     return CGPoint(x:center.x+sin(rad)*r,y:center.y-cos(rad)*r)
    }
    func line(_ a:CGPoint,_ b:CGPoint,_ shade:Color,_ width:Double) {
     var p=Path();p.move(to:a);p.addLine(to:b)
     c.stroke(p,with:.color(shade),lineWidth:width)
    }
    var rail=Path()
    rail.addArc(center:center,radius:radius,startAngle:.degrees(-90-visible),endAngle:.degrees(-90+visible),clockwise:false)
    c.stroke(rail,with:.color(Optics.rule),lineWidth:1)
    for tick in stride(from:-175,through:175,by:5) {
     let delta=Double(tick)-angle
     guard abs(delta)<=visible else { continue }
     let major=tick.isMultiple(of:15)
     line(point(delta,radius),point(delta,radius-(major ? 16:8)),major ? Optics.muted:Optics.rule,1)
     if major && abs(delta)<visible-5 {
      c.draw(Text(tick.formatted(.number.locale(locale))+"°").font(.system(size:10,weight:.medium,design:.monospaced)).foregroundStyle(Optics.muted),
       at:point(delta,radius-30))
     }
    }
    let pointer=point(0,radius)
    var marker=Path()
    marker.move(to:CGPoint(x:pointer.x-4,y:pointer.y-9));marker.addLine(to:CGPoint(x:pointer.x+4,y:pointer.y-9))
    marker.addLine(to:CGPoint(x:pointer.x,y:pointer.y+3));marker.closeSubpath()
    c.fill(marker,with:.color(color))
    line(pointer,point(0,radius-19),color,2)
   }.contentShape(Rectangle()).gesture(DragGesture(minimumDistance:0).onChanged { drag in
    guard enabled else{return}
    let degrees=atan2(drag.location.x-center.x,center.y-drag.location.y)*180/Double.pi
    let origin=atan2(drag.startLocation.x-center.x,center.y-drag.startLocation.y)*180/Double.pi
    if dragAnchor==nil { dragAnchor=angle+origin }
    if let dragAnchor { angle=clamp(((dragAnchor-degrees)*2).rounded()/2,-175...175) }
   }.onEnded {_ in dragAnchor=nil })
  }.environment(\.layoutDirection,.leftToRight)
   .accessibilityElement(children:.ignore).accessibilityLabel(label)
   .accessibilityValue(angle.formatted(.number.precision(.fractionLength(1)).locale(locale))+"°")
   .accessibilityAdjustableAction { direction in
    guard enabled else{return}
    if direction == .increment { angle=clamp(angle+0.5,-175...175) }
    if direction == .decrement { angle=clamp(angle-0.5,-175...175) }
   }.accessibilityIdentifier(identifier)
 }

 @State private var dragAnchor:Double?

 private func clamp(_ value:Double,_ range:ClosedRange<Double>)->Double {
  min(range.upperBound,max(range.lowerBound,value))
 }
}
private struct MorphIntroduction:View {
 var complete:(Double?)->Void
 @EnvironmentObject private var model:M8c
 @Environment(\.accessibilityReduceMotion) private var reduceMotion
 @Environment(\.layoutDirection) private var direction
 @State private var page=0
 @State private var progress=0.0
 @State private var angle=0.0

 init(complete:@escaping (Double?)->Void) {
  self.complete=complete
 }

 #if DEBUG && targetEnvironment(simulator)
 init(captureAngle:Double,complete:@escaping (Double?)->Void) {
  self.init(complete:complete)
  _page=State(initialValue:2)
  _progress=State(initialValue:2)
  _angle=State(initialValue:captureAngle)
 }
 #endif

 var body:some View {
  GeometryReader { geo in
   let wide=geo.size.width>geo.size.height && geo.size.width>650
   let artHeight=min(540,max(210,geo.size.height*0.49))
   VStack(spacing:0) {
    HStack {
     Text(verbatim:F5z.appName).font(.system(.headline,design:.monospaced)).foregroundStyle(Optics.ink)
     Spacer()
     Button(model.t("skip_intro")) { complete(nil) }
      .buttonStyle(.plain).padding(.horizontal,12).frame(minHeight:44)
      .foregroundStyle(Optics.ink).accessibilityIdentifier("intro-skip")
    }.padding(.horizontal,20)
    ScrollView {
     Group {
      if wide {
       HStack(spacing:25) {
        art.frame(maxWidth:580).frame(height:min(geo.size.height*0.72,480))
        briefing.frame(maxWidth:390)
       }.frame(maxWidth:1050)
      } else {
       VStack(spacing:11) {
        art.frame(maxWidth:600).frame(height:artHeight)
        briefing.frame(maxWidth:480)
       }
      }
     }.padding(.horizontal,20).padding(.vertical,8).frame(maxWidth:.infinity)
    }.scrollBounceBehavior(.basedOnSize)
   }
  }.background(Optics.desk).preferredColorScheme(.dark)
 }

 private var art:some View {
  IntroOptic(progress:progress)
   .background(Optics.plate,in:RoundedRectangle(cornerRadius:20))
   .clipShape(RoundedRectangle(cornerRadius:20))
   .overlay { RoundedRectangle(cornerRadius:20).strokeBorder(Optics.rule).allowsHitTesting(false) }
   .contentShape(Rectangle())
   .gesture(DragGesture(minimumDistance:12).onChanged { drag in
    guard !reduceMotion && abs(drag.translation.width)>abs(drag.translation.height) else{return}
    progress=bounded(Double(page)+Double(drag.translation.width)*swipeSign/240)
   }.onEnded { drag in
    guard abs(drag.translation.width)>abs(drag.translation.height) else { move(to:page);return }
    let travel=Double(drag.translation.width)*swipeSign
    let forecast=Double(drag.predictedEndTranslation.width)*swipeSign
    if abs(travel)>65 || abs(forecast)>145 { move(to:page+(travel>0 ? 1:-1)) }
    else { move(to:page) }
   })
   .accessibilityElement(children:.ignore).accessibilityLabel(model.t("intro_art")).accessibilityIdentifier("intro-optic")
 }

 private var briefing:some View {
  VStack(alignment:.leading,spacing:12) {
   HStack(spacing:7) {
    ForEach(0..<3) { index in
     Capsule().fill(index==page ? Optics.beam:Optics.rule)
      .frame(width:index==page ? 28:9,height:4)
    }
   }.accessibilityHidden(true)
   Text(model.t("intro_title_\(page)")).font(.system(.largeTitle,design:.serif).weight(.medium))
    .foregroundStyle(Optics.ink).accessibilityIdentifier("intro-title")
    .accessibilityAddTraits(.isHeader)
   Text(model.t("intro_copy_\(page)")).font(.body).foregroundStyle(Optics.muted)
    .fixedSize(horizontal:false,vertical:true)
   if page==2 {
    VStack(spacing:0) {
     AngleDial(angle:$angle,color:Optics.brass,label:model.t("angle"),identifier:"intro-aim")
      .frame(height:introductionDialHeight)
     Text(model.decimal(angle)+"°")
      .font(.system(.headline,design:.monospaced)).foregroundStyle(Optics.ink)
      .accessibilityIdentifier("intro-angle")
    }.frame(maxWidth:.infinity).padding(.bottom,5)
     .background(Optics.plate,in:RoundedRectangle(cornerRadius:10))
   }
   HStack(spacing:12) {
    if page>0 {
     Button {
      move(to:page-1)
     } label: {
      Image(systemName:"arrow.backward").font(.headline)
       .frame(minWidth:48,minHeight:48).foregroundStyle(Optics.ink)
       .background(Optics.plate,in:RoundedRectangle(cornerRadius:10))
     }.buttonStyle(.plain).accessibilityLabel(model.t("intro_back")).accessibilityIdentifier("intro-back")
    }
    Button {
     if page==2 { complete(angle) }
     else { move(to:page+1) }
    } label: {
     Label(model.t(page==2 ? "intro_start":"intro_next"),systemImage:"arrow.forward")
      .font(.headline).multilineTextAlignment(.center)
      .frame(maxWidth:.infinity,minHeight:48).padding(.horizontal,8)
      .foregroundStyle(Optics.desk).background(Optics.beam,in:RoundedRectangle(cornerRadius:10))
    }.buttonStyle(.plain).accessibilityIdentifier("intro-next")
   }.padding(.top,3)
  }.frame(maxWidth:.infinity,alignment:.leading)
 }

 private var introductionDialHeight:CGFloat {
  #if DEBUG && targetEnvironment(simulator)
  if ScreenshotLaunch.current == .introductionAngle { return 104 }
  #endif
  return 68
 }

 private var swipeSign:Double { direction == .rightToLeft ? 1:-1 }
 private func bounded(_ value:Double)->Double { min(2,max(0,value)) }
 private func move(to index:Int) {
  let target=Int(bounded(Double(index)))
  page=target
  withAnimation(reduceMotion ? nil:.easeInOut(duration:0.43)) { progress=Double(target) }
 }
}

private struct IntroOptic:View,Animatable {
 var progress:Double
 var animatableData:Double {
  get { progress }
  set { progress=newValue }
 }

 private let pigments:[SIMD3<Double>]=[
  .init(0.13,0.92,0.79), .init(0.78,0.42,0.98), .init(1.0,0.67,0.29)
 ]

 var body:some View {
  Canvas { c,s in
   let position=min(2,max(0,progress))
   let step=min(1,Int(position)), blend=position-Double(step)
   let pigment=pigments[step]*(1-blend)+pigments[step+1]*blend
   let light=Color(red:pigment.x,green:pigment.y,blue:pigment.z)
   let unit=min(s.width,s.height)
   let center=CGPoint(x:s.width/2,y:s.height*0.51)
   c.fill(Path(CGRect(origin:.zero,size:s)),with:.radialGradient(
    Gradient(colors:[light.opacity(0.28),Optics.plate,Optics.desk]),
    center:CGPoint(x:center.x+unit*(position-1)*0.20,y:center.y-unit*0.12),startRadius:0,endRadius:unit*0.7))

   func mix(_ a:CGPoint,_ b:CGPoint,_ amount:Double)->CGPoint {
    CGPoint(x:a.x+(b.x-a.x)*amount,y:a.y+(b.y-a.y)*amount)
   }
   func axis(_ form:Int,_ t:Double)->CGPoint {
    switch form {
    case 0: return CGPoint(x:center.x+unit*(0.15-0.31*t),y:center.y+unit*(0.23-0.48*t))
    case 1: return CGPoint(x:center.x+unit*(-0.41+0.82*t),y:center.y+unit*(0.23-0.46*t)+sin(.pi*t)*unit*0.08)
    default:
     let a=(-74+148*t)*Double.pi/180
     return CGPoint(x:center.x+sin(a)*unit*0.39,y:center.y+unit*0.20-cos(a)*unit*0.39)
    }
   }
   func halfWidth(_ form:Int,_ t:Double)->Double {
    let taper=pow(max(0,sin(.pi*t)),0.34)
    if form==0 { return unit*0.103*(0.22+0.78*taper) }
    if form==1 { return unit*(0.006+0.023*taper) }
    return unit*(0.006+0.010*taper)
   }
   func point(_ t:Double)->CGPoint { mix(axis(step,t),axis(step+1,t),blend) }
   func stroke(_ points:[CGPoint],_ shade:Color,_ width:Double,dash:[CGFloat]=[]) {
    guard let first=points.first else{return}
    var line=Path();line.move(to:first);line.addLines(points)
    c.stroke(line,with:.color(shade),style:StrokeStyle(lineWidth:width,lineCap:.round,dash:dash))
   }
   func ring(_ center:CGPoint,_ radius:Double,_ color:Color) {
    let circle=Path(ellipseIn:CGRect(x:center.x-radius,y:center.y-radius,width:radius*2,height:radius*2))
    c.stroke(circle,with:.color(color),lineWidth:1)
   }
   for x in stride(from:16.0,to:s.width,by:16) {
    for y in stride(from:16.0,to:s.height,by:16) {
     c.fill(Path(ellipseIn:CGRect(x:x,y:y,width:1,height:1)),with:.color(light.opacity(0.21)))
    }
   }
   let engravedCenter=CGPoint(x:center.x-unit*(0.20-position*0.09),y:center.y+unit*(0.10-position*0.075))
   for ringScale in [0.31,0.39,0.46] { ring(engravedCenter,unit*ringScale,light.opacity(0.15)) }
   stroke([CGPoint(x:center.x-unit*0.44,y:center.y),CGPoint(x:center.x+unit*0.44,y:center.y)],light.opacity(0.23),1,dash:[3,7])
   stroke([CGPoint(x:center.x,y:center.y-unit*0.40),CGPoint(x:center.x,y:center.y+unit*0.40)],light.opacity(0.23),1,dash:[3,7])

   var upper:[CGPoint]=[],lower:[CGPoint]=[],core:[CGPoint]=[]
   for index in 0...64 {
    let t=Double(index)/64,p=point(t)
    let before=point(max(0,t-0.004)),after=point(min(1,t+0.004))
    let dx=after.x-before.x,dy=after.y-before.y,len=max(0.001,hypot(dx,dy))
    let width=halfWidth(step,t)*(1-blend)+halfWidth(step+1,t)*blend
    upper.append(CGPoint(x:p.x-dy/len*width,y:p.y+dx/len*width))
    lower.append(CGPoint(x:p.x+dy/len*width,y:p.y-dx/len*width))
    core.append(p)
   }
   var outline=Path()
   outline.addLines(upper+lower.reversed())
   outline.closeSubpath()
   c.stroke(outline,with:.color(light.opacity(0.18)),lineWidth:unit*0.035)
   c.fill(outline,with:.linearGradient(Gradient(stops:[
    .init(color:Optics.ink,location:0),.init(color:light,location:0.29),
    .init(color:light.opacity(0.65),location:0.55),.init(color:light.opacity(0.27),location:0.77),
    .init(color:Optics.ink,location:1)
   ]),startPoint:CGPoint(x:center.x-unit*0.32,y:center.y-unit*0.25),
      endPoint:CGPoint(x:center.x+unit*0.32,y:center.y+unit*0.25)))
   stroke(core,Optics.ink.opacity(0.43+0.21*min(1,position)),1.6)
   c.stroke(outline,with:.color(light.opacity(0.9)),lineWidth:1.55)
   let facets=max(0,1-position)
   if facets>0 {
    for index in [6,21,42,58] {
     stroke([upper[index],core[index+2],lower[index]],Optics.ink.opacity(0.51*facets),1)
    }
   }
   let calibration=max(0,position-1)
   for index in 0...12 {
    let p=axis(2,Double(index)/12)
    let bx=center.x,by=center.y+unit*0.20
    let dist=hypot(p.x-bx,p.y-by)
    let length=unit*(index.isMultiple(of:3) ? 0.077:0.039)*calibration
    let end=CGPoint(x:p.x-(p.x-bx)/dist*length,y:p.y-(p.y-by)/dist*length)
    stroke([p,end],Optics.ink.opacity(calibration*0.93),1.25)
    if index.isMultiple(of:3) && calibration>0.15 {
     let label=CGPoint(x:p.x-(p.x-bx)/dist*unit*0.108,y:p.y-(p.y-by)/dist*unit*0.108)
     c.draw(Text("\((index-6)*15)°").font(.system(size:unit*0.036,design:.monospaced))
      .foregroundStyle(Optics.ink.opacity(calibration)),at:label)
    }
   }
   for scale in [0.020,0.032] {
    ring(point(0),scale*unit,light.opacity(0.55))
    ring(point(1),scale*unit,light.opacity(0.55))
   }
  }
 }
}
