// Trợ giúp: tác giả và hướng dẫn sử dụng app.
// Nội dung rút gọn từ phần "Hướng dẫn sử dụng" trong README.md — chỉ mô tả chức năng đã có.

import 'package:flutter/material.dart';

import '../../l10n/gen/app_localizations.dart';
import '../../thong_tin_app.dart';

class TroGiupScreen extends StatelessWidget {
  const TroGiupScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final cs = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(title: Text(t.helpTitle)),
      body: ListView(
        padding: const EdgeInsets.only(bottom: 32),
        children: [
          // ---------------- Tác giả
          Card(
            margin: const EdgeInsets.all(16),
            color: cs.primaryContainer,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(Icons.savings, size: 36, color: cs.onPrimaryContainer),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          '$tenApp $phienBan',
                          style: Theme.of(context).textTheme.titleLarge!.copyWith(color: cs.onPrimaryContainer),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Text(
                    t.aboutAuthorLine(tacGia),
                    style: TextStyle(color: cs.onPrimaryContainer, fontWeight: FontWeight.bold),
                  ),
                  SelectableText(emailTacGia, style: TextStyle(color: cs.onPrimaryContainer)),
                  const SizedBox(height: 4),
                  Text('$congTac.', style: TextStyle(color: cs.onPrimaryContainer)),
                  const SizedBox(height: 8),
                  Text(t.helpDataLocalOnly, style: TextStyle(fontSize: 12, color: cs.onPrimaryContainer)),
                ],
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
            child: Text(t.helpGuideHeader, style: Theme.of(context).textTheme.titleMedium),
          ),
          for (final m in _cacMuc) _MucHuongDan(m),
        ],
      ),
    );
  }
}

class _Muc {
  final IconData icon;
  final String tieuDe;
  final List<String> dong;
  const _Muc(this.icon, this.tieuDe, this.dong);
}

class _MucHuongDan extends StatelessWidget {
  final _Muc muc;
  const _MucHuongDan(this.muc);

  @override
  Widget build(BuildContext context) {
    return ExpansionTile(
      leading: Icon(muc.icon),
      title: Text(muc.tieuDe),
      childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
      expandedCrossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (final d in muc.dong)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 3),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('•  '),
                Expanded(child: Text(d)),
              ],
            ),
          ),
      ],
    );
  }
}

