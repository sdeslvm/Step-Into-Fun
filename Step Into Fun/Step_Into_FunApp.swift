//


import SwiftUI

@main
struct Step_Into_FunApp: App {
    @UIApplicationDelegateAdaptor(StepIntoFunAppDelegate.self) private var appDelegate
    var body: some Scene {
        WindowGroup {
            StepIntoFunGameInitialView()
        }
    }
}
