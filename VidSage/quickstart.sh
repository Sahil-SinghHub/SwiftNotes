#!/bin/bash

# VidSage Quick Start Guide
echo "🎯 VidSage Quick Start"
echo "====================="
echo ""

# Check if Ollama is running
echo "📡 Checking Ollama status..."
if /opt/homebrew/bin/brew services list | grep -q "ollama.*started"; then
    echo "✅ Ollama is running"
else
    echo "⚠️  Ollama is not running. Starting now..."
    /opt/homebrew/bin/brew services start ollama
    sleep 2
fi

# Check if llama2 model exists
echo ""
echo "🤖 Checking AI models..."
if /opt/homebrew/bin/ollama list | grep -q "llama2"; then
    echo "✅ Llama2 model is ready"
else
    echo "⚠️  Llama2 model not found. Please run: ollama pull llama2"
fi

echo ""
echo "📱 Project Structure:"
echo "   12 Swift files created"
echo "   3 main directories (Models, ViewModels, Views)"
echo "   All components ready"
echo ""
echo "🚀 To build the app:"
echo ""
echo "Option 1 - Create Xcode Project:"
echo "   1. Open Xcode"
echo "   2. File → New → Project → iOS App"
echo "   3. Name it 'VidSage', choose SwiftUI"
echo "   4. Copy all .swift files into the project"
echo "   5. Add Photos capability in Signing & Capabilities"
echo "   6. Build and run (⌘+R)"
echo ""
echo "Option 2 - Use existing project structure:"
echo "   All files are in: /Users/kiet10/Documents/Project/VidSage"
echo ""
echo "📖 Documentation:"
echo "   • README.md - Overview and features"
echo "   • IMPLEMENTATION_GUIDE.md - Detailed technical guide"
echo ""
echo "🎨 Key Features Ready:"
echo "   ✓ Dark mode with glassmorphism"
echo "   ✓ 3D book cards for sessions"
echo "   ✓ PencilKit drawing integration"
echo "   ✓ Video PiP player with snapshots"
echo "   ✓ Polaroid-style video captures"
echo "   ✓ AI insights (Theory, Formulas, Examples)"
echo "   ✓ AI Chat assistant"
echo "   ✓ Auto-save every second"
echo ""
echo "💡 Test Ollama:"
echo "   curl http://localhost:11434/api/generate -d '{\"model\":\"llama2\",\"prompt\":\"Hello\",\"stream\":false}'"
echo ""
echo "Happy coding! 🎉"
