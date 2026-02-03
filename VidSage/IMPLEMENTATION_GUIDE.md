# VidSage - Implementation Guide

## 📱 Complete SwiftUI Application Structure

I've created a comprehensive SwiftUI application with the following components:

### Project Structure

```
VidSage/
├── VidSageApp.swift                      # App entry point with environment setup
├── Models/
│   └── Session.swift                     # Data models (Session, NotePage, VideoSnapshot)
├── ViewModels/
│   ├── SessionManager.swift              # Session CRUD and auto-save logic
│   └── AIService.swift                   # Ollama integration for AI features
├── Views/
│   ├── HomeView.swift                    # Dashboard with 3D book cards
│   ├── CreateSessionView.swift           # Session creation with icon/color picker
│   ├── SessionWorkspaceView.swift        # Main workspace container
│   ├── VideoImportView.swift             # Video selection interface
│   ├── SettingsView.swift                # App settings
│   └── Components/
│       ├── NotebookCanvasView.swift      # PencilKit canvas with lined paper
│       ├── VideoPlayerPiP.swift          # PiP video player with snapshots
│       └── AIInsightsDrawer.swift        # AI insights panel
├── README.md                             # Comprehensive documentation
├── project.json                          # Project metadata
└── setup.sh                              # Initialization script
```

## 🎨 Design Features Implemented

### 1. Home Screen (HomeView.swift)
- **VidSage Logo** with neon gradient (purple → pink → blue)
- **Resume Last Session Card** with glassmorphism
- **3D Book Grid** - Sessions displayed as rotated book covers
- **Floating + Button** with purple glow and shadow
- **Dark gradient background** (deep purple to blue)

### 2. Session Workspace (SessionWorkspaceView.swift)
- **Notebook Canvas** with authentic lined paper texture
- **PencilKit Integration** for drawing and handwriting
- **Side Toolbar** with vertical icons (Draw, Video, AI, Settings)
- **Picture-in-Picture Video Player** overlay
- **Auto-save indicator** in top bar

### 3. Video Integration (VideoPlayerPiP.swift)
- **AVFoundation** video playback
- **Custom controls** with play/pause
- **Snap button** to capture frames
- **AVAssetImageGenerator** for frame extraction
- **Polaroid snapshots** pinned to notebook

### 4. AI Insights (AIInsightsDrawer.swift)
- **Slide-over panel** from right edge
- **Tab navigation**: Theory, Formulas, Examples, Ask AI
- **Chat interface** with bubble messages
- **Glassmorphism background**
- **Real-time AI responses** from Ollama

## 🔧 Technical Implementation

### Auto-Save System
Located in `SessionManager.swift`:
```swift
- Uses Combine Timer (1-second interval)
- Debounced saving to UserDefaults
- Automatic lastModified timestamp update
```

### PencilKit Integration
Located in `NotebookCanvasView.swift`:
```swift
- PKCanvasView wrapped in UIViewRepresentable
- Supports Apple Pencil with low latency
- Drawing data saved as Data (PKDrawing)
- Toggle between draw mode and text mode
```

### Video Snapshots
Located in `VideoPlayerPiP.swift`:
```swift
- AVAssetImageGenerator extracts frames
- Snapshots saved as JPEG data
- Random rotation (-5° to +5°) for authentic look
- Position tracking for draggable Polaroids
```

### Ollama AI Integration
Located in `AIService.swift`:
```swift
- HTTP requests to localhost:11434
- Llama2 model for text generation
- Separate endpoints for Theory, Formulas, Examples
- Chat interface with message history
```

## 🚀 How to Build and Run

### Option 1: Create Xcode Project Manually

1. **Open Xcode** and create a new project:
   - File → New → Project
   - iOS → App
   - Name: VidSage
   - Interface: SwiftUI
   - Language: Swift

2. **Copy all Swift files** into your Xcode project:
   ```bash
   # In Xcode, right-click on VidSage folder
   # Select "Add Files to VidSage"
   # Navigate to /Users/kiet10/Documents/Project/VidSage
   # Add all .swift files maintaining the folder structure
   ```

3. **Configure Capabilities**:
   - Select VidSage target
   - Go to "Signing & Capabilities"
   - Add your development team
   - Add capability: "Photos" (for video import)

4. **Update Info.plist**:
   Add these privacy descriptions:
   ```xml
   <key>NSPhotoLibraryUsageDescription</key>
   <string>We need access to import videos for note-taking</string>
   <key>NSPhotoLibraryAddUsageDescription</key>
   <string>We need access to save snapshots</string>
   ```

5. **Build and Run** (⌘+R)

### Option 2: Use Swift Package Manager (for macOS app)

```bash
cd /Users/kiet10/Documents/Project/VidSage
swift build
```

## 🤖 Ollama Setup

The setup script has already started:
1. ✅ Started Ollama service
2. ⏳ Downloading Llama2 model (in progress)