const _cacMuc = <_Muc>[
  _Muc(Icons.rocket_launch_outlined, 'Bắt đầu nhanh', [
    'Khai số dư hiện tại cho từng ví: ở Tổng quan bấm vào thẻ ví → biểu tượng bút → "Số dư hiện tại". Thêm thẻ tín dụng, ví điện tử bằng ô "Thêm ví".',
    'Khai các khoản nợ đang có ở tab Nợ.',
    'Khai lương, thưởng, hóa đơn, chi tiêu đều đặn ở Kế hoạch → Thu – chi dự kiến.',
    'Thêm sinh nhật, ngày giỗ ở Kế hoạch → Sự kiện; bấm "Thêm lễ Tết mẫu" để có sẵn ngày lễ.',
    'Muốn nạp sẵn kế hoạch và các khoản nợ của gia đình: Cài đặt → "Nạp kế hoạch gia đình".',
    'Sau đó hằng ngày chỉ cần bấm + để ghi giao dịch.',
  ]),
  _Muc(Icons.dialpad, 'Nhập số tiền (theo nghìn đồng)', [
    'Mọi ô tiền nhập theo NGHÌN đồng: gõ 30 = 30.000 ₫, 15.000 = 15.000.000 ₫, 1,5 = 1.500 ₫.',
    'Dòng dưới ô luôn hiện số tiền đầy đủ để kiểm tra trước khi lưu.',
    'Dấu "." trên bàn phím số được hiểu là dấu phẩy thập phân; dấu chấm nhóm nghìn do app tự thêm.',
  ]),
  _Muc(Icons.dashboard_outlined, 'Tổng quan', [
    'Mục tiêu (trả nợ, định cư, mua nhà, mua xe...): bấm "Thêm mục tiêu"; bút để sửa, thùng rác để xoá.',
    'Hình mục tiêu: mặc định là con_be.gif; trong form dùng nút ‹ › để đổi qua các hình có sẵn, hoặc "Chọn hình" để lấy ảnh trong máy.',
    'Hàng thẻ ví (tiền mặt, tài khoản ngân hàng, thẻ tín dụng, ví điện tử) vuốt ngang; bấm vào một ví để xem lịch sử, chuyển tiền, điều chỉnh số dư. Ô "Thêm ví" ở cuối hàng; "Xem tất cả" mở danh sách ví (cả ví đã lưu trữ).',
    'Chọn kỳ Ngày / Tuần / Tháng / Quý / Năm; mũi tên ‹ › để lùi tới; bấm tên kỳ để về kỳ hiện tại.',
    'Biểu đồ thu – chi và chi theo danh mục; chạm vào cột để xem số đầy đủ.',
    'Mục "Sắp tới (30 ngày)": hạn trả nợ, hạn thanh toán thẻ, sự kiện.',
  ]),
  _Muc(Icons.today_outlined, 'Chi tiêu mỗi ngày', [
    'Bảng "Hôm nay": tổng chi, ăn uống, mua sắm, ngoại lệ so với trung bình mỗi ngày của tuần và của tháng.',
    'Mặt buồn: chi cao hơn trung bình; mặt vui: thấp hơn. Giữ ngón tay / di chuột lên biểu tượng để xem mức trung bình.',
    'Ăn uống / mua sắm lấy theo danh mục chi có biểu tượng ăn uống / mua sắm.',
    'Ngoại lệ: chi bật "Ngoài kế hoạch" hoặc thuộc danh mục không có dự kiến trong tháng.',
    'Trung bình tính trên các ngày đã qua của tuần/tháng, gồm hôm nay (tuần bắt đầu thứ Hai).',
    '"Mức nên tiêu mỗi ngày" = (thu − chi tháng này − dự chi chưa chi của tháng) ÷ số ngày còn lại (gồm hôm nay).',
    'Dự chi chưa chi: với mỗi danh mục, phần dự kiến trong tháng chưa chi hết.',
    'Mở "7 ngày gần đây" để xem từng ngày.',
  ]),
  _Muc(Icons.stacked_bar_chart, 'Chi tiêu các ngày', [
    'Biểu đồ cột chồng chi từng ngày: ăn uống, mua sắm, chi khác; đường nét đứt là trung bình mỗi ngày của khoảng.',
    'Bấm "Từ" / "Đến" để chọn ngày bắt đầu – kết thúc, hoặc chọn nhanh "Tháng này" / "Tháng trước". Tối đa 93 ngày.',
    'Chạm vào cột để xem số tiền từng phần; dòng dưới biểu đồ ghi tổng, số ngày và ngày chi nhiều nhất.',
  ]),
  _Muc(Icons.bar_chart, 'So sánh các tuần / tháng', [
    'Chọn Tuần hoặc Tháng; bấm "Từ" / "Đến" để chọn khoảng thời gian (tối đa 52 tuần / 36 tháng), hoặc bấm "8 tuần" / "12 tháng" để về các kỳ gần nhất.',
    'Kỳ bị khoảng chọn cắt ngang ghi "(một phần)" và chỉ tính phần nằm trong khoảng.',
    'Biểu đồ cột: thu và chi của từng kỳ. Biểu đồ đường: tổng chi, ăn uống, mua sắm, ngoại lệ của từng kỳ. Chạm vào cột/điểm để xem số đầy đủ.',
    'Danh sách bên dưới (mới nhất trước): tổng chi, trung bình mỗi ngày, ▲/▼ % so kỳ trước (đỏ là chi nhiều hơn, xanh là ít hơn).',
    'Kỳ hiện tại ghi "(đến nay)": chỉ tính đến hôm nay, nên % so theo chi trung bình mỗi ngày.',
  ]),
  _Muc(Icons.storage_outlined, 'Dữ liệu, sao lưu và nâng cấp', [
    'Dữ liệu nằm trong file money_tracker.db ở thư mục dữ liệu (Windows: %APPDATA%\\QuanLyTien). Cài đặt → Dữ liệu hiện đường dẫn.',
    'Mỗi lần bản app mới cần đổi cấu trúc dữ liệu, app tự chép file cũ thành money_tracker.v<số cũ>.bak trước khi nâng cấp.',
    'Nếu không mở được dữ liệu, app hiện màn hình lỗi kèm hướng dẫn khôi phục từ file .bak.',
    '"Xoá các bản sao lưu cũ": xoá mọi file .bak; dữ liệu đang dùng không bị ảnh hưởng.',
    '"Đặt lại dữ liệu hiện tại": sao lưu ra file .bak rồi xoá hết, quay về như mới cài. Hình mục tiêu đã chọn vẫn để lại trong thư mục muc_tieu.',
  ]),
  _Muc(Icons.add_circle_outline, 'Ghi giao dịch (nút +)', [
    'Chi: tiêu tiền, kể cả quẹt thẻ tín dụng (chọn ví là thẻ).',
    'Thu: lương, thưởng, lì xì...',
    'Chuyển: giữa các ví của mình — rút ATM, nạp tiền, trả thẻ tín dụng; có nút nhanh "Rút ATM", "Trả thẻ tín dụng".',
    'Điều chỉnh: số dư trong app lệch thực tế → nhập số dư thực tế, app tự ghi chênh lệch.',
    'Bật "Ngoài kế hoạch" cho khoản phát sinh không dự tính trước.',
    'Chuyển và Điều chỉnh không tính vào thu/chi; chỉ phí chuyển tính là chi.',
    'Sửa: bấm vào giao dịch trong danh sách. Xoá: biểu tượng thùng rác trên màn sửa.',
  ]),
  _Muc(Icons.credit_card, 'Ví và thẻ tín dụng', [
    'Thẻ tín dụng nhập "Dư nợ hiện tại", hạn mức, ngày sao kê, hạn thanh toán, lãi suất.',
    'Đến hạn: vào ví thẻ → "Trả thẻ" (app điền sẵn dư nợ; sửa thành số trên sao kê).',
    'Trả đủ sao kê đúng hạn thì ngân hàng không tính lãi. Ô lãi suất chỉ dùng cho kịch bản trả nợ; nếu luôn trả đủ có thể để trống.',
    'Ví không dùng nữa: bật "Lưu trữ (ẩn ví)". Chỉ xoá được ví chưa có giao dịch.',
  ]),
  _Muc(Icons.handshake_outlined, 'Nợ', [
    'Hai tab: Mình nợ (đi vay) và Nợ mình (cho vay).',
    'Thêm khoản nợ: số gốc, hạn trả, lãi suất, "Trả tối thiểu mỗi tháng". Khoản vay cũ thì tắt "Tiền vay đã vào ví".',
    'Mỗi lần trả: mở khoản nợ → "Ghi trả nợ" → nhập tiền gốc, tiền lãi (nếu có), chọn ví. Lãi được ghi thành chi "Lãi & phí".',
    'Trả nợ luôn ghi bằng "Ghi trả nợ", không ghi bằng Chi thường, để số còn nợ giảm đúng.',
    'Trả hết thì tự chuyển sang "Đã tất toán"; quá hạn hiện chữ đỏ.',
  ]),
  _Muc(Icons.event_note_outlined, 'Kế hoạch và dự chi', [
    'Thu – chi dự kiến: khai các khoản biết trước với chu kỳ hằng ngày / tuần / tháng / quý / năm / một lần.',
    'Bill giống nhau mỗi tháng: khai một lần, chu kỳ "Hằng tháng", "Bắt đầu từ" là ngày đến hạn gần nhất.',
    'Khoản chỉ đóng vào vài tháng trong năm (vd học phí): mỗi tháng đóng tạo một khoản "Hằng năm".',
    'Dự chi: so dự kiến với thực tế theo danh mục; thanh xanh dưới 80%, vàng 80–100%, đỏ khi vượt.',
    'Khi trả bill, ghi Chi đúng danh mục đã khai thì dự chi mới khớp.',
    'Không khai khoản trả nợ (Ghi trả nợ / Trả thẻ) vào kế hoạch — sẽ bị tính hai lần trong kịch bản.',
  ]),
  _Muc(Icons.cake_outlined, 'Sự kiện trong năm', [
    'Sinh nhật, đám giỗ, cưới hỏi, lễ Tết, kỷ niệm; chọn Dương lịch hoặc Âm lịch.',
    'Chọn "Đám giỗ" app tự chuyển sang Âm lịch; nhập năm mất/năm sinh để hiện "lần thứ N".',
    'Số tiền dự kiến tự cộng vào dự chi của tháng đó.',
    'Trong 7 ngày trước sự kiện có nút "Ghi chi" điền sẵn; mục "Đã qua, chưa ghi chi" nhắc khoản quên ghi.',
  ]),
  _Muc(Icons.insights_outlined, 'Phân tích và kịch bản trả nợ', [
    'Ngoài dự tính: tổng chi ngoài kế hoạch, chi vượt dự kiến, top 5; gợi ý quỹ dự phòng theo trung bình 6 tháng.',
    'Trả nợ & kịch bản: nhập số tiền dành trả nợ mỗi tháng, chọn "Lãi cao trước" hoặc "Nợ nhỏ trước" → xem tháng hết nợ và tổng lãi.',
    'Thử "nếu thu nhập tăng": chọn từ tháng nào, tăng bao nhiêu → so với hiện tại.',
    '"Muốn hết nợ sau bao lâu?": kéo thanh số năm → app tính số tiền cần dành và thu nhập cần có mỗi tháng.',
    'Kết quả là ước tính: lãi suất không đổi, khoản nợ chưa rõ lãi được tính như không lãi.',
  ]),
  _Muc(Icons.lightbulb_outline, 'Mẹo', [
    'Ghi ngay khi tiêu và chọn đúng danh mục.',
    'Mỗi tuần đối chiếu tiền mặt và tài khoản một lần; lệch thì dùng Điều chỉnh.',
    'Thưởng và các khoản lớn theo mùa nên để riêng cho các tháng có bill lớn.',
  ]),
];
