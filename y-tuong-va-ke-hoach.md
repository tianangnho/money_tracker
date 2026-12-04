# Money Tracker — Ý tưởng và kế hoạch triển khai

App Android ghi chép thu chi cá nhân, viết bằng **Flutter + Dart**, lập trình trên **VS Code (Windows 11)**.

**Tác giả:** Hoang Nguyen — hoangmechatronics@gmail.com · cộng tác cùng **Claude** (Anthropic).

> **Bản cập nhật 6 (03/12/2026):** đã có **code chạy được** trong thư mục `app/` (xem mục 14 *Tình trạng*), thêm **nhập nhanh số tiền theo nghìn đồng** (mục 2.13), lệnh build bằng **CMake** (`build.cmd`, mục 12). Công nghệ thực tế đổi so với đề xuất ban đầu: `sqflite` thay drift, `provider` thay Riverpod, `Navigator` thay go_router (mục 3).

> **Bản cập nhật 2:** thêm kế hoạch lương / thưởng / lì xì Tết / ngoại giao / khoản ngoài kế hoạch, dự chi theo ngày-tuần-tháng-năm, bảng theo dõi, dự báo mốc tiền lớn và ngày hết nợ, thống kê khoản ngoài dự tính, kịch bản "nếu tăng thu nhập thì bao giờ hết nợ" (và ngược lại: muốn hết nợ sau N năm thì cần thu nhập bao nhiêu). Xem mục 2.4 → 2.9, 7, 8.
>
> **Bản cập nhật 3:** quản lý nhiều **loại tiền** (tiền mặt, tài khoản ngân hàng, thẻ tín dụng, ví điện tử) và các **giao dịch làm thay đổi số tiền trong từng loại**: thu, chi, chuyển ví (rút ATM, nạp tiền, trả thẻ, rút tiền từ thẻ), vay/trả nợ, điều chỉnh số dư. Xem mục 2.0, 2.1, 7, 8.2.
>
> **Bản cập nhật 4:** thêm mục **2.11 Các loại biểu đồ** (kèm hình phác thảo, dữ liệu nguồn, thư viện và giai đoạn làm).
>
> **Bản cập nhật 5:** thêm mục **2.12 Sự kiện trong năm** (sinh nhật, đám giỗ theo âm lịch, đám cưới, lễ Tết, kỷ niệm): nhắc trước, dự chi tự động, gợi ý số tiền từ năm trước, lịch dương + âm. Xem thêm mục 6, 7, 8.

## 1. Ý tưởng

Một app nhỏ, dùng offline, mở lên là nhập được ngay trong vài giây, nhưng đủ sâu để **lập kế hoạch tài chính cá nhân**:

- Theo dõi tiền nằm ở đâu: **tiền mặt, tài khoản ngân hàng, thẻ tín dụng (tiền đang mượn)**, ví điện tử.
- Mỗi ngày nhập **tiền tăng** (thu), **tiền giảm** (chi), và các lần **chuyển tiền giữa các loại** (rút ATM, trả thẻ...).
- Xem số dư và biến động theo **mốc thời gian**: ngày, tuần, tháng, quý, năm.
- Quản lý **các khoản nợ**: nợ ai, nợ bao nhiêu, bao giờ trả.
- Lập **kế hoạch thu/chi**: lương, thưởng, lì xì Tết, ngoại giao, chi sinh hoạt, và biết trước cái gì là "ngoài kế hoạch".
- **Dự báo**: các mốc cần nhiều tiền sắp tới, bao giờ trả xong nợ.
- **Kịch bản**: "nếu từ tháng X lương tăng Y thì hết nợ vào lúc nào", "muốn 5 năm hết nợ thì lương cần bao nhiêu".

Nguyên tắc: đơn giản, ít bấm, số liệu nằm trên máy (không tài khoản, không cần mạng), giao diện tiếng Việt.

## 2. Chức năng

### 2.0. Các loại tiền (ví) — MỚI

Mỗi loại tiền là một **ví** có số dư riêng. Mọi giao dịch đều tác động lên ít nhất một ví.

| Loại ví | Ví dụ | Ý nghĩa số dư | Thông tin thêm |
|---|---|---|---|
| **Tiền mặt** | Ví tiền, két nhà | Tiền đang cầm, ≥ 0 | — |
| **Tài khoản ngân hàng** | VCB, MB, tài khoản lương | Tiền trong tài khoản, ≥ 0 | Tên ngân hàng, số tài khoản (che bớt) |
| **Thẻ tín dụng** | Thẻ A, Thẻ B | Tiền **đang mượn** (dư nợ thẻ), lưu là số âm | Hạn mức, **ngày sao kê**, **ngày đến hạn thanh toán**, lãi suất %/năm, phí thường niên |
| **Ví điện tử** | MoMo, ZaloPay | Tiền trong ví, ≥ 0 | — |

Các con số tổng hợp (hiện ở Tổng quan):

- **Tiền khả dụng** = tiền mặt + tài khoản + ví điện tử.
- **Dư nợ thẻ** = tổng dư nợ các thẻ tín dụng; **hạn mức còn lại** = hạn mức − dư nợ.
- **Tài sản ròng** = tiền khả dụng − dư nợ thẻ − nợ vay còn lại + tiền cho vay còn thu về.

Cảnh báo riêng cho thẻ tín dụng: dùng quá 80% hạn mức, sắp đến ngày hạn thanh toán (3 ngày / 1 ngày), **tiền khả dụng không đủ để trả sao kê**. Mỗi ví có thể lưu trữ (ẩn) khi không dùng nữa, không xoá lịch sử.

### 2.1. Giao dịch (cốt lõi)

| Trường | Ý nghĩa |
|---|---|
| Loại | Tăng (thu), Giảm (chi), Chuyển ví, Điều chỉnh số dư (xem bảng dưới) |
| Số tiền | Số nguyên VND, lưu bằng `int` (không dùng `double` để tránh sai số) |
| Ngày | Mặc định hôm nay, cho phép chọn ngày khác |
| Danh mục | Ăn uống, đi lại, nhà cửa, lương, thưởng... (tự thêm/sửa được) |
| Gắn với kế hoạch | Chọn khoản kế hoạch tương ứng (vd "Lương tháng 12"); để trống nếu không có |
| **Ngoài kế hoạch** | Cờ đánh dấu khoản phát sinh không dự tính (xem 2.8) |
| **Ví** | Bắt buộc: tiền đi ra / vào ví nào. Với "Chuyển ví" có thêm **ví đích** và **phí** (nếu có) |
| Ghi chú | Văn bản ngắn |

Thao tác: thêm, sửa, xoá, tìm kiếm, lọc theo danh mục / ví / khoảng ngày / ngoài kế hoạch.

**Các loại giao dịch và tác động lên số tiền trong từng ví**

| Loại giao dịch | Tác động | Ví dụ | Tính vào thu/chi thống kê? |
|---|---|---|---|
| **Tăng (thu)** | **+** ví nhận | Lương vào tài khoản; nhận lì xì tiền mặt | Có (thu) |
| **Giảm (chi)** | **−** ví chi. Nếu ví là **thẻ tín dụng**: dư nợ thẻ tăng, tiền khả dụng chưa mất | Ăn uống bằng tiền mặt; mua sắm quẹt thẻ | Có (chi) |
| **Chuyển ví** | **−** ví nguồn, **+** ví đích; **phí** tách riêng thành một khoản chi | Rút ATM (tài khoản → tiền mặt); nạp tiền mặt vào tài khoản; **trả thẻ tín dụng** (tài khoản → thẻ, dư nợ giảm); **rút tiền mặt từ thẻ** (thẻ → tiền mặt, dư nợ tăng, thường có phí); nạp ví điện tử | **Không** (chỉ phần phí tính là chi) |
| **Vay thêm / trả nợ** | Vay: **+** ví nhận, tăng nợ. Trả: **−** ví trả, giảm nợ (gắn với một khoản nợ ở 2.3) | Vay bạn 10 triệu vào tài khoản; trả góp tháng này từ tiền mặt | Hiện thành nhóm riêng "Vay/Trả nợ" (tách phần lãi/phí là chi) |
| **Điều chỉnh số dư** | **±** để số dư app khớp số thực tế | Đếm lại tiền mặt thấy lệch; đối chiếu sao kê ngân hàng | Không (hiện ở mục "chênh lệch kiểm kê") |

Quy tắc: **chuyển ví và điều chỉnh không làm đổi tổng tài sản ròng do thu/chi**, nên không bị tính nhầm vào thu/chi hay biểu đồ chi tiêu.

**Ví dụ chuỗi giao dịch** (đối chiếu số dư sau mỗi bước):

| Bước | Giao dịch | Tiền mặt | Tài khoản | Thẻ (dư nợ) |
|---|---|---|---|---|
| 0 | Số dư ban đầu | 2.000.000 | 30.000.000 | 0 |
| 1 | Thu: lương 15.000.000 vào tài khoản | 2.000.000 | 45.000.000 | 0 |
| 2 | Chuyển: rút ATM 3.000.000 (tài khoản → tiền mặt) | 5.000.000 | 42.000.000 | 0 |
| 3 | Chi: ăn uống 150.000 bằng tiền mặt | 4.850.000 | 42.000.000 | 0 |
| 4 | Chi: mua sắm 4.000.000 quẹt thẻ | 4.850.000 | 42.000.000 | 4.000.000 |
| 5 | Chuyển: trả thẻ 4.000.000 từ tài khoản | 4.850.000 | 38.000.000 | 0 |

Tài sản ròng sau bước 5 = 4.850.000 + 38.000.000 − 0 = **42.850.000** = 32.000.000 (ban đầu) + 15.000.000 (lương) − 150.000 − 4.000.000. Dùng làm ca kiểm thử (mục 11).

**Thẻ tín dụng — chu trình**: chi trong kỳ → **ngày sao kê** chốt dư nợ → **ngày đến hạn** phải trả (đủ hoặc tối thiểu) bằng giao dịch *Chuyển ví* từ tài khoản. Trả đủ đúng hạn thì không lãi; trả thiếu thì phần còn lại chịu lãi theo lãi suất thẻ (dùng trong dự báo, mục 8.2). Rút tiền mặt từ thẻ khác với quẹt thẻ: thường **tính lãi ngay và có phí**, app cho nhập phí khi chuyển.

