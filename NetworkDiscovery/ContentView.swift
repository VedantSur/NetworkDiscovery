//
//  ContentView.swift
//  NetworkDiscovery
//
//  Created by Vedant Surjan on 14/10/2026.
//

import SwiftUI
import Network

struct ContentView: View {
    @State private var status = "Ready"
    @State private var browser: NWBrowser?
    @State private var serviceNames: [String] = []

    var body: some View {
        VStack {
            Image(systemName: "globe")
                .imageScale(.large)
                .foregroundStyle(.tint)

            Text("Network Discovery")
                .font(.title)
                .fontWeight(.bold)

            Text(status)
                .foregroundStyle(.secondary)

            Button("Start Discovery") {
                startDiscovery()
            }
            .buttonStyle(.borderedProminent)
            
            if serviceNames.isEmpty {
                Text("No test services discovered")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            } else {
                ForEach(serviceNames, id: \.self) { name in
                    Text(name)
                }
            }
        }
        .padding()
    }

    private func startDiscovery() {
        browser?.cancel()

        let parameters = NWParameters.tcp
        parameters.includePeerToPeer = false

        let newBrowser = NWBrowser(
            for: .bonjour(
                type: "_hotspotdemo._tcp",
                domain: "local."
            ),
            using: parameters
        )
        
        newBrowser.stateUpdateHandler = { state in
            Task { @MainActor in
                switch state {
                case .ready:
                    status = "Browsing for test services..."
                    
                case .waiting(let error):
                    status = "Waiting: \(error)"
                    
                case .failed(let error):
                    status = "Discovery failed: \(error)"
                    
                default:
                    break
                }
            }
        }
        
        newBrowser.browseResultsChangedHandler = { results, _ in
            Task { @MainActor in
                let names = results.compactMap { result -> String? in
                    if case let .service(name, _, _, _) = result.endpoint {
                        return name
                    }
                    return nil
                }

                serviceNames = Array(Set(names)).sorted()
            }
        }

        serviceNames = []

        browser = newBrowser
        status = "Starting discovery…"
        newBrowser.start(queue: .main)
    }
}

#Preview {
    ContentView()
}
