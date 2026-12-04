# Quản lý tiền (Money Tracker)

App Android quản lý tiền cá nhân, viết bằng Flutter/Dart: thu chi hằng ngày, nhiều ví (tiền mặt, tài khoản, thẻ tín dụng), nợ, kế hoạch thu chi, sự kiện trong năm (sinh nhật, giỗ âm lịch...), thống kê ngoài dự tính, kịch bản trả nợ ("muốn 5 năm hết nợ cần thu nhập bao nhiêu").

**Tác giả:** Hoang Nguyen — hoangmechatronics@gmail.com
**Cộng tác:** Claude (Anthropic)

Ý tưởng, thiết kế, lộ trình và tình trạng: [y-tuong-va-ke-hoach.md](y-tuong-va-ke-hoach.md).

## Cần có

- Flutter SDK (stable) — đang dùng 3.50.1, cài ở `C:\dev\flutter`
- Android SDK — chỉ cần khi build APK
- Visual Studio Build Tools 2022 (workload C++) — chỉ cần khi build bản Windows
- CMake ≥ 3.21 và Ninja trong `PATH`

## Build

```powershell
.\build.cmd              # APK + bản Windows -> dist\
.\build.cmd apk          # APK release -> dist\QuanLyTien-<phiên bản>-release.apk
.\build.cmd windows      # Windows -> dist\QuanLyTien-<phiên bản>-windows\money_tracker.exe (+ .zip)
.\build.cmd exe          # chỉ build Windows để thử, không chép dist\, không nén zip
                         #   -> app\build\windows\x64\runner\Release\money_tracker.exe
.\build.cmd check        # kiểm tra code + chạy test
.\build.cmd run_app      # chạy trên điện thoại/emulator đang cắm
.\build.cmd help         # tất cả lệnh
```

## Nhập tiền nhanh

Ô nhập tiền tính theo **nghìn đồng**: gõ `30` = 30.000 ₫, `1,5` = 1.500 ₫. Dòng dưới ô luôn hiện số đầy đủ.

## Dữ liệu

Lưu trong SQLite ngay trên máy, không gửi đi đâu. Điện thoại: thư mục riêng của app. Windows: `%APPDATA%\QuanLyTien\money_tracker.db`. Hai nơi không đồng bộ với nhau. Gỡ app là mất dữ liệu (chức năng sao lưu chưa làm).

## Hướng dẫn sử dụng

App có 5 tab ở dưới: **Tổng quan · Giao dịch · Nợ · Kế hoạch · Phân tích**. Ở góc trên Tổng quan: nút **?** mở trang *Tác giả và hướng dẫn*, nút ⚙ mở **Cài đặt**.

### Bắt đầu nhanh (làm một lần)

1. **Khai ví** với số dư hiện tại. Lần đầu mở app đã có sẵn 2 ví "Tiền mặt" và "Tài khoản ngân hàng", số dư 0. Bấm vào từng ví → biểu tượng ✏ → nhập *Số dư hiện tại*. Thêm thẻ tín dụng hoặc ví điện tử bằng ô **Thêm ví** ở cuối hàng ví (xem mục *Ví*).
2. **Khai các khoản nợ** đang có ở tab **Nợ** (xem mục *Nợ*).
3. **Khai thu – chi dự kiến** ở *Kế hoạch → Thu – chi dự kiến*: lương, thưởng, tiền nhà, điện nước, ăn uống mỗi ngày... (xem mục *Kế hoạch*).
4. **Thêm sự kiện trong năm** ở *Kế hoạch → Sự kiện*: sinh nhật, ngày giỗ; bấm **Thêm lễ Tết mẫu** để có sẵn các ngày lễ.

Sau đó, hằng ngày chỉ cần **ghi giao dịch** (nút **+**). Cuối tuần hoặc cuối tháng, xem **Kế hoạch → Dự chi** và **Phân tích**.

### Nhập số tiền

