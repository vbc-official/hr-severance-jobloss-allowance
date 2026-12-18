# Tính Trợ cấp thôi việc và Trợ cấp mất việc làm chính xác

> **Nhóm chuyên môn:** Nhân sự, Lao động, Lương & BHXH 2026 | **Kho độc lập:** `vbc-official/hr-severance-jobloss-allowance` | **Giấy phép:** MIT

Xác định điều kiện hưởng, tách thời gian không tính trợ cấp (đã đóng BHTN, nghỉ thai sản/hưởng hưu) và tính toán chính xác mức Trợ cấp thôi việc (0.5 tháng/năm) hoặc Trợ cấp mất việc làm (01 tháng/năm, tối thiểu 02 tháng) theo BLLĐ 2019.

---

## 1. Chức năng cốt lõi của Skill

Skill này giúp AI Agent và người dùng thực hiện trọn vẹn nghiệp vụ **Tính Trợ cấp thôi việc và Trợ cấp mất việc làm chính xác** theo quy trình chuẩn hóa:
1. **Kiểm tra & thu thập đủ đầu vào bắt buộc:** Tự động rà soát 4 trường dữ liệu đầu vào trước khi xử lý.
2. **Thực thi theo quy trình 5 bước chuẩn:** Dẫn dắt từng bước từ phân tích điều kiện, áp dụng căn cứ pháp lý đến hoàn thiện hồ sơ/kết quả đầu ra.
3. **Kiểm soát rủi ro & nghiệm thu:** Áp dụng các quy tắc kiểm soát bắt buộc, cảnh báo lỗi thường gặp và xuất checklist nghiệm thu 4 điểm.

## 2. Khi nào kích hoạt & Câu lệnh gọi mẫu

- Khi chấm dứt HĐLĐ đúng luật với nhân sự đã làm việc từ đủ 12 tháng trở lên và có thời gian làm việc trước năm 2009 hoặc giai đoạn không tham gia BHTN.
- Khi doanh nghiệp cắt giảm nhân sự do thay đổi cơ cấu, công nghệ hoặc vì lý do kinh tế (phải tính Trợ cấp mất việc làm).
- Khi kiểm toán quỹ dự phòng trợ cấp thôi việc/mất việc làm cuối năm tài chính.

**Ví dụ câu lệnh gọi AI Agent (Prompt mẫu):**
- *"Áp dụng skill `hr-severance-jobloss-allowance` để thực hiện: Tính Trợ cấp thôi việc và Trợ cấp mất việc làm chính xác."*
- *"Kiểm tra dữ liệu đầu vào và lập checklist nghiệm thu cho nghiệp vụ Tính Trợ cấp thôi việc và Trợ cấp mất việc làm chính xác."*
- *"Hướng dẫn chi tiết từng bước và cảnh báo lỗi thường gặp khi làm Tính Trợ cấp thôi việc và Trợ cấp mất việc làm chính xác."*

## 3. Căn cứ pháp lý & Chuẩn nghiệp vụ

- Bộ luật Lao động 2019 (Điều 46 về Trợ cấp thôi việc; Điều 47 về Trợ cấp mất việc làm).
- Nghị định 145/2020/NĐ-CP (Điều 8 hướng dẫn chi tiết thời gian làm việc để tính trợ cấp thôi việc, trợ cấp mất việc làm và tiền lương làm căn cứ tính).
- Thông tư 111/2013/TT-BTC (khoản 2 Điều 2 về miễn thuế TNCN đối với trợ cấp thôi việc, trợ cấp mất việc làm chi trả theo đúng mức quy định của BLLĐ).

## 4. Dữ liệu đầu vào cần chuẩn bị

