import Combine

final class Inspection<V> {
    let notice = PassthroughSubject<UInt, Never>()
    private var callbacks: [UInt: (V) -> Void] = [:]

    func visit(_ view: V, _ line: UInt) {
        guard let callback = callbacks.removeValue(forKey: line) else { return }
        callback(view)
    }

    func register(line: UInt, callback: @escaping (V) -> Void) {
        callbacks[line] = callback
    }
}