Mọi ô tiền đều nhập theo **nghìn đồng**: gõ `30` = 30.000 ₫, `15.000` = 15.000.000 ₫, `1,5` = 1.500 ₫. Dòng dưới ô luôn hiện số đầy đủ để kiểm tra trước khi lưu.

### Tổng quan

- **Tài sản ròng** = tiền khả dụng − dư nợ thẻ − nợ vay + tiền cho vay. Bên dưới là từng phần.
- **Hàng thẻ ví** (vuốt ngang): số dư từng ví; với thẻ tín dụng là *dư nợ* và hạn mức còn lại. Bấm vào một ví để xem lịch sử, chuyển tiền hoặc điều chỉnh số dư.
- **Chọn kỳ**: Ngày / Tuần / Tháng / Quý / Năm. Mũi tên ‹ › để lùi/tới; bấm vào tên kỳ để quay về kỳ hiện tại.
- **Thu / Chi / Còn lại** của kỳ, kèm ▲▼ % so với kỳ trước.
- Biểu đồ **Thu và chi** theo ngày hoặc tháng; chạm vào cột để xem số đầy đủ.
- **Chi theo danh mục**: biểu đồ tròn và bảng xếp hạng.
- **Sắp tới (30 ngày)**: hạn trả nợ (đỏ nếu quá hạn), hạn thanh toán thẻ, sự kiện kèm số tiền dự kiến.

### Ghi giao dịch (nút +)

Chọn một trong 4 loại ở trên cùng:

| Loại | Dùng khi | Cần điền |
|---|---|---|
| **Chi** | tiêu tiền (kể cả quẹt thẻ tín dụng) | số tiền, *Chi từ ví*, danh mục |
| **Thu** | nhận tiền: lương, thưởng, lì xì... | số tiền, *Vào ví*, danh mục |
| **Chuyển** | chuyển giữa các ví của mình: rút ATM, nạp tiền, **trả thẻ tín dụng** | số tiền, *Từ ví*, *Đến ví*, phí (nếu có). Hai nút nhanh: **Rút ATM**, **Trả thẻ tín dụng** |
| **Điều chỉnh** | số dư trong app lệch với thực tế (đếm lại tiền mặt, đối chiếu sao kê) | chọn ví, nhập *Số dư thực tế*; app tự ghi phần chênh lệch |

- **Ngày** mặc định là hôm nay; bấm vào để chọn ngày khác.
- Công tắc **Ngoài kế hoạch**: bật cho khoản phát sinh không dự tính trước (hỏng xe, ốm...). Khoản này sẽ hiện trong *Phân tích → Ngoài dự tính*.
- **Chuyển** và **Điều chỉnh** không tính vào thu/chi; chỉ phí chuyển được tính là chi.

### Giao dịch

- Danh sách theo **Tuần / Tháng / Năm**, nhóm theo ngày; cuối mỗi dòng ngày là số thu − chi của ngày đó.
- Lọc: Tất cả · Thu · Chi · Chuyển / điều chỉnh · Ngoài kế hoạch · Vay / trả nợ.
- Bấm vào một giao dịch để **sửa**; muốn xoá thì bấm biểu tượng 🗑 trên màn sửa.

### Ví

Vào bằng cách bấm thẻ ví ở Tổng quan, hoặc *Cài đặt → Ví*.

- **Loại ví**: Tiền mặt, Tài khoản ngân hàng, Thẻ tín dụng, Ví điện tử.
- **Thẻ tín dụng** có thêm các ô: *Dư nợ hiện tại*, *Hạn mức*, *Ngày sao kê*, *Hạn thanh toán*, *Lãi suất*. Có hạn thanh toán thì Tổng quan sẽ nhắc trong mục Sắp tới.
- Màn chi tiết ví có nút **Chuyển tiền** (với thẻ là **Trả thẻ**, điền sẵn số dư nợ) và **Điều chỉnh số dư**, cùng toàn bộ lịch sử của ví.
- Ví không dùng nữa: bật **Lưu trữ (ẩn ví)**; lịch sử vẫn giữ. Chỉ xoá được ví chưa có giao dịch nào.

