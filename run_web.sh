#!/bin/bash

echo "🚀 Starting VMMS Flutter Web Application..."
echo "📍 Project: Ethiopian IT Park Corporation - VMMS"
echo ""

# Check if Flutter is installed
if ! command -v flutter &> /dev/null; then
    echo "❌ Flutter is not installed or not in PATH"
    echo "💡 Please install Flutter first:"
    echo "   sudo snap install flutter --classic"
    echo "   OR follow: https://docs.flutter.dev/get-started/install"
    exit 1
fi

echo "✅ Flutter found: $(flutter --version | head -n 1)"
echo ""

# Navigate to project directory
cd "$(dirname "$0")"

echo "📦 Installing dependencies..."
flutter pub get

echo ""
echo "🔨 Generating code..."
flutter packages pub run build_runner build --delete-conflicting-outputs

echo ""
echo "🌐 Starting web server..."
echo "📱 The VMMS app will open in your browser shortly..."
echo ""
echo "🔗 API Endpoint: http://localhost:5000/api"
echo "🏢 Organization: Ethiopian IT Park Corporation"
echo ""

# Run Flutter web with specific port and host
flutter run -d web-server --web-hostname 0.0.0.0 --web-port 8080

echo ""
echo "👋 Thanks for using VMMS Flutter!"
