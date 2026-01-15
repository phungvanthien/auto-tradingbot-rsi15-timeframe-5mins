#!/bin/bash

# Script khởi động RSI Trading Bot
# Chạy Jupiter service và bot chính

set -e

echo "🚀 KHỞI ĐỘNG RSI TRADING BOT"
echo "=============================="
echo ""

# Màu sắc cho output
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
NC='\033[0m' # No Color

# Kiểm tra dependencies
echo "📦 Kiểm tra dependencies..."

# Kiểm tra Node.js
if ! command -v node &> /dev/null; then
    echo -e "${RED}❌ Node.js chưa được cài đặt${NC}"
    echo "   Cài đặt: brew install node (macOS) hoặc https://nodejs.org/"
    exit 1
fi
echo -e "${GREEN}✅ Node.js: $(node --version)${NC}"

# Kiểm tra Cargo
if ! command -v cargo &> /dev/null; then
    echo -e "${RED}❌ Cargo (Rust) chưa được cài đặt${NC}"
    echo "   Cài đặt: curl --proto '=https' --tlsv1.2 -sSf https://sh.rustup.rs | sh"
    exit 1
fi
echo -e "${GREEN}✅ Cargo: $(cargo --version)${NC}"

# Kiểm tra file .env
if [ ! -f .env ]; then
    echo -e "${RED}❌ File .env không tồn tại!${NC}"
    echo "   Tạo file .env từ env.template:"
    echo "   cp env.template .env"
    echo "   Sau đó cấu hình WALLET_PRIVATE_KEY trong .env"
    exit 1
fi
echo -e "${GREEN}✅ File .env tồn tại${NC}"

echo ""
echo "🔧 Cài đặt dependencies (nếu cần)..."

# Cài đặt dependencies cho Jupiter service
if [ ! -d "jupiter-service/node_modules" ]; then
    echo "   📦 Cài đặt dependencies cho Jupiter service..."
    cd jupiter-service
    npm install
    cd ..
else
    echo -e "   ${GREEN}✅ Jupiter service dependencies đã sẵn sàng${NC}"
fi

echo ""
echo "🌐 Khởi động Jupiter service..."

# Tạo thư mục logs nếu chưa có
mkdir -p logs

# Kiểm tra và dừng Jupiter service cũ nếu đang chạy
echo "   🔍 Kiểm tra Jupiter service cũ..."
if lsof -ti:3002 > /dev/null 2>&1; then
    echo -e "   ${YELLOW}⚠️  Port 3002 đang được sử dụng, đang dừng process cũ...${NC}"
    pkill -f "node.*jupiter" 2>/dev/null || true
    pkill -f "jupiter.*index.js" 2>/dev/null || true
    sleep 2
    if lsof -ti:3002 > /dev/null 2>&1; then
        echo -e "   ${YELLOW}⚠️  Đang force kill process trên port 3002...${NC}"
        kill -9 $(lsof -ti:3002) 2>/dev/null || true
        sleep 1
    fi
fi

# Function để cleanup khi exit
cleanup() {
    echo ""
    echo -e "${YELLOW}🛑 Đang dừng tất cả services...${NC}"
    kill $(jobs -p) 2>/dev/null || true
    wait
    echo -e "${GREEN}✅ Đã dừng tất cả services${NC}"
    exit 0
}

# Trap Ctrl+C
trap cleanup SIGINT SIGTERM

# Khởi động Jupiter service (port 3002)
echo -e "${YELLOW}1. Khởi động Jupiter service (port 3002)...${NC}"
cd jupiter-service
npm start > ../logs/jupiter-service.log 2>&1 &
JUPITER_PID=$!
cd ..
sleep 3

# Kiểm tra Jupiter service
if ps -p $JUPITER_PID > /dev/null; then
    echo -e "${GREEN}   ✅ Jupiter service đã khởi động (PID: $JUPITER_PID)${NC}"
else
    echo -e "${RED}   ❌ Jupiter service không khởi động được${NC}"
    echo "   Xem logs: tail -f logs/jupiter-service.log"
    exit 1
fi

# Đợi một chút để service sẵn sàng
echo ""
echo -e "${YELLOW}⏳ Đợi Jupiter service sẵn sàng...${NC}"
sleep 3

# Kiểm tra health của Jupiter service
echo ""
echo "🔍 Kiểm tra health của Jupiter service..."
if curl -s http://localhost:3002/health > /dev/null 2>&1; then
    echo -e "${GREEN}   ✅ Jupiter service: Healthy${NC}"
else
    echo -e "${YELLOW}   ⚠️  Jupiter service: Chưa sẵn sàng (có thể đang khởi tạo)${NC}"
    echo "   Đợi thêm vài giây..."
    sleep 5
    if curl -s http://localhost:3002/health > /dev/null 2>&1; then
        echo -e "${GREEN}   ✅ Jupiter service: Healthy${NC}"
    else
        echo -e "${RED}   ❌ Jupiter service: Vẫn chưa sẵn sàng${NC}"
        echo "   Xem logs: tail -f logs/jupiter-service.log"
    fi
fi

echo ""
echo "🤖 Khởi động bot chính (Rust)..."
echo ""

# Khởi động bot chính
cargo run 2>&1 | tee logs/bot.log &
BOT_PID=$!

# Đợi bot khởi động
sleep 5

# Kiểm tra bot
if ps -p $BOT_PID > /dev/null; then
    echo -e "${GREEN}   ✅ Bot đã khởi động (PID: $BOT_PID)${NC}"
else
    echo -e "${RED}   ❌ Bot không khởi động được${NC}"
    echo "   Xem logs: tail -f logs/bot.log"
    kill $JUPITER_PID 2>/dev/null || true
    exit 1
fi

echo ""
echo "=============================="
echo -e "${GREEN}✅ TẤT CẢ SERVICES ĐÃ KHỞI ĐỘNG!${NC}"
echo "=============================="
echo ""
echo "📊 Thông tin services:"
echo "   • Jupiter service:  http://localhost:3002"
echo "   • Bot web dashboard: http://localhost:8080"
echo ""
echo "📝 Logs:"
echo "   • Bot:              tail -f logs/bot.log"
echo "   • Jupiter service:  tail -f logs/jupiter-service.log"
echo ""
echo -e "${YELLOW}💡 Nhấn Ctrl+C để dừng tất cả services${NC}"
echo ""
echo -e "${GREEN}🌐 Mở trình duyệt: http://localhost:8080${NC}"
echo ""

# Đợi cho đến khi nhận signal
wait

