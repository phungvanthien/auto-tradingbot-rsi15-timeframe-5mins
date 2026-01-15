# Sơ Đồ Luồng Hoạt Động - Bollinger Bands Trading Bot

## 📊 Tổng Quan Hệ Thống

```
┌─────────────────────────────────────────────────────────────────┐
│                    BOLLINGER BANDS TRADING BOT                   │
│                    (Timeframe: 5 phút)                          │
└─────────────────────────────────────────────────────────────────┘
```

## 🔄 Luồng Hoạt Động Chính

### 1. Khởi Động Bot

```
┌─────────────────────────────────────────────────────────────┐
│ 1. KHỞI ĐỘNG                                                │
├─────────────────────────────────────────────────────────────┤
│                                                              │
│  ┌──────────────┐                                           │
│  │ Load Keypair │                                           │
│  │ từ .env      │                                           │
│  └──────┬───────┘                                           │
│         │                                                    │
│         ▼                                                    │
│  ┌──────────────────┐                                       │
│  │ Load config.json │                                       │
│  │ - buy_amount: 0.5 SOL                                    │
│  │ - sell_amount: 0.5 SOL                                   │
│  │ - period: 20                                             │
│  │ - std_dev: 2.0                                           │
│  │ - check_interval: 300s (5 phút)                          │
│  │ - initial_bands (nếu có)                                 │
│  └──────┬───────────────────┘                                │
│         │                                                    │
│         ▼                                                    │
│  ┌──────────────────────────┐                               │
│  │ Khởi tạo PriceHistory    │                               │
│  │ - Nếu có initial_bands:   │                               │
│  │   → Tạo 20 giá giả lập    │                               │
│  │   → Bot chạy ngay        │                               │
│  │ - Nếu không:              │                               │
│  │   → Chờ thu thập 20 nến   │                               │
│  └──────┬───────────────────┘                                │
│         │                                                    │
│         ▼                                                    │
│  ┌──────────────────────────┐                               │
│  │ Setup Cron Job           │                               │
│  │ "0 */5 * * * *"          │                               │
│  │ (Mỗi 5 phút)             │                               │
│  └──────┬───────────────────┘                                │
│         │                                                    │
│         ▼                                                    │
│  ┌──────────────────────────┐                               │
│  │ Khởi động Web Server     │                               │
│  │ http://localhost:8080    │                               │
│  └──────┬───────────────────┘                                │
│         │                                                    │
│         ▼                                                    │
│  ┌──────────────────────────┐                               │
│  │ Cập nhật số dư ban đầu  │                               │
│  │ (initial_balances)       │                               │
│  └──────────────────────────┘                                │
│                                                              │
└─────────────────────────────────────────────────────────────┘
```

### 2. Vòng Lặp Kiểm Tra (Mỗi 5 Phút)

```
┌─────────────────────────────────────────────────────────────┐
│ 2. VÒNG LẶP KIỂM TRA (Cron: Mỗi 5 phút)                      │
├─────────────────────────────────────────────────────────────┤
│                                                              │
│  ┌──────────────────────────┐                               │
│  │ Cron Job Trigger         │                               │
│  │ (0 */5 * * * *)         │                               │
│  └──────┬───────────────────┘                                │
│         │                                                    │
│         ▼                                                    │
│  ┌──────────────────────────┐                               │
│  │ Lấy giá từ Binance      │                               │
│  │ GET /api/v3/ticker/price │                               │
│  │ symbol=SOLUSDT          │                               │
│  └──────┬───────────────────┘                                │
│         │                                                    │
│         ▼                                                    │
│  ┌──────────────────────────┐                               │
│  │ Kiểm tra Timeframe      │                               │
│  │ - Đã đủ 5 phút?          │                               │
│  │   → Thêm nến mới         │                               │
│  │   → Cập nhật nến hiện tại│                               │
│  └──────┬───────────────────┘                                │
│         │                                                    │
│         ▼                                                    │
│  ┌──────────────────────────┐                               │
│  │ Thêm vào PriceHistory   │                               │
│  │ - Chỉ thêm nếu đủ 5 phút │                               │
│  │ - Max: 60 nến (5 giờ)    │                               │
│  └──────┬───────────────────┘                                │
│         │                                                    │
│         ▼                                                    │
│  ┌──────────────────────────┐                               │
│  │ Tính Bollinger Bands     │                               │
│  │ - SMA (20 nến)           │                               │
│  │ - Upper = SMA + 2*std    │                               │
│  │ - Middle = SMA           │                               │
│  │ - Lower = SMA - 2*std    │                               │
│  └──────┬───────────────────┘                                │
│         │                                                    │
│         ▼                                                    │
│  ┌──────────────────────────┐                               │
│  │ Cập nhật State           │                               │
│  │ - current_price          │                               │
│  │ - price_history          │                               │
│  │ - band_history           │                               │
│  │ - bollinger_bands        │                               │
│  └──────┬───────────────────┘                                │
│         │                                                    │
│         ▼                                                    │
│  ┌──────────────────────────┐                               │
│  │ Kiểm tra điều kiện giao  │                               │
│  │ dịch                      │                               │
│  └──────┬───────────────────┘                                │
│         │                                                    │
│         ▼                                                    │
└─────────────────────────────────────────────────────────────┘
```

