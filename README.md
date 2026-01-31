# PDFBrain

📚 AI-powered PDF library. Make all your PDFs searchable and organized.

## Features

- 🔍 **Full-Text Search** - Search inside all PDFs instantly
- 🤖 **AI Summary** - Auto-generate document summaries
- 🏷️ **Smart Tags** - AI-suggested categories
- 💬 **Chat with PDF** - Ask questions about documents
- 📑 **Extract Tables** - Convert tables to CSV/Excel
- 🔗 **Cross-Reference** - Find related documents
- 📱 **OCR** - Make scanned PDFs searchable
- ☁️ **Sync** - iCloud Drive integration

## Installation

```bash
git clone https://github.com/LennardVW/PDFBrain.git
cd PDFBrain
swift build -c release
cp .build/release/pdfbrain /usr/local/bin/
```

## Usage

```bash
# Add PDF to library
pdfbrain add ~/Downloads/contract.pdf

# Scan folder
pdfbrain scan ~/Documents/PDFs

# Search
pdfbrain search "termination clause"
pdfbrain search "annual revenue 2023"

# AI Summary
pdfbrain summarize <id>

# Chat with document
pdfbrain chat <id>
> What are the key terms?

# Extract data
pdfbrain extract-tables <id>
```

## AI Features

### Document Summaries
```bash
$ pdfbrain summarize report.pdf

Summary:
- Q3 revenue: $2.4M (+15% YoY)
- New customers: 150
- Churn rate: 2.1%
```

### Question Answering
```bash
$ pdfbrain chat contract.pdf
Ask: What's the notice period?

Answer: Section 4.2 states a 30-day written notice 
is required for termination.
```

### Smart Tags
```bash
$ pdfbrain tags invoice_2024.pdf

Detected Tags:
- finance
- 2024
- vendor-acme
- type-invoice
```

## Supported Operations

| Feature | Description |
|---------|-------------|
| Full-text search | Find any word in any PDF |
| OCR | Make scans searchable |
| Metadata extraction | Title, author, dates |
| Table extraction | Export to Excel/CSV |
| Image extraction | Save PDF images |
| Merge/Split | Combine or separate PDFs |
| Compress | Reduce file size |
| Convert | PDF to text/markdown |

## Library Organization

```
~/PDFBrain/
├── Library/
│   ├── 2024/
│   ├── Contracts/
│   ├── Invoices/
│   └── Receipts/
├── Index/
│   └── search.index
└── Cache/
    └── thumbnails/
```

## Configuration

`~/.pdfbrain/config.json`:
```json
{
  "libraryPath": "~/PDFBrain",
  "autoOCR": true,
  "aiModel": "gpt-4",
  "openaiKey": "sk-...",
  "sync": {
    "icloud": true,
    "dropbox": false
  }
}
```

## Requirements
- macOS 15.0+ (Tahoe)
- Swift 6.0+
- OpenAI API key (for AI features)
- ~2GB disk space for index

## Privacy

- All PDFs stay on your Mac
- Optional cloud sync (your choice)
- AI processing via API (can be disabled)

## License
MIT
