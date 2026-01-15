#!/bin/bash

# Script dừng tất cả services của RSI Trading Bot

echo "🛑 Dừng RSI Trading Bot Services"
echo "================================"
echo ""

# Màu sắc
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
NC='\033[0m'

# Dừng bot chính (Rust)
echo "1. Dừng bot chính..."
if pkill -f "cargo run" 2>/dev/null; then
    echo -e "   ${GREEN}✅ Đã dừng bot chính${NC}"
else
    echo -e "   ${YELLOW}⚠️  Bot chính không đang chạy${NC}"
fi

# Dừng Jupiter service
echo "2. Dừng Jupiter service..."
if lsof -ti:3002 > /dev/null 2>&1; then
    PID=$(lsof -ti:3002)
    kill $PID 2>/dev/null || kill -9 $PID 2>/dev/null
    echo -e "   ${GREEN}✅ Đã dừng Jupiter service (PID: $PID)${NC}"
else
    echo -e "   ${YELLOW}⚠️  Jupiter service không đang chạy${NC}"
fi

# Dừng tất cả node processes liên quan
echo "3. Dừng các Node.js processes liên quan..."
if pkill -f "node.*jupiter" 2>/dev/null; then
    echo -e "   ${GREEN}✅ Đã dừng Node.js processes${NC}"
else
    echo -e "   ${YELLOW}⚠️  Không có Node.js processes liên quan${NC}"
fi

# Đợi một chút
sleep 1

# Kiểm tra lại
echo ""
echo "🔍 Kiểm tra lại..."
if lsof -ti:3002 > /dev/null 2>&1; then
    echo -e "   ${RED}❌ Port 3002 vẫn đang được sử dụng${NC}"
    echo "   Force kill..."
    kill -9 $(lsof -ti:3002) 2>/dev/null || true
    sleep 1
fi

if ps aux | grep -E "cargo run|node.*jupiter" | grep -v grep > /dev/null; then
    echo -e "   ${YELLOW}⚠️  Vẫn còn một số processes đang chạy${NC}"
else
    echo -e "   ${GREEN}✅ Tất cả services đã được dừng${NC}"
fi

echo ""
echo "================================"
echo -e "${GREEN}✅ Hoàn tất${NC}"
echo ""

