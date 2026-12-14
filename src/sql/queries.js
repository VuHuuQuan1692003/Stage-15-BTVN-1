// Phần B (Mức AI: AI-0): ba truy vấn tra cứu và báo cáo mã giảm giá.
// Mỗi giá trị là một chuỗi SQL; tham số truyền bằng dấu ? theo đúng thứ tự ghi dưới đây.
// Cột trả về dùng bí danh camelCase, đúng thứ tự trong bảng ở Phần B của đề bài.

// Đầu vào: [code]. Đầu ra: id, code, discountType, discountValue, remainingUses; 0 hoặc 1 hàng.
const findCouponByCode = `
SELECT 
    id, 
    code,  
    discount_type AS discountType, discount_value AS discountValue, 
    (max_uses - used_count) AS remainingUses
FROM coupons 
WHERE code = ?
`;

// Đầu vào: [categoryId]. Đầu ra: code, discountType, discountValue, remainingUses; theo code tăng dần.
const activeCouponsForCategory = `
SELECT
  c.code, 
  c.discount_type AS discountType,
  c.discount_value AS discountValue,
  (c.max_uses - c.used_count) AS remainingUses
FROM coupons c JOIN coupon_categories cc ON cc.coupon_id = c.id
WHERE cc.category_id = ? && c.expires_at > NOW() && c.used_count < c.max_uses
ORDER BY c.code ASC
`;

// Đầu vào: không có. Đầu ra: code, usedCount, totalDiscount, usageRank; theo usageRank rồi code tăng dần.
const couponUsageRanking = `
SELECT
    c.code,
    COUNT(r.id) AS usedCount,
    COALESCE(SUM(r.discount_amount), 0) AS totalDiscount,
    RANK() OVER (ORDER BY COUNT(r.id) DESC) AS usageRank
FROM coupons c
LEFT JOIN coupon_redemptions r ON r.coupon_id = c.id
GROUP BY c.id, c.code
ORDER BY usageRank ASC, c.code ASC
`;

module.exports = {
  findCouponByCode,
  activeCouponsForCategory,
  couponUsageRanking,
};