### 3. Logic Quyết Định Giao Dịch

```
┌─────────────────────────────────────────────────────────────┐
│ 3. QUYẾT ĐỊNH GIAO DỊCH                                      │
├─────────────────────────────────────────────────────────────┤
│                                                              │
│  ┌──────────────────────────┐                               │
│  │ Kiểm tra Cooldown        │                               │
│  │ - Đã đủ 5 phút từ lần    │                               │
│  │   swap cuối?             │                               │
│  │   → Nếu chưa: Bỏ qua      │                               │
│  └──────┬───────────────────┘                                │
│         │                                                    │
│         ▼                                                    │
│  ┌──────────────────────────┐                               │
│  │ So sánh giá với Bands    │                               │
│  └──────┬───────────────────┘                                │
│         │                                                    │
│         ├──────────────────────┬──────────────────────┐     │
│         │                      │                      │     │
│         ▼                      ▼                      ▼     │
│  ┌──────────────┐    ┌──────────────┐    ┌──────────────┐ │
│  │ Giá <= Lower │    │ Giá trong    │    │ Giá >= Upper │ │
│  │ Band - 0.1%  │    │ phạm vi      │    │ Band + 0.1%  │ │
│  │              │    │ Bands        │    │              │ │
│  └──────┬───────┘    └──────┬───────┘    └──────┬───────┘ │
│         │                   │                   │          │
│         │                   │                   │          │
│         ▼                   ▼                   ▼          │
│  ┌──────────────┐    ┌──────────────┐    ┌──────────────┐ │
│  │ TÍN HIỆU MUA │    │ KHÔNG GIAO   │    │ TÍN HIỆU BÁN │ │
│  │              │    │ DỊCH         │    │              │ │
│  └──────┬───────┘    └──────────────┘    └──────┬───────┘ │
│         │                                        │          │
│         │                                        │          │
│         ▼                                        ▼          │
│  ┌──────────────┐                        ┌──────────────┐ │
│  │ Kiểm tra số │                        │ Kiểm tra số │ │
│  │ dư USDC     │                        │ dư SOL      │ │
│  └──────┬───────┘                        └──────┬───────┘ │
│         │                                        │          │
│         ▼                                        ▼          │
│  ┌──────────────┐                        ┌──────────────┐ │
│  │ Đủ USDC?     │                        │ Đủ SOL?      │ │
│  │ → Mua 0.5 SOL│                        │ → Bán 0.5 SOL│ │
│  └──────┬───────┘                        └──────┬───────┘ │
│         │                                        │          │
│         └────────────────┬───────────────────────┘          │
│                          │                                    │
│                          ▼                                    │
│                  ┌──────────────┐                            │
│                  │ Kiểm tra     │                            │
│                  │ Spread       │                            │
│                  │ (chỉ cho SELL)│                           │
│                  └──────┬───────┘                            │
│                         │                                    │
│                         ▼                                    │
│                  ┌──────────────┐                            │
│                  │ Spread >=   │                            │
│                  │ 0.2%?       │                            │
│                  └──────┬───────┘                            │
│                         │                                    │
│                         ▼                                    │
│                  ┌──────────────┐                            │
│                  │ THỰC HIỆN   │                            │
│                  │ SWAP        │                            │
│                  └──────┬───────┘                            │
│                         │                                    │
└─────────────────────────┼────────────────────────────────────┘
                           │
                           ▼
```

### 4. Thực Hiện Swap