### 2.2. Các mốc thời gian

- Trang tổng quan có thanh chọn: **Hôm nay | Tuần | Tháng | Quý | Năm | Tuỳ chọn**.
- Mỗi mốc hiển thị: tổng tăng, tổng giảm, chênh lệch, so với kỳ trước (+/- %).
- Biểu đồ cột tăng/giảm theo ngày hoặc tháng; biểu đồ tròn tỷ lệ chi theo danh mục.
- Lịch tháng: bấm vào ngày để xem giao dịch của ngày đó.

### 2.3. Các loại nợ

| Loại | Mô tả |
|---|---|
| **Đi vay** (mình nợ) | Vay ngân hàng, vay người quen, mua trả góp, thẻ tín dụng |
| **Cho vay** (người khác nợ mình) | Cho bạn bè/người thân mượn |

Mỗi khoản nợ: tên, đối tác, số tiền gốc, ngày vay, **hạn trả**, lãi suất (%/năm, tuỳ chọn), kiểu trả (một lần / trả góp theo kỳ / trả tuỳ ý), số tiền trả tối thiểu mỗi kỳ, trạng thái.

- **Ghi nhận trả nợ**: mỗi lần trả là một bản ghi con; số còn nợ = gốc + lãi đã tính − tổng đã trả. Khi ghi trả nợ chọn **trả từ ví nào** (tiền mặt, tài khoản, thẻ...) thì app tự tạo giao dịch tương ứng và trừ đúng ví; **vay thêm** cộng tiền vào ví nhận.
- **Nhắc hạn**: thông báo trước hạn 3 ngày / 1 ngày / đúng ngày.
- Màn hình tổng hợp: tổng đang nợ, tổng người khác nợ mình, khoản sắp đến hạn, khoản quá hạn (tô đỏ).

### 2.4. Kế hoạch thu — chi (MỚI)

Một khái niệm chung: **Khoản kế hoạch** = một khoản thu hoặc chi có dự kiến trước, lặp theo chu kỳ hoặc xảy ra một lần.

**Kế hoạch thu**

| Nhóm | Ví dụ | Chu kỳ thường gặp |
|---|---|---|
| Lương | Lương tháng 15 triệu, nhận ngày 5 | Hằng tháng |
| Thưởng | Thưởng quý, thưởng cuối năm, tháng lương 13 | Hằng quý / hằng năm / một lần |
| Lì xì nhận | Tiền mừng tuổi dịp Tết | Hằng năm (Tết) |
| Thu khác | Làm thêm, tiền lãi, tiền cho thuê | Tuỳ |

**Kế hoạch chi**

| Nhóm | Ví dụ | Chu kỳ thường gặp |
|---|---|---|
| Sinh hoạt | Ăn uống, đi lại, điện nước, tiền nhà | Ngày / tuần / tháng |
| Lì xì Tết (cho đi) | Lì xì ông bà, bố mẹ, cháu, đồng nghiệp | Hằng năm (Tết) |
| Ngoại giao | Cưới hỏi, đám ma, sinh nhật, thăm hỏi, quà biếu, tiệc | Theo sự kiện, có ngày hoặc ước tính theo tháng |
| Trả nợ | Tự lấy từ lịch trả của từng khoản nợ (2.3) | Theo lịch nợ |
| Tiết kiệm | Trích quỹ dự phòng, quỹ mục tiêu | Hằng tháng |
| **Ngoài kế hoạch** | Hỏng xe, ốm đau, mua đồ đột xuất | Không biết trước → ghi khi phát sinh, và app **trích dự phòng** theo thống kê (2.8) |

Mỗi khoản có: tên, hướng (thu/chi), nhóm, số tiền, chu kỳ (ngày / tuần / tháng / quý / năm / một lần), ngày bắt đầu — kết thúc, ngày trong kỳ (vd ngày 5 hằng tháng, tháng 12 hằng năm, hoặc ngày Tết), tự sinh giao dịch hay chỉ nhắc.

> **Tết**: ngày mùng 1 Tết là âm lịch nên đổi dương lịch mỗi năm. Giai đoạn đầu cho người dùng nhập ngày Tết từng năm (hoặc lưu bảng ngày Tết trong `assets/`); sau này có thể dùng package đổi âm-dương lịch. Cần kiểm tra lại ngày cụ thể từng năm, không đoán.

### 2.5. Lập dự chi ngày / tuần / tháng / năm (MỚI)

- Nhập dự chi ở **bất kỳ chu kỳ nào** (vd ăn uống 100k/ngày, xăng 300k/tuần, điện nước 1,2 triệu/tháng, bảo hiểm 6 triệu/năm). App **tự quy đổi** ra các chu kỳ còn lại bằng cách đếm số lần xảy ra trong từng kỳ cụ thể (không nhân gần đúng 30 ngày), nên tháng 28 ngày và tháng 31 ngày cho số khác nhau.
- Mỗi kỳ hiển thị: dự chi, đã chi, **còn được chi**, và hạn mức chi mỗi ngày còn lại trong kỳ ("hôm nay có thể chi tối đa X").
- Cảnh báo khi đã dùng 80% và 100% dự chi của danh mục/kỳ.
- Dự chi tháng/năm là tổng của các khoản chi kế hoạch thuộc kỳ đó; không cần bảng "ngân sách" riêng.

### 2.6. Bảng theo dõi (MỚI)

Bảng dạng lưới như một bảng tính, dễ quét mắt:

| Chế độ | Cột | Hàng |
|---|---|---|
| Tuần | 7 ngày | Các khoản kế hoạch + danh mục chi |
| Tháng | Ngày 1…31 (hoặc 4–5 tuần) | như trên |
| Năm | 12 tháng | như trên |

- Mỗi ô có **Dự kiến / Thực tế / Chênh lệch**; màu: xanh (trong hạn), vàng (≥ 80%), đỏ (vượt), xám (chưa tới kỳ).
- Có dòng **tổng thu, tổng chi, chênh lệch, số dư luỹ kế** ở cuối.
- Chạm vào ô để xem các giao dịch tạo nên số đó; vuốt ngang cho bảng rộng, cố định cột tên.
- Xuất bảng ra **Excel** (dùng làm báo cáo hoặc in).

### 2.7. Dự báo, dự toán tiền lớn và ngày hết nợ (MỚI)

1. **Mốc tiền lớn** (`MocLon`): Tết, học phí, đóng bảo hiểm năm, du lịch, cưới, mua xe, sửa nhà... Mỗi mốc: tên, ngày, số tiền cần, mức ưu tiên, số đã dành riêng.
2. Với mỗi mốc app trả lời:
   - Tới ngày đó số dư dự báo là bao nhiêu → **đủ hay thiếu bao nhiêu**.
   - Muốn đủ thì từ giờ đến lúc đó phải **để dành mỗi tháng bao nhiêu**.
   - Có đụng độ không (vd tháng 1–2 vừa lì xì Tết vừa đóng bảo hiểm vừa trả nợ).
3. **Ngày hết nợ**: từng khoản và toàn bộ, theo lịch trả hiện tại; tổng lãi phải trả; so sánh các chiến lược trả (xem 8.3).
4. **Biểu đồ dự báo**: số dư và dư nợ theo từng tháng trong 1–10 năm tới; đánh dấu mốc lớn và tháng số dư âm.
5. **Dòng cảnh báo sớm**: "Tháng 2/2027 dự báo thiếu 8 triệu", "Khoản nợ A quá hạn trước khi đủ tiền", "Ngày 15/3 đến hạn thẻ A 12 triệu nhưng tiền khả dụng dự báo chỉ còn 9 triệu".

Độ tin cậy: dự báo dựa vào kế hoạch + dữ liệu thực tế đã nhập. Cần ít nhất 1–3 tháng dữ liệu thật thì khoản "ngoài kế hoạch" mới có mức trích dự phòng hợp lý.

### 2.8. Thống kê khoản ngoài dự tính (MỚI)

Chọn **tuần / tháng / năm vừa qua** (hoặc kỳ bất kỳ) → app liệt kê:

1. **Giao dịch ngoài kế hoạch**: giao dịch chi mà bạn gắn cờ "ngoài kế hoạch" hoặc không khớp khoản kế hoạch nào.
2. **Phần chi vượt dự chi**: danh mục có đã chi > dự chi (số vượt = thực tế − dự chi).
3. **Khoản thu ngoài dự tính** (thưởng đột xuất, tiền được cho...).
4. Tổng hợp: tổng ngoài dự tính, **% so với tổng chi**, top 5 khoản lớn nhất, nhóm nào hay phát sinh nhất, so sánh với các kỳ trước.
5. **Gợi ý quỹ dự phòng**: trung bình ngoài dự tính của 6–12 tháng gần nhất → đề xuất trích mỗi tháng; con số này được đưa vào dự báo (2.7).
6. **Sự kiện**: sự kiện nào đã qua mà chưa ghi chi (nhắc ghi bù), sự kiện chi vượt/thấp hơn dự kiến, và chi ngoại giao đột xuất chưa có sự kiện (gợi ý tạo sự kiện cho năm sau, mục 2.12).

### 2.9. Kịch bản "nếu… thì…" (MỚI)

Kịch bản là một bộ **điều chỉnh** chạy thử trên dữ liệu thật, không làm đổi dữ liệu gốc:

| Loại điều chỉnh | Ví dụ |
|---|---|
| Tăng/giảm thu nhập | Từ 7/2027 lương +3 triệu/tháng |
| Thưởng / thu một lần | Tháng 12/2027 thưởng thêm 30 triệu |
| Giảm/tăng chi | Giảm chi ngoại giao 20% từ tháng sau |
| Trả thêm nợ | Mỗi tháng trả thêm 5 triệu vào nợ A |
| Chi một lần | Tháng 5/2028 mua xe 40 triệu |
| Đổi lãi suất | Khoản vay A giảm còn 8%/năm từ 2028 |
| Dùng thẻ tín dụng | Mỗi tháng quẹt thẻ thêm 5 triệu; chỉ trả tối thiểu thay vì trả đủ (xem lãi phát sinh) |

**Hai chiều tính:**

