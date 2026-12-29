import SwiftUI
let pt=Theme(name:"Bukora",symbol:"takeoutbag.and.cup.and.straw.fill",eyebrow:"Pantry dispatch",slogan:"Give your shelf a plan.",intro:"Track what is left in each batch, find the ingredients that need using first, and reserve enough for your next meal.",ink:Color(hex:0x0D1B3E),paper:Color(hex:0xFFF9EB),pop:Color(hex:0xD4AF37),wash:Color(hex:0xF0E2BA),signal:Color(hex:0x9B111E))
let recordFields=[FieldSpec("Amount on hand · grams",0,100000,480),FieldSpec("Per portion · grams",1,5000,80),FieldSpec("Use within days of entry",0,1000,7,true)]
struct PantryCalc { let r:Record;init(_ r:Record){self.r=r};var grams:Double{r.numbers[0]};var per:Double{r.numbers[1]};var portions:Int{Int(floor((grams/per).nextUp))};func required(_ people:Int)->Double{let d=Double(people)*per-grams;return d <= max(grams,1).ulp*4 ? 0:max(0,d)}
 var deadline:Date{Calendar.current.date(byAdding:.day,value:Int(r.numbers[2]),to:Calendar.current.startOfDay(for:r.anchor)) ?? r.anchor}
 var days:Int{Calendar.current.dateComponents([.day],from:Calendar.current.startOfDay(for:Date()),to:deadline).day ?? 0}
 var tick:String{days<0 ? "\(abs(days))d past plan":days==0 ? "Today":"\(days)d left"}
 var overbooked:Int{max(0,booked-portions)}
 var booked:Int {r.tags.reduce(0){$0+(Int($1.components(separatedBy:"|").first ?? "") ?? 0)}}
}
@main struct BukoraApp:App{@UIApplicationDelegateAdaptor(AppDelegate.self) var appDelegate;var body:some Scene{WindowGroup{StudioAppRoot(theme:pt){PantryHome()}}}}
struct PantryHome:View{
 @EnvironmentObject var s:Studio;@State var adding=false;@State var order=0
 var rows:[Record]{order==0 ? s.ledger.entries.sorted{PantryCalc($0).deadline<PantryCalc($1).deadline}:s.ledger.entries.sorted{$0.name.localizedCaseInsensitiveCompare($1.name) == .orderedAscending}}
 var body:some View{NavigationStack{ScrollView{VStack(alignment:.leading,spacing:18){
 HStack{Label("BUKORA / PROVISIONS",systemImage:"leaf.fill").font(.caption.monospaced().bold()).foregroundStyle(pt.signal);Spacer();NavigationLink{Preferences(t:pt,noun:"ingredient",action:"Five meals cooked")}label:{Image(systemName:"gearshape").padding(8)}.accessibilityIdentifier("settings").accessibilityLabel("Settings")}
 Text("Pantry shelf").font(.system(.largeTitle,design:.rounded,weight:.black))
 HStack{VStack(alignment:.leading,spacing:8){Text("SHELF WEIGHT").font(.caption.monospaced());Text(f(s.ledger.entries.reduce(0){$0+$1.numbers[0]})+" g").font(.largeTitle.bold().monospacedDigit());Text("\(s.ledger.entries.count) ingredient " + (s.ledger.entries.count == 1 ? "batch":"batches"))};Spacer();Image(systemName:"cabinet.fill").font(.system(size:54)).foregroundStyle(pt.pop)}.frame(maxWidth:.infinity).padding(20).foregroundStyle(pt.paper).background(pt.ink,in:RoundedRectangle(cornerRadius:23))
 HStack{Text("Shelf labels").font(.title2.bold());Spacer();Button{adding=true}label:{Label("Add batch",systemImage:"plus")}.buttonStyle(.borderedProminent).tint(pt.ink).foregroundStyle(pt.paper).accessibilityIdentifier("new")}
 Picker("Order",selection:$order){Text("Use first").tag(0);Text("A–Z").tag(1)}.pickerStyle(.segmented)
 if rows.isEmpty{Text("Start with one ingredient. Weigh what is left and give it a use-by planning window.").padding(.vertical,10)}
 ForEach(rows){r in let p=PantryCalc(r);NavigationLink{IngredientDetail(id:r.id)}label:{HStack{VStack(alignment:.leading){Text(r.name).font(.headline);Text(f(p.grams)+" g • "+String(p.portions)+" full portions").font(.caption)};Spacer();Text(p.tick).font(.caption.bold()).padding(8).foregroundStyle(p.days<=0 ? pt.paper:pt.ink).background(p.days<=0 ? pt.signal:pt.pop,in:Capsule())}.padding(14).foregroundStyle(pt.ink).background(pt.wash,in:RoundedRectangle(cornerRadius:12))}.accessibilityIdentifier("entry-\(r.name)")}
 }.padding(20)}.background(pt.paper).foregroundStyle(pt.ink).sheet(isPresented:$adding){EntryEditor("Add a batch","The planning window is personal; it is not a food safety or spoilage prediction.",t:pt,specs:recordFields)}}}
}
struct IngredientDetail:View{@EnvironmentObject var s:Studio;let id:UUID;@State var edit=false
 var body:some View{ScrollView{if let r=s.entry(id){let p=PantryCalc(r);VStack(alignment:.leading,spacing:18){Text("INGREDIENT LABEL").font(.caption.monospaced().bold());Text(r.name).font(.largeTitle.bold());HStack{Metric(title:"On hand",value:f(p.grams)+" g");Metric(title:"Per portion",value:f(p.per)+" g")}.padding().background(pt.pop,in:RoundedRectangle(cornerRadius:12))
 NavigationLink{FreshnessLane(selected:r.id)}label:{ActionTile(title:"Use-first lane",detail:"Order all batches by planned use date",symbol:"calendar",t:pt)}.accessibilityIdentifier("tool1")
 NavigationLink{PortionBench(id:id)}label:{ActionTile(title:"Portion bench",detail:"Scale portions and find any shortfall",symbol:"scalemass",t:pt)}.accessibilityIdentifier("tool2")
 NavigationLink{MealBoard(id:id)}label:{ActionTile(title:"Meal board",detail:"Reserve portions and cook from the shelf",symbol:"fork.knife",t:pt)}.accessibilityIdentifier("tool3")
 Text(r.note.isEmpty ? "No batch notes yet.":r.note).font(.callout);RemoveEntry(record:r)}.padding(20).toolbar{Button("Edit"){edit=true}.accessibilityIdentifier("edit")}.sheet(isPresented:$edit){EntryEditor("Edit ingredient","Update the stock or portion size. The use window starts on the original entry date.",t:pt,specs:recordFields,prior:r)}}}.background(pt.paper).foregroundStyle(pt.ink)}}
