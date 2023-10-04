//
//  InfoTab.swift
//
//  Shortkit
//  Created by Lucas Radouch
//  lucasradouch.com
//

import SwiftUI

struct InfoTab: View {
    @Environment(\.colorScheme) var colorScheme
    
    var body: some View {
        VStack {
            // SVG rendering with proper scaling and color adaptation
            Image("ShortkitLogo")
                .resizable()
                .interpolation(.high)
                .renderingMode(.template)
                .aspectRatio(contentMode: .fit)
                .frame(width: 100, height: 100)
                .foregroundStyle(colorScheme == .dark ? Color.white : Color.black)
                .padding(.top, 30)
                .accessibilityLabel("Shortkit Logo")

            // App Name and Version
            Text("Shortkit")
                .font(.title)
                .padding(.top, 30)
                .padding(.bottom, 20)
            Text("Version 2.0")
            Text("Built by Lucas Radouch")
                .padding(.bottom, 20)

            // App Description
            Text("Shortkit is a lightweight menu bar tool for macOS that runs custom commands.")
                .multilineTextAlignment(.center)
                .padding(.horizontal, 150)
                .padding(.bottom, 20)
            Text("Designed to boost productivity and perfect for developers, content creators, and multitaskers looking for a personalized approach to daily tasks.")
                .multilineTextAlignment(.center)
                .padding(.horizontal, 150)
                .padding(.bottom, 20)

            // Copyright with dynamic year
            Text("© \(String(Calendar.current.component(.year, from: Date())))")

            Spacer()

            // Help Button
            Button(action: {
                if let url = URL(string: "https://lucasradouch.com/shortkit") {
                    NSWorkspace.shared.open(url)
                }
            }) {
                Image(systemName: "questionmark.circle")
                    .foregroundColor(.blue)
                    .font(.system(size: 20))
            }
            .padding(.bottom, 20)
            .buttonStyle(PlainButtonStyle())
        }
        .padding()
    }
}

struct InfoTab_Previews: PreviewProvider {
    static var previews: some View {
        InfoTab()
    }
}