1. **Xuôi** — cho điều chỉnh, tính kết quả: ngày hết nợ, tổng lãi, số dư thấp nhất, mốc lớn nào thiếu. So sánh cạnh nhau với **phương án hiện tại** và giữa nhiều kịch bản.
2. **Ngược (câu hỏi chính)** — cho mục tiêu, tính điều kiện cần:
   - *"Muốn 5 năm trả xong nợ thì lương mỗi tháng cần tăng bao nhiêu?"* → ra con số thu nhập cần có (hiện tại + phần tăng).
   - *"Muốn hết nợ trước Tết 2028 thì mỗi tháng phải trả bao nhiêu / giảm chi bao nhiêu?"*
   - *"Mỗi tháng chỉ dư được 6 triệu thì bao giờ hết nợ?"*

Ví dụ minh hoạ (tính tay, một khoản): nợ gốc 600 triệu, lãi 10%/năm, muốn hết sau 5 năm (60 tháng) → phải trả khoảng **12.748.000 đ/tháng** (tổng trả ≈ 764,9 triệu, trong đó lãi ≈ 164,9 triệu). Nếu hiện mỗi tháng chỉ dành được 8 triệu để trả nợ thì cần thêm ≈ **4,75 triệu/tháng** thu nhập thực nhận (hoặc cắt chi tương đương). Với nhiều khoản nợ, kế hoạch thu chi và mốc lớn, app tính bằng mô phỏng (mục 8).

Kịch bản lưu lại để mở lại, đổi tên, nhân bản.

### 2.10. Tiện ích

- Xuất / nhập **CSV, Excel**, sao lưu file JSON vào bộ nhớ máy.
- Khoá app bằng PIN hoặc vân tay (giai đoạn sau).
- Chế độ sáng/tối.

### 2.11. Các loại biểu đồ (MỚI)

Nguyên tắc: **mỗi biểu đồ trả lời một câu hỏi**; chạm vào cột/lát/điểm thì hiện chi tiết (tooltip) và chạm lần nữa mở danh sách giao dịch tạo nên con số đó.

**Danh sách biểu đồ**

| # | Biểu đồ | Trả lời câu hỏi | Dữ liệu | Màn hình | Giai đoạn |
|---|---|---|---|---|---|
| 1 | **Cột đôi Thu/Chi** theo ngày, tuần, tháng | Kỳ này thu và chi bao nhiêu, so kỳ trước? | Tổng thu/chi theo kỳ | Tổng quan | 2 |
| 2 | **Tròn (donut) + danh sách xếp hạng** cơ cấu chi theo danh mục | Tiền chi vào đâu nhiều nhất? | Chi theo danh mục | Tổng quan, Thống kê | 2 |
| 3 | **Đường số dư** theo thời gian (tổng, hoặc mỗi ví một đường) | Số dư lên xuống thế nào? | Số dư luỹ kế theo ngày | Tổng quan, Chi tiết ví | 2 |
| 4 | **Mini sparkline** 7/30 ngày trên thẻ ví | Ví này dạo này tăng hay giảm? | Số dư luỹ kế | Hàng thẻ ví | 2 |
| 5 | **Cơ cấu tài sản**: cột chồng/donut tiền mặt · tài khoản · ví điện tử · dư nợ thẻ | Tiền đang nằm ở đâu, nợ bao nhiêu? | Số dư từng ví | Tổng quan | 1–2 |
| 6 | **Vòng/đồng hồ hạn mức thẻ tín dụng** | Đã dùng bao nhiêu % hạn mức, còn bao lâu tới hạn trả? | Dư nợ, hạn mức, ngày hạn | Chi tiết thẻ | 3 |
| 7 | **Thanh tiến độ dự chi** (thực tế / dự chi, màu theo ngưỡng 80% – 100%) | Danh mục nào sắp vượt? | Thực tế, dự chi theo danh mục | Kế hoạch, Theo dõi | 4 |
| 8 | **Cột đôi Dự kiến vs Thực tế** (kèm đường chênh lệch luỹ kế) | Kế hoạch có bám sát thực tế không? | Dự kiến/thực tế theo kỳ | Bảng theo dõi | 5 |
| 9 | **Thác nước (waterfall) dòng tiền tháng**: số dư đầu → +lương → −sinh hoạt → −trả nợ → −ngoại giao → số dư cuối | Tiền tháng này đi đâu, còn lại bao nhiêu? | Thu/chi theo nhóm kế hoạch | Theo dõi, Dự báo | 5 |
| 10 | **Bản đồ nhiệt (heatmap) chi theo ngày** (tuần × thứ, màu đậm = chi nhiều) | Ngày nào trong tuần/tháng hay tiêu nhiều? | Chi theo ngày | Thống kê | 5 |
| 11 | **Cột chồng Trong kế hoạch / Ngoài kế hoạch** theo tháng + đường % ngoài dự tính; **cột ngang top 5** khoản ngoài dự tính | Ngoài dự tính chiếm bao nhiêu, tăng hay giảm? | Cờ ngoài kế hoạch, phần vượt dự chi | Ngoài dự tính | 5 |
| 12 | **Đường dự báo số dư** 1–10 năm, đánh dấu mốc lớn (◆), tô đỏ vùng số dư âm | Khi nào thiếu tiền, tới mốc lớn có đủ không? | Kết quả `moPhong` | Dự báo | 6 |
| 13 | **Vùng chồng dư nợ** giảm dần theo từng khoản (về 0 = hết nợ), đánh dấu ngày hết nợ (●) | Bao giờ trả xong nợ, khoản nào trả trước? | Dư nợ từng khoản theo tháng | Dự báo, Nợ | 6 |
| 14 | **Tiến độ mục tiêu/mốc lớn**: vòng % đã để dành + đường "cần để dành mỗi tháng" | Còn thiếu bao nhiêu, mỗi tháng phải để dành bao nhiêu? | `MocLon`, số dư dự báo | Mốc lớn | 6 |
| 15 | **Đường chồng so sánh kịch bản** (hiện tại vs kịch bản A, B) cho dư nợ/số dư; **cột so sánh** ngày hết nợ và tổng lãi | Tăng thu nhập X thì hết nợ sớm hơn bao nhiêu, tiết kiệm bao nhiêu lãi? | Nhiều kết quả `moPhong` | Kịch bản | 7 |
| 16 | **Đường "thu nhập cần có" theo số năm muốn hết nợ** (trục X: 2…10 năm, trục Y: thu nhập/tháng cần) | Muốn hết nợ sau 3, 5, 7 năm thì cần bao nhiêu? | Gọi `timTangThuNhapCan` cho nhiều mục tiêu | Kịch bản (máy tính ngược) | 7 |
| 17 | **Cột tổng chi dự kiến cho sự kiện theo tháng** (12 cột, tô đậm tháng vượt mức đặt) | Tháng nào sinh nhật, giỗ, cưới dồn nhiều nhất? | `SuKien` + số tiền dự kiến | Sự kiện, Tổng quan | 4b |

**Hình phác thảo** (chỉ minh hoạ bố cục, số liệu giả):

*1. Cột đôi Thu/Chi theo tháng*

```
 triệu
 20 ┤  █         █
 15 ┤  █ ░   █ ░ █ ░
 10 ┤  █ ░ █ █ ░ █ ░
  5 ┤  █ ░ █ █ ░ █ ░
    └──┴───┴───┴───┴──
      T1   T2  T3  T4      █ Thu   ░ Chi
```

*2. Cơ cấu chi theo danh mục (donut + xếp hạng; tối đa 6 lát, phần còn lại gộp "Khác")*

```
Chi tháng 12 — 18,2tr
 Ăn uống      ██████████████░░░░░░  6,5tr  36%
 Nhà cửa      ██████████░░░░░░░░░░  4,0tr  22%
 Ngoại giao   ██████░░░░░░░░░░░░░░  2,9tr  16%
 Đi lại       ████░░░░░░░░░░░░░░░░  2,0tr  11%
 Khác         ████░░░░░░░░░░░░░░░░  2,8tr  15%
```

*9. Thác nước dòng tiền tháng (triệu)*

```
Số dư đầu    │███████████████                30
+ Lương      │               ▓▓▓▓▓▓▓▓        +15
− Sinh hoạt  │                  ░░░░░         −9
− Trả nợ     │               ░░░              −6
− Ngoại giao │              ░                 −2
Số dư cuối   │██████████████                 28
```

*10. Bản đồ nhiệt chi theo ngày trong tuần*

```
        Tuần1 Tuần2 Tuần3 Tuần4
 T2       ░     ▒     ░     ▒
 T3       ░     ░     ▓     ░
 T4       ▒     ░     ░     ░
 T5       ░     ▒     ▒     ▓
 T6       ▓     ▓     ▒     █
 T7       █     ▓     █     ▓
 CN       ▒     ▒     ▓     ▒        ░ ít  ▒  ▓  █ nhiều
```

*12. Đường dự báo số dư với mốc lớn và vùng thiếu tiền*

```
 triệu
 60 ┤                              ╭──────
 40 ┤                  ╭───────────╯
 20 ┤   ◆Tết     ╭─────╯     ◆Mua xe
  0 ┼──────╲╱────╯
-10 ┤      ▒▒ thiếu tiền (tô đỏ)
    └──┬────┬────┬────┬────┬────
     1/27  4/27  7/27 10/27  1/28
```

*13. Dư nợ giảm dần, ngày hết nợ*

```
 triệu
 600 ┤▓▓▓╲
 450 ┤▓▓▓▓▓╲
 300 ┤░░░░░░░╲
 150 ┤░░░░░░░░░╲╲
   0 ┼───────────────●──────  hết nợ 12/2031
     2027  2028  2029  2030  2031
     ▓ Nợ A   ░ Nợ B
```

**Quy ước thiết kế chung**

- **Màu có nghĩa cố định**: thu = xanh lá, chi = đỏ/cam, dư nợ/thẻ = tím hoặc đỏ đậm, dự báo = nét đứt, mốc lớn = hình thoi. Mỗi biểu đồ dùng **không quá 6 màu** danh mục, phần còn lại gộp "Khác".
- **Không chỉ dựa vào màu**: thêm nhãn, biểu tượng hoặc hoa văn (người dùng mù màu, màn hình ngoài nắng); kiểm tra đủ tương phản ở cả chế độ sáng và tối.
- **Số gọn**: trục và nhãn viết `1,5tr`, `250k`, `2,3 tỷ` thay vì số dài; tooltip mới hiện đủ `1.500.000 ₫`.
- **Trục bắt đầu từ 0** với biểu đồ cột; biểu đồ đường có thể cắt trục nhưng phải ghi rõ.
- **Trạng thái trống**: chưa đủ dữ liệu thì hiện thông báo ("Cần ít nhất 1 tháng dữ liệu để dự báo") thay vì vẽ biểu đồ rỗng/sai.
- **Dự báo luôn ghi giả định** ngay dưới biểu đồ (lãi suất, mức trích dự phòng, kịch bản đang bật).
- Biểu đồ dài (10 năm) cho phép chọn thang: 1 · 3 · 5 · 10 năm; kéo/chụm để phóng to.

