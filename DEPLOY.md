# 🚀 Hướng dẫn Triển khai RSI Trading Bot lên Localhost

## Yêu cầu hệ thống

- **Rust** (Cargo) - để chạy bot chính
- **Node.js** (v16+) - để chạy Jupiter service
- **Solana CLI** (tùy chọn) - để tạo keypair

## Bước 1: Cài đặt Dependencies

### 1.1. Cài đặt Rust (nếu chưa có)
```bash
curl --proto '=https' --tlsv1.2 -sSf https://sh.rustup.rs | sh
source $HOME/.cargo/env
```

### 1.2. Cài đặt Node.js (nếu chưa có)
```bash
# Với Homebrew (macOS)
brew install node

# Hoặc tải từ https://nodejs.org/
```

### 1.3. Cài đặt dependencies cho Jupiter service
```bash
cd jupiter-service
npm install
cd ..
```

## Bước 2: Cấu hình Wallet

### 2.1. Tạo file .env
```bash
cp env.template .env
```

### 2.2. Cấu hình WALLET_PRIVATE_KEY trong .env

**Cách 1: Sử dụng file keypair (Khuyến nghị)**
```bash
# Nếu có Solana CLI keypair mặc định
WALLET_PRIVATE_KEY=~/.config/solana/id.json

# Hoặc đường dẫn tuyệt đối
WALLET_PRIVATE_KEY=/Users/username/.config/solana/id.json
```

**Cách 2: Tạo keypair mới**
```bash
# Tạo keypair mới
solana-keygen new --outfile ~/my-trading-bot-wallet.json

# Sau đó trong .env:
WALLET_PRIVATE_KEY=~/my-trading-bot-wallet.json
```

**Cách 3: Sử dụng Base58 private key**
```bash
# Lấy private key từ file keypair
cat ~/.config/solana/id.json | jq -r '.[:64]' | xxd -r -p | base58

# Sau đó trong .env:
WALLET_PRIVATE_KEY=your_base58_private_key_string_here
```

### 2.3. Kiểm tra địa chỉ ví
```bash
# Nếu dùng file keypair
solana address -k ~/.config/solana/id.json

# Nạp SOL vào ví (tối thiểu 0.1 SOL cho phí giao dịch)
```

## Bước 3: Cấu hình Bot

### 3.1. Kiểm tra config.json
File `config.json` đã được cấu hình với RSI job:
- Period: 14 (RSI 14)
- Check interval: 300 giây (5 phút)
- Buy amount: 0.1 SOL (cực tiểu), 0.2 SOL (phân kỳ đáy)
- Sell amount: 0.1 SOL (RSI > 70), 0.2 SOL (phân kỳ đỉnh)

Bạn có thể chỉnh sửa theo nhu cầu.

## Bước 4: Khởi động Bot

### Cách 1: Sử dụng script tự động (Khuyến nghị)
```bash
chmod +x start-rsi-bot.sh
./start-rsi-bot.sh
```

### Cách 2: Khởi động thủ công

**Terminal 1: Khởi động Jupiter service**
```bash
cd jupiter-service
npm start
```

**Terminal 2: Khởi động bot chính**
```bash
cargo run
```

## Bước 5: Truy cập Dashboard

Sau khi bot khởi động, mở trình duyệt:
```
http://localhost:8080
```

## Kiểm tra Services

### Kiểm tra Jupiter service
```bash
curl http://localhost:3002/health
```

### Kiểm tra Bot API
```bash
curl http://localhost:8080/api/status
```

## Xem Logs

### Bot logs
```bash
tail -f logs/bot.log
```

### Jupiter service logs
```bash
tail -f logs/jupiter-service.log
```

### Hoặc xem trong terminal khi chạy

## Dừng Bot

Nhấn `Ctrl+C` trong terminal đang chạy bot, hoặc:
```bash
# Tìm và dừng processes
pkill -f "cargo run"
pkill -f "node.*jupiter"
```

## Troubleshooting

### Lỗi: "WALLET_PRIVATE_KEY not found"
- Kiểm tra file `.env` có tồn tại
- Kiểm tra đường dẫn keypair trong `.env` có đúng

### Lỗi: "Cannot connect to Jupiter service"
- Đảm bảo Jupiter service đang chạy trên port 3002
- Kiểm tra: `curl http://localhost:3002/health`

### Lỗi: "Insufficient funds"
- Đảm bảo ví có đủ SOL (tối thiểu 0.1 SOL)
- Kiểm tra số dư: `solana balance <wallet_address>`

### Bot không giao dịch
- Kiểm tra RSI đã đủ dữ liệu chưa (cần 15 nến = 75 phút)
- Kiểm tra config.json có đúng không
- Xem logs để biết lý do

## Lưu ý Bảo mật

⚠️ **QUAN TRỌNG:**
- **KHÔNG** commit file `.env` vào git
- **KHÔNG** chia sẻ private key
- Chỉ sử dụng ví riêng cho trading bot
- Đảm bảo ví có đủ SOL và token để swap

## Cấu trúc Ports

- **8080**: Bot web dashboard
- **3002**: Jupiter swap service
- **3001**: Raydium service (không bắt buộc cho RSI bot)

