# Ý tưởng 2 — Phân tích dòng tiền gia đình và hướng dẫn app

**Ngày lập:** 03/12/2026  
**Mục đích:** gom các khoản thu, chi, nợ và mốc đóng tiền thành một bản dự toán dễ theo dõi; nêu những gì app cần hỗ trợ tiếp theo.

> Đây là bản phân tích theo các số liệu đã cung cấp, **chưa phải dữ liệu đã nhập vào app**. Những khoản chi chưa được liệt kê không được coi là bằng 0 trong thực tế; phần dư dưới đây chỉ là phần còn lại sau các khoản đã biết.

## 1. Giả định dùng trong bản tính

- Lương **40.000.000 đ mỗi tháng** được coi là tiền thực nhận. Nếu đây là lương trước thuế, phần dư thực tế sẽ thấp hơn.
- Thưởng khoảng **80.000.000 đ vào tháng 3 mỗi năm**; bảng 2027 tính khoản thưởng này vào thu nhập tháng 3 và giả định mức đó lặp hằng năm. Vì là khoản thưởng theo mùa, không coi đây là thu nhập đều để chi tiêu hằng tháng.

- Học phí của Hấu được hiểu là mức tiền phải đóng **mỗi tháng được liệt kê**, không phải tổng của cả nhóm tháng.
- Ba khóa ILA: **30.000.000 đ mỗi lần đóng**, lặp mỗi 9 tháng, lần đầu tháng 03/2027 rồi tháng 12/2027.
- Bill ngân hàng **16.600.000 đ/tháng** được ghi như một khoản chi/trả hàng tháng riêng. Chưa giả định bill này là tiền trả cho khoản nợ ngân hàng 1.470.000.000 đ, và chưa chia bill thành gốc/lãi.
- Khoản **850.000 đ ứng trước cho ông bà ngoại** được tính là tiền ra khỏi quỹ mỗi tháng. Nếu khoản này sẽ được hoàn lại thì về kế toán nên theo dõi như khoản ứng/tiền sẽ thu lại, không phải chi phí tiêu dùng.
- Tháng 6, 7, 8 chưa có số học phí được cung cấp. Bảng minh họa để 0 ở ba tháng này **chỉ để tính theo dữ liệu hiện có**, không khẳng định những tháng ấy chắc chắn không phải đóng học phí.
- Lãi suất, lịch trả gốc và điều kiện cụ thể của các khoản nợ chưa được cung cấp thì để **chưa rõ**, không tự suy đoán.

## 2. Thu nhập và các khoản ra đều mỗi tháng

### Thu nhập

| Khoản thu | Số tiền |
|---|---:|
| Lương mỗi tháng | **40.000.000 đ/tháng** |
| Thưởng tháng 3 mỗi năm (ước tính) | **80.000.000 đ/năm** |
| **Tổng thu dự kiến năm 2027** | **560.000.000 đ** (lương 480 triệu + thưởng 80 triệu) |

### Các khoản cố định đã nêu

| Khoản | Số tiền/tháng |
|---|---:|
| Hóa đơn điện | 1.000.000 đ |
| Hóa đơn nước | 450.000 đ |
| Hóa đơn Internet | 200.000 đ |
| Hóa đơn rác | 100.000 đ |
| Ứng trước cho ông bà ngoại | 850.000 đ |
| Bill ngân hàng (chưa phân tích gốc/lãi) | 16.600.000 đ |
| **Tổng các khoản cố định đã nêu** | **19.200.000 đ** |
| **Còn lại trước học phí Hấu, ILA và các chi phí chưa liệt kê** | **20.800.000 đ** |

Tổng cố định được tính: 1.000.000 + 450.000 + 200.000 + 100.000 + 850.000 + 16.600.000 = **19.200.000 đ/tháng**.

## 3. Lịch học phí Hấu

| Tháng đóng | Học phí mỗi tháng | Số tháng | Tổng theo năm |
|---|---:|---:|---:|
| Tháng 3, 9, 12 | 13.447.000 đ | 3 | 40.341.000 đ |
| Tháng 1, 2, 4, 5, 10, 11 | 2.612.000 đ | 6 | 15.672.000 đ |
| Tháng 6, 7, 8 | Chưa có số liệu | 3 | Chưa xác định |
| **Tổng các tháng đã có số liệu** |  | **9** | **56.013.000 đ** |

