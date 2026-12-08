import SwiftUI

@main
struct MyApp: App {
    @State private var contactStore = ContactStore()

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environment(contactStore)
        }
    }
}