### Nợ

Hai tab **Mình nợ** (đi vay) và **Nợ mình** (cho vay); mỗi tab có dòng tổng ở trên.

- **Thêm khoản nợ** (nút +): tên, người/ngân hàng, *Số tiền gốc*, ngày vay, *Hạn trả*, lãi suất, *Trả tối thiểu mỗi tháng*.
  - Bật **Tiền vay đã vào ví** (hoặc *Tiền cho vay lấy từ ví*) nếu tiền vừa nhận/vừa đưa, để số dư ví đúng. Khoản vay cũ thì để tắt.
- Bấm vào khoản nợ để mở chi tiết:
  - **Ghi trả nợ** (với khoản cho vay là **Ghi thu nợ**): nhập *Tiền gốc*, *Tiền lãi* (nếu có), chọn ví. Phần lãi được ghi thành khoản chi "Lãi & phí".
  - **Vay thêm / Cho mượn thêm**: tăng số còn nợ.
- Trả hết thì khoản nợ tự chuyển sang **Đã tất toán**. Thẻ khoản nợ hiện thanh tiến độ đã trả và chữ **Quá hạn** nếu qua hạn trả.
- Xoá một khoản nợ thì xoá luôn các giao dịch gắn với nó (app hỏi lại trước khi xoá).

### Kế hoạch

**Tab Thu – chi dự kiến**: các khoản biết trước.

| Ví dụ | Thu/Chi | Danh mục | Số tiền | Chu kỳ | Bắt đầu từ |
|---|---|---|---|---|---|
| Lương | Thu | Lương | `15.000` | Hằng tháng | ngày nhận lương gần nhất |
| Thưởng cuối năm | Thu | Thưởng | `30.000` | Hằng năm | ngày dự kiến nhận |
| Ăn uống | Chi | Ăn uống | `100` | Hằng ngày | hôm nay |
| Xăng xe | Chi | Đi lại | `300` | Hằng tuần | ngày đổ xăng |
| Bảo hiểm | Chi | Bảo hiểm | `6.000` | Hằng năm | ngày đóng |

Dòng **Trung bình mỗi tháng** ở trên cùng tính sẵn thu, chi, dư của 12 tháng tới, đã gồm cả sự kiện.

**Tab Dự chi**: so dự kiến với thực tế theo Ngày / Tuần / Tháng / Năm.
- Bảng **Thu / Chi / Còn lại**: cột dự kiến và cột thực tế.
- **Mỗi ngày còn được chi ≈ …**: chỉ hiện ở kỳ hiện tại; báo đỏ nếu đã chi vượt.
- Từng danh mục có thanh tiến độ: xanh dưới 80%, vàng 80–100%, đỏ khi vượt. Danh mục có chi mà không có dự kiến thì hiện chữ *Ngoài kế hoạch*.

**Tab Sự kiện**: các ngày trong năm thường phải chi tiền.
- Bấm **+** để thêm: chọn loại (Sinh nhật, Đám giỗ, Cưới / hiếu / hỉ, Lễ Tết, Kỷ niệm), **Dương lịch** hoặc **Âm lịch**, ngày – tháng, số tiền dự kiến, danh mục.
  - Chọn *Đám giỗ* thì app tự chuyển sang Âm lịch. Nhập *Năm mất* hoặc *Năm sinh* để hiện "giỗ lần thứ N" / "sinh nhật lần thứ N".
  - Với ngày âm lịch, form hiện luôn ngày dương lịch của năm nay để kiểm tra.
  - Sự kiện một lần (đám cưới bạn): tắt *Lặp lại hằng năm* rồi chọn năm.
