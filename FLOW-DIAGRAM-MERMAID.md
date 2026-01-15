# Sơ Đồ Luồng Hoạt Động - Bollinger Bands Trading Bot (Mermaid)

## 📊 1. Tổng Quan Hệ Thống

```mermaid
graph TB
    A[Khởi động Bot] --> B[Load Keypair từ .env]
    B --> C[Load config.json]
    C --> D{Có initial_bands?}
    D -->|Có| E[Tạo 20 giá giả lập]
    D -->|Không| F[Khởi tạo PriceHistory rỗng]
    E --> G[Setup Cron Job: Mỗi 5 phút]
    F --> G
    G --> H[Khởi động Web Server :8080]
    H --> I[Cập nhật số dư ban đầu]
    I --> J[Vòng lặp kiểm tra]
    
    style A fill:#667eea,stroke:#333,stroke-width:2px,color:#fff
    style J fill:#10b981,stroke:#333,stroke-width:2px,color:#fff
```

## 🔄 2. Vòng Lặp Kiểm Tra (Mỗi 5 Phút)

```mermaid
flowchart TD
    A[Cron Job Trigger<br/>Mỗi 5 phút] --> B[Lấy giá từ Binance API]
    B --> C{Đủ 5 phút<br/>từ nến cuối?}
    C -->|Chưa đủ| D[Cập nhật nến hiện tại]
    C -->|Đủ 5 phút| E[Thêm nến mới]
    D --> F[Thêm vào PriceHistory]
    E --> F
    F --> G{Đủ 20 nến?}
    G -->|Chưa đủ| H[Chờ thêm dữ liệu]
    G -->|Đủ| I[Tính Bollinger Bands]
    I --> J[SMA = Trung bình 20 nến]
    J --> K[Upper = SMA + 2*std]
    K --> L[Middle = SMA]
    L --> M[Lower = SMA - 2*std]
    M --> N[Cập nhật AppState]
    N --> O[Kiểm tra điều kiện giao dịch]
    
    style A fill:#667eea,stroke:#333,stroke-width:2px,color:#fff
    style I fill:#f59e0b,stroke:#333,stroke-width:2px,color:#fff
    style O fill:#10b981,stroke:#333,stroke-width:2px,color:#fff
```

## 💹 3. Logic Quyết Định Giao Dịch

```mermaid
flowchart TD
    A[Kiểm tra điều kiện giao dịch] --> B{Đã đủ 5 phút<br/>từ swap cuối?}
    B -->|Chưa đủ| C[Bỏ qua - Cooldown]
    B -->|Đủ| D[So sánh giá với Bands]
    
    D --> E{Giá <= Lower Band<br/>- 0.1%?}
    E -->|Có| F[Kiểm tra số dư USDC]
    E -->|Không| G{Giá >= Upper Band<br/>+ 0.1%?}
    
    F --> H{Đủ USDC<br/>để mua 0.5 SOL?}
    H -->|Có| I[🟢 TÍN HIỆU MUA]
    H -->|Không| J[Bỏ qua - Không đủ vốn]
    
    G -->|Có| K[Kiểm tra số dư SOL]
    G -->|Không| L[Giá trong phạm vi Bands]
    L --> M[⏸️ Không giao dịch]
    
    K --> N{Đủ SOL<br/>để bán 0.5 SOL?}
    N -->|Không| O[Bỏ qua - Không đủ SOL]
    N -->|Có| P[Kiểm tra Spread]
    
    P --> Q{Spread >= 0.2%?<br/>Giá bán - Giá mua TB}
    Q -->|Không đủ| R[Bỏ qua - Spread thấp]
    Q -->|Đủ| S[🔴 TÍN HIỆU BÁN]
    
    I --> T[Thực hiện Swap]
    S --> T
    
    style I fill:#10b981,stroke:#333,stroke-width:2px,color:#fff
    style S fill:#ef4444,stroke:#333,stroke-width:2px,color:#fff
    style M fill:#9ca3af,stroke:#333,stroke-width:2px,color:#fff
    style T fill:#667eea,stroke:#333,stroke-width:2px,color:#fff
```

## 🔄 4. Quy Trình Thực Hiện Swap

```mermaid
sequenceDiagram
    participant Bot as Main Bot
    participant Check as API Check
    participant Jupiter as Jupiter Service
    participant Solana as Solana RPC
    participant State as AppState
    
    Bot->>Check: Kiểm tra kết nối
    Check->>Solana: Test RPC connection
    Solana-->>Check: ✅ Connected
    Check->>Jupiter: GET /health
    Jupiter-->>Check: ✅ Healthy
    
    Check-->>Bot: ✅ Sẵn sàng swap
    
    Bot->>Jupiter: POST /swap<br/>{inputMint, outputMint, amount, slippage: 1.5%}
    
    alt Swap thành công
        Jupiter->>Solana: Build & Send Transaction
        Solana-->>Jupiter: Transaction Signature
        Jupiter-->>Bot: ✅ Success + Signature
        Bot->>State: Lưu TradeRecord (SUCCESS)
        Bot->>State: Cập nhật số dư ngay lập tức
        Bot->>State: Cập nhật last_swap_time
    else Swap thất bại
        Jupiter-->>Bot: ❌ Error
        Bot->>State: Lưu TradeRecord (FAILED)
    end
```