Once complete, verify:
```bash
# Check Ollama is running
/opt/homebrew/bin/brew services list | grep ollama

# Test Ollama API
curl http://localhost:11434/api/generate -d '{
  "model": "llama2",
  "prompt": "Explain photosynthesis",
  "stream": false
}'
```

## 📝 Usage Guide

### Creating Your First Session
1. Launch the app
2. Tap the purple **+** button (bottom right)
3. Enter a title (e.g., "Biology Notes")
4. Select an icon (e.g., flask for chemistry)
5. Choose a color theme
6. Tap **Create**

### Taking Notes with Drawing
1. Open a session
2. Tap the **pencil icon** in the sidebar (turns blue)
3. Draw or write with Apple Pencil or finger
4. Tap again to exit draw mode and type text

### Importing and Analyzing Videos
1. In the workspace, tap **Video** icon
2. Select a video from your library
3. Video appears as floating PiP overlay
4. During playback, tap **Snap** to capture frames
5. Snapshots appear as Polaroids on your notebook

### Using AI Features
1. After importing a video, tap the **Brain** icon
2. AI processes the video content
3. Browse:
   - **Theory**: Conceptual explanations
   - **Formulas**: Mathematical/scientific formulas
   - **Examples**: Practical examples
   - **Ask AI**: Chat with the AI assistant
4. Type questions in the chat for instant answers

## 🎯 Key Features

| Feature | Implementation | File |
|---------|---------------|------|
| 3D Book Cards | `rotation3DEffect` with perspective | HomeView.swift |
| Page Flip | SwiftUI transitions | NotebookCanvasView.swift |
| Glassmorphism | `.ultraThinMaterial` background | Multiple files |
| Neon Glow | LinearGradient + shadow | HomeView.swift |
| Auto-Save | Combine Timer + UserDefaults | SessionManager.swift |
| Drawing | PencilKit PKCanvasView | NotebookCanvasView.swift |
| Video Snapshots | AVAssetImageGenerator | VideoPlayerPiP.swift |
| AI Chat | HTTP POST to Ollama API | AIService.swift |
| Polaroid Effect | Rotated frames with shadows | PolaroidSnapshotView |

## 🎨 Color Palette

```swift
Background Gradient: 
  - Color(red: 0.05, green: 0.05, blue: 0.15)
  - Color(red: 0.1, green: 0.05, blue: 0.2)

Notebook Paper:
  - Background: Color(red: 0.98, green: 0.97, blue: 0.94)
  - Lines: Color(red: 0.7, green: 0.85, blue: 0.95).opacity(0.3)
  - Margin: Color.red.opacity(0.3)

Accent Colors:
  - Primary: .purple
  - Secondary: .pink
  - Tertiary: .blue
```

## 🔮 Advanced Customization

### Add New AI Models
Edit `AIService.swift`:
```swift
let body: [String: Any] = [
    "model": "llama2",  // Change to "codellama", "mistral", etc.
    "prompt": prompt,
    "stream": false
]
```

### Customize Notebook Style
Edit `NotebookPaperBackground`:
- Change line spacing
- Modify paper color
- Adjust margin position

### Add Page Flip Animation
Implement in `SessionWorkspaceView`:
```swift
.transition(.asymmetric(
    insertion: .move(edge: .trailing),
    removal: .move(edge: .leading)
))
```

## 🐛 Troubleshooting

### Issue: Drawing not working
**Solution**: Ensure drawing mode is enabled (pencil icon is blue)

### Issue: Video won't import
**Solution**: 
1. Grant Photos permission in Settings
2. Ensure video format is .mp4 or .mov

### Issue: AI not responding
**Solution**:
```bash
# Restart Ollama
/opt/homebrew/bin/brew services restart ollama

# Check if model is downloaded
/opt/homebrew/bin/ollama list
```

### Issue: Snapshots not appearing
**Solution**: Check console for AVFoundation errors, ensure video has loaded

## 📊 Performance Optimizations

1. **LazyVStack/LazyVGrid** for session lists
2. **Image compression** (0.8 quality) for snapshots
3. **Debounced auto-save** (1-second interval)
4. **Background threads** for video processing
5. **Data caching** in UserDefaults

## 🚧 Known Limitations

- Sessions stored in UserDefaults (limited to ~4MB total)
- No iCloud sync (local only)
- Ollama requires local server running
- Video processing may be slow for large files

## 🎓 Educational Value

This app demonstrates:
- Modern SwiftUI architecture (MVVM)
- Advanced UI techniques (glassmorphism, 3D effects)
- PencilKit integration
- AVFoundation video manipulation
- AI integration with local LLMs
- Reactive programming with Combine
- Data persistence strategies

Perfect for learning iOS development! 🍎

---

Built with ❤️ using SwiftUI, PencilKit, AVFoundation, and Ollama
