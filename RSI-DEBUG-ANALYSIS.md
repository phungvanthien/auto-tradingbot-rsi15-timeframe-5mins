# Phân tích vấn đề: Lệnh mua khi RSI > 30 không phải phân kỳ

## Vấn đề
Có các lệnh mua khi RSI14 > 30 mà không phải là phân kỳ của RSI14 và giá.

## Nguyên nhân có thể

### 1. Logic phát hiện phân kỳ có thể có bug
Hàm `detect_bullish_divergence` có thể trả về `true` trong các trường hợp:
- Có 2 đáy giá
- Giá đáy sau thấp hơn đáy trước (`price_lower = true`)
- RSI đáy sau cao hơn đáy trước (`rsi_higher = true`)

**Vấn đề tiềm ẩn**: Nếu RSI tại đáy thứ hai > 30 (thậm chí > 50), nhưng vẫn cao hơn đáy thứ nhất, thì vẫn được coi là phân kỳ.

**Ví dụ**:
- Đáy 1: Giá = 100, RSI = 25
- Đáy 2: Giá = 95, RSI = 35
- → Phân kỳ đáy (giá thấp hơn, RSI cao hơn) → MUA
- Nhưng RSI = 35 > 30, không phải vùng oversold

### 2. Điều kiện kiểm tra không đủ chặt
Hiện tại chỉ kiểm tra:
- `price_lower = last_low.1 < prev_low.1` (giá đáy sau < đáy trước)
- `rsi_higher = last_low.2 > prev_low.2` (RSI đáy sau > đáy trước)

**Thiếu**: Không kiểm tra RSI tại đáy thứ hai có nằm trong vùng hợp lý không (< 50)

## Giải pháp đã áp dụng

1. **Thêm kiểm tra RSI tại điểm đáy**:
   - Chỉ mua khi RSI tại điểm đáy ≤ 50
   - Nếu RSI > 50, bỏ qua tín hiệu (có thể là false positive)

2. **Thêm log debug**:
   - Log khi phát hiện phân kỳ
   - Log khi có 2 đáy nhưng không phải phân kỳ
   - Giúp debug và theo dõi

## Khuyến nghị

1. **Kiểm tra lại dữ liệu lịch sử**:
   - Xem các lệnh mua có RSI > 30
   - Kiểm tra xem có phải phân kỳ không
   - Xem RSI tại điểm đáy là bao nhiêu

2. **Có thể cần điều chỉnh thêm**:
   - Chỉ mua phân kỳ khi RSI tại đáy thứ hai < 40 (thay vì 50)
   - Hoặc yêu cầu cả 2 đáy đều < 50
   - Hoặc yêu cầu RSI hiện tại < 50 khi phát hiện phân kỳ

3. **Theo dõi sau khi fix**:
   - Xem có còn lệnh mua sai không
   - Điều chỉnh ngưỡng RSI nếu cần