Nếu tháng 6, 7, 8 không phải đóng học phí thì tổng năm theo lịch hiện tại là **56.013.000 đ**. Cần xác nhận ba tháng còn thiếu trước khi xem đây là ngân sách học phí đầy đủ.

## 4. Lịch đóng ILA

Mỗi lần đóng **30.000.000 đ**, cách nhau 9 tháng:

| Lần | Tháng dự kiến | Số tiền |
|---:|---|---:|
| 1 | 03/2027 | 30.000.000 đ |
| 2 | 12/2027 | 30.000.000 đ |
| 3 | 09/2028 | 30.000.000 đ |
| 4 | 06/2029 | 30.000.000 đ |
| 5 | 03/2030 | 30.000.000 đ |
| 6 | 12/2030 | 30.000.000 đ |
| 7 | 09/2031 | 30.000.000 đ |
| 8 | 06/2032 | 30.000.000 đ |

Về dài hạn, chu kỳ 30 triệu mỗi 9 tháng tương đương dành khoảng **3.333.333 đ/tháng**. Tuy nhiên, năm 2027 có hai lần đóng nên tổng ILA trong năm là **60.000.000 đ**, tương đương **5.000.000 đ/tháng nếu chia riêng cho năm 2027**. Đây là khoản lớn theo từng kỳ, không nên chỉ nhìn mức trung bình tháng.

## 5. Dự toán dòng tiền năm 2027

Bảng dưới dùng các khoản cố định 19.200.000 đ/tháng, học phí theo tháng đã nêu, ILA 30 triệu vào tháng 3 và tháng 12, cùng khoản thưởng ước tính 80 triệu vào tháng 3. “Còn lại” = lương + thưởng − tổng các khoản đã biết trong tháng.

| Tháng 2027 | Lương | Thưởng | Cố định | Học phí Hấu | ILA | Tổng khoản đã biết | Còn lại trong tháng |
|---|---:|---:|---:|---:|---:|---:|---:|
| Tháng 1 | 40.000.000 | — | 19.200.000 | 2.612.000 | — | 21.812.000 | **18.188.000** |
| Tháng 2 | 40.000.000 | — | 19.200.000 | 2.612.000 | — | 21.812.000 | **18.188.000** |
| Tháng 3 | 40.000.000 | 80.000.000 | 19.200.000 | 13.447.000 | 30.000.000 | 62.647.000 | **57.353.000** |
| Tháng 4 | 40.000.000 | — | 19.200.000 | 2.612.000 | — | 21.812.000 | **18.188.000** |
| Tháng 5 | 40.000.000 | — | 19.200.000 | 2.612.000 | — | 21.812.000 | **18.188.000** |
| Tháng 6 | 40.000.000 | — | 19.200.000 | 0* | — | 19.200.000 | **20.800.000** |
| Tháng 7 | 40.000.000 | — | 19.200.000 | 0* | — | 19.200.000 | **20.800.000** |
| Tháng 8 | 40.000.000 | — | 19.200.000 | 0* | — | 19.200.000 | **20.800.000** |
| Tháng 9 | 40.000.000 | — | 19.200.000 | 13.447.000 | — | 32.647.000 | **7.353.000** |
| Tháng 10 | 40.000.000 | — | 19.200.000 | 2.612.000 | — | 21.812.000 | **18.188.000** |
| Tháng 11 | 40.000.000 | — | 19.200.000 | 2.612.000 | — | 21.812.000 | **18.188.000** |
| Tháng 12 | 40.000.000 | — | 19.200.000 | 13.447.000 | 30.000.000 | 62.647.000 | **−22.647.000** |
| **Cả năm 2027** | **480.000.000** | **80.000.000** | **230.400.000** | **56.013.000** | **60.000.000** | **346.413.000** | **213.587.000** |

\* Để 0 vì hiện chưa có mức học phí tháng 6, 7, 8 trong thông tin đầu vào; cần xác nhận.

### Cách đọc kết quả

