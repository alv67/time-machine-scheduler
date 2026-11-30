import Foundation

/// Nodo dell'albero dei file di una notte, con la dimensione aggregata: una cartella
/// vale la somma dei suoi figli, un file la sua dimensione.
struct FileNode: Identifiable, Equatable {
    let path: String
    let name: String
    let size: Int
    var children: [FileNode]?

    var id: String { path }
}

enum FileTree {
    /// Dagli elementi (dimensione, percorso) costruisce l'albero per cartelle,
    /// figli ordinati per dimensione decrescente. La radice è "/" col totale.
    static func build(from files: [(bytes: Int, path: String)]) -> FileNode {
        final class Node {
            var size = 0
            var children: [String: Node] = [:]
        }
        let root = Node()
        for file in files {
            let parts = file.path.split(separator: "/").map(String.init)
            guard !parts.isEmpty else { continue }
            root.size += file.bytes
            var current = root
            for part in parts {
                if let existing = current.children[part] {
                    current = existing
                } else {
                    let node = Node()
                    current.children[part] = node
                    current = node
                }
                current.size += file.bytes
            }
        }
        func convert(_ node: Node, path: String) -> FileNode {
            let children = node.children
                .map { convert($0.value, path: path + "/" + $0.key) }
                .sorted { $0.size > $1.size }
            return FileNode(
                path: path.isEmpty ? "/" : path,
                name: path.isEmpty ? "/" : (path as NSString).lastPathComponent,
                size: node.size,
                children: children.isEmpty ? nil : children
            )
        }
        return convert(root, path: "")
    }
}
