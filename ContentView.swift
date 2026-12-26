import SwiftUI

struct ContentView: View {
    @StateObject private var chat = Chat()
    @State private var texto = ""
    @State private var ajustes = Llave.leer().isEmpty
    @AppStorage("modelo") private var modelo = "gemini-flash-latest"

    var body: some View {
        VStack(spacing: 12) {
            HStack {
                Text("J.A.R.V.I.S.").font(.system(.title2, design: .rounded).weight(.light)).kerning(6)
                Spacer()
                Button { ajustes = true } label: { Image(systemName: "gearshape") }
                    .accessibilityLabel("Ajustes")
            }
            Orb(pensando: chat.pensando)
            ScrollViewReader { proxy in
                ScrollView {
                    LazyVStack(spacing: 10) {
                        ForEach(chat.mensajes) { m in
                            Text(m.texto)
                                .padding(12)
                                .background(azul.opacity(m.mio ? 0.25 : 0.07), in: RoundedRectangle(cornerRadius: 12))
                                .frame(maxWidth: .infinity, alignment: m.mio ? .trailing : .leading)
                                .id(m.id)
                        }
                    }
                }
                .onChange(of: chat.mensajes.count) {
                    proxy.scrollTo(chat.mensajes.last?.id, anchor: .bottom)
                }
            }
            HStack {
                TextField("Escribe a Jarvis", text: $texto)
                    .padding(12)
                    .overlay(Capsule().stroke(azul.opacity(0.6)))
                    .onSubmit(enviar)
                Button(action: enviar) { Image(systemName: "arrow.up.circle.fill").font(.largeTitle) }
                    .disabled(chat.pensando)
                    .accessibilityLabel("Enviar")
            }
        }
        .padding()
        .tint(azul)
        .foregroundStyle(.white)
        .background(fondo.ignoresSafeArea())
        .sheet(isPresented: $ajustes) { Ajustes(modelo: $modelo) }
    }

    func enviar() {
        let t = texto.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !t.isEmpty, !chat.pensando else { return }
        texto = ""
        Task { await chat.enviar(t, modelo: modelo) }
    }
}

struct Ajustes: View {
    @Binding var modelo: String
    @State private var clave = Llave.leer()
    @Environment(\.dismiss) private var cerrar

    var body: some View {
        NavigationStack {
            Form {
                Section("Clave de Google AI Studio") { SecureField("Pégala aquí", text: $clave) }
                Section("Modelo") { TextField("Modelo", text: $modelo).textInputAutocapitalization(.never) }
            }
            .navigationTitle("Ajustes")
            .toolbar {
                Button("Guardar") { Llave.guardar(clave.trimmingCharacters(in: .whitespacesAndNewlines)); cerrar() }
            }
        }
    }
}