| Trường dữ liệu | Mô tả & Yêu cầu cụ thể |
| :--- | :--- |
| **Lý do chấm dứt HĐLĐ** | Thôi việc thông thường (Điều 34 khoản 1,2,3,4,6,7,9,10; Điều 35; Điều 36) hay Mất việc làm (Điều 34 khoản 11 - cơ cấu, kinh tế, sáp nhập). |
| **Tổng thời gian làm việc thực tế** | Từ ngày bắt đầu làm việc (gồm cả thử việc, học nghề nếu có, các HĐLĐ nối tiếp) đến ngày chấm dứt. |
| **Tổng thời gian đã đóng BHTN và đã chi trả trợ cấp** | Số tháng đã tham gia BHTN (từ 01/01/2009 trở đi, trừ các giai đoạn miễn đóng BHTN như nghỉ thai sản, nghỉ ốm từ 14 ngày trở lên trong tháng, nghỉ không lương từ 14 ngày trở lên). |
| **Bình quân tiền lương 06 tháng liền kề** | Tiền lương theo HĐLĐ bình quân của 06 tháng liền kề trước khi NLĐ thôi việc hoặc mất việc làm. |

**Mẫu JSON đầu vào (`input.json`):**
```json
{
  "Lý do chấm dứt HĐLĐ": "<Thôi việc thông thường (Điều 34 khoản 1,2,3,4,6,>",
  "Tổng thời gian làm việc thực tế": "<Từ ngày bắt đầu làm việc (gồm cả thử việc, học n>",
  "Tổng thời gian đã đóng BHTN và đã chi trả trợ cấp": "<Số tháng đã tham gia BHTN (từ 01/01/2009 trở đi,>",
  "Bình quân tiền lương 06 tháng liền kề": "<Tiền lương theo HĐLĐ bình quân của 06 tháng liền>"
}
```

## 5. Quy trình thực hiện chi tiết từng bước

### Bước 1: Kiểm tra điều kiện hưởng Trợ cấp thôi việc hoặc Mất việc làm
  - Điều kiện chung: NLĐ đã làm việc thường xuyên cho NSDLĐ từ đủ 12 tháng trở lên.
  - Loại trừ trường hợp KHÔNG được hưởng trợ cấp thôi việc: NLĐ bị sa thải theo Điều 125; NLĐ đơn phương chấm dứt trái luật; NLĐ đủ điều kiện hưởng lương hưu (đã có quy định riêng); NLĐ nước ngoài bị trục xuất.

### Bước 2: Tính Thời gian làm việc để tính trợ cấp
  - Công thức: Thời gian tính trợ cấp = Tổng thời gian đã làm việc thực tế - Thời gian đã tham gia BHTN - Thời gian làm việc đã được NSDLĐ chi trả trợ cấp thôi việc/mất việc trước đó.
  - Kiểm tra kỹ các tháng NLĐ nghỉ thai sản, nghỉ ốm hưởng BHXH không đóng BHTN: theo Nghị định 145/2020/NĐ-CP, thời gian nghỉ hưởng chế độ BHXH vẫn được cộng vào tổng thời gian làm việc và KHÔNG bị trừ (vì không đóng BHTN).

### Bước 3: Áp dụng quy tắc làm tròn năm
  - Thời gian tính trợ cấp có lẻ từ đủ 01 tháng đến dưới 06 tháng được tính bằng 1/2 năm (0.5 năm).
  - Thời gian tính trợ cấp có lẻ từ đủ 06 tháng trở lên được tính bằng 01 năm.

### Bước 4: Tính số tiền trợ cấp và kiểm tra mức sàn mất việc làm
  - Trợ cấp thôi việc = Số năm tính trợ cấp x 1/2 tháng tiền lương bình quân 06 tháng liền kề.
  - Trợ cấp mất việc làm = Số năm tính trợ cấp x 01 tháng tiền lương bình quân 06 tháng liền kề, nhưng ít nhất phải bằng 02 tháng tiền lương (ngay cả khi số năm tính trợ cấp sau khi trừ BHTN bằng 0 nếu đã làm đủ 12 tháng).

