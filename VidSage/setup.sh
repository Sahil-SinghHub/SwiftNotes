#!/bin/bash

# VidSage Setup Script
echo "🚀 Setting up VidSage SwiftUI Project..."

# Create Xcode project directory
cd /Users/kiet10/Documents/Project/VidSage

# Start Ollama service
echo "📡 Starting Ollama service..."
/opt/homebrew/bin/brew services start ollama

# Wait for Ollama to start
sleep 3

# Pull the Llama2 model if not already present
echo "🤖 Pulling Llama2 model (this may take a while)..."
/opt/homebrew/bin/ollama pull llama2

echo "✅ Setup complete!"
echo ""
echo "📝 Next steps:"
echo "1. Open VidSage.xcodeproj in Xcode"
echo "2. Select your development team in Signing & Capabilities"
echo "3. Run the project on a simulator or device"
echo ""
echo "🎨 Features included:"
echo "   • Dark mode with notebook aesthetics"
echo "   • PencilKit drawing integration"
echo "   • Video import and PiP player"
echo "   • Video snapshot (Polaroid style)"
echo "   • AI insights powered by Ollama"
echo "   • Auto-save functionality"
echo ""
echo "Make sure Ollama is running: brew services list | grep ollama"
