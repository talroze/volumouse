//
//  VolmouseApp.swift
//  Volmouse
//
//  Created on 2024
//  Copyright © 2024. All rights reserved.
//

import SwiftUI

@main
struct VolmouseApp: App {
    @NSApplicationDelegateAdaptor(AppCoordinator.self) var appCoordinator
    
    var body: some Scene {
        Settings {
            EmptyView()
        }
    }
}