**Thư viện và cách làm**

- `fl_chart` đủ cho 1, 2, 3, 4, 8, 11, 12, 13, 15, 16, 17: `BarChart`, `PieChart`, `LineChart`; mốc lớn dùng `ExtraLinesData`; **thác nước** làm bằng `BarChart` với cột có khoảng `fromY`–`toY`.
- Vẽ tay (`CustomPainter` hoặc widget lưới) cho: bản đồ nhiệt (10), đồng hồ hạn mức (6), vòng tiến độ (14), thanh tiến độ (7), cơ cấu tài sản (5). Đều đơn giản, không cần thêm thư viện.
- Mỗi biểu đồ lấy dữ liệu từ **hàm gom dữ liệu thuần** trong `core/du_lieu_bieu_do.dart` (đầu vào: danh sách giao dịch/kết quả mô phỏng; đầu ra: danh sách điểm), để test được mà không cần vẽ.

**Mở rộng (chưa nằm trong lộ trình):** biểu đồ **dòng chảy Sankey** (Thu → Ví → Chi/Trả nợ) cho một tháng; cần package riêng hoặc tự vẽ.

### 2.12. Sự kiện trong năm — MỚI

Những ngày lặp lại hằng năm (hoặc một lần) mà **thường phải chi tiền**: sinh nhật, đám giỗ, đám cưới, lễ Tết, ngày kỷ niệm. Mục tiêu: không bị bất ngờ, biết trước tháng nào tốn nhiều, và có số liệu chi cho từng sự kiện qua các năm.

**Các loại sự kiện**

| Loại | Ví dụ | Lịch | Lặp |
|---|---|---|---|
| Sinh nhật | Mẹ, vợ/chồng, con, bạn | Dương (hoặc âm, tuỳ người) | Hằng năm; hiện "sinh nhật lần thứ N" nếu biết năm sinh |
| **Đám giỗ** | Giỗ ông bà, cha mẹ | **Âm lịch** | Hằng năm; hiện "giỗ lần thứ N" nếu biết năm mất; giỗ đầu, giỗ hết tang |
| Đám cưới / hiếu / hỉ | Mừng cưới bạn, phúng viếng, đầy tháng | Dương | Một lần (có ngày cụ thể) |
| Lễ, Tết | Tết Nguyên Đán, Tết Dương lịch, Giỗ Tổ Hùng Vương, Trung thu, Vu Lan, 8/3, 20/10, 20/11, Giáng sinh | Dương hoặc **âm** | Hằng năm |
| Kỷ niệm | Ngày cưới, ngày yêu, ngày vào làm | Dương | Hằng năm |
| Khác | Họp lớp, họp họ, giỗ họ, thôi nôi | Dương/âm | Tuỳ |

Có sẵn **bộ sự kiện mẫu** (lễ, Tết phổ biến) để người dùng bấm chọn nhập vào, không phải gõ từng cái; các ngày cá nhân (sinh nhật, giỗ) tự thêm.

**Thông tin mỗi sự kiện**

- Tên, loại, **kiểu lịch (dương/âm)**, ngày – tháng, năm gốc (năm sinh/năm mất/năm cưới, để tính "lần thứ N").
- Người liên quan và quan hệ (Mẹ, Ông nội, Bạn Hùng...), ghi chú.
- **Hướng** (chi hoặc thu), **số tiền dự kiến**, ví mặc định sẽ chi.
- **Nhắc trước**: chọn các mốc 14 / 7 / 3 / 1 ngày và đúng ngày (để kịp chuẩn bị quà, đi ATM lấy tiền mặt, rút từ tài khoản sang tiền mặt).
- Lặp: hằng năm hoặc một lần.

**Gắn với tiền**

1. Số tiền dự kiến của sự kiện **tự thành dự chi** của đúng tháng/ngày đó (nhóm *ngoại giao*, hoặc *lì xì Tết*); không cần tạo thêm khoản kế hoạch trùng lặp. Dự báo (2.7), bảng theo dõi (2.6) và mô phỏng (8.2) đều tính các khoản này.
2. Khi tới ngày, nút **"Ghi chi"** mở sẵn giao dịch đã điền tên sự kiện, số tiền dự kiến, ví mặc định; giao dịch lưu `suKienId`, khớp kế hoạch nên **không bị coi là ngoài dự tính**.
3. **Gợi ý số tiền từ năm trước**: "Năm ngoái giỗ ông nội chi 2.000.000" (lấy từ giao dịch đã gắn sự kiện).
4. **Lịch sử theo sự kiện**: tổng chi qua các năm, theo từng người; sự kiện nào tốn nhất trong năm.
5. **Cảnh báo dồn dập**: tháng có tổng dự kiến sự kiện lớn hơn mức đặt (hoặc lớn hơn số dư dự báo) thì báo trước, để để dành dần (liên kết với *Mốc lớn*).
6. Chi ngoại giao phát sinh mà chưa có sự kiện nào (vd được mời đám cưới đột xuất) vẫn là "ngoài dự tính" (2.8); app gợi ý tạo sự kiện cho năm sau nếu lặp lại.

**Âm lịch — các điểm dễ sai (phải có test)**

- Đổi **âm ↔ dương** bằng hàm thuần `lich_am.dart` (tự cài thuật toán đổi âm–dương lịch Việt Nam công khai, hoặc dùng package; chọn khi làm và đối chiếu với lịch chính thức). Ngày dương của cùng một ngày giỗ **khác nhau mỗi năm**.
- **Năm âm lịch lệch năm dương lịch**: các ngày cuối năm âm (tháng Chạp) có thể rơi vào tháng 1–2 dương lịch năm sau → khi lấy sự kiện của "năm dương Y" phải xét cả năm âm Y−1 và Y.
- **Tháng thiếu** (không có ngày 30 âm): lùi về ngày cuối tháng (cho chọn).
- **Tháng nhuận**: mặc định lấy tháng thường, không nhắc thêm ở tháng nhuận; có tuỳ chọn nhắc cả hai.
- Sinh nhật **29/2 dương**: năm không nhuận dùng 28/2 (hoặc 1/3, cho chọn).

**Hiển thị**

- **Lịch tháng** (mục 2.2): mỗi ngày có chấm màu theo loại sự kiện; hiện song song **dương lịch và âm lịch**.
- **Tổng quan**: khối "Sự kiện 30 ngày tới" kèm tổng số tiền dự kiến.
- **Kế hoạch → tab Sự kiện**: danh sách theo tháng cả năm, bật/tắt từng sự kiện, lọc theo loại/người.
- **Bảng theo dõi**: sự kiện hiện thành hàng riêng ở cột tháng/ngày tương ứng.
- **Biểu đồ 17** (mục 2.11): tổng dự kiến chi cho sự kiện theo từng tháng, để thấy tháng nào "nặng".

Hình phác thảo (số liệu giả, ngày chỉ minh hoạ):

```
Sự kiện 30 ngày tới                                      Dự kiến
 05/01  [Sinh nhật] Mẹ — lần 62                         1.000.000
 18/01  [Giỗ] Ông nội — lần 5 (âm 10/12)                2.000.000
 24/01  [Cưới] Bạn Hùng (một lần)                       1.000.000
 30/01  [Tết] 30 Tết — lì xì                            3.000.000
                                                     ─────────────
                                         Tổng 30 ngày   7.000.000
                                         Tiền khả dụng dự báo đủ ✔
```

Dữ liệu và thuật toán: xem bảng `SuKien` ở mục 7, `lan_phat_sinh` và `lich_am` ở mục 6, 8.1.

### 2.13. Nhập nhanh số tiền theo nghìn đồng — MỚI (đã làm)

Mọi ô nhập tiền tính theo đơn vị **nghìn đồng**, để gõ ít phím:

| Gõ | Hiểu là | Dòng hiển thị dưới ô |
|---|---|---|
| `1` | 1.000 đ | `= 1.000 ₫` |
| `2` | 2.000 đ | `= 2.000 ₫` |
| `30` | 30.000 đ | `= 30.000 ₫` |
| `15000` | 15.000.000 đ | ô tự nhóm thành `15.000`, hiện `= 15.000.000 ₫` |
| `1,5` (hoặc `1.5` trên bàn phím số) | 1.500 đ | `= 1.500 ₫` |
| `12748,227` | 12.748.227 đ | `= 12.748.227 ₫` |

- Bên phải ô luôn có chữ **"nghìn ₫"** để nhớ đơn vị; dòng dưới ô hiện **số tiền đầy đủ** (in đậm).
- Phần sau dấu phẩy là phần lẻ dưới 1.000 đ (tối đa 3 chữ số), dùng khi cần số chính xác như sao kê ngân hàng.
- Dấu `.` gõ trên bàn phím số được tự đổi thành dấu phẩy thập phân; dấu chấm nhóm nghìn do app tự thêm.
- Ở mọi nơi khác (danh sách, tổng quan, biểu đồ có tooltip) số tiền luôn hiển thị đầy đủ `1.500.000 ₫`; riêng trục biểu đồ viết gọn `1,5tr`.
- Code: `docNghin`, `hienNghin`, `chuanHoaNhapNghin` trong `lib/core/dinh_dang.dart`; ô nhập `ONhapTien` trong `lib/widgets/chung.dart`; có test trong `test/core/dinh_dang_test.dart`.

## 3. Công nghệ

Bảng dưới là **công nghệ đang dùng trong code** (Flutter 3.50.1 / Dart 3.14). Cột cuối ghi lựa chọn đề xuất ban đầu nếu đã đổi.

