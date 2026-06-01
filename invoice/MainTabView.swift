import SwiftUI

struct MainTabView: View {
    @State private var selection: Int = 0

    var body: some View {
        TabView(selection: $selection) {
            InvoicesListView()
                .tabItem {
                    Label("Invoices", systemImage: "doc.text")
                }
                .tag(0)

            ClientsListView()
                .tabItem {
                    Label("Clients", systemImage: "person.2")
                }
                .tag(1)

            CurrencyListView()
                .tabItem {
                    Label("Currency", systemImage: "dollarsign.circle")
                }
                .tag(2)

            BusinessView()
                .tabItem {
                    Label("Business", systemImage: "person.crop.square")
                }
                .tag(3)
        }
        .tint(Theme.green)
    }
}

#Preview {
    MainTabView().environmentObject(AppStore())
}