- Danh sách 12 tháng tới, nhóm theo tháng, kèm tổng dự kiến của mỗi tháng.
- Trong vòng 7 ngày trước sự kiện có nút **Ghi chi**, mở sẵn giao dịch đã điền tên, số tiền, danh mục. Mục **Đã qua, chưa ghi chi** nhắc các sự kiện vừa qua mà chưa ghi.
- Số tiền dự kiến của sự kiện tự cộng vào dự chi của tháng đó.
- Tắt công tắc *Đang bật* nếu không muốn tính một sự kiện vào dự chi.

### Phân tích

**Tab Ngoài dự tính** (chọn Tuần / Tháng / Quý / Năm):
- Tổng chi ngoài dự tính và tỷ lệ % trên tổng chi.
- *Trung bình 6 tháng trước*: gợi ý số tiền nên để riêng mỗi tháng làm quỹ dự phòng.
- Các danh sách: **Lớn nhất** (top 5), **Chi vượt dự kiến** theo danh mục, **Đã đánh dấu "ngoài kế hoạch"**, **Danh mục chưa có dự kiến**.

**Tab Trả nợ & kịch bản** (cần có ít nhất một khoản đang nợ hoặc thẻ đang dư nợ):
1. Xem **Tổng dư nợ** và danh sách các khoản.
2. **Mỗi tháng dành để trả nợ**: mặc định = thu − chi theo kế hoạch; sửa tuỳ ý. Bấm *Dùng số theo kế hoạch* để quay lại số mặc định.
3. Chọn chiến lược: **Lãi cao trước** (tốn ít lãi nhất) hoặc **Nợ nhỏ trước** (hết từng khoản nhanh).
4. Khung **Hiện tại** cho biết tháng hết nợ, sau bao lâu, tổng lãi phải trả, và tháng hết của từng khoản.
5. **Kịch bản: nếu thu nhập tăng**: chọn *Từ tháng* và *Tăng thêm/tháng*. App so với hiện tại: hết nợ sớm hơn bao lâu, bớt bao nhiêu tiền lãi. Biểu đồ **Dư nợ theo thời gian** vẽ hai đường để so.
6. **Muốn hết nợ sau bao lâu?**: kéo thanh 1–15 năm. App trả lời mỗi tháng cần dành bao nhiêu, **thu nhập cần khoảng bao nhiêu**, và còn thiếu bao nhiêu so với hiện tại. Bảng bên dưới tính sẵn cho 1, 2, 3, 5, 7, 10 năm.

### Cài đặt

- **Ví**: danh sách tất cả ví, kể cả ví đã lưu trữ.
- **Danh mục thu chi**: hai tab Chi / Thu. Bấm **+** để thêm; bấm một danh mục để đổi tên, biểu tượng, màu. Chỉ xoá được danh mục chưa dùng ở đâu.
- **Nạp kế hoạch gia đình**: nạp sẵn kế hoạch và 3 khoản nợ theo [idea2.md](idea2.md) — lương, thưởng tháng 3, hóa đơn hằng tháng, học phí Hấu theo từng tháng, 8 kỳ ILA. Khoản đã có cùng tên thì bỏ qua, nên bấm lại không bị trùng. Ngày trong tháng tạm để ngày 1; sửa lại trong *Kế hoạch → Thu – chi dự kiến* nếu cần.
- **Tác giả và hướng dẫn sử dụng**: trang trợ giúp trong app (cũng mở được bằng nút **?** ở góc trên Tổng quan).
- **Giới thiệu**: phiên bản, tác giả.

### Mẹo

- Ghi ngay khi tiêu, chọn đúng danh mục: Dự chi và Ngoài dự tính so sánh theo danh mục.
- Mỗi tuần đối chiếu tiền mặt và số dư tài khoản một lần; lệch thì dùng **Điều chỉnh**.
- Trả nợ thì luôn ghi bằng **Ghi trả nợ** ở tab Nợ, không ghi bằng *Chi* thường, để số còn nợ giảm đúng.
- Không thêm khoản trả nợ vào *Thu – chi dự kiến* (xem Hỏi – đáp câu 5).