struct FreshnessLane:View{@EnvironmentObject var s:Studio;let selected:UUID
 var body:some View{ScrollView{VStack(alignment:.leading,spacing:17){SheetTitle(eyebrow:"Rotate stock",title:"Use-first lane");Text("These are the use dates you set, not food safety advice.")
 ForEach(s.ledger.entries.sorted{PantryCalc($0).deadline<PantryCalc($1).deadline}){r in let p=PantryCalc(r);HStack(alignment:.top){VStack{Image(systemName:r.id==selected ? "circle.inset.filled":"circle").foregroundStyle(pt.signal);Rectangle().fill(pt.signal).frame(width:2,height:34)};VStack(alignment:.leading,spacing:4){Text(p.deadline.formatted(date:.abbreviated,time:.omitted)).font(.caption.monospaced());Text(r.name).font(.title3.bold());Text(p.tick+" · "+f(p.grams)+" g").foregroundStyle(p.days<=0 ? pt.signal:pt.ink)}}.padding().frame(maxWidth:.infinity,alignment:.leading).background(pt.wash,in:RoundedRectangle(cornerRadius:15))}
 }.padding(20)}.background(pt.paper).foregroundStyle(pt.ink)}}
struct PortionBench:View{@EnvironmentObject var s:Studio;let id:UUID;@State var people=4
 var body:some View{ScrollView{if let r=s.entry(id){let p=PantryCalc(r);VStack(alignment:.leading,spacing:19){SheetTitle(eyebrow:r.name,title:"Portion bench");Stepper("Plan for \(people) portions",value:$people,in:1...100)
 VStack(alignment:.leading,spacing:4){Text("WEIGH OUT").font(.caption.monospaced());Text(f(Double(people)*p.per)+" g").font(.system(size:46,weight:.black,design:.rounded))}.frame(maxWidth:.infinity,alignment:.leading).padding().background(pt.pop,in:RoundedRectangle(cornerRadius:15))
 Text(p.required(people)==0 ? "You have enough. After cooking: "+f(p.grams-Double(people)*p.per)+" g.":"Short by "+f(p.required(people))+" g.")
 Text("Your shelf currently holds \(p.portions) complete portions. Reservations are shown separately on the meal board.").font(.callout)}.padding(20)}}.background(pt.paper).foregroundStyle(pt.ink)}}
