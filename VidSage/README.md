# VidSage - AI-Powered Learning Companion

A premium SwiftUI application that combines note-taking, video analysis, and AI-powered insights for an enhanced learning experience.

## Features

### 🎨 Premium Design
- **Dark Mode Interface** with notebook-style textures
- **Glassmorphism** effects and neon accents
- **3D Book Cards** for session visualization
- **Page-flip animations** for notebook navigation
- **Polaroid-style** video snapshots

### ✍️ Note-Taking
- **PencilKit Integration** for natural drawing and handwriting
- **Lined Paper Canvas** with authentic notebook aesthetics
- **Text and Drawing** support on the same page
- **Auto-save** functionality (every second)

### 🎥 Video Integration
- **Picture-in-Picture** video player overlay
- **Video Snapshots** at specific timestamps
- **Polaroid Pins** - snapshots appear as pinned Polaroids on your notebook
- **FFmpeg Processing** for advanced video operations

### 🤖 AI Insights (Powered by Ollama)
- **Theory Extraction** - AI-generated theoretical explanations
- **Formula Detection** - Key formulas with explanations
- **Example Generation** - Practical examples related to content
- **Ask AI Chat** - Interactive AI assistant for questions

## Prerequisites

- macOS 13.0 or later
- Xcode 15.0 or later
- Homebrew installed
- FFmpeg (`brew install ffmpeg`)
- Ollama (`brew install ollama`)

## Installation

1. **Clone or navigate to the project**:
   ```bash
   cd /Users/kiet10/Documents/Project/VidSage
   ```

2. **Run the setup script**:
   ```bash
   chmod +x setup.sh
   ./setup.sh
   ```

3. **Open in Xcode**:
   ```bash
   open VidSage.xcodeproj
   ```
   
   Note: If the .xcodeproj doesn't exist, create a new SwiftUI project in Xcode and copy all the Swift files into it.

4. **Configure Signing**:
   - Select your development team in "Signing & Capabilities"
   - Ensure the bundle identifier is unique

5. **Run the project** on a simulator or device

## Project Structure

```
VidSage/
├── VidSageApp.swift                 # App entry point
├── Models/
│   └── Session.swift                # Data models
├── ViewModels/
│   ├── SessionManager.swift         # Session management
│   └── AIService.swift              # Ollama AI integration
├── Views/
│   ├── HomeView.swift               # Dashboard
│   ├── CreateSessionView.swift      # Session creation
│   ├── SessionWorkspaceView.swift   # Main workspace
│   ├── VideoImportView.swift        # Video import
│   ├── SettingsView.swift           # Settings
│   └── Components/
│       ├── NotebookCanvasView.swift # PencilKit canvas
│       ├── VideoPlayerPiP.swift     # Video player
│       └── AIInsightsDrawer.swift   # AI insights panel
└── setup.sh                         # Setup script
```

## Usage

### Creating a Session
1. Tap the floating **+** button on the home screen
2. Enter a session title
3. Choose an icon and color
4. Tap **Create**

### Taking Notes
1. Select a session from the dashboard
2. Use the **Draw** tool to enable PencilKit drawing
3. Write or draw directly on the lined paper canvas
4. Notes are auto-saved every second

### Importing Videos
1. In the workspace, tap the **Video** icon
2. Select a video from your photo library
3. The video appears as a PiP overlay
4. Use the **Snap** button to capture frames

### Using AI Insights
1. Tap the **AI** (brain) icon in the sidebar
2. Wait for AI processing (requires video import)
3. Browse **Theory**, **Formulas**, and **Examples** tabs
4. Use **Ask AI** to chat with the AI assistant

## Ollama Configuration

The app uses Ollama with the Llama2 model. To ensure it's running:

```bash
# Check Ollama status
brew services list | grep ollama

# Start Ollama if not running
brew services start ollama

# Test Ollama
curl http://localhost:11434/api/generate -d '{
  "model": "llama2",
  "prompt": "Hello!",
  "stream": false
}'
```

## Technical Details

### Technologies Used
- **SwiftUI** - Modern declarative UI framework
- **PencilKit** - Apple Pencil and drawing support
- **AVFoundation** - Video playback and frame extraction
- **Combine** - Reactive programming for auto-save
- **Ollama** - Local AI model inference
- **FFmpeg** - Video processing (installed via Homebrew)

### Key Features Implementation

**Auto-Save**: Uses a Combine timer that saves session data every second to UserDefaults.

**Video Snapshots**: Uses `AVAssetImageGenerator` to extract frames at specific timestamps.

**PencilKit**: Integrated with `PKCanvasView` for low-latency drawing with Apple Pencil support.

**AI Integration**: Makes HTTP requests to local Ollama server (localhost:11434) for AI-generated content.

## Troubleshooting

### Ollama not responding
```bash
brew services restart ollama
ollama list  # Verify llama2 model is installed
```

### Video import not working
- Ensure camera/photo library permissions are granted
- Check that the video format is supported (.mp4, .mov)

### Drawing not working
- Make sure "Draw" mode is enabled (blue highlight on pencil icon)
- PencilKit requires iOS 13.0+ or macOS 10.15+

## Future Enhancements

- [ ] iCloud sync for sessions
- [ ] Export notes as PDF
- [ ] OCR for handwriting recognition
- [ ] More AI models (vision models for image analysis)
- [ ] Collaborative sessions
- [ ] Audio recording and transcription

## License

This project is created for educational purposes.

## Credits

Designed and developed with SwiftUI, PencilKit, and Ollama integration.
