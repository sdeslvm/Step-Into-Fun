import Foundation
import SwiftUI

struct StepIntoFunEntryScreen: View {
    @StateObject private var loader: StepIntoFunWebLoader

    init(loader: StepIntoFunWebLoader) {
        _loader = StateObject(wrappedValue: loader)
    }

    var body: some View {
        ZStack {
            StepIntoFunWebViewBox(loader: loader)
                .opacity(loader.state == .finished ? 1 : 0.5)
            switch loader.state {
            case .progressing(let percent):
                StepIntoFunProgressIndicator(value: percent)
            case .failure(let err):
                StepIntoFunErrorIndicator(err: err)  // err теперь String
            case .noConnection:
                StepIntoFunOfflineIndicator()
            default:
                EmptyView()
            }
        }
    }
}

private struct StepIntoFunProgressIndicator: View {
    let value: Double
    var body: some View {
        GeometryReader { geo in
            StepIntoFunLoadingOverlay(progress: value)
                .frame(width: geo.size.width, height: geo.size.height)
                .background(Color.black)
        }
    }
}

private struct StepIntoFunErrorIndicator: View {
    let err: String  // было Error, стало String
    var body: some View {
        Text("Ошибка: \(err)").foregroundColor(.red)
    }
}

private struct StepIntoFunOfflineIndicator: View {
    var body: some View {
        Text("Нет соединения").foregroundColor(.gray)
    }
}

