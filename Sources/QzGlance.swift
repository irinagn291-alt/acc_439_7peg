import WidgetKit
import SwiftUI

struct S8x:TimelineEntry {let date:Date;var save:B3k}
struct D9h:TimelineProvider {
 func placeholder(in context:Context)->S8x {S8x(date:Date(),save:B3k())}
 func getSnapshot(in context:Context,completion:@escaping(S8x)->Void){completion(S8x(date:Date(),save:F5z.read()))}
 func getTimeline(in context:Context,completion:@escaping(Timeline<S8x>)->Void){
  let now=Date(),save=F5z.read(),mid=F5z.c0.startOfDay(for:now)
  var rows=[S8x(date:now,save:save)]
  for i in 1...7 {if let d=F5z.c0.date(byAdding:.day,value:i,to:mid){rows.append(S8x(date:d,save:save))}}
  completion(Timeline(entries:rows,policy:.atEnd))
 }
}
struct P6m:View {
 private static let levels=F5z.load()
 let e:S8x;let family:WidgetFamily
 var lang:String {F5z.locale(e.save)}
 func whole(_ value:Int)->String { value.formatted(.number.locale(Locale(identifier:lang))) }
 func t(_ k:String)->String{F5z.text(k,lang)}
 var complete:Bool{e.save.days[F5z.day(e.date)] != nil}
 var accent:Color{Color(red:139/255,green:92/255,blue:246/255)}
 var pink:Color{Color(red:244/255,green:114/255,blue:182/255)}
 var body:some View {
  Group{
   switch family {
   case .accessoryInline:Label(t(complete ? "daily_done":"daily_ready"),systemImage:complete ? "checkmark.circle":"circle.dotted")
   case .accessoryCircular:VStack(spacing:2){Image(systemName:complete ? "checkmark.circle.fill":"scope");Text("\(whole(F5z.daily(e.date)))").font(.headline)}
   case .accessoryRectangular:VStack(alignment:.leading){Text(verbatim:F5z.appName).font(.headline).accessibilityIdentifier("brand-widget");Label(t(complete ? "daily_done":"daily_ready"),systemImage:complete ? "checkmark.circle":"scope").font(.caption)}
   case .systemSmall:VStack(alignment:.leading,spacing:8){Label(t("daily"),systemImage:"sun.max.fill").font(.caption.bold()).foregroundStyle(pink);Spacer(minLength:0);HStack{Text("\(whole(F5z.daily(e.date)))").font(.system(size:46,weight:.bold,design:.rounded));Spacer();Image(systemName:"scope").font(.system(size:34)).foregroundStyle(accent)};Text(t(complete ? "completed":"ready")).font(.caption);Spacer(minLength:0)}
   case .systemMedium:VStack(alignment:.leading,spacing:10){header;HStack{ForEach(F5z.worldKeys.indices,id:\.self){w in mini(w)}};Text(t("widget_tap")).font(.caption2).foregroundStyle(.secondary)}
   default:VStack(alignment:.leading,spacing:7){header;ForEach(F5z.worldKeys.indices,id:\.self){w in
    let sum=worldStars(w)
    HStack(spacing:10){Image(systemName:"circle.hexagongrid.fill").foregroundStyle(accent);Text(t(F5z.worldKeys[w])).font(.caption);Spacer();Text("\(whole(sum))/\(whole(48)) ★").font(.caption.monospacedDigit()).foregroundStyle(pink)}
    ProgressView(value:Double(sum),total:48).tint(accent)
   };HStack{Text(t("themes")).font(.caption.bold());Spacer();ForEach(0..<4,id:\.self){i in Image(systemName:e.save.earned>=F5z.themeThresholds[i] ? "circle.fill":"circle.dotted").foregroundStyle([accent,Color.cyan,pink,.orange][i])}}}
   }
  }.environment(\.layoutDirection,lang == "ar-SA" ? .rightToLeft : .leftToRight).foregroundStyle(.white).widgetURL(URL(string:"pegprism://\(family == .systemSmall || family == .accessoryInline || family == .accessoryCircular || family == .accessoryRectangular ? "daily":"worlds")"))
 }
 var header:some View {HStack{Text(t("world_progress")).font(.headline);Spacer();Label("\(whole(e.save.earned))",systemImage:"star.fill").font(.subheadline.bold()).foregroundStyle(pink)}}
 func worldStars(_ w:Int)->Int {Self.levels.lazy.filter{$0.world==w}.reduce(0){$0+(e.save.best[String($1.id)] ?? 0)}}
 func mini(_ w:Int)->some View{VStack(spacing:4){ZStack{Circle().stroke(accent.opacity(0.2),lineWidth:5);Circle().trim(from:0,to:Double(worldStars(w))/48).stroke(accent,style:StrokeStyle(lineWidth:5,lineCap:.round)).rotationEffect(.degrees(-90));Text("\(whole(w+1))").font(.caption.bold())}.frame(width:34,height:34);Text(t(F5z.worldKeys[w])).font(.system(size:9)).lineLimit(1);Text("\(whole(worldStars(w)))/\(whole(48))").font(.caption2).foregroundStyle(.secondary)}.frame(maxWidth:.infinity)}
}
#if QZ_WIDGET
@main struct G0t:Widget {
 let kind="LilacArc.Progress.3cf7b9"
 var body:some WidgetConfiguration {
  StaticConfiguration(kind:kind,provider:D9h()){e in W4f(e:e)}
   .configurationDisplayName(F5z.appName)
   .description(Text(F5z.text("widget_description")))
   .supportedFamilies([.systemSmall,.systemMedium,.systemLarge,.accessoryCircular,.accessoryRectangular,.accessoryInline])
 }
}
struct W4f:View {
 @Environment(\.widgetFamily) var family
 let e:S8x
 var body:some View{P6m(e:e,family:family).containerBackground(for:.widget){Color(red:23/255,green:18/255,blue:35/255)}}
}
#else
struct Z3y:View {
 @EnvironmentObject var v:M8c
 var body:some View {ScrollView{VStack(alignment:.leading,spacing:22){Text(v.t("widget_explain")).foregroundStyle(.secondary)
  P6m(e:S8x(date:Date(),save:v.s),family:.systemSmall).padding(18).frame(width:170,height:170).background(.white.opacity(0.04),in:RoundedRectangle(cornerRadius:24))
  P6m(e:S8x(date:Date(),save:v.s),family:.systemMedium).padding(18).frame(maxWidth:380).frame(height:170).background(.white.opacity(0.04),in:RoundedRectangle(cornerRadius:24))
  P6m(e:S8x(date:Date(),save:v.s),family:.systemLarge).padding(18).frame(maxWidth:380).frame(height:375).background(.white.opacity(0.04),in:RoundedRectangle(cornerRadius:24))
  Text(v.t("lockscreen")).font(.headline);P6m(e:S8x(date:Date(),save:v.s),family:.accessoryRectangular).padding().background(.white.opacity(0.05),in:RoundedRectangle(cornerRadius:18))
 }.padding(22).frame(maxWidth:800).frame(maxWidth:.infinity)}.background(Color(red:23/255,green:18/255,blue:35/255))}
}
#endif