```
┌─────────────────────────────────────────────────────────────┐
│ 4. THỰC HIỆN SWAP                                           │
├─────────────────────────────────────────────────────────────┤
│                                                              │
│  ┌──────────────────────────┐                               │
│  │ Kiểm tra kết nối        │                               │
│  │ - RPC Endpoint: OK?     │                               │
│  │ - Jupiter Service: OK?   │                               │
│  └──────┬───────────────────┘                                │
│         │                                                    │
│         ▼                                                    │
│  ┌──────────────────────────┐                               │
│  │ Swap via Jupiter         │                               │
│  │ POST /swap               │                               │
│  │ {                        │                               │
│  │   inputMint: USDC/SOL    │                               │
│  │   outputMint: SOL/USDC   │                               │
│  │   amountIn: 0.5          │                               │
│  │   slippage: 1.5%         │                               │
│  │ }                        │                               │
│  └──────┬───────────────────┘                                │
│         │                                                    │
│         ├──────────────────────┐                             │
│         │                      │                             │
│         ▼                      ▼                             │
│  ┌──────────────┐    ┌──────────────┐                       │
│  │ Thành công   │    │ Thất bại     │                       │
│  └──────┬───────┘    └──────┬───────┘                       │
│         │                   │                               │
│         │                   │                               │
│         ▼                   ▼                               │
│  ┌──────────────┐    ┌──────────────┐                       │
│  │ Lưu giao dịch│    │ Lưu giao dịch│                       │
│  │ (SUCCESS)    │    │ (FAILED)     │                       │
│  └──────┬───────┘    └──────┬───────┘                       │
│         │                   │                               │
│         ▼                   │                               │
│  ┌──────────────┐           │                               │
│  │ Cập nhật số  │           │                               │
│  │ dư ngay lập  │           │                               │
│  │ tức          │           │                               │
│  └──────┬───────┘           │                               │
│         │                   │                               │
│         └───────────────────┘                                │
│                                                              │
└─────────────────────────────────────────────────────────────┘
```

### 5. Cập Nhật Dashboard

```
┌─────────────────────────────────────────────────────────────┐
│ 5. DASHBOARD (Web Server)                                   │
├─────────────────────────────────────────────────────────────┤
│                                                              │
│  ┌──────────────────────────┐                               │
│  │ Client Request           │                               │
│  │ GET /api/data            │                               │
│  └──────┬───────────────────┘                                │
│         │                                                    │
│         ▼                                                    │
│  ┌──────────────────────────┐                               │
│  │ Lấy dữ liệu từ State     │                               │
│  │ - balances               │                               │
│  │ - trades                 │                               │
│  │ - price_history          │                               │
│  │ - band_history           │                               │
│  │ - bollinger_bands        │                               │
│  │ - current_price          │                               │
│  └──────┬───────────────────┘                                │
│         │                                                    │
│         ▼                                                    │
│  ┌──────────────────────────┐                               │
│  │ Render Dashboard         │                               │
│  │ - Hiển thị số dư         │                               │
│  │ - Biểu đồ giá + Bands    │                               │
│  │ - Bảng giao dịch         │                               │
│  │ - Profit tracking        │                               │
│  └──────────────────────────┘                                │
│                                                              │
└─────────────────────────────────────────────────────────────┘
```

## 🔄 Luồng Dữ Liệu Chi Tiết

### A. Thu Thập Giá (Mỗi 5 Phút)

```
Binance API
    │
    ▼
Lấy giá SOL/USDT
    │
    ▼
Kiểm tra Timeframe (5 phút)
    │
    ├─ Chưa đủ 5 phút → Cập nhật nến hiện tại
    │
    └─ Đủ 5 phút → Thêm nến mới
            │
            ▼
    PriceHistory.add_price()
            │
            ▼
    Tính Bollinger Bands
            │
            ▼
    Cập nhật AppState
```

### B. Logic Giao Dịch

```
Giá hiện tại
    │
    ├─ <= Lower Band * 0.999
    │       │
    │       ▼
    │   Kiểm tra số dư USDC
    │       │
    │       ├─ Đủ → MUA 0.5 SOL
    │       │
    │       └─ Không đủ → Bỏ qua
    │
    ├─ >= Upper Band * 1.001
    │       │
    │       ▼
    │   Kiểm tra số dư SOL
    │       │
    │       ▼
    │   Kiểm tra Spread (>= 0.2%)
    │       │
    │       ├─ Đủ → BÁN 0.5 SOL
    │       │
    │       └─ Không đủ → Bỏ qua
    │
    └─ Trong phạm vi Bands
            │
            ▼
        Không giao dịch
```

### C. Swap Process

