#if DEBUG
import SwiftUI
func demoRecord()->Record {Record(name:"Green lentils",note:"Reserve a batch for soup.",numbers:recordFields.map{$0.initial})}
@MainActor private func previewStore()->Studio { let s=Studio(file:URL.temporaryDirectory.appending(path:UUID().uuidString+".json"));_=s.save(demoRecord());return s }
#Preview("Record workspace") { let s=previewStore();return NavigationStack{IngredientDetail(id:s.ledger.entries[0].id)}.environmentObject(s) }
#Preview("Settings") { NavigationStack{Preferences(t:pt,noun:"ingredient",action:"Five meals cooked")}.environmentObject(previewStore()) }
#Preview("Achievements") { Milestones(t:pt,noun:"ingredient",action:"Five meals cooked").environmentObject(previewStore()) }
#Preview("Input form") { EntryEditor("New record","",t:pt,specs:recordFields).environmentObject(previewStore()) }
#endif