## 📊 5. Cấu Trúc Dữ Liệu

```mermaid
classDiagram
    class PriceHistory {
        +Vec~PricePoint~ prices
        +usize period
        +usize max_store
        +Option~DateTime~ last_added_time
        +u64 timeframe_minutes
        +add_price(price, timestamp)
        +calculate_bollinger_bands(std_dev)
    }
    
    class PricePoint {
        +f64 price
        +DateTime timestamp
    }
    
    class AppState {
        +Vec~TokenBalance~ balances
        +Option~InitialBalances~ initial_balances
        +Vec~TradeRecord~ trades
        +Vec~PricePoint~ price_history
        +Vec~BandPoint~ band_history
        +Option~BollingerBandsInfo~ bollinger_bands
        +Option~f64~ current_price
        +Option~Instant~ last_swap_time
    }
    
    class TradeRecord {
        +String order_type
        +f64 amount
        +f64 entry_price
        +f64 fee
        +f64 fee_usdc
        +String status
        +String transaction_signature
        +DateTime timestamp
    }
    
    class BollingerBandsInfo {
        +f64 upper_band
        +f64 middle_band
        +f64 lower_band
        +f64 current_price
    }
    
    PriceHistory --> PricePoint : contains
    AppState --> PriceHistory : uses
    AppState --> TradeRecord : stores
    AppState --> BollingerBandsInfo : stores
```

## 🌐 6. Kiến Trúc Hệ Thống

```mermaid
graph TB
    subgraph "Main Bot (Rust)"
        A[Main Process]
        B[Cron Scheduler]
        C[Price Collector]
        D[Bollinger Bands Calculator]
        E[Trade Decision Engine]
    end
    
    subgraph "Web Server (Actix-web)"
        F[HTTP Server :8080]
        G[API Endpoints]
        H[Static Files]
    end
    
    subgraph "Jupiter Service (Node.js)"
        I[Express Server :3002]
        J[Jupiter API Wrapper]
    end
    
    subgraph "External Services"
        K[Binance API]
        L[Solana RPC]
        M[Jupiter Aggregator]
    end
    
    subgraph "Storage"
        N[AppState<br/>In-Memory]
        O[config.json]
        P[.env]
    end
    
    A --> B
    B --> C
    C --> K
    C --> D
    D --> E
    E --> I
    I --> J
    J --> M
    M --> L
    
    A --> F
    F --> G
    F --> H
    G --> N
    
    A --> N
    A --> O
    A --> P
    
    style A fill:#667eea,stroke:#333,stroke-width:2px,color:#fff
    style F fill:#10b981,stroke:#333,stroke-width:2px,color:#fff
    style I fill:#f59e0b,stroke:#333,stroke-width:2px,color:#fff
```

## ⏱️ 7. Timeline Hoạt Động

```mermaid
gantt
    title Timeline Hoạt Động Bot (5 phút đầu)
    dateFormat HH:mm
    axisFormat %H:%M
    
    section Khởi động
    Load Config           :00:00, 00:01
    Setup Cron Job        :00:01, 00:01
    Start Web Server      :00:01, 00:02
    Update Initial Balance:00:02, 00:03
    
    section Thu thập dữ liệu
    Lấy giá lần 1         :00:05, 00:05
    Lấy giá lần 2         :00:10, 00:10
    Lấy giá lần 3         :00:15, 00:15
    ...                   :00:20, 00:20
    Lấy giá lần 20        :01:40, 01:40
    
    section Tính toán
    Tính Bands lần đầu    :01:40, 01:41
    Bắt đầu kiểm tra giao dịch:01:41, 01:45
    
    section Giao dịch
    Kiểm tra điều kiện    :01:45, 01:46
    Thực hiện swap (nếu có):01:46, 01:47
```

## 🔀 8. Luồng Dữ Liệu Chi Tiết

```mermaid
flowchart LR
    subgraph "Data Sources"
        A[Binance API]
        B[Solana RPC]
    end
    
    subgraph "Processing"
        C[Price Collector]
        D[PriceHistory]
        E[Bollinger Calculator]
        F[Trade Engine]
    end
    
    subgraph "Storage"
        G[AppState]
        H[Trade Records]
    end
    
    subgraph "Output"
        I[Web Dashboard]
        J[API Endpoints]
    end
    
    A --> C
    C --> D
    D --> E
    E --> F
    F --> B
    F --> H
    D --> G
    H --> G
    G --> I
    G --> J
    
    style A fill:#f59e0b,stroke:#333,stroke-width:2px,color:#fff
    style B fill:#667eea,stroke:#333,stroke-width:2px,color:#fff
    style I fill:#10b981,stroke:#333,stroke-width:2px,color:#fff
```

## 🎯 9. Quyết Định Giao Dịch Chi Tiết