- Tổng các khoản đã biết trong 2027 là **346.413.000 đ**; tổng thu ước tính gồm lương và thưởng là **560.000.000 đ**; phần còn lại theo bảng là **213.587.000 đ**, trung bình khoảng **17.798.917 đ/tháng**.
- Đây **không phải tiền tiết kiệm chắc chắn**: chưa trừ ăn uống, đi lại, y tế, quần áo, sửa chữa, giải trí, dự phòng và các chi khác chưa kể. Tiền thưởng là ước tính; nếu thưởng thấp hơn 80 triệu thì phần dư giảm tương ứng.
- Thưởng tháng 3 làm tháng 3 không còn thiếu: sau các khoản đã biết còn **57.353.000 đ**. Tuy vậy, tháng 12 vẫn có các khoản đã biết **62.647.000 đ**, cao hơn lương tháng đó **22.647.000 đ**. Nên giữ lại một phần thưởng tháng 3 và phần dư các tháng sau để trang trải khoản ILA tháng 12.
- Nếu từ tháng 1 và tháng 2 đều giữ lại toàn bộ phần dư minh họa (18.188.000 đ mỗi tháng), tổng 36.376.000 đ đủ trang trải kỳ ILA 30 triệu vào tháng 3 — **chỉ khi** không phát sinh các khoản chi khác đáng kể. Thưởng tháng 3 tạo thêm quỹ dự phòng cho các tháng tiếp theo.

## 6. Các khoản nợ lớn

| Khoản nợ | Số tiền gốc | Lãi suất | Hạn / đáo hạn | Ghi chú |
|---|---:|---|---|---|
| Nợ ông bà nội | 400.000.000 đ | Không lãi | Tháng 4/2032 | “3 JSC” |
| Nợ ông bà ngoại | 130.000.000 đ | Chưa rõ | Chưa rõ | “1 bốn số” |
| Nợ ngân hàng | 1.470.000.000 đ | Chưa rõ | Năm 2047 | Bill ngân hàng 16,6 triệu/tháng chưa được xác nhận là khoản trả của nợ này |
| **Tổng gốc các khoản nợ đã nêu** | **2.000.000.000 đ** |  |  | Chưa cộng lãi chưa biết |

### Quỹ chuẩn bị trả khoản nợ ông bà nội

Khoản 400 triệu không lãi, đáo hạn tháng 4/2032. Nếu bắt đầu dành tiền từ tháng 1/2027 và góp đều đến hết tháng 4/2032, có **64 tháng**:

**400.000.000 ÷ 64 = 6.250.000 đ/tháng** (chưa tính lãi vì khoản này được nêu là không lãi).

Nếu dành mức này trong 12 tháng năm 2027 thì sẽ để riêng **75.000.000 đ**. Phần dư minh họa năm 2027 sau khoản để riêng này còn **138.587.000 đ** (đã tính thưởng tháng 3 khoảng 80 triệu), trước các chi phí chưa được liệt kê. Đây chỉ là cách chia đều để lập quỹ, không phải lịch trả nợ đã được xác nhận với ông bà.

### Những gì chưa thể dự báo chính xác

- **Nợ ông bà ngoại 130 triệu:** chưa có lãi suất và hạn trả nên chưa thể tính số cần dành mỗi tháng hoặc ngày trả xong.
- **Nợ ngân hàng 1,47 tỷ:** chưa có lãi suất, lịch trả gốc/lãi và chưa xác nhận bill 16,6 triệu liên quan tới khoản nợ này hay không. Vì vậy không thể tính chính xác dư nợ theo tháng, tổng lãi hay ngày tất toán sớm.
- Chỉ biết hạn đáo hạn **2047** không đủ để suy ra lịch trả nợ. Không nên lấy một lãi suất giả định để kết luận ngày trả xong.

## 7. Nhận xét và việc nên làm tiếp

1. Các khoản đã nêu hiện tạo ra phần dư dự kiến năm 2027 khoảng **213,59 triệu đồng** (trung bình **17,80 triệu đồng/tháng**), đã tính thưởng tháng 3 khoảng 80 triệu. Đây chưa trừ chi phí chưa liệt kê và phụ thuộc vào mức thưởng thực tế.
2. Nên lập **quỹ ILA riêng** và **quỹ đáo hạn 400 triệu**. Mức tham khảo dài hạn cho ILA khoảng 3,33 triệu/tháng; khoản 400 triệu cần khoảng 6,25 triệu/tháng từ tháng 1/2027 đến tháng 4/2032. Thưởng tháng 3 tạo thêm nguồn để bù các tháng có bill lớn, nhưng nên dành trước cho các mốc thay vì xem như thu nhập thường xuyên. Cần kiểm tra tổng hai khoản dành riêng so với các chi phí sinh hoạt còn thiếu trước khi chốt.
3. Xác nhận thêm: học phí tháng 6–8; 40 triệu là lương thực nhận hay trước thuế; khoản ứng 850 nghìn có được hoàn lại không; hạn/lãi của nợ 130 triệu; lãi và bảng trả nợ ngân hàng; bill 16,6 triệu có thuộc khoản vay 1,47 tỷ không.
4. Ghi rõ các lần đóng ILA theo ngày, không chỉ nhập mức trung bình. Khi đã xác nhận lịch học phí, lập riêng mỗi mức theo đúng tháng để dự chi không bị sai.

