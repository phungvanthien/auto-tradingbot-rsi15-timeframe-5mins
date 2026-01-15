# ⚡ Quick Start - RSI Trading Bot

## Triển khai nhanh lên Localhost

### Bước 1: Kiểm tra cấu hình

✅ **Đã có:**
- File `.env` với `WALLET_PRIVATE_KEY`
- Dependencies đã cài đặt (Rust, Node.js)
- Jupiter service dependencies đã sẵn sàng

### Bước 2: Khởi động Bot

**Cách đơn giản nhất:**
```bash
./start-rsi-bot.sh
```

Script này sẽ tự động:
1. ✅ Kiểm tra dependencies
2. ✅ Khởi động Jupiter service (port 3002)
3. ✅ Khởi động bot chính (Rust)
4. ✅ Hiển thị thông tin services

### Bước 3: Truy cập Dashboard

Sau khi bot khởi động (khoảng 10-15 giây), mở trình duyệt:
```
http://localhost:8080
```

### Bước 4: Kiểm tra Bot hoạt động

1. **Kiểm tra dashboard:**
   - Xem số dư SOL/USDC
   - Xem RSI hiện tại
   - Xem biểu đồ giá và RSI

2. **Kiểm tra logs:**
   ```bash
   # Terminal mới
   tail -f logs/bot.log
   ```

3. **Kiểm tra API:**
   ```bash
   curl http://localhost:8080/api/status
   ```

## Khởi động thủ công (nếu cần)

**Terminal 1: Jupiter Service**
```bash
cd jupiter-service
npm start
```

**Terminal 2: Bot chính**
```bash
cargo run
```

## Dừng Bot

Nhấn `Ctrl+C` trong terminal đang chạy script, hoặc:
```bash
pkill -f "cargo run"
pkill -f "node.*jupiter"
```

## Lưu ý

- Bot cần **ít nhất 15 nến (75 phút)** để tính RSI 14
- Đảm bảo ví có **đủ SOL** (tối thiểu 0.1 SOL cho phí giao dịch)
- Bot sẽ tự động kiểm tra mỗi **5 phút** (theo config)

## Troubleshooting

### Bot không khởi động
```bash
# Kiểm tra lỗi
tail -f logs/bot.log

# Kiểm tra Jupiter service
curl http://localhost:3002/health
```

### Không có dữ liệu RSI
- Đợi ít nhất 75 phút để bot thu thập đủ dữ liệu
- Kiểm tra bot có đang chạy: `ps aux | grep cargo`

### Lỗi kết nối
- Kiểm tra file `.env` có đúng không
- Kiểm tra internet connection
- Kiểm tra RPC endpoints trong logs

## Cấu hình nâng cao

Chỉnh sửa `config.json` để thay đổi:
- `period`: Số kỳ RSI (mặc định 14)
- `check_interval_seconds`: Khoảng thời gian kiểm tra (mặc định 300 = 5 phút)
- `buy_amount`: Số lượng SOL mua khi RSI cực tiểu (mặc định 0.1)
- `buy_amount_divergence`: Số lượng SOL mua khi phân kỳ đáy (mặc định 0.2)
- `sell_amount`: Số lượng SOL bán khi RSI > 70 (mặc định 0.1)
- `sell_amount_divergence`: Số lượng SOL bán khi phân kỳ đỉnh (mặc định 0.2)

Sau khi thay đổi config, cần **restart bot**.