```mermaid
stateDiagram-v2
    [*] --> KiểmTraCooldown
    
    KiểmTraCooldown --> ChưaĐủCooldown: < 5 phút
    KiểmTraCooldown --> SoSánhGiá: >= 5 phút
    
    ChưaĐủCooldown --> [*]
    
    SoSánhGiá --> TínHiệuMua: Giá <= Lower - 0.1%
    SoSánhGiá --> TínHiệuBán: Giá >= Upper + 0.1%
    SoSánhGiá --> KhôngGiaoDịch: Trong phạm vi
    
    KhôngGiaoDịch --> [*]
    
    TínHiệuMua --> KiểmTraUSDC
    KiểmTraUSDC --> ĐủUSDC: Có đủ
    KiểmTraUSDC --> KhôngĐủVốn: Không đủ
    KhôngĐủVốn --> [*]
    
    TínHiệuBán --> KiểmTraSOL
    KiểmTraSOL --> ĐủSOL: Có đủ
    KiểmTraSOL --> KhôngĐủSOL: Không đủ
    KhôngĐủSOL --> [*]
    
    ĐủSOL --> KiểmTraSpread
    KiểmTraSpread --> SpreadĐủ: >= 0.2%
    KiểmTraSpread --> SpreadThấp: < 0.2%
    SpreadThấp --> [*]
    
    ĐủUSDC --> ThựcHiệnSwap
    SpreadĐủ --> ThựcHiệnSwap
    
    ThựcHiệnSwap --> SwapThànhCông: Success
    ThựcHiệnSwap --> SwapThấtBại: Failed
    
    SwapThànhCông --> CậpNhậtSốDư
    SwapThấtBại --> [*]
    
    CậpNhậtSốDư --> [*]
```

## 📈 10. Profit Calculation Flow (FIFO)

```mermaid
flowchart TD
    A[Lấy danh sách giao dịch] --> B[Sắp xếp theo thời gian]
    B --> C[Khởi tạo SOL Inventory]
    C --> D{Duyệt từng giao dịch}
    
    D --> E{Loại giao dịch?}
    E -->|BUY| F[Thêm vào Inventory<br/>amount, price, fee, timestamp]
    E -->|SELL| G[Lấy từ Inventory<br/>theo FIFO]
    
    F --> D
    
    G --> H[Match với BUY cũ nhất]
    H --> I[Tính toán Profit]
    I --> J[Profit = Revenue - Cost - Fees]
    J --> K[Revenue = sell_price × amount]
    K --> L[Cost = buy_price × amount]
    L --> M[Fees = buy_fee + sell_fee]
    M --> N[Profit = Revenue - Cost - Fees]
    N --> O[Cập nhật tổng profit]
    O --> D
    
    D --> P{Hết giao dịch?}
    P -->|Chưa| D
    P -->|Xong| Q[Hiển thị tổng profit]
    
    style F fill:#10b981,stroke:#333,stroke-width:2px,color:#fff
    style G fill:#ef4444,stroke:#333,stroke-width:2px,color:#fff
    style N fill:#667eea,stroke:#333,stroke-width:2px,color:#fff
```

## 🔧 11. API Endpoints

```mermaid
graph LR
    A[Client Browser] --> B[Web Server :8080]
    
    B --> C[GET /api/data]
    B --> D[GET /api/balances]
    B --> E[GET /api/status]
    B --> F[GET /api/trades]
    B --> G[POST /api/force-update-balances]
    B --> H[POST /api/reset-all-data]
    
    C --> I[AppState]
    D --> I
    E --> I
    F --> I
    G --> I
    H --> I
    
    I --> J[Response JSON]
    J --> A
    
    style A fill:#667eea,stroke:#333,stroke-width:2px,color:#fff
    style B fill:#10b981,stroke:#333,stroke-width:2px,color:#fff
    style I fill:#f59e0b,stroke:#333,stroke-width:2px,color:#fff
```

## 📝 Ghi Chú

### Các điểm quan trọng:

1. **Timeframe 5 phút**: Mỗi nến đại diện cho 5 phút, chỉ thêm nến mới khi đủ 5 phút
2. **Cooldown 5 phút**: Tối thiểu 5 phút giữa các lần swap
3. **Spread check**: Chỉ bán nếu spread >= 0.2% (tính từ giá mua trung bình)
4. **Jupiter only**: Chỉ sử dụng Jupiter để swap (đã xóa Raydium)
5. **Profit tracking**: Tính profit dựa trên FIFO (First In First Out)
6. **Initial bands**: Có thể khởi tạo với giá trị thủ công để bot chạy ngay

### Cách xem sơ đồ:

1. **GitHub/GitLab**: Tự động render Mermaid
2. **VS Code**: Cài extension "Markdown Preview Mermaid Support"
3. **Online**: https://mermaid.live/ hoặc https://mermaid-js.github.io/mermaid-live-editor/

### Export sơ đồ:

- Copy code Mermaid vào https://mermaid.live/
- Export thành PNG, SVG, hoặc PDF