struct MealBoard:View{@EnvironmentObject var s:Studio;let id:UUID;@State var meal="";@State var portions=2;@FocusState var keyboard:Bool
 var body:some View{ScrollView{if let r=s.entry(id){let p=PantryCalc(r);VStack(alignment:.leading,spacing:15){SheetTitle(eyebrow:"Kitchen plan",title:"Meal board");Text("\(p.booked) portions reserved • \(max(0,p.portions-p.booked)) available").bold();if p.overbooked>0{Text("Reserved portions exceed current stock by \(p.overbooked). Cancel a plan or update the stock before cooking.").font(.callout.bold()).foregroundStyle(pt.signal)};TextField("Meal name",text:$meal).textFieldStyle(.roundedBorder).focused($keyboard).accessibilityIdentifier("mealName");Stepper("\(portions) portions",value:$portions,in:1...100)
 Button("Reserve portions"){let name=meal.trimmingCharacters(in:.whitespacesAndNewlines);var next=r;next.tags.append("\(portions)|"+name);if s.save(next){meal="";keyboard=false}}.buttonStyle(.borderedProminent).tint(pt.ink).foregroundStyle(pt.paper).accessibilityIdentifier("reserve").disabled(meal.trimmingCharacters(in:.whitespacesAndNewlines).isEmpty || portions+p.booked>p.portions)
 if r.tags.isEmpty{Label("No meals reserved. Plan a meal above, then mark it cooked when the stock has actually been used.",systemImage:"takeoutbag.and.cup.and.straw").font(.callout).padding().background(pt.wash,in:RoundedRectangle(cornerRadius:12))}
 ForEach(Array(r.tags.enumerated()),id:\.offset){i,tag in let parts=tag.split(separator:"|",maxSplits:1);let amount=Int(parts.first ?? "0") ?? 0
 VStack(alignment:.leading,spacing:8){Text(String(parts.last ?? "Meal")).font(.headline);Text("\(amount) portions · "+f(Double(amount)*p.per)+" g");HStack{Button("Cooked"){var next=r;next.tags.remove(at:i);next.numbers[0]=max(0,next.numbers[0]-Double(amount)*p.per);next.count+=1;_ = s.change{l in if let j=l.entries.firstIndex(where:{$0.id==id}){l.entries[j]=next;l.marked+=1}}}.disabled(p.required(amount)>0);Button("Cancel plan"){var next=r;next.tags.remove(at:i);_=s.save(next)}}}.padding().background(pt.wash,in:RoundedRectangle(cornerRadius:12))}
 }.padding(20)}}.background(pt.paper).foregroundStyle(pt.ink)}}
#Preview{PantryHome().environmentObject(Studio())}