| Việc | Đang dùng | Lý do | Ban đầu đề xuất |
|---|---|---|---|
| Ngôn ngữ / framework | Dart + Flutter | Một mã nguồn cho Android | — |
| Cơ sở dữ liệu | **`sqflite`** (SQLite) | Không cần bước sinh code (`build_runner`), build đơn giản; dữ liệu cá nhân nhỏ nên nạp hết vào bộ nhớ rồi tính bằng hàm thuần Dart | drift |
| Quản lý trạng thái | **`provider`** (`ChangeNotifier`) | Đủ cho một `AppState`, ít khái niệm | Riverpod |
| Biểu đồ | `fl_chart` 1.3 | Cột, donut, đường | (giữ) |
| Định dạng ngày/tiền | Tự viết (`core/dinh_dang.dart`, `core/ngay.dart`) | Không phụ thuộc `intl`, kiểm soát định dạng VN | `intl` |
| Giao diện tiếng Việt | `flutter_localizations` | Lịch chọn ngày, nút OK/Huỷ tiếng Việt | — |
| Điều hướng | `Navigator` có sẵn | Ít màn hình, không cần thư viện | go_router |
| Âm lịch | Tự cài thuật toán Hồ Ngọc Đức (`core/lich_am.dart`) | Không cần package, có test đối chiếu Tết 2023–2026 | — |
| Thông báo nhắc hạn | *chưa làm* — `flutter_local_notifications` | | (giữ) |
| Xuất file | *chưa làm* — `csv`, `excel`, `share_plus` | | (giữ) |
| Bảng theo dõi lưới | *chưa làm* — `two_dimensional_scrollables` | | (giữ) |

> Flutter 3.47+ đánh dấu `package:flutter/material.dart` là *deprecated* (chuyển sang `material_ui`), nhưng `flutter_localizations` vẫn dựa trên nó. Code đang dùng `flutter/material.dart` để có giao diện tiếng Việt; cảnh báo đã tắt trong `analysis_options.yaml`. Khi `flutter_localizations` hỗ trợ `material_ui` thì đổi import.

## 4. Chuẩn bị môi trường (Windows 11 + VS Code)

1. Cài **Git for Windows** (đã có nếu đang dùng Git Bash).
2. Tải **Flutter SDK** (bản stable) giải nén vào ví dụ `C:\dev\flutter`, thêm `C:\dev\flutter\bin` vào `PATH`.
3. Cài **Android Studio** (để lấy Android SDK, emulator, cmdline-tools). Trong SDK Manager cài: Android SDK Platform mới nhất, Command-line Tools, Platform-Tools, Emulator.
4. Chấp nhận giấy phép Android:
   ```powershell
   flutter doctor --android-licenses
   ```
5. Cài extension VS Code: **Flutter** (tự kèm **Dart**).
6. Kiểm tra mọi thứ:
   ```powershell
   flutter doctor
   ```
   Cần tick ở: Flutter, Android toolchain, VS Code. (Visual Studio chỉ cần nếu muốn chạy bản Windows desktop.)
7. Thiết bị chạy thử, chọn một:
   - **Emulator**: tạo trong Android Studio > Device Manager (bật ảo hoá CPU trong BIOS nếu máy báo lỗi).
   - **Điện thoại thật**: bật Tuỳ chọn nhà phát triển > Gỡ lỗi USB, cắm cáp, chạy `flutter devices` để kiểm tra.

## 5. Tạo project (đã làm)

Project đã được tạo trong `app/` bằng:

```powershell
flutter create --org vn.mytools --project-name money_tracker --platforms android app
cd app
flutter pub add sqflite path provider fl_chart "flutter_localizations:{sdk: flutter}"
```

Khi clone code về máy khác (chưa có thư mục `android/`), chỉ cần `build.cmd setup` — lệnh tự tạo lại phần Android mà không ghi đè code.

## 6. Cấu trúc thư mục

Cấu trúc **thực tế** trong code (phần đánh dấu *(chưa có)* là dự kiến cho các giai đoạn sau):

```
03_money_tracker/
├── CMakeLists.txt, cmake/flutter_buoc.cmake, build.cmd   # lệnh build (mục 12)
├── y-tuong-va-ke-hoach.md, README.md
└── app/
    ├── pubspec.yaml, analysis_options.yaml
    ├── android/                        # do flutter create sinh ra
    ├── test/                           # không đóng gói vào APK
    │   ├── core/*_test.dart            # 36 test hàm thuần
    │   └── widget_test.dart            # 3 test chạy cả app với kho trong bộ nhớ
    └── lib/
        ├── main.dart                   # mở SQLite rồi chạy app
        ├── app.dart                    # MaterialApp, theme sáng/tối, tiếng Việt, 5 tab
        ├── thong_tin_app.dart          # tên app, phiên bản, tác giả
        ├── core/                       # HÀM THUẦN, có test
        │   ├── ngay.dart               # tiện ích ngày, cộng tháng lùi cuối tháng
        │   ├── thoi_gian.dart          # kỳ ngày/tuần/tháng/quý/năm
        │   ├── dinh_dang.dart          # định dạng tiền, nhập theo nghìn
        │   ├── so_du_vi.dart           # số dư ví, tài sản ròng, số còn nợ
        │   ├── lich_am.dart            # âm ↔ dương lịch
        │   ├── lan_phat_sinh.dart      # khoản kế hoạch + sự kiện → các ngày xảy ra
        │   ├── thong_ke.dart           # thu chi theo kỳ/danh mục, dự chi, ngoài dự tính
        │   └── mo_phong.dart           # mô phỏng trả nợ + bài toán ngược (gộp tim_nguoc)
        ├── data/
        │   ├── models.dart             # Vi, DanhMuc, GiaoDich, No, KhoanKeHoach, SuKien
        │   ├── kho.dart                # KhoSqlite (máy thật) + KhoBoNho (test)
        │   └── du_lieu_mac_dinh.dart   # danh mục, ví, lễ Tết mẫu
        ├── state/app_state.dart        # ChangeNotifier giữ dữ liệu, ghi xuống kho
        ├── widgets/
        │   ├── chung.dart              # ô nhập tiền, chọn kỳ, thanh tiến độ...
        │   ├── bieu_do.dart            # cột thu/chi, donut, đường
        │   └── bieu_tuong.dart         # icon, màu cố định
        └── features/
            ├── tong_quan/              # tài sản ròng, thẻ ví, kỳ, biểu đồ, sắp tới
            ├── giao_dich/              # danh sách + form 4 loại
            ├── vi/                     # danh sách, form (kể cả thẻ tín dụng), chi tiết
            ├── no/                     # mình nợ / nợ mình, ghi trả, vay thêm
            ├── ke_hoach/               # dự chi, khoản thu–chi dự kiến
            ├── su_kien/                # sự kiện năm, âm lịch, "Ghi chi"
            ├── phan_tich/              # ngoài dự tính, kịch bản trả nợ
            ├── cai_dat/                # ví, danh mục, giới thiệu
            ├── theo_doi/               # (chưa có) bảng lưới tuần/tháng/năm
            └── du_bao/                 # (chưa có) dự báo số dư dài hạn, mốc lớn
```

## 6b. Cấu trúc thư mục đề xuất ban đầu (tham khảo)

```
app/lib/
├── main.dart
├── app.dart                    # MaterialApp, theme, router
├── data/
│   ├── database.dart           # drift: bảng + truy vấn
│   ├── repositories/           # viRepo, giaoDichRepo, noRepo, keHoachRepo, suKienRepo, mocLonRepo, kichBanRepo
│   └── models/                 # lớp dữ liệu
├── features/
│   ├── tong_quan/              # trang chủ, chọn mốc thời gian, biểu đồ
│   ├── giao_dich/              # danh sách, thêm/sửa (thu, chi, chuyển ví, điều chỉnh)
│   ├── vi/                     # danh sách ví, chi tiết ví, thẻ tín dụng, chuyển tiền
│   ├── no/                     # danh sách nợ, chi tiết, ghi trả nợ
│   ├── ke_hoach/               # khoản kế hoạch thu/chi, dự chi, mốc lớn
│   ├── su_kien/                # sinh nhật, đám giỗ, cưới, lễ Tết; lịch dương + âm; ghi chi
│   ├── theo_doi/               # bảng theo dõi tuần/tháng/năm
│   ├── thong_ke/               # khoản ngoài dự tính, so sánh kỳ
│   ├── du_bao/                 # biểu đồ dự báo, ngày hết nợ, mốc lớn
│   ├── kich_ban/               # tạo/chạy/so sánh kịch bản, bài toán ngược
│   └── cai_dat/                # danh mục, sao lưu, giao diện
├── core/
│   ├── thoi_gian.dart          # đầu/cuối tuần, tháng, quý, năm
│   ├── so_du_vi.dart           # số dư từng ví, tiền khả dụng, tài sản ròng (hàm thuần)
│   ├── lan_phat_sinh.dart      # khoản kế hoạch + sự kiện → các ngày xảy ra trong khoảng
│   ├── lich_am.dart            # đổi âm lịch ↔ dương lịch (hàm thuần)
│   ├── mo_phong.dart           # mô phỏng dòng tiền + dư nợ theo tháng (hàm thuần)
│   ├── tim_nguoc.dart          # bài toán ngược: cần thu nhập bao nhiêu
│   ├── du_lieu_bieu_do.dart    # gom dữ liệu cho từng biểu đồ (hàm thuần)
│   ├── dinh_dang.dart          # định dạng tiền, ngày
│   └── thong_bao.dart          # nhắc hạn
└── widgets/                    # thành phần dùng chung
    └── bieu_do/                # các biểu đồ tái sử dụng (cột, donut, thác nước, heatmap, đồng hồ...)
```

`lan_phat_sinh.dart`, `mo_phong.dart`, `tim_nguoc.dart` là **hàm thuần Dart, không phụ thuộc giao diện/CSDL**, để chạy `flutter test` kiểm tra bằng số liệu mẫu.

## 7. Mô hình dữ liệu