## Hỏi – đáp (Q&A)

### 1. Cơ sở dữ liệu dùng gì?

**SQLite**: một file `.db` nằm ngay trên máy, không cần server, không cần mạng hay tài khoản, nên app chạy offline hoàn toàn.

- Android dùng thư viện `sqflite`. Windows dùng `sqflite_common_ffi`, và `package:sqlite3` tự kèm `sqlite3.dll`.
- Khi mở app, toàn bộ dữ liệu được nạp vào bộ nhớ (dữ liệu cá nhân nhỏ). Số dư, thống kê, dự báo tính bằng hàm Dart thuần trong `lib/core/`, có test.
- Ban đầu tài liệu đề xuất `drift`. Code đổi sang `sqflite` vì không cần bước sinh code (`build_runner`), nên build đơn giản hơn.
- Dữ liệu chỉ nằm trên một máy: mất máy hoặc gỡ app là mất. Chức năng sao lưu CSV/JSON sẽ làm ở giai đoạn sau.

### 2. File test có bị đóng gói vào APK không?

**Không.** Flutter chỉ đóng gói code trong `lib/` mà `main.dart` dùng tới; thư mục `test/` chỉ chạy khi gõ `.\build.cmd check` hoặc `run_tests`. Lệnh `apk` / `windows` không chạy test. Muốn kiểm tra trước rồi mới build thì dùng `.\build.cmd check apk`.

### 3. Thẻ tín dụng có "lãi suất năm". Nếu không trễ hạn thanh toán thì có bị tính lãi không?

**Không**, nếu trả **toàn bộ dư nợ sao kê** trước ngày đến hạn. Thường được miễn lãi khoảng 45–55 ngày, tính từ ngày quẹt thẻ.

| Trường hợp | Có lãi? |
|---|---|
| Quẹt mua hàng, trả **đủ** sao kê đúng hạn | Không |
| Chỉ trả **tối thiểu** / trả một phần | Có. Nhiều ngân hàng ở Việt Nam tính lãi trên **toàn bộ** dư nợ sao kê từ ngày giao dịch, không chỉ phần còn thiếu |
| Trả **trễ** hạn | Có lãi, cộng thêm phí trả chậm |
| **Rút tiền mặt** từ thẻ | Có, tính lãi ngay từ ngày rút, kèm phí rút khoảng 2–4% |

Mỗi ngân hàng quy định hơi khác, nên xem lại điều khoản thẻ của mình.

**Trong app:**
- Ô "Lãi suất thẻ" chỉ dùng trong *Phân tích → Trả nợ & kịch bản*. App **không tự cộng lãi** vào số dư thẻ. Nếu ngân hàng tính lãi thật, ghi một khoản **Chi** danh mục "Lãi & phí" (hoặc *Điều chỉnh số dư* thẻ).
- Kịch bản đang coi dư nợ thẻ là khoản nợ chịu lãi hằng tháng, tức là giả định bạn **không** trả đủ. Nếu tháng nào cũng trả đủ, cứ **để trống** ô lãi suất thẻ để kịch bản không tính dư lãi.
- *Dự kiến bổ sung:* lựa chọn "Luôn trả đủ sao kê" cho thẻ, và cảnh báo khi trả thẻ ít hơn số sao kê.

### 4. Hằng tháng phải trả bill ngân hàng thì làm sao?

**A. Trả góp khoản vay** (vay mua nhà, xe, tín chấp...)

*Một lần lúc đầu:* tab **Nợ**, bấm **+**, chọn **Mình đi vay**, rồi điền:
- tên và ngân hàng;
- **Số tiền gốc** = số còn nợ hiện tại (nếu khoản vay có từ trước);
- lãi suất %/năm;
- **Trả tối thiểu mỗi tháng** = số góp hằng tháng (Kịch bản dùng số này để tính ngày hết nợ);
- hạn trả = ngày trả kỳ cuối.

Công tắc "Tiền vay đã vào ví" **để tắt** nếu là khoản vay cũ.

