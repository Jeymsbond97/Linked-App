#!/bin/bash

echo "🔍 SweetPad xatolikni tekshiryapman..."
echo ""

# 1. Xcode Command Line Tools tekshirish
echo "1. Xcode Command Line Tools tekshiryapman..."
if command -v xcodebuild &> /dev/null; then
    echo "✅ xcodebuild topildi"
    xcodebuild -version
else
    echo "❌ xcodebuild topilmadi"
    echo "📥 Xcode Command Line Tools o'rnatish kerak:"
    echo "   xcode-select --install"
fi

echo ""

# 2. Xcode path tekshirish
echo "2. Xcode path tekshiryapman..."
XCODE_PATH=$(xcode-select -p 2>&1)
if [ $? -eq 0 ]; then
    echo "✅ Xcode path: $XCODE_PATH"
else
    echo "❌ Xcode path topilmadi"
    echo "🔧 To'g'rilash uchun:"
    echo "   sudo xcode-select --switch /Applications/Xcode.app/Contents/Developer"
fi

echo ""

# 3. Xcode.app mavjudligini tekshirish
echo "3. Xcode.app mavjudligini tekshiryapman..."
if [ -d "/Applications/Xcode.app" ]; then
    echo "✅ Xcode.app /Applications da mavjud"
else
    echo "❌ Xcode.app topilmadi"
    echo "📥 Xcode'ni App Store'dan o'rnating"
fi

echo ""

# 4. Project faylini tekshirish
echo "4. Project faylini tekshiryapman..."
if [ -f "IOS project.xcodeproj/project.pbxproj" ]; then
    echo "✅ Project fayli topildi"
else
    echo "❌ Project fayli topilmadi"
fi

echo ""
echo "📋 Tuzatish uchun quyidagi buyruqlarni bajaring:"
echo ""
echo "1. Xcode Command Line Tools o'rnatish:"
echo "   xcode-select --install"
echo ""
echo "2. Xcode path'ni to'g'rilash:"
echo "   sudo xcode-select --switch /Applications/Xcode.app/Contents/Developer"
echo ""
echo "3. Environment variable qo'shish (~/.zshrc ga):"
echo "   export DEVELOPER_DIR=\"/Applications/Xcode.app/Contents/Developer\""
echo "   export PATH=\"/Applications/Xcode.app/Contents/Developer/usr/bin:\$PATH\""
echo ""
echo "4. Terminal'ni qayta ishga tushirish yoki:"
echo "   source ~/.zshrc"
echo ""