```
DanhMuc
  id, ten, huong (tang|giam), bieuTuong, mau

Vi
  id, ten, loai (tienMat|taiKhoan|theTinDung|viDienTu),
  soDuBanDau (int; thẻ tín dụng là số âm = dư nợ ban đầu),
  hanMucTin (int?), ngaySaoKe (1-31)?, ngayHanThanhToan (1-31)?,   # chỉ thẻ tín dụng
  laiSuatNam (double?), phiThuongNien (int?),                      # chỉ thẻ tín dụng
  luuTru (bool), ghiChu

KhoanKeHoach                     # thay cho KhoanDinhKy và NganSach
  id, ten, huong (thu|chi),
  nhom (luong|thuong|liXiNhan|liXiTet|ngoaiGiao|sinhHoat|traNo|tietKiem|khac),
  danhMucId -> DanhMuc?, soTien (int),
  chuKy (ngay|tuan|thang|quy|nam|motLan),
  ngayBatDau, ngayKetThuc?,
  ngayTrongKy,                   # ngày trong tháng / thứ trong tuần / tháng+ngày trong năm
  tuSinhGiaoDich (bool), ghiChu

GiaoDich
  id, loai (tang|giam|chuyen|dieuChinh), soTien (int), ngay (date),
  viId -> Vi,                            # ví chính: nhận (tang) / chi (giam) / nguồn (chuyen)
  viDichId -> Vi?, phi (int?),           # chỉ khi loai = chuyen (phí tách thành chi)
  danhMucId -> DanhMuc?, ghiChu,         # chuyen / dieuChinh không cần danh mục
  khoanKeHoachId -> KhoanKeHoach?,       # khớp kế hoạch nào
  suKienId -> SuKien?,                   # chi/thu cho sự kiện nào (giỗ, sinh nhật...)
  ngoaiKeHoach (bool),                   # cờ "ngoài dự tính"
  noId -> No?, vaiTroNo (vayThem|traNo)?, thanhToanNoId -> ThanhToanNo?

No
  id, ten, loai (diVay|choVay), doiTac, soTienGoc (int),
  ngayVay, hanTra (date?), laiSuatNam (double?),
  kieuTra (motLan|traGop|tuyY), soTienTraToiThieu (int?), ngayTraTrongThang?,
  trangThai (dangNo|tatToan)

ThanhToanNo
  id, noId -> No, ngay, soTien (int), ghiChu

MocLon                           # các mốc cần nhiều tiền
  id, ten, ngay, soTienCan (int), uuTien, soTienDaDanh (int), ghiChu

SuKien                           # sinh nhật, giỗ, cưới, lễ Tết, kỷ niệm
  id, ten, loai (sinhNhat|damGio|damCuoiHieu|leTet|kyNiem|khac),
  kieuLich (duong|am), ngay (1-31), thang (1-12),
  thangNhuan (bool?),            # chỉ lịch âm: ngày thuộc tháng nhuận
  namGoc (int?),                 # năm sinh / năm mất / năm cưới -> tính "lần thứ N"
  lap (hangNam|motLan), ngayMotLan (date?),   # motLan: ngày dương lịch cụ thể
  nguoiLienQuan, quanHe,
  huong (chi|thu), nhom (ngoaiGiao|liXiTet|khac),
  soTienDuKien (int?), viMacDinhId -> Vi?,
  nhacTruoc (danh sách số ngày, vd 14,7,1,0),
  quyTacThangThieu (lùiCuốiTháng|bỏ), quyTacNhuan (thangThuong|ca2), quyTac29Thang2 (28|1thang3),
  batTat (bool), ghiChu

KichBan
  id, ten, ghiChu, ngayTao

DieuChinhKichBan
  id, kichBanId -> KichBan,
  loai (tangThu|giamChi|traThemNo|thuMotLan|chiMotLan|doiLaiSuat),
  doiTuong,                      # khoanKeHoachId | noId | nhom
  kieuGiaTri (soTien|phanTram), giaTri, tuNgay, denNgay?
```

Ghi chú:

- **Số dư một ví** = `soDuBanDau` + tổng `tang` vào ví − tổng `giam` từ ví + tổng `chuyen` **đến** ví − tổng `chuyen` **đi** khỏi ví − tổng `phi` các lần chuyển đi + tổng `dieuChinh` (có dấu). Với thẻ tín dụng số dư âm: dư nợ = −số dư. Giao dịch `dieuChinh` có thể nhập số dư thực tế, app tự tính chênh lệch có dấu.
- **Tài sản ròng** = Σ số dư mọi ví (thẻ đã là số âm) − nợ vay còn lại + tiền cho vay còn thu. Số dư luôn **tính từ giao dịch**, không lưu cứng, để sửa/xoá giao dịch cũ không làm lệch.
- Số còn nợ = gốc + lãi đã tính − tổng đã trả.
- Dự chi/ngân sách của một kỳ **không lưu riêng**: tính ra từ `KhoanKeHoach` bằng `lan_phat_sinh.dart`.
- **Ngoài dự tính** = (`ngoaiKeHoach = true`) hoặc (giao dịch chi không có `khoanKeHoachId`), cộng thêm phần chi vượt dự chi theo danh mục.
- Truy vấn mẫu cho một kỳ:
  ```sql
  SELECT loai, SUM(so_tien) AS tong
  FROM giao_dich
  WHERE ngay >= :dauKy AND ngay < :dauKySau
  GROUP BY loai;
  ```

## 8. Thuật toán dự báo và kịch bản

### 8.1. Sinh lần xảy ra của khoản kế hoạch

`List<DateTime> cacNgayPhatSinh(KhoanKeHoach k, DateTime tu, DateTime den)` — trả về các ngày khoản đó xảy ra trong `[tu, den)`. Xử lý: ngày 31 ở tháng chỉ có 30 ngày (lùi về ngày cuối tháng), năm nhuận, chu kỳ tuần theo thứ, khoản một lần, ngày kết thúc. Mọi con số dự chi/thu theo ngày-tuần-tháng-năm đều tính từ hàm này nên nhất quán.

Hàm cũng nhận **sự kiện** (`SuKien`): với lịch dương lấy thẳng ngày–tháng; với **lịch âm** gọi `lich_am.dart` đổi từng năm âm lịch liên quan (Y−1, Y, Y+1) sang ngày dương rồi lọc theo `[tu, den)`, áp dụng quy tắc tháng thiếu/nhuận. Kết quả mỗi lần xảy ra gồm ngày dương, tên sự kiện, số tiền dự kiến, "lần thứ N". Nhờ đó dự chi, bảng theo dõi, dự báo và nhắc nhở dùng chung một nguồn.

### 8.2. Mô phỏng theo tháng

Bắt đầu từ tháng hiện tại với số dư thật và dư nợ thật. Mỗi tháng:

1. `thu` = tổng các khoản thu kế hoạch trong tháng (+ điều chỉnh kịch bản).
2. `chi` = tổng các khoản chi kế hoạch + chi dự kiến cho **sự kiện** trong tháng + **trích dự phòng ngoài kế hoạch** (trung bình 6–12 tháng gần nhất, bật/tắt được) + mốc lớn rơi vào tháng.
3. Mỗi khoản nợ: cộng lãi `dư nợ × lãiNăm / 12`, trừ khoản trả tối thiểu.
   **Thẻ tín dụng** xử lý như khoản nợ vòng: chi bằng thẻ trong tháng làm tăng dư nợ thẻ; tới ngày đến hạn trả **đủ sao kê** (mặc định) hoặc **tối thiểu** (kịch bản); phần chưa trả chịu lãi suất thẻ. Khoản trả thẻ lấy từ tiền khả dụng.
4. `thặngDư = thu − chi − tổng trả tối thiểu`. Nếu > 0 và còn nợ → đem trả thêm theo chiến lược (8.3); nếu < 0 → số dư giảm, ghi cảnh báo.
5. Lưu một dòng: tháng, thu, chi, trả nợ, dư nợ từng khoản, số dư tiền.

Mô phỏng theo dõi **một quỹ tiền khả dụng chung** (tiền mặt + tài khoản + ví điện tử); chuyển ví nội bộ không làm đổi quỹ này nên bỏ qua, chỉ phí chuyển và thẻ tín dụng mới ảnh hưởng. Số dư ban đầu lấy từ số dư thật từng ví tại thời điểm chạy.

Dừng khi hết nợ hoặc tới giới hạn (vd 50 năm). Kết quả: ngày hết nợ từng khoản và tất cả, tổng lãi, tháng số dư thấp nhất (âm = thiếu tiền), mốc lớn đủ/thiếu.

```dart
class DongThang {
  final DateTime thang;
  final int thu, chi, traNo, soDu;
  final Map<int, int> duNoTheoKhoan; // noId -> dư nợ cuối tháng
}

class KetQuaMoPhong {
  final List<DongThang> cacThang;
  final DateTime? ngayHetNo;   // null nếu không bao giờ hết trong giới hạn
  final int tongLai;
  final int soDuThapNhat;
}

KetQuaMoPhong moPhong(BoDuLieu d, List<DieuChinh> dieuChinh,
    {ChienLuoc chienLuoc = ChienLuoc.laiCaoTruoc, int soThangToiDa = 600});
```

### 8.3. Chiến lược trả thêm

- **Lãi cao trước** (avalanche): tổng lãi thấp nhất — mặc định.
- **Nợ nhỏ trước** (snowball): hết từng khoản nhanh, dễ giữ động lực.
- **Theo thứ tự tự chọn.**

Trang dự báo cho so sánh ngày hết nợ và tổng lãi giữa các chiến lược.

### 8.4. Bài toán ngược: cần thu nhập bao nhiêu

*"Muốn hết nợ trước ngày T thì từ tháng M cần tăng thu nhập thêm bao nhiêu mỗi tháng?"*

Hàm `moPhong` đơn điệu theo mức tăng thu nhập (tăng nhiều thì hết nợ sớm hơn), nên dùng **tìm kiếm nhị phân** trên mức tăng `x`:

```dart
/// Trả về số tiền tăng thu nhập/tháng nhỏ nhất để hết nợ không muộn hơn mucTieu.
/// null nếu cặp (mục tiêu, trần) không đạt được.
int? timTangThuNhapCan(BoDuLieu d, DateTime mucTieu, DateTime tuThang,
    {int tran = 500000000}) {
  bool dat(int x) {
    final kq = moPhong(d, [DieuChinh.tangThu(x, tu: tuThang)]);
    return kq.ngayHetNo != null && !kq.ngayHetNo!.isAfter(mucTieu);
  }
  if (!dat(tran)) return null;
  var thap = 0, cao = tran;
  while (cao - thap > 1000) {          // sai số 1.000 đ
    final giua = (thap + cao) ~/ 2;
    if (dat(giua)) { cao = giua; } else { thap = giua; }
  }
  return cao;
}
```

