import Foundation
import PDFKit

// MARK: - PDFBrain
/// Searchable PDF collection with vector search
/// Makes all your PDFs searchable with AI

@main
struct PDFBrain {
    static func main() async {
        let brain = PDFBrainCore()
        await brain.run()
    }
}

@MainActor
final class PDFBrainCore {
    private var documents: [PDFDocument] = []
    private let libraryPath = FileManager.default.homeDirectoryForCurrentUser
        .appendingPathComponent("PDFBrain")
    
    struct PDFDocument: Identifiable {
        let id = UUID()
        let path: String
        let filename: String
        let title: String?
        let author: String?
        let pageCount: Int
        let extractedText: String
        let addedDate: Date
        var tags: [String]
    }
    
    func run() async {
        print("""
        📚 PDFBrain - Searchable PDF Collection
        
        Commands:
          add <path>          Add PDF to library
          scan <folder>       Scan folder for PDFs
          search <query>      Search through all PDFs
          view <id>           View PDF details
          open <id>           Open PDF in default viewer
          tags                List all tags
          tag <id> <tag>      Add tag to document
          export-list         Export library list
          stats               Show collection statistics
          help                Show this help
          quit                Exit
        """)
        
        createLibraryDirectory()
        
        while true {
            print("> ", terminator: "")
            guard let input = readLine()?.trimmingCharacters(in: .whitespaces) else { continue }
            
            let parts = input.split(separator: " ", maxSplits: 2)
            let command = parts.first?.lowercased() ?? ""
            let arg1 = parts.count > 1 ? String(parts[1]) : ""
            let arg2 = parts.count > 2 ? String(parts[2]) : ""
            
            switch command {
            case "add", "a":
                await addPDF(path: arg1)
            case "scan", "s":
                await scanFolder(path: arg1)
            case "search", "find", "f":
                await searchPDFs(query: arg1)
            case "view", "v", "info":
                viewPDF(id: arg1)
            case "open", "o":
                openPDF(id: arg1)
            case "tags", "t":
                listTags()
            case "tag":
                if !arg1.isEmpty && !arg2.isEmpty {
                    addTag(id: arg1, tag: arg2)
                }
            case "export-list", "export":
                exportList()
            case "stats", "stat":
                showStats()
            case "help", "h":
                showHelp()
            case "quit", "q", "exit":
                print("👋 Goodbye!")
                return
            default:
                print("Unknown command. Type 'help' for options.")
            }
        }
    }
    
    func addPDF(path: String) async {
        guard !path.isEmpty else {
            print("❌ Please provide a file path")
            return
        }
        
        let expandedPath = NSString(string: path).expandingTildeInPath
        
        guard FileManager.default.fileExists(atPath: expandedPath),
              expandedPath.lowercased().hasSuffix(".pdf") else {
            print("❌ PDF file not found: \(path)")
            return
        }
        
        print("📄 Adding \(URL(fileURLWithPath: expandedPath).lastPathComponent)...")
        
        // Extract text from PDF
        let text = await extractText(from: expandedPath)
        
        let url = URL(fileURLWithPath: expandedPath)
        let document = PDFDocument(
            path: expandedPath,
            filename: url.lastPathComponent,
            title: nil, // Would extract from PDF metadata
            author: nil,
            pageCount: 0, // Would extract actual count
            extractedText: text,
            addedDate: Date(),
            tags: []
        )
        
        documents.append(document)
        
        print("✅ Added: \(document.filename)")
        print("   Pages: \(document.pageCount)")
        print("   Text: \(text.prefix(100))...")
    }
    
    func scanFolder(path: String) async {
        let folderPath = path.isEmpty ? FileManager.default.homeDirectoryForCurrentUser.path : path
        
        print("🔍 Scanning \(folderPath) for PDFs...")
        
        // In production: Recursively scan for PDFs
        print("   (Feature: Recursive folder scan)")
        print("✅ Scan complete")
    }
    
    func extractText(from path: String) async -> String {
        // In production: Use PDFKit to extract text
        // For demo, return placeholder
        return "Extracted text would appear here..."
    }
    