```
Quyết định Swap
    │
    ▼
Kiểm tra Cooldown (5 phút)
    │
    ├─ Chưa đủ → Bỏ qua
    │
    └─ Đủ → Tiếp tục
            │
            ▼
    Kiểm tra kết nối
    │
    ├─ RPC: OK
    │
    └─ Jupiter Service: OK
            │
            ▼
    Gọi Jupiter Service
    POST /swap
            │
            ├─ Thành công
            │   │
            │   ▼
            │   Lưu TradeRecord
            │   │
            │   ▼
            │   Cập nhật số dư
            │   │
            │   ▼
            │   Cập nhật last_swap_time
            │
            └─ Thất bại
                │
                ▼
                Lưu TradeRecord (FAILED)
```

## 📊 Cấu Trúc Dữ Liệu

### PriceHistory
```
PriceHistory {
    prices: Vec<PricePoint>  // Tối đa 60 nến (5 giờ)
    period: 20               // Số nến để tính Bands
    timeframe_minutes: 5     // Timeframe
    last_added_time: DateTime
}
```

### AppState (Shared State)
```
AppState {
    balances: Vec<TokenBalance>      // Số dư hiện tại
    initial_balances: Option<...>     // Số dư ban đầu
    trades: Vec<TradeRecord>         // Lịch sử giao dịch
    price_history: Vec<PricePoint>   // Lịch sử giá (60 nến)
    band_history: Vec<BandPoint>     // Lịch sử Bands
    bollinger_bands: Option<...>      // Bands hiện tại
    current_price: Option<f64>        // Giá hiện tại
    last_swap_time: Option<Instant>  // Thời gian swap cuối
}
```

## 🔧 Các Service

```
┌─────────────────────────────────────────────────────────────┐
│ SERVICES                                                     │
├─────────────────────────────────────────────────────────────┤
│                                                              │
│  1. Main Bot (Rust)                                         │
│     - Port: N/A (background process)                        │
│     - Chức năng:                                            │
│       • Thu thập giá                                        │
│       • Tính Bollinger Bands                                │
│       • Quyết định giao dịch                                │
│       • Thực hiện swap                                      │
│                                                              │
│  2. Web Server (Actix-web)                                  │
│     - Port: 8080                                            │
│     - Chức năng:                                            │
│       • API endpoints                                       │
│       • Dashboard frontend                                   │
│                                                              │
│  3. Jupiter Service (Node.js)                               │
│     - Port: 3002                                            │
│     - Chức năng:                                            │
│       • Wrapper cho Jupiter API                              │
│       • Thực hiện swap                                       │
│                                                              │
└─────────────────────────────────────────────────────────────┘
```

## 📈 Timeline Hoạt Động

```
Thời gian: 0:00 ────────────────────────────────────────────> 5:00

0:00  │ Khởi động bot
      │ ├─ Load config
      │ ├─ Setup cron job
      │ └─ Khởi động web server
      │
0:05  │ Lần 1: Lấy giá
      │ ├─ Thêm nến 1
      │ └─ Chưa đủ 20 nến → Chờ
      │
0:10  │ Lần 2: Lấy giá
      │ ├─ Thêm nến 2
      │ └─ Chưa đủ 20 nến → Chờ
      │
...   │ ...
      │
1:40  │ Lần 20: Lấy giá
      │ ├─ Thêm nến 20
      │ ├─ Đủ 20 nến → Tính Bands
      │ └─ Bắt đầu kiểm tra giao dịch
      │
1:45  │ Lần 21: Lấy giá
      │ ├─ Thêm nến 21
      │ ├─ Tính Bands (nến 2-21)
      │ └─ Kiểm tra điều kiện
      │     ├─ Giá <= Lower → MUA
      │     ├─ Giá >= Upper → BÁN
      │     └─ Trong phạm vi → Không giao dịch
      │
...   │ Lặp lại mỗi 5 phút
      │
```

## 🎯 Điểm Quan Trọng

1. **Timeframe 5 phút**: Mỗi nến đại diện cho 5 phút
2. **Chỉ thêm nến mới nếu đủ 5 phút**: Tránh trùng lặp dữ liệu
3. **Cooldown 5 phút**: Tối thiểu 5 phút giữa các lần swap
4. **Spread check**: Chỉ bán nếu spread >= 0.2%
5. **Jupiter only**: Chỉ sử dụng Jupiter để swap
6. **Profit tracking**: Tính profit dựa trên giao dịch thực tế (FIFO)

