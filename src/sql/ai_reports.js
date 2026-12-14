// Phần D (Mức AI: AI-2): mã do trợ lý AI sinh cho trang báo cáo mã giảm giá.
// Anh Hùng nhờ trợ lý AI viết ba truy vấn dưới đây theo yêu cầu ở mục 4, Phần D của đề bài.
// Mã chạy được và trả kết quả trông hợp lý. Việc của bạn: kiểm chứng bằng test, sửa chỗ sai,
// giữ chỗ đúng, rồi ghi mọi quyết định vào NHAT_KY_AI.md (Giữ / Sửa / Loại bỏ, lý do, bằng chứng).
// Giữ nguyên tên xuất, tên cột và thứ tự tham số.

// Mỗi mã: số danh mục được áp, số lượt đã dùng và tổng tiền đã giảm. Không tham số.
const couponCategorySummary = `
SELECT
    c.code AS code,
    COUNT(DISTINCT cc.category_id) AS categoryCount,
    COALESCE(r_agg.usedCount, 0) AS usedCount,
    COALESCE(r_agg.totalDiscount, 0) AS totalDiscount
FROM coupons c
LEFT JOIN coupon_categories cc
    ON cc.coupon_id = c.id
LEFT JOIN (
    SELECT
        coupon_id,
        COUNT(*) AS usedCount,
        COALESCE(SUM(discount_amount), 0) AS totalDiscount
    FROM coupon_redemptions
    GROUP BY coupon_id
) r_agg
    ON r_agg.coupon_id = c.id
GROUP BY c.id, c.code, r_agg.usedCount, r_agg.totalDiscount
ORDER BY c.code ASC`;

// Khách hàng đã có đơn nhưng chưa đơn nào áp mã giảm giá. Không tham số.
const customersWithoutCoupon = `
SELECT
    u.id AS id,
    u.full_name AS fullName
FROM users u
WHERE EXISTS (
    SELECT 1
    FROM orders o
    WHERE o.user_id = u.id
)
AND NOT EXISTS (
    SELECT 1
    FROM coupon_redemptions r
    JOIN orders o2
        ON o2.id = r.order_id
    WHERE o2.user_id = u.id
)
ORDER BY u.id ASC`;

// Lịch sử áp mã, mới nhất trước, phân trang. Tham số: [limit, offset].
const redemptionHistoryPage = `
SELECT
    r.id AS redemptionId,
    c.code AS code,
    r.order_id AS orderId,
    r.discount_amount AS discountAmount
FROM coupon_redemptions r
JOIN coupons c
    ON c.id = r.coupon_id
ORDER BY r.redeemed_at DESC, r.id DESC
LIMIT ? OFFSET ?`;

module.exports = {
    couponCategorySummary,
    customersWithoutCoupon,
    redemptionHistoryPage,
};