*Mỗi tháng:* tab **Nợ**, chọn khoản vay, bấm **Ghi trả nợ**, rồi nhập:
- **Tiền gốc** = phần gốc trên bill;
- **Tiền lãi** = phần lãi trên bill;
- Trả từ ví: Tài khoản.

Bấm Lưu. Kết quả: tài khoản giảm đúng tổng gốc + lãi, số còn nợ chỉ giảm phần gốc, còn phần lãi được tính là chi "Lãi & phí". Nên tách gốc/lãi theo bill; nếu nhập cả tổng vào ô gốc thì số "còn nợ" trong app sẽ thấp hơn thực tế.

**B. Sao kê thẻ tín dụng**
- Mỗi lần quẹt: thêm **Chi**, chọn ví là **thẻ**. Dư nợ thẻ tăng, tiền khả dụng chưa giảm.
- Đến hạn: ở Tổng quan, bấm vào thẻ ví của thẻ, chọn **Trả thẻ**. App điền sẵn số dư nợ; sửa lại thành **số trên sao kê**, chọn ví nguồn là Tài khoản, rồi Lưu. Cách khác: bấm **+**, chọn **Chuyển**, bấm nút nhanh **"Trả thẻ tín dụng"**.
- Số sao kê có thể khác dư nợ trong app, vì những lần quẹt sau ngày sao kê sẽ vào kỳ sau.
- Nếu đã nhập ngày hạn thanh toán của thẻ, Tổng quan sẽ nhắc trong mục **Sắp tới**.

*App còn thiếu:* ngày trả **hằng tháng** cho khoản vay (hiện chỉ nhắc hạn cuối), nút "Ghi trả kỳ này" điền sẵn số góp, và tính tiền trả nợ vào Dự chi.

### 5. Mỗi tháng có một bill giống nhau thì đưa vào dự chi thế nào?

Với bill cố định (tiền nhà, điện, nước, internet, học phí, bảo hiểm...), chỉ cần khai **một lần**. Vào **Kế hoạch → Thu – chi dự kiến**, bấm **+**:

| Ô | Điền | Ví dụ |
|---|---|---|
| Thu / Chi | **Chi** | |
| Danh mục | đúng loại bill | Điện nước, mạng |
| Tên | tên bill | Internet FPT |
| Số tiền mỗi lần | theo nghìn đồng | `250` = 250.000 ₫ |
| Chu kỳ | **Hằng tháng** | |
| Bắt đầu từ | ngày đến hạn của bill gần nhất (app lặp đúng ngày này mỗi tháng) | 05/12/2026 → ngày 5 hằng tháng |
| Kết thúc | để trống nếu trả mãi | hết hợp đồng 12/2027 |

Bill ngày 31 thì ở tháng thiếu ngày, app tự lùi về ngày cuối tháng.

*Mỗi tháng khi trả:* bấm **+**, chọn **Chi**, nhập số tiền, chọn **cùng danh mục** đã khai, chọn ví đã trả, rồi Lưu. App so dự kiến với thực tế **theo danh mục**, nên phải chọn đúng danh mục.

*Xem kết quả:*
- **Kế hoạch → Dự chi** hiện `250k / 250k` kèm thanh tiến độ (đỏ khi vượt), và dòng "Mỗi ngày còn được chi" đã tính cả bill.
- Bill tháng nào tiền lệch một chút (vd tiền điện) thì nhập số trung bình; *Phân tích → Ngoài dự tính* chỉ tính phần vượt lên trên.

**Ngoại lệ:** không dùng cách này cho bill **trả góp khoản vay** hoặc **trả thẻ tín dụng**. Hai loại giao dịch đó không tính là chi sinh hoạt, nên dòng dự chi luôn hiện thực tế = 0, và Kịch bản trả nợ sẽ tính số tiền đó hai lần. Với khoản vay, chỉ cần điền "Trả tối thiểu mỗi tháng" như câu 4.
