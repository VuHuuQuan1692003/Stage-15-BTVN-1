# Nhật ký giữ, sửa, loại bỏ (Phần D, mức AI-2)

Mỗi dòng là một quyết định về một đoạn trong `src/sql/ai_reports.js`. Cột "Quyết định" ghi đúng một trong ba chữ: `Giữ`, `Sửa`, `Loại bỏ`. Cột "Bằng chứng" ghi tên test hoặc câu lệnh bạn đã chạy và kết quả thật trước, sau khi sửa (ví dụ số hàng, con số sai và con số đúng). Thêm dòng nếu cần; không để trống ô nào trong dòng đã dùng.

| Đoạn mã | Quyết định | Lý do | Bằng chứng |
|---|---|---|---|
| couponCategorySummary | Sửa | LEFT JOIN đồng thời coupon_categories và coupon_redemptions gây nhân dòng khi một mã có nhiều danh mục và nhiều lượt dùng, làm sai lệch tổng giảm giá; tách aggregate theo coupon_id trước rồi mới đếm danh mục. | Chạy vitest d-ai-reports.test.js: trước sửa bị nhân tổng giảm giá theo số danh mục, sau sửa trả đúng số hàng và số liệu usedCount, totalDiscount. |
| customersWithoutCoupon | Sửa | Dùng NOT IN với truy vấn con có orders.user_id gặp bẫy NULL nếu có đơn khách vãng lai áp mã, khiến điều kiện trả về rỗng; đổi sang NOT EXISTS để kiểm tra chính xác. | Chạy vitest d-ai-reports.test.js: trước sửa trả thiếu hoặc sai danh sách khách hàng, sau sửa dùng NOT EXISTS trả đúng các khách có đơn nhưng chưa đơn nào áp mã. |
| redemptionHistoryPage | Sửa | Chỉ sắp xếp theo r.redeemed_at DESC chưa xác định thứ tự ổn định khi các lượt áp mã trùng thời điểm phân trang LIMIT OFFSET; bổ sung r.id DESC làm tiêu chí phụ. | Chạy vitest d-ai-reports.test.js: trước sửa thứ tự phân trang dễ lệch khi trùng redeemed_at, sau sửa ORDER BY r.redeemed_at DESC, r.id DESC trả đúng thứ tự các hàng. |

## Câu hỏi bạn đã hỏi trợ lý AI (nếu có)

- Câu hỏi: Phân tích và sửa 3 truy vấn `couponCategorySummary`, `customersWithoutCoupon`, `redemptionHistoryPage` trong `src/sql/ai_reports.js` theo đúng yêu cầu đề bài và lược đồ bảng.
- Phần trả lời bạn dùng và phần bạn bỏ, kèm lý do: Giữ cấu trúc tách riêng aggregate của `coupon_redemptions`, dùng `NOT EXISTS` cho `customersWithoutCoupon`, và thêm `r.id DESC` cho `redemptionHistoryPage`; đối chiếu lại tên cột và kết quả chạy test thực tế trên database test trước khi chốt.
