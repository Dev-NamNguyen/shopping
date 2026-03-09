#!/bin/bash

# Script to configure iOS signing for VNB Ban Hang app

echo "🚀 Configuring iOS signing for VNB Ban Hang..."

# Clean previous builds
echo "1. Cleaning previous builds..."
flutter clean
flutter pub get

# Update iOS Deployment Target to fix potential issues
echo "2. Updating iOS Deployment Target..."
cd ios

# Set minimum iOS version to 11.0 (compatible with ML Kit)
sed -i '' 's/IPHONEOS_DEPLOYMENT_TARGET = [0-9.]*/IPHONEOS_DEPLOYMENT_TARGET = 11.0/g' Runner.xcodeproj/project.pbxproj

# Configure Pod minimum iOS version
if [ -f "Podfile" ]; then
    sed -i '' "s/platform :ios, '[0-9.]*'/platform :ios, '11.0'/g" Podfile
fi

cd ..

echo "3. Running pod install..."
cd ios && pod install && cd ..

echo "✅ iOS configuration completed!"
echo ""
echo "📱 Next steps:"
echo "1. Open ios/Runner.xcworkspace in Xcode"
echo "2. Select Runner project → Signing & Capabilities"
echo "3. Choose your Team (Apple Developer Account)"
echo "4. Ensure Bundle Identifier is: com.vnb.sportshop"
echo "5. Run: flutter run"
echo ""
echo "🔧 If you encounter signing issues:"
echo "   - Make sure you have a valid Apple Developer account"
echo "   - Check that your device is registered in the Developer Portal"
echo "   - Try changing the Bundle Identifier to something unique"
