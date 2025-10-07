import SwiftUI

// MARK: - Протоколы для улучшения расширяемости

protocol ProgressDisplayable {
    var progressPercentage: Int { get }
}

protocol BackgroundProviding {
    associatedtype BackgroundContent: View
    func makeBackground() -> BackgroundContent
}

// MARK: - Расширенная структура загрузки

struct StepIntoFunLoadingOverlay: View, ProgressDisplayable {
    let progress: Double
    @State private var pulse = false
    @State private var rotation: Double = 0
    var progressPercentage: Int { Int(progress * 100) }

    var body: some View {
        GeometryReader { geo in
            ZStack {
                // Elegant animated gradient background
                AngularGradient(
                    gradient: Gradient(colors: [
                        Color(hex: "#0F1020"),
                        Color(hex: "#1A1B3A"),
                        Color(hex: "#23294E"),
                        Color(hex: "#1A1B3A"),
                        Color(hex: "#0F1020"),
                    ]),
                    center: .center
                )
                .ignoresSafeArea()
                .rotationEffect(.degrees(rotation))
                .overlay(
                    ZStack {
                        Circle()
                            .fill(
                                RadialGradient(
                                    gradient: Gradient(colors: [Color(hex: "#00D4FF").opacity(0.18), .clear]),
                                    center: .center,
                                    startRadius: 0, endRadius: min(geo.size.width, geo.size.height) * 0.4
                                )
                            )
                            .blur(radius: 40)
                        Circle()
                            .fill(
                                RadialGradient(
                                    gradient: Gradient(colors: [Color(hex: "#7B68EE").opacity(0.18), .clear]),
                                    center: .topLeading,
                                    startRadius: 0, endRadius: min(geo.size.width, geo.size.height) * 0.6
                                )
                            )
                            .offset(x: -geo.size.width * 0.25, y: -geo.size.height * 0.2)
                            .blur(radius: 50)
                        Circle()
                            .fill(
                                RadialGradient(
                                    gradient: Gradient(colors: [Color(hex: "#FF006E").opacity(0.14), .clear]),
                                    center: .bottomTrailing,
                                    startRadius: 0, endRadius: min(geo.size.width, geo.size.height) * 0.6
                                )
                            )
                            .offset(x: geo.size.width * 0.28, y: geo.size.height * 0.22)
                            .blur(radius: 60)
                    }
                )

                VStack(spacing: 24) {
                    Spacer()
                    // Title and subtitle
                    VStack(spacing: 8) {
                        Text("Step Into Fun")
                            .font(.system(size: 32, weight: .semibold))
                            .foregroundColor(.white)
                            .shadow(color: .black.opacity(0.35), radius: 10, y: 6)
                        Text("Preparing your experience…")
                            .font(.system(size: 17, weight: .regular))
                            .foregroundColor(.white.opacity(0.85))
                    }

                    // Progress and percentage
                    VStack(spacing: 14) {
                        StepIntoFunProgressBar(value: progress)
                            .frame(width: geo.size.width * 0.58, height: 10)
                        Text("Loading \(progressPercentage)%")
                            .font(.system(size: 15, weight: .medium))
                            .foregroundColor(.white.opacity(0.9))
                    }
                    .padding(18)
                    .background(Color.white.opacity(0.06))
                    .overlay(
                        RoundedRectangle(cornerRadius: 16)
                            .stroke(Color.white.opacity(0.12), lineWidth: 1)
                    )
                    .cornerRadius(16)
                    .shadow(color: .black.opacity(0.3), radius: 18, y: 8)

                    // Tips / status line
                    Text(hintText)
                        .font(.system(size: 13))
                        .foregroundColor(.white.opacity(0.75))
                        .padding(.top, 8)
                    Spacer()
                }
                .frame(width: geo.size.width, height: geo.size.height)
            }
            .onAppear {
                pulse = true
                withAnimation(.linear(duration: 12).repeatForever(autoreverses: false)) {
                    rotation = 360
                }
            }
        }
    }
}

private extension StepIntoFunLoadingOverlay {
    var hintText: String {
        switch progressPercentage {
        case 0..<25: return "Initializing modules"
        case 25..<50: return "Setting up graphics"
        case 50..<75: return "Optimizing performance"
        case 75..<100: return "Almost there"
        default: return "Ready!"
        }
    }
}

// MARK: - Фоновые представления

struct StepIntoFunBackground: View, BackgroundProviding {
    func makeBackground() -> some View {
        Image("background")
            .resizable()
            .scaledToFill()
            .ignoresSafeArea()
    }

    var body: some View {
        makeBackground()
    }
}

// MARK: - Индикатор прогресса с анимацией

struct StepIntoFunProgressBar: View {
    let value: Double
    @State private var shimmerOffset: CGFloat = -1.0
    @State private var pulseScale: CGFloat = 1.0
    @State private var particles: [ProgressParticle] = []