## 8. Đưa thông tin vào app

> **Đã làm (03/12/2026):** trong app, vào *Cài đặt → Nạp kế hoạch gia đình*, bấm **Nạp**. App thêm 25 khoản kế hoạch, 3 khoản nợ và 2 danh mục mới ("Gia đình", "Trả ngân hàng"). Dữ liệu nằm trong `app/lib/data/du_lieu_gia_dinh.dart`. Có test kiểm tra con số khớp bảng mục 5: thu 2027 là 560.000.000 đ, chi đã biết 346.413.000 đ; tháng 3 và tháng 12 mỗi tháng chi 62.647.000 đ.
>
> Cách app ghi lại lịch này:
> - Học phí Hấu: mỗi tháng đóng là một khoản **Hằng năm** riêng, tổng 9 khoản.
> - ILA: app chưa có chu kỳ 9 tháng, nên ghi **8 khoản Một lần** từ 03/2027 đến 06/2032.
> - Ngày trong tháng tạm để **ngày 1**.
> - Ngày vay của 3 khoản nợ tạm để 01/12/2026. Lãi suất chưa rõ thì để trống.
> - Nợ ngân hàng có hạn 31/12/2047 (chỉ biết năm 2047).

Phần dưới là ghi chú lúc lập tài liệu:

- Lương 40 triệu, điện/nước/Internet/rác, khoản 850 nghìn và bill 16,6 triệu có thể được mô tả thành các khoản thu/chi dự kiến hằng tháng.
- Ba khoản nợ có thể ghi ở tab **Nợ** với số gốc, hạn đã biết và ghi chú nguyên văn. Với nợ chưa rõ lãi/hạn, để trống thông tin chưa có; không nhập số đoán.
- **Giới hạn hiện tại:** chu kỳ kế hoạch trong app là ngày/tuần/tháng/quý/năm/một lần, chưa có lịch theo các tháng chọn lọc (học phí 2 mức) hoặc chu kỳ mỗi 9 tháng (ILA). Vì vậy app hiện chưa tự tái hiện chính xác lịch này bằng một khoản lặp duy nhất. Tạm thời cần tạo các khoản một lần theo ngày thực tế, hoặc chờ bổ sung lịch thu chi nâng cao.
- File này chỉ là tài liệu phân tích; **không tự nhập hay thay đổi dữ liệu trong app**.

## 9. Phần Trợ giúp trong app

> **Đã làm (03/12/2026):** trang **Tác giả và hướng dẫn** mở từ *Cài đặt → Tác giả và hướng dẫn sử dụng* hoặc từ nút **?** ở góc trên Tổng quan. Code ở `app/lib/features/cai_dat/tro_giup_screen.dart`.

Yêu cầu ban đầu:

Trong app nên có mục **“Tác giả và hướng dẫn sử dụng cho app”** ở Cài đặt hoặc menu Trợ giúp. Màn hình này nên có:

- Tên app, tác giả **Hoang Nguyen — hoangmechatronics@gmail.com**, và dòng cộng tác **Claude (Anthropic)**.
- Hướng dẫn ngắn theo các mục: bắt đầu nhanh; cách nhập tiền theo nghìn đồng; thêm thu/chi/chuyển ví/điều chỉnh số dư; quản lý thẻ tín dụng và khoản nợ; tạo kế hoạch và sự kiện; xem thống kê và kịch bản.
- Nội dung chỉ hướng dẫn cách dùng **các chức năng đã có**; phần chưa làm cần ghi rõ, không trình bày như đã hoạt động.