Biến thể dùng cùng khung: tìm **số tiền trả thêm mỗi tháng**, tìm **% giảm chi cần thiết**, hoặc đảo lại "với mức dư X thì ngày hết nợ là bao giờ" (chỉ cần gọi `moPhong`).

Kết quả hiển thị: *"Để hết nợ trước 12/2031 cần thu nhập thực nhận tăng thêm ≈ A đ/tháng từ tháng M; tức thu nhập hiện tại B → cần C."* Kèm ghi chú: thu nhập tính theo số **thực nhận** (sau thuế, bảo hiểm); thuế TNCN lũy tiến chưa tự tính ở bản đầu.

### 8.5. Công thức kiểm tra nhanh (một khoản, trả đều hằng tháng)

Với gốc `P`, lãi tháng `r = lãiNăm/12`, `n` tháng:

```
PMT = P × r / (1 − (1 + r)^−n)
```

Ví dụ P = 600.000.000, lãi 10%/năm, n = 60 → PMT ≈ 12.748.227 đ/tháng (đã tính thử). Dùng làm **test đối chiếu** cho `moPhong` khi chỉ có một khoản nợ, không thu chi khác.

## 9. Màn hình

Thanh điều hướng dưới: **Tổng quan · Giao dịch · Nợ · Kế hoạch · Phân tích**. Cài đặt nằm ở icon góc trên.

1. **Tổng quan**: thẻ **tài sản ròng**, hàng thẻ **số dư từng ví** (tiền mặt, tài khoản, thẻ tín dụng hiện dư nợ + hạn mức còn lại; chạm vào ví để xem lịch sử, nút *Chuyển tiền*, *Điều chỉnh số dư*), chọn mốc thời gian, tổng tăng/giảm, biểu đồ, giao dịch gần nhất, "hôm nay còn được chi X", cảnh báo nợ sắp đến hạn, mốc lớn và **sự kiện sắp tới** (kèm số tiền dự kiến).
2. **Thêm giao dịch** (nút `+` nổi): bốn tab **Chi | Thu | Chuyển | Điều chỉnh**. Chi/Thu: chọn ví (nhớ ví dùng gần nhất), bàn phím số, danh mục dạng lưới, ngày, gắn khoản kế hoạch (nếu có), công tắc **Ngoài kế hoạch**, ghi chú. Chuyển: ví nguồn → ví đích, số tiền, phí; có nút tắt "Rút ATM", "Trả thẻ tín dụng". Điều chỉnh: nhập số dư thực tế, app hiện chênh lệch. Nhập xong quay về ngay.
3. **Giao dịch**: nhóm theo ngày, vuốt để xoá, bộ lọc.
4. **Nợ**: hai tab *Mình nợ* / *Nợ mình*; thanh tiến độ trả; chi tiết có lịch sử trả, ngày dự kiến hết nợ, nút "Ghi trả nợ".
5. **Kế hoạch**: tab *Thu* (lương, thưởng, lì xì) · *Chi* (dự chi, ngoại giao, Tết) · *Mốc lớn* · *Sự kiện* (danh sách theo tháng cả năm, thêm/sửa sự kiện, nút "Ghi chi").
6. **Phân tích** (tab con):
   - *Bảng theo dõi* (tuần/tháng/năm)
   - *Ngoài dự tính* (thống kê kỳ vừa qua)
   - *Dự báo* (biểu đồ số dư/dư nợ, ngày hết nợ, mốc lớn)
   - *Kịch bản* (danh sách kịch bản, so sánh, máy tính ngược "muốn hết nợ sau N năm")
7. **Cài đặt**: danh mục, ngày Tết các năm, trích dự phòng, xuất/nhập dữ liệu, giao diện, nhắc nhở, PIN.

## 10. Lộ trình triển khai

| Giai đoạn | Nội dung | Kết quả kiểm được | Ước tính* |
|---|---|---|---|
| **0. Chuẩn bị** | Cài môi trường, `flutter doctor` xanh, chạy app mẫu | App mẫu chạy | 0,5–1 ngày |
| **1. Ví + Giao dịch** | CSDL, **Vi** (tiền mặt/tài khoản/thẻ tín dụng), DanhMuc + GiaoDich 4 loại (thu, chi, chuyển, điều chỉnh), `so_du_vi.dart`, danh sách theo ngày, danh mục mặc định | Chạy đúng ví dụ 6 bước ở 2.1; tắt mở app còn dữ liệu | 5–7 ngày |
| **2. Mốc thời gian** | `thoi_gian.dart`, trang tổng quan, ngày/tuần/tháng/quý/năm, biểu đồ, lịch tháng | Số liệu đúng với tính tay | 3–4 ngày |
| **3. Nợ + thẻ tín dụng** | No + ThanhToanNo, danh sách/chi tiết, ghi vay/trả nợ từ ví, nhắc hạn, tính lãi; thẻ tín dụng: ngày sao kê, hạn thanh toán, hạn mức, cảnh báo | Số còn nợ khớp, quá hạn tô đỏ, nhắc trả thẻ đúng ngày | 5–6 ngày |
| **4. Kế hoạch thu/chi + dự chi** | KhoanKeHoach, `lan_phat_sinh.dart`, màn Kế hoạch, dự chi ngày/tuần/tháng/năm, "còn được chi hôm nay", gắn giao dịch ↔ kế hoạch, cờ ngoài kế hoạch | Dự chi tháng 2 khác tháng 1 đúng số ngày | 5–7 ngày |
| **4b. Sự kiện trong năm** | SuKien, `lich_am.dart` (đổi âm ↔ dương), sinh lần xảy ra cho sự kiện, bộ sự kiện mẫu, tab Sự kiện, lịch tháng dương + âm, gợi ý số tiền năm trước, nút "Ghi chi", biểu đồ 17 | Giỗ âm lịch ra đúng ngày dương từng năm; sự kiện thành dự chi đúng tháng | 4–6 ngày |
| **5. Bảng theo dõi + thống kê ngoài dự tính** | Bảng lưới tuần/tháng/năm, màu theo mức dùng, xuất Excel; màn Ngoài dự tính, gợi ý quỹ dự phòng | Bảng khớp tổng ở Tổng quan | 5–7 ngày |
| **6. Dự báo & mốc lớn** | MocLon, `mo_phong.dart`, ngày hết nợ, biểu đồ dự báo, chiến lược trả nợ | Khớp công thức PMT (8.5); mốc thiếu/đủ đúng | 5–7 ngày |
| **7. Kịch bản** | KichBan + điều chỉnh, so sánh với hiện tại, `tim_nguoc.dart` (bài toán ngược) | "Hết nợ sau N năm cần tăng thu nhập X" khớp mô phỏng lại với X | 4–6 ngày |
| **8. Nhắc nhở** | Thông báo hạn nợ, khoản kế hoạch, mốc lớn, nhắc nhập hằng ngày | Nhận thông báo đúng giờ | 2–3 ngày |
| **9. Tiện ích** | Xuất/nhập CSV + JSON, sao lưu, chế độ tối, PIN/vân tay | Khôi phục được từ file | 3–4 ngày |
| **10. Hoàn thiện** | Test, sửa lỗi, icon + tên app, build APK | APK cài được lên điện thoại | 2–3 ngày |

\* Cho người làm một mình, vài giờ mỗi ngày; chỉ để tham khảo.

**Gợi ý thứ tự dùng thật**: sau giai đoạn 1–2 đã dùng được hằng ngày. Nên làm xong 1–5 và **nhập dữ liệu thật 1–3 tháng** rồi mới tin vào dự báo (giai đoạn 6–7), vì khoản ngoài dự tính và mức chi thực tế cần dữ liệu lịch sử.

## 11. Kiểm thử

- **Unit test** (`flutter test`) cho phần tính toán thuần:
  - `so_du_vi`: chạy lại chuỗi 6 bước ở mục 2.1, kỳ vọng cuối cùng Tiền mặt 4.850.000, Tài khoản 38.000.000, Thẻ dư nợ 0, tài sản ròng 42.850.000; chuyển ví không đổi tài sản ròng (chỉ phí làm giảm); chuyển nhầm cùng một ví bị từ chối; sửa/xoá giao dịch cũ thì số dư tính lại đúng; điều chỉnh số dư ra đúng chênh lệch.
  - `lich_am`: đổi qua lại âm ↔ dương cho kết quả khớp (đổi đi rồi đổi về ra đúng ngày cũ) với nhiều năm; mùng 1 Tết các năm gần đây (vd 2024, 2025, 2026) khớp lịch chính thức — **đối chiếu với lịch in/lịch của nhà nước, không đoán**; ngày 30 âm ở tháng thiếu lùi về ngày cuối tháng; tháng nhuận; ngày âm tháng Chạp rơi sang tháng 1–2 dương năm sau vẫn được tính vào năm âm đúng.
  - Sự kiện: giỗ âm lịch trả đúng ngày dương mỗi năm; sinh nhật 29/2 ở năm không nhuận; "lần thứ N" đúng; sự kiện một lần chỉ xảy ra một lần; nhắc trước tính đúng ngày.
  - `du_lieu_bieu_do`: tổng các lát donut bằng tổng chi; danh mục vượt 6 thì gộp "Khác" mà tổng không đổi; thác nước: số dư đầu + các bước = số dư cuối; kỳ không có dữ liệu trả danh sách rỗng (hiện trạng thái trống).
  - `lan_phat_sinh`: tháng 28/29/30/31 ngày, ngày 31 lùi về cuối tháng, năm nhuận, chu kỳ tuần, khoản một lần, biên 00:00 ngày đầu kỳ.
  - `mo_phong`: một khoản nợ không thu chi khác phải ra đúng PMT (12.748.227 ± vài đồng làm tròn); không có nợ thì chỉ có dòng tiền; số dư âm sinh cảnh báo.
  - `tim_nguoc`: lấy `x` tìm được, chạy lại `moPhong` phải hết nợ không muộn hơn mục tiêu, còn `x − 1.000` thì muộn hơn.
  - Thống kê ngoài dự tính: cờ, giao dịch không khớp kế hoạch, phần vượt dự chi.