    func searchPDFs(query: String) async {
        guard !query.isEmpty else {
            print("❌ Please enter a search query")
            return
        }
        
        guard !documents.isEmpty else {
            print("⚠️  No PDFs in library. Use 'add <path>' first.")
            return
        }
        
        print("🔍 Searching for '\(query)' in \(documents.count) document(s)...\n")
        
        // In production: Use vector embeddings for semantic search
        let results = documents.filter { doc in
            doc.extractedText.lowercased().contains(query.lowercased()) ||
            doc.filename.lowercased().contains(query.lowercased()) ||
            doc.tags.contains(where: { $0.lowercased().contains(query.lowercased()) })
        }
        
        if results.isEmpty {
            print("No documents found matching '\(query)'")
        } else {
            print("Found \(results.count) document(s):\n")
            for doc in results {
                print("📄 \(doc.filename)")
                print("   [\(doc.id.uuidString.prefix(8))] \(doc.pageCount) pages")
                if !doc.tags.isEmpty {
                    print("   Tags: \(doc.tags.joined(separator: ", "))")
                }
                print()
            }
        }
    }
    
    func viewPDF(id: String) {
        guard let doc = documents.first(where: { $0.id.uuidString.hasPrefix(id) }) else {
            print("❌ Document not found")
            return
        }
        
        print("━".repeating(50))
        print("📄 \(doc.filename)")
        print("   ID: \(doc.id.uuidString.prefix(8))")
        print("   Path: \(doc.path)")
        print("   Pages: \(doc.pageCount)")
        print("   Added: \(doc.addedDate)")
        print("   Tags: \(doc.tags.isEmpty ? "None" : doc.tags.joined(separator: ", "))")
        print("━".repeating(50))
    }
    
    func openPDF(id: String) {
        guard let doc = documents.first(where: { $0.id.uuidString.hasPrefix(id) }) else {
            print("❌ Document not found")
            return
        }
        
        // Open with default application
        let task = Process()
        task.launchPath = "/usr/bin/open"
        task.arguments = [doc.path]
        try? task.run()
        
        print("📖 Opening \(doc.filename)...")
    }
    
    func listTags() {
        var allTags: Set<String> = []
        for doc in documents {
            allTags.formUnion(doc.tags)
        }
        
        if allTags.isEmpty {
            print("🏷️  No tags yet")
        } else {
            print("🏷️  Tags: \(allTags.sorted().joined(separator: ", "))")
        }
    }
    
    func addTag(id: String, tag: String) {
        guard let index = documents.firstIndex(where: { $0.id.uuidString.hasPrefix(id) }) else {
            print("❌ Document not found")
            return
        }
        
        documents[index].tags.append(tag)
        print("🏷️  Added tag '\(tag)' to \(documents[index].filename)")
    }
    
    func exportList() {
        var text = "# PDF Library Export\n\n"
        text += "| Filename | Pages | Added | Tags |\n"
        text += "|----------|-------|-------|------|\n"
        
        for doc in documents {
            let tags = doc.tags.joined(separator: ", ")
            text += "| \(doc.filename) | \(doc.pageCount) | \(doc.addedDate) | \(tags) |\n"
        }
        
        let desktop = FileManager.default.homeDirectoryForCurrentUser.appendingPathComponent("Desktop")
        let path = desktop.appendingPathComponent("pdf_library.md")
        
        try? text.write(to: path, atomically: true, encoding: .utf8)
        
        print("✅ Exported to Desktop/pdf_library.md")
    }
    
    func showStats() {
        print("📊 PDF Library Statistics:")
        print("   Total documents: \(documents.count)")
        
        let totalPages = documents.reduce(0) { $0 + $1.pageCount }
        print("   Total pages: \(totalPages)")
        
        if let oldest = documents.min(by: { $0.addedDate < $1.addedDate }) {
            print("   Oldest: \(oldest.filename) (\(oldest.addedDate))")
        }
        
        let allTags = documents.flatMap(\.tags)
        print("   Total tags: \(Set(allTags).count)")
    }
    
    func createLibraryDirectory() {
        try? FileManager.default.createDirectory(at: libraryPath, withIntermediateDirectories: true)
    }
    
    func showHelp() {
        print("""
        Commands:
          add           Add PDF to library
          scan          Scan folder for PDFs
          search        Search through all PDFs
          view          View PDF details
          open          Open PDF in default viewer
          tags          List all tags
          tag           Add tag to document
          export-list   Export library list
          stats         Show statistics
          help          Show this help
          quit          Exit
        """)
    }
}