## 10. Tự động tạo giao dịch
- Tất cả các mục thu-chi dự kiến hoặc trong sự kiên trong phần kế hoạch sẽ tự động tạo giao dịch đúng ngày.
- Mỗi giao dịch sẽ có checkbox để trạng thái. Nếu check vào nghĩa là đã hoàn tất giao dịch, chưa checked thì chưa tính hoàn tất.

## 11. Mục tổng quan
Không show tài sản ròng, tiền khả dụng hay nợ vay.
Thay bằng mục tiêu. Ví dụ
 + Trả nợ
 + Định cư
 + Mua nhà
 + Mua xe
 Có nút thêm các mục tiêu, xóa bỏ hoặc hiệu chỉnh.
 Có khung nhỏ để thêm hình, có nút để chọn hình 

## 12. Hình mặc định
+ Tạo hình svg một bác nông dân đang cuốc đất

## 13. Update ngôn ngữ
+ Trong mục cài đặt có thể đổi ngôn ngữ: Tiếng Việt/ English

## 14. Tài sản tích lũy
+ Thêm mục tài sản tích lũy ngang hàng với mục nợ
+ Trong đó có các loại: vàng, USD, đất đai, chứng khoán
+ Có tỷ giá cho mỗi loại.
+ Quy đổi sang tiền đồng

## 14 Images
> **Đã làm (04/12/2026):** mục tiêu chưa có hình dùng `assets/images/con_be.gif`. Form *Thêm/Sửa mục tiêu* có nút **‹** **›** hai bên hình để duyệt mọi hình trong `app/assets/images/` (jpg, png, gif, webp, svg; hình mặc định đứng đầu, còn lại theo tên). Hình có sẵn được lưu dạng `asset:assets/images/<tên>`. Muốn thêm hình: chép file vào `app/assets/images/` rồi build lại. Code: `app/lib/features/tong_quan/anh_co_san.dart`.

- Thay hinh nong_dan.svg bằng hình con_be.gif cho mặc định
- Thêm hai nút '<', '>' để thay đổi các hình trong folder images

## 15 Các loại ví
> **Đã làm (04/12/2026):** Tổng quan có mục **Ví** ngay dưới Mục tiêu: hàng thẻ ví vuốt ngang (biểu tượng, loại ví, tên, số dư; thẻ tín dụng hiện dư nợ màu tím), bấm thẻ để mở chi tiết ví. Ô **Thêm ví** ở cuối hàng mở form thêm ví; nút **Xem tất cả** mở danh sách ví. Không hiện tổng tài sản ròng/tiền khả dụng/nợ (theo mục 11).

- Thêm vào tổng quan các loại ví như: Tiền mặt, Tài khoản ngân hàng, Thẻ tín dụng,... giống version đầu tiên
- Có thể thêm ví mới

## 16 Nâng cấp
> **Đã làm (04/12/2026):** nâng cấp chạy lại được (`damBaoCauTruc` trong `app/lib/data/kho.dart`: `CREATE TABLE IF NOT EXISTS`, kiểm tra cột bằng `PRAGMA table_info`, cả bước nâng cấp trong một giao tác); trước khi nâng cấp tự chép `money_tracker.v{cũ}.bak`; không mở được CSDL thì hiện màn hình lỗi song ngữ (nút *Mở thư mục dữ liệu*, *Thử lại*, hướng dẫn khôi phục từ `.bak`); CSDL mới hơn app báo "hãy cập nhật app". Test: `app/test/data/nang_cap_csdl_test.dart` (bản 1→4, user_version ghi sai, CSDL mới hơn, đặt lại). Cài đặt → **Dữ liệu**: *Xoá các bản sao lưu cũ* (xoá các file `.bak`) và *Đặt lại dữ liệu hiện tại* (sao lưu ra `.bak` rồi quay về như mới cài); cả hai hỏi "Bạn có chắc chắn không?".

