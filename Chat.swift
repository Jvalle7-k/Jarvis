import Foundation
import Security

struct Mensaje: Identifiable {
    let id = UUID()
    let mio: Bool
    let texto: String
}

enum Llave {
    static let base: [String: Any] = [kSecClass as String: kSecClassGenericPassword,
                                      kSecAttrAccount as String: "gemini"]
    static func leer() -> String {
        var q = base
        q[kSecReturnData as String] = true
        var r: AnyObject?
        SecItemCopyMatching(q as CFDictionary, &r)
        return (r as? Data).flatMap { String(data: $0, encoding: .utf8) } ?? ""
    }
    static func guardar(_ v: String) {
        SecItemDelete(base as CFDictionary)
        var q = base
        q[kSecValueData as String] = Data(v.utf8)
        SecItemAdd(q as CFDictionary, nil)
    }
}

@MainActor
final class Chat: ObservableObject {
    @Published var mensajes: [Mensaje] = []
    @Published var pensando = false

    func enviar(_ texto: String, modelo: String) async {
        mensajes.append(Mensaje(mio: true, texto: texto))
        pensando = true
        defer { pensando = false }
        do {
            let respuesta = try await pedir(modelo: modelo)
            mensajes.append(Mensaje(mio: false, texto: respuesta))
        } catch {
            mensajes.append(Mensaje(mio: false, texto: "No pude responder: \(error.localizedDescription)"))
        }
    }

    private func pedir(modelo: String) async throws -> String {
        let url = URL(string: "https://generativelanguage.googleapis.com/v1beta/models/\(modelo):generateContent")!
        var req = URLRequest(url: url)
        req.httpMethod = "POST"
        req.setValue("application/json", forHTTPHeaderField: "Content-Type")
        req.setValue(Llave.leer(), forHTTPHeaderField: "x-goog-api-key")
        let historial = mensajes.map { ["role": $0.mio ? "user" : "model", "parts": [["text": $0.texto]]] as [String: Any] }
        req.httpBody = try JSONSerialization.data(withJSONObject: [
            "systemInstruction": ["parts": [["text": "Eres Jarvis, un asistente personal. Responde en español, breve, con tono elegante."]]],
            "contents": historial
        ])
        let (data, _) = try await URLSession.shared.data(for: req)
        let json = try JSONSerialization.jsonObject(with: data) as? [String: Any]
        if let e = (json?["error"] as? [String: Any])?["message"] as? String {
            throw NSError(domain: "Jarvis", code: 1, userInfo: [NSLocalizedDescriptionKey: e])
        }
        let partes = (((json?["candidates"] as? [[String: Any]])?.first?["content"] as? [String: Any])?["parts"] as? [[String: Any]]) ?? []
        let texto = partes.compactMap { $0["text"] as? String }.joined()
        return texto.isEmpty ? "No recibí respuesta. Intenta de nuevo." : texto
    }
}