    var body: some View {
        GeometryReader { geometry in
            progressContainer(in: geometry)
                .onAppear {
                    startShimmerAnimation()
                    startPulseAnimation()
                    generateParticles(width: geometry.size.width)
                }
        }
    }

    private func progressContainer(in geometry: GeometryProxy) -> some View {
        ZStack(alignment: .leading) {
            backgroundTrack(height: geometry.size.height)
            progressTrack(in: geometry)
            particleOverlay(in: geometry)
        }
    }

    private func backgroundTrack(height: CGFloat) -> some View {
        RoundedRectangle(cornerRadius: height / 2)
            .fill(
                LinearGradient(
                    gradient: Gradient(colors: [
                        Color(hex: "#0A0A0A"), Color(hex: "#1A1A2E"), Color(hex: "#16213E"),
                    ]),
                    startPoint: .leading,
                    endPoint: .trailing
                )
            )
            .frame(height: height)
            .overlay(
                RoundedRectangle(cornerRadius: height / 2)
                    .stroke(
                        LinearGradient(
                            gradient: Gradient(colors: [
                                Color(hex: "#00D4FF").opacity(0.3),
                                Color(hex: "#7B68EE").opacity(0.2),
                            ]),
                            startPoint: .leading,
                            endPoint: .trailing
                        ),
                        lineWidth: 1.5
                    )
            )
            .shadow(color: Color.black.opacity(0.4), radius: 8, y: 4)
    }

    private func progressTrack(in geometry: GeometryProxy) -> some View {
        let width = CGFloat(value) * geometry.size.width
        let height = geometry.size.height

        return ZStack {
            // Основной неоновый градиент
            RoundedRectangle(cornerRadius: height / 2)
                .fill(
                    LinearGradient(
                        gradient: Gradient(colors: [
                            Color(hex: "#00D4FF"), Color(hex: "#5B73FF"), Color(hex: "#9D50BB"),
                            Color(hex: "#FF006E"),
                        ]),
                        startPoint: .leading,
                        endPoint: .trailing
                    )
                )
                .frame(width: width, height: height)
                .scaleEffect(pulseScale)
                .shadow(color: Color(hex: "#00D4FF").opacity(0.6), radius: 12, y: 0)
                .shadow(color: Color(hex: "#5B73FF").opacity(0.4), radius: 20, y: 0)

            // Анимированный блеск
            RoundedRectangle(cornerRadius: height / 2)
                .fill(
                    LinearGradient(
                        gradient: Gradient(colors: [
                            Color.clear,
                            Color.white.opacity(0.8),
                            Color.clear,
                        ]),
                        startPoint: .leading,
                        endPoint: .trailing
                    )
                )
                .frame(width: width * 0.3, height: height)
                .offset(x: shimmerOffset * width)
                .clipped()
                .frame(width: width, height: height)

            // Внутреннее свечение
            RoundedRectangle(cornerRadius: height / 2)
                .fill(
                    RadialGradient(
                        gradient: Gradient(colors: [
                            Color.white.opacity(0.4),
                            Color.clear,
                        ]),
                        center: .center,
                        startRadius: 0,
                        endRadius: height / 2
                    )
                )
                .frame(width: width, height: height * 0.6)
        }
        .animation(.easeInOut(duration: 0.3), value: value)
    }

    private func particleOverlay(in geometry: GeometryProxy) -> some View {
        let width = CGFloat(value) * geometry.size.width

        return ZStack {
            ForEach(particles.indices, id: \.self) { index in
                if particles[index].x <= width {
                    Circle()
                        .fill(
                            RadialGradient(
                                gradient: Gradient(colors: [
                                    Color(hex: "#00D4FF").opacity(0.8),
                                    Color.clear,
                                ]),
                                center: .center,
                                startRadius: 0,
                                endRadius: 2
                            )
                        )
                        .frame(width: 4, height: 4)
                        .position(x: particles[index].x, y: particles[index].y)
                        .opacity(particles[index].opacity)
                }
            }
        }
    }

    private func startShimmerAnimation() {
        withAnimation(Animation.linear(duration: 2.0).repeatForever(autoreverses: false)) {
            shimmerOffset = 1.2
        }
    }

    private func startPulseAnimation() {
        withAnimation(Animation.easeInOut(duration: 1.5).repeatForever(autoreverses: true)) {
            pulseScale = 1.05
        }
    }

    private func generateParticles(width: CGFloat) {
        particles = (0..<15).map { _ in
            ProgressParticle(
                x: CGFloat.random(in: 0...width),
                y: CGFloat.random(in: 2...8),
                opacity: Double.random(in: 0.3...0.9)
            )
        }
    }
}

private struct ProgressParticle {
    let x: CGFloat
    let y: CGFloat
    let opacity: Double
}

// MARK: - Превью

#Preview("Vertical") {
    StepIntoFunLoadingOverlay(progress: 0.2)
}

#Preview("Horizontal") {
    StepIntoFunLoadingOverlay(progress: 0.2)
        .previewInterfaceOrientation(.landscapeRight)
}