- Làm nâng cấp chạy lại được. Trước mỗi bước, kiểm tra cột hoặc bảng đã có chưa (PRAGMA table_info, CREATE TABLE IF NOT EXISTS). Khi đó user_version sai cũng không gây lỗi. Đây là mục đáng làm nhất, và cũng tự sửa luôn trường hợp của bạn.
- Sao lưu tự động trước khi nâng cấp. Nếu user_version nhỏ hơn bản app thì chép money_tracker.db thành money_tracker.v{cũ}.bak trước khi chạy onUpgrade.
- Hiện màn hình lỗi thay vì im lặng. Bọc việc mở DB trong try/catch. Nếu lỗi thì vẫn gọi runApp với một màn hình báo rõ lỗi gì, nút "Mở thư mục dữ liệu" và hướng dẫn khôi phục từ file .bak.
- Xử lý DB mới hơn app. Báo "Dữ liệu được tạo bởi bản app mới hơn, hãy cập nhật app" thay vì treo.
- Một bài test cho nâng cấp. Test dựng DB ở từng phiên bản 1 đến 4 rồi nâng lên bản mới nhất. Mỗi lần thêm phiên bản sẽ biết ngay nếu làm hỏng đường nâng cấp.
- Trong cài đặt, có nút delete database cũ, và reset database hiện tại. Có hiện ra dialog xác nhận việc đang làm là delete hay reset, bạn có chắc chắn không ?

## 17 Thống kê
> **Đã làm (04/12/2026):** Tổng quan có **Chi tiêu mỗi ngày** (bảng hôm nay: tổng chi, ăn uống, mua sắm, ngoại lệ so với TB/ngày của tuần và tháng, mặt vui/buồn; *7 ngày gần đây*), **Mức nên tiêu mỗi ngày** = (thu − chi tháng này − dự chi chưa chi) ÷ số ngày còn lại (gồm hôm nay), và **So sánh các tuần / tháng** (8 tuần / 12 tháng: biểu đồ cột thu – chi, biểu đồ đường chi theo nhóm, danh sách % so kỳ trước). Ăn uống / mua sắm lấy theo danh mục có biểu tượng `an_uong` / `mua_sam`; ngoại lệ = chi gắn cờ ngoài kế hoạch hoặc thuộc danh mục không có dự kiến trong tháng. Code: `app/lib/core/chi_tieu_ngay.dart`, `app/lib/features/tong_quan/chi_tieu_ngay_widget.dart`, `so_sanh_ky_widget.dart`.
- Trong tổng quan thống kê và so sánh tiền chi mỗi ngày, nhất là khoản ăn uống, mua sắm và ngoại lệ. So sánh với mức trung bình của tuần, của tháng.
- Hiện biểu tượng mặt buồn khi ngày nào chi tiêu hơn mức trung bình của tuần, hay của tháng.
- Hiện biểu tượng mặt vui khi ngày nào chi tiêu dưới mức trung bình của tuần, hay tháng.
- Lấy lượng tiền còn lại trừ đi các dự chi của tháng, sau đó đem kết quả chia cho số ngày còn lại của tháng để có số tiền trung bình phải tiêu.
- So sánh các tuần với nhau
- So sánh các tháng với nhau
- Vẽ các biểu đồ line/column thống kê cho tôi

## 18 thêm
> **Đã làm (04/12/2026):** phần *So sánh các tuần / tháng* có thanh trượt đổi số kỳ trên biểu đồ (4–26 tuần, 3–24 tháng). Tổng quan có biểu đồ **Chi tiêu các ngày** (cột chồng ăn uống / mua sắm / chi khác + đường trung bình), chọn ngày *Từ* – *Đến* hoặc nhanh *Tháng này* / *Tháng trước* (tối đa 93 ngày). Tài sản tích lũy có thêm loại **Tiền mặt** (chỉ nhập số tiền). Code: `app/lib/features/tong_quan/chi_cac_ngay_widget.dart`, `BieuDoCotChong` trong `app/lib/widgets/bieu_do.dart`.
- Thêm thanh trược để có thể thay đổi thời gian kéo biểu đồ
- Thêm biểu đồ so sánh chi tiêu các ngày trong tháng, Có khung thời gian bắt đầu - kết thúc để user có thể thay đổi biểu đồ.
- Trong mục tài sản tích lũy thêm loại "Tiền Mặt" vào
- Ở biểu đồ So sánh các tuần /Tháng thay thanh trược bằng hai ô nhập thời gian bắt đầu và thời gian kết thúc
  > **Đã làm (04/12/2026):** thanh trượt được thay bằng hai ô *Từ* / *Đến* (tối đa 52 tuần / 36 tháng) và nút nhanh *8 tuần* / *12 tháng* gần nhất; kỳ bị khoảng cắt ngang ghi "(một phần)" và chỉ tính phần trong khoảng.