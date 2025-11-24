#!/bin/bash

# Script to run iOS app on iPhone Simulator

# Find Xcode
XCODE_PATH=""
if [ -d "/Users/tokhirbek/Downloads/Xcode-beta.app" ]; then
    XCODE_PATH="/Users/tokhirbek/Downloads/Xcode-beta.app"
elif [ -d "/Applications/Xcode.app" ]; then
    XCODE_PATH="/Applications/Xcode.app"
fi

if [ -z "$XCODE_PATH" ]; then
    echo "❌ Error: Xcode not found!"
    exit 1
fi

export DEVELOPER_DIR="$XCODE_PATH/Contents/Developer"
export PATH="$DEVELOPER_DIR/usr/bin:$PATH"

cd "$(dirname "$0")"

echo "🔍 Checking iOS Simulator availability..."
echo ""

# Check if iOS Simulator is available
DESTINATIONS=$(xcodebuild -project "IOS project.xcodeproj" -scheme "IOS project" -showdestinations 2>&1)

if echo "$DESTINATIONS" | grep -q "iOS Simulator"; then
    echo "✅ iOS Simulator available!"
    
    # Get first available iPhone simulator
    SIMULATOR=$(echo "$DESTINATIONS" | grep "iOS Simulator" | grep -i "iPhone" | head -1 | sed -n 's/.*name:\([^,}]*\).*/\1/p')
    
    if [ -z "$SIMULATOR" ]; then
        # Try to get any iOS Simulator
        SIMULATOR=$(echo "$DESTINATIONS" | grep "iOS Simulator" | head -1 | sed -n 's/.*name:\([^,}]*\).*/\1/p')
    fi
    
    if [ -n "$SIMULATOR" ]; then
        echo "📱 Using simulator: $SIMULATOR"
        echo ""
        echo "🔨 Building for iOS Simulator..."
        echo ""
        
        # Build for iOS Simulator
        xcodebuild -project "IOS project.xcodeproj" \
            -scheme "IOS project" \
            -destination "platform=iOS Simulator,name=$SIMULATOR" \
            clean build
        
        if [ $? -eq 0 ]; then
            echo ""
            echo "✅ Build successful!"
            echo ""
            echo "🚀 Launching app on iOS Simulator..."
            
            # Boot simulator if not running
            xcrun simctl boot "$SIMULATOR" 2>/dev/null || true
            
            # Open Simulator app
            open -a Simulator
            
            # Wait a bit for simulator to start
            sleep 3
            
            # Install and launch app
            APP_PATH=$(find ~/Library/Developer/Xcode/DerivedData -name "IOS project.app" -type d 2>/dev/null | head -1)
            
            if [ -n "$APP_PATH" ]; then
                echo "📲 Installing app..."
                xcrun simctl install "$SIMULATOR" "$APP_PATH"
                
                # Get bundle identifier
                BUNDLE_ID=$(defaults read "$APP_PATH/Contents/Info.plist" CFBundleIdentifier 2>/dev/null || echo "com.IOS-project")
                
                echo "🚀 Launching app..."
                xcrun simctl launch "$SIMULATOR" "$BUNDLE_ID"
                
                echo ""
                echo "✅ App launched on iPhone Simulator!"
            else
                echo "❌ App bundle not found!"
            fi
        else
            echo "❌ Build failed!"
            exit 1
        fi
    else
        echo "❌ No iPhone simulator found in available destinations"
    fi
else
    echo "❌ iOS Simulator not available!"
    echo ""
    echo "📥 To install iOS Simulator:"
    echo "   1. Open Xcode: open \"$XCODE_PATH\""
    echo "   2. Go to Xcode > Settings > Platforms"
    echo "   3. Download and install iOS Simulator"
    echo ""
    echo "Or use Xcode directly:"
    echo "   open \"IOS project.xcodeproj\""
fi

