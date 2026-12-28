import SwiftUI

@main
struct JarvisApp: App {
    var body: some Scene {
        WindowGroup { ContentView().preferredColorScheme(.dark) }
    }
}

let azul = Color(red: 0.25, green: 0.78, blue: 1.0)
let fondo = Color(red: 0.01, green: 0.04, blue: 0.09)

struct Orb: View {
    let pensando: Bool
    var body: some View {
        TimelineView(.animation) { t in
            let s = t.date.timeIntervalSinceReferenceDate * (pensando ? 3 : 1)
            ZStack {
                Circle()
                    .fill(RadialGradient(colors: [.white, azul, .clear], center: .center, startRadius: 0, endRadius: 45))
                    .frame(width: 90, height: 90)
                    .scaleEffect(1 + 0.08 * sin(s * 2))
                ForEach(0..<4, id: \.self) { i in
                    Circle()
                        .trim(from: 0, to: 0.75 - Double(i) * 0.12)
                        .stroke(azul.opacity(0.9 - Double(i) * 0.15),
                                style: StrokeStyle(lineWidth: i % 2 == 0 ? 3 : 8, dash: i % 2 == 0 ? [] : [2, 5]))
                        .frame(width: 100 + CGFloat(i) * 28, height: 100 + CGFloat(i) * 28)
                        .rotationEffect(.degrees(s * Double(20 + i * 12) * (i % 2 == 0 ? 1 : -1)))
                }
            }
            .shadow(color: azul, radius: 10)
        }
        .frame(height: 200)
        .accessibilityHidden(true)
    }
}
