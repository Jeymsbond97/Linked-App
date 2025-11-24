#!/bin/bash

echo "🔍 Destination va Simulator'ni tekshiryapman..."
echo ""

# 1. Mavjud simulator'larni ko'rsatish
echo "1. Mavjud iOS Simulator'lar:"
echo "--------------------------------"
xcrun simctl list devices available 2>/dev/null | grep -i "iphone" | head -10 || echo "❌ Simulator topilmadi yoki xcrun ishlamayapti"

echo ""
echo "2. Boot qilingan simulator'lar:"
echo "--------------------------------"
xcrun simctl list devices booted 2>/dev/null | grep -i "iphone" || echo "Hech qanday simulator ishlamayapti"

echo ""
echo "3. Xcode path:"
echo "--------------------------------"
xcode-select -p 2>/dev/null || echo "❌ Xcode path topilmadi"

echo ""
echo "📋 Tuzatish uchun:"
echo ""
echo "1. Xcode'da project'ni oching"
echo "2. Scheme dropdown'da 'IOS project' ni tanlang"
echo "3. Destination dropdown'da iPhone simulator tanlang (masalan: iPhone 15 Pro)"
echo "4. Cmd + R (Run) - bir marta ishga tushiring"
echo "5. Keyin SweetPad'da qayta urinib ko'ring"
echo ""

