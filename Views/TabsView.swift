//
//  TabsView.swift
//
//  Shortkit
//  Created by Lucas Radouch
//  lucasradouch.com
//

import SwiftUI

struct TabsView: View {
    var body: some View {
        TabView {
            CommandsTab()
                .tabItem {
                    Text("Commands")
                    Image(systemName: "keyboard")
                }

            LogTab()
                .tabItem {
                    Text("Log")
                    Image(systemName: "doc.plaintext")
                }

            SettingsTab()
                .tabItem {
                    Text("Settings")
                    Image(systemName: "gearshape")
                }

            InfoTab()
                .tabItem {
                    Text("Info")
                    Image(systemName: "info.circle")
                }
        }
        .padding(15)
    }
}

struct TabsView_Previews: PreviewProvider {
    static var previews: some View {
        TabsView().environmentObject(CommandStore())
    }
}