### Bước 5: Xử lý thuế TNCN và thuế TNDN cho khoản trợ cấp
  - Khoản trợ cấp thôi việc, mất việc làm chi trả theo đúng mức quy định của BLLĐ được miễn thuế TNCN.
  - Nếu công ty chi trả vượt mức luật định, phần vượt phải tính vào thu nhập chịu thuế TNCN (áp dụng khấu trừ 10% nếu chi trả sau khi chấm dứt HĐLĐ từ 2 triệu trở lên).

## 6. Công thức, Định mức & Quy tắc kiểm soát

- Trợ cấp thôi việc = Số năm tính trợ cấp (làm tròn 0.5 hoặc 1) x 0.5 x Bình quân lương HĐLĐ 06 tháng liền kề.
- Trợ cấp mất việc làm = Max(2 tháng lương, Số năm tính trợ cấp x 1.0 x Bình quân lương HĐLĐ 06 tháng liền kề).
- Quy tắc miễn thuế TNCN: Chỉ phần chi trả đúng theo Điều 46, 47 BLLĐ 2019 được miễn thuế TNCN; phần hỗ trợ thêm (Ex-gratia) chịu thuế TNCN.

## 7. Lỗi thường gặp & Checklist nghiệm thu

### Lỗi thực tế cần tránh
- [!] Quên tính thời gian thử việc hoặc thời gian nghỉ thai sản (không đóng BHTN) vào thời gian tính trợ cấp thôi việc cho nhân viên nghỉ việc.
- [!] Nhầm rằng nhân sự đóng BHTN 100% thời gian thì khi bị cắt giảm do thay đổi cơ cấu (mất việc làm) sẽ không được hưởng trợ cấp mất việc tối thiểu 02 tháng lương.
- [!] Lấy lương thực nhận (bao gồm OT, thưởng) thay vì tiền lương ghi trên HĐLĐ bình quân 06 tháng liền kề để tính trợ cấp.

### Checklist đầu ra bắt buộc
- [ ] Bảng kê chi tiết quá trình làm việc, quá trình đóng BHTN và thời gian nghỉ thai sản/không đóng BHTN.
- [ ] Bảng tính Trợ cấp thôi việc / Trợ cấp mất việc làm kèm quy tắc làm tròn minh bạch.
- [ ] Bảng phân tách phần miễn thuế TNCN và phần chịu thuế TNCN (nếu có hỗ trợ thêm).
- [ ] Chứng từ thanh toán hoàn tất trong vòng 14 ngày làm việc.

## 8. Hướng dẫn Cài đặt & Cấu trúc Kho

### Cài đặt trực tiếp vào dự án / công cụ AI
```bash
git clone https://github.com/vbc-official/hr-severance-jobloss-allowance.git
```

- **Antigravity Plugin:** chép thư mục này vào `%USERPROFILE%\.gemini\config\plugins\hr-severance-jobloss-allowance` (Windows) hoặc `~/.gemini/config/plugins/hr-severance-jobloss-allowance` (macOS/Linux).
- **Standalone Skill (Antigravity / Claude Code / Codex / Cursor / Gemini CLI):** chép `skills/hr-severance-jobloss-allowance/` vào `.agents/skills/hr-severance-jobloss-allowance` hoặc `.claude/skills/hr-severance-jobloss-allowance`.

### Cấu trúc tệp trong Repository
```text
hr-severance-jobloss-allowance/
├── SKILL.md                              # Hướng dẫn chuẩn cho AI Agent (YAML + 6 mục)
├── skills/hr-severance-jobloss-allowance/SKILL.md         # Bản tương thích Plugin/Agents
├── plugin.json                           # Metadata Antigravity Plugin
├── README.md                             # Tài liệu hướng dẫn đầy đủ
└── assets/icon.svg
```

## Giấy phép

MIT License - Copyright (c) 2026 Vietnam Enterprise Community Development Co., Ltd. (VBC).
