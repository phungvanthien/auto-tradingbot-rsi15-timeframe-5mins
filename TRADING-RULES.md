# Điều Kiện Giao Dịch RSI Bot

## 📊 Thông Số Chung
- **Timeframe**: 5 phút (nến 5 phút)
- **RSI Period**: 14 (RSI14)
- **Khối lượng giao dịch**: Tất cả lệnh đều cố định **0.2 SOL**
- **Cooldown**: Tối thiểu 5 phút (300 giây) giữa các lần swap

---

## 🟢 ĐIỀU KIỆN MUA (BUY)

### **BUY: RSI14 < 30 VÀ Cực Tiểu trong 30 Phiên**
**Điều kiện (TẤT CẢ phải thỏa):**
1. ✅ RSI14 hiện tại **< 30**
2. ✅ RSI14 hiện tại = **cực tiểu trong 30 phiên gần nhất**

**Khối lượng**: 0.2 SOL

**Ý nghĩa**: Chỉ mua khi RSI14 ở vùng oversold (< 30) VÀ đạt giá trị thấp nhất trong 30 phiên gần nhất

---

## 🔴 ĐIỀU KIỆN BÁN (SELL)

### **SELL: RSI14 > 70 VÀ Cực Đại trong 30 Phiên**
**Điều kiện (TẤT CẢ phải thỏa):**
1. ✅ RSI14 hiện tại **> 70**
2. ✅ RSI14 hiện tại = **cực đại trong 30 phiên gần nhất**

**Khối lượng**: 0.2 SOL

**Ý nghĩa**: Chỉ bán khi RSI14 ở vùng overbought (> 70) VÀ đạt giá trị cao nhất trong 30 phiên gần nhất

---

## 📋 Tóm Tắt Điều Kiện

### **MUA:**
| Điều kiện | RSI14 | Khối lượng |
|-----------|-------|------------|
| BUY | < 30 VÀ = min(30 phiên) | 0.2 SOL |

### **BÁN:**
| Điều kiện | RSI14 | Khối lượng |
|-----------|-------|------------|
| SELL | > 70 VÀ = max(30 phiên) | 0.2 SOL |

---

## ⚠️ Lưu Ý Quan Trọng

1. **Kiểm tra số dư trước khi giao dịch**:
   - Mua: Kiểm tra số dư USDC (cần 0.2 SOL × giá + buffer 1%)
   - Bán: Kiểm tra số dư SOL (cần 0.2 SOL + 0.001 SOL phí)

2. **Cooldown**: Tối thiểu 5 phút giữa các lần swap để tránh giao dịch quá thường xuyên

3. **RSI14 được tính trong 30 phiên gần nhất**: Cực tiểu/cực đại chỉ được tính trong 30 nến 5 phút gần nhất (tương đương 2.5 giờ)

4. **Giá trị RSI14 được lưu**: RSI14 tại thời điểm vào lệnh được lưu vào bảng "Báo cáo Giao dịch" để theo dõi

5. **Logic đơn giản**: Bot chỉ sử dụng 2 điều kiện cơ bản:
   - Mua: RSI < 30 VÀ là min trong 30 phiên
   - Bán: RSI > 70 VÀ là max trong 30 phiên
   - Không sử dụng phân kỳ (divergence)