- **Widget test** cho màn thêm giao dịch (nhập số, chọn danh mục, lưu).
- Chạy thử thực tế trên điện thoại thật ít nhất một tháng với dữ liệu thật trước khi coi là xong.

## 12. Build bằng CMake và cài lên điện thoại

CMake chỉ đóng vai trò "menu lệnh": mỗi target gọi một lệnh Flutter (`cmake/flutter_buoc.cmake`), dùng generator **Ninja**. Gõ ở thư mục gốc `03_money_tracker`:

```powershell
.\build.cmd              # build APK + bản Windows (release) -> dist\
.\build.cmd apk          # chỉ APK   -> dist\QuanLyTien-0.1.0-release.apk
.\build.cmd windows      # chỉ Windows -> dist\QuanLyTien-0.1.0-windows\money_tracker.exe (+ file .zip)
.\build.cmd run_windows  # chạy thử ngay trên máy tính
.\build.cmd check        # flutter analyze + flutter test
.\build.cmd check apk    # kiểm tra rồi build
.\build.cmd run_app      # chạy trên điện thoại/emulator đang cắm (hot reload)
.\build.cmd help         # xem tất cả lệnh
```

Hoặc gọi CMake trực tiếp:

```powershell
cmake -S . -B build -G Ninja
cmake --build build --target apk
```

| Target | Việc |
|---|---|
| `apk` (mặc định) | `flutter build apk --release`, chép vào `dist\` |
| `apk_debug` | APK debug |
| `windows` (mặc định) | `flutter build windows --release`, chép thư mục chạy được + nén `.zip` vào `dist\` |
| `run_windows` | `flutter run -d windows` |
| `setup` | tạo `android/` nếu thiếu, `pub get` |
| `pub_get`, `analyze`, `run_tests`, `check` | tải thư viện, kiểm tra code, chạy test |
| `run_app` | `flutter run` |
| `flutter_clean`, `doctor` | dọn build, kiểm tra môi trường |

- CMake tìm Flutter theo thứ tự: `PATH` → `%FLUTTER_ROOT%\bin` → `C:\dev\flutter\bin`. Đổi bằng `-DFLUTTER_EXE=...`; nếu đổi chỗ cài thì chạy `.\build.cmd reconfigure`.
- **File test không nằm trong APK**: Flutter chỉ đóng gói code trong `lib/` mà `main.dart` dùng tới; `test/` chỉ chạy khi gõ `check`/`run_tests`. Target `apk` không chạy test (muốn chắc thì dùng `build.cmd check apk`).
- APK release hiện ký bằng khoá debug của Flutter (cài trực tiếp được). Nếu đưa lên Google Play thì cần keystore riêng và `flutter build appbundle`.
- Cần **Android SDK** (mục 4, bước 3–4) mới build được APK; bản Windows cần **Visual Studio Build Tools 2022** với workload "Desktop development with C++"; `check` thì không cần cả hai.
- Máy hiện tại đã cài (03/12/2026): Android SDK ở `%LOCALAPPDATA%\Android\Sdk` (cài bằng Android CLI mới — lệnh `android sdk install ...` thay cho `sdkmanager`), JDK 21, VS Build Tools 2022 17.14 (cài bằng `winget install Microsoft.VisualStudio.2022.BuildTools`).
- Bản Windows dùng SQLite qua FFI (`sqflite_common_ffi`; `package:sqlite3` 3.x tự kèm thư viện SQLite), dữ liệu nằm ở `%APPDATA%\QuanLyTien\money_tracker.db` — **khác dữ liệu trên điện thoại** (hai nơi không đồng bộ).

Cài lên điện thoại: chép file `.apk` trong `dist\` sang máy, mở để cài (cho phép cài từ nguồn không xác định).
Chạy trên Windows: mở `dist\QuanLyTien-<phiên bản>-windows\money_tracker.exe`; gửi cho máy khác thì gửi file `.zip`, giải nén rồi chạy (cả thư mục, không chỉ file .exe).

## 13. Lưu ý

- **Tiền dùng `int`** (đơn vị đồng). Không dùng `double` cho số tiền; lãi tính bằng `double` rồi làm tròn về `int` ở mỗi tháng, ghi rõ quy tắc làm tròn.
- **Thẻ tín dụng** lưu số dư là số **âm** (dư nợ); khi hiển thị đổi thành "Dư nợ 4.000.000". Giao dịch **chuyển ví** là một bản ghi duy nhất (không tách hai bản ghi thu và chi), để không bị lệch khi sửa/xoá một nửa.
- **Ngày** lưu dạng ngày (không kèm múi giờ) hoặc ISO `yyyy-MM-dd` để tránh lệch ngày khi so sánh theo kỳ.
- Dự báo chỉ là **ước tính** dựa trên giả định: thu nhập theo kế hoạch, lãi suất không đổi (trừ khi kịch bản đổi), mức trích dự phòng bằng trung bình quá khứ. App nên ghi rõ giả định ngay trên màn dự báo.
- Thu nhập trong kịch bản là số **thực nhận**; chưa tự tính thuế TNCN/bảo hiểm (có thể thêm ở bản sau).
- Dữ liệu tài chính cá nhân: không đưa file sao lưu thật lên repo công khai; thêm `*.db`, `*.csv`, `*.xlsx` sao lưu vào `.gitignore`.
- Android 13 trở lên cần xin quyền thông báo (`POST_NOTIFICATIONS`); nhắc đúng giờ cần quyền báo thức chính xác (`SCHEDULE_EXACT_ALARM`), kiểm tra khi làm giai đoạn 8.
- Làm theo thứ tự giai đoạn, xong giai đoạn nào chạy thử giai đoạn đó rồi mới sang tiếp.

## 14. Tình trạng (03/12/2026)

**Đã làm và có test** (`.\build.cmd check`: `flutter analyze` sạch, 39/39 test qua):

| Phần | Nội dung |
|---|---|
| Ví (2.0) | Tiền mặt, tài khoản, thẻ tín dụng (hạn mức, ngày sao kê, hạn thanh toán, lãi), ví điện tử; lưu trữ ví; tài sản ròng, tiền khả dụng, dư nợ thẻ |
| Giao dịch (2.1) | Thu, Chi, Chuyển (rút ATM, trả thẻ, phí), Điều chỉnh số dư (nhập số thực tế); cờ "ngoài kế hoạch"; danh sách theo tháng/tuần/năm, lọc |
| Mốc thời gian (2.2) | Ngày / tuần / tháng / quý / năm, so kỳ trước |
| Nợ (2.3) | Đi vay / cho vay, ghi tiền vào ví lúc vay, ghi trả/thu nợ từ ví, tiền lãi tách thành khoản chi, vay thêm, tự tất toán, quá hạn tô đỏ |
| Kế hoạch (2.4, 2.5) | Khoản thu/chi dự kiến theo chu kỳ ngày–tuần–tháng–quý–năm–một lần; dự chi vs thực tế theo danh mục; "mỗi ngày còn được chi" |
| Ngoài dự tính (2.8) | Có cờ, danh mục không có kế hoạch, chi vượt; top 5; gợi ý quỹ dự phòng (trung bình 6 tháng) |
| Kịch bản (2.9, 8) | Bao giờ hết nợ, tổng lãi, lãi cao trước / nợ nhỏ trước, tăng thu nhập từ tháng X, **muốn hết nợ sau N năm cần dành/thu nhập bao nhiêu**, bảng 1–10 năm, biểu đồ dư nợ |
| Biểu đồ (2.11) | Số 1 (cột thu/chi), 2 (donut + xếp hạng), 6 (thanh hạn mức thẻ), 7 (thanh tiến độ dự chi), 13/15 (đường dư nợ hiện tại vs kịch bản), 16 (bảng thu nhập cần theo số năm) |
| Sự kiện (2.12) | Sinh nhật, giỗ âm lịch, cưới, lễ Tết, kỷ niệm; lần thứ N; bộ lễ Tết mẫu; tự vào dự chi; nút "Ghi chi"; sự kiện đã qua chưa ghi; gợi ý số tiền năm trước |
| Nhập nhanh (2.13) | Ô tiền theo nghìn đồng |
| Build (12) | CMake + Ninja qua `build.cmd` |

**Cập nhật 04/12/2026:** Tổng quan = Mục tiêu (hình mặc định `con_be.gif`, nút ‹ › duyệt hình trong `assets/images/`) + hàng thẻ ví có ô "Thêm ví" + thu/chi theo kỳ + sắp tới. Không hiện tài sản ròng/tiền khả dụng/nợ vay ở Tổng quan.

**Chưa làm** (theo lộ trình mục 10): bảng theo dõi dạng lưới + xuất Excel (2.6), mốc lớn và dự báo số dư dài hạn (2.7), thông báo nhắc hạn (giai đoạn 8), sao lưu/khôi phục CSV-JSON, PIN (giai đoạn 9), các biểu đồ 3–5, 8–12, 14, 17.

**Build (03/12/2026):** đã build được `dist\QuanLyTien-0.1.0-release.apk` (57,8 MB) và bản Windows `dist\QuanLyTien-0.1.0-windows\money_tracker.exe` (+ `.zip` 13 MB). Bản Windows đã mở thử: cửa sổ "Quản lý tiền" chạy, tạo CSDL ở `%APPDATA%\QuanLyTien`. **APK chưa cài thử trên điện thoại thật.**

## 15. Ý tưởng mở rộng (sau này)

- Đối chiếu sao kê ngân hàng/thẻ (nhập CSV sao kê, tự khớp giao dịch, báo giao dịch lệch).
- Ví ngoại tệ, vàng, tiết kiệm có kỳ hạn (số dư kèm lãi tích luỹ).
- Chụp ảnh hoá đơn gắn vào giao dịch.
- Đồng bộ lên Google Drive.
- Widget màn hình chính: nút thêm nhanh và số dư.
- Nhập nhanh bằng giọng nói ("ăn sáng 30 nghìn").
- Tính thuế TNCN lũy tiến khi mô phỏng tăng lương (từ lương gross ra net).
- Kịch bản lạm phát (chi tăng theo năm), kịch bản mất/giảm thu nhập (chạy thử "nếu nghỉ việc 3 tháng thì quỹ dự phòng đủ không").
- Nhập danh sách ngoại giao theo sự kiện (đám cưới của ai, ngày nào, mừng bao nhiêu) rồi gom vào dự chi tự động.
