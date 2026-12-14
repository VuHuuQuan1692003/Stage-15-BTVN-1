DROP TRIGGER IF EXISTS trg_coupon_redemptions_after_delete;

DROP VIEW IF EXISTS v_order_payments;

-- Trigger chạy sau khi xóa một hàng của coupon_redemptions.
-- Đầu vào: OLD (hàng vừa bị xóa). Đầu ra: used_count của mã tương ứng giảm 1.
CREATE TRIGGER trg_coupon_redemptions_after_delete
AFTER DELETE ON coupon_redemptions
FOR EACH ROW
BEGIN
    UPDATE coupons
    SET used_count = GREATEST(CAST(used_count AS SIGNED) - 1, 0)
    WHERE id = OLD.coupon_id;
END;

-- View v_order_payments: mỗi đơn hàng một hàng.
-- Cột theo thứ tự: order_id, customer_name, total, coupon_code, discount_amount, payable.
CREATE VIEW v_order_payments AS
SELECT
    o.id AS order_id,
    u.full_name AS customer_name,
    o.total AS total,
    c.code AS coupon_code,
    COALESCE(cr.discount_amount, 0) AS discount_amount,
    o.total - COALESCE(cr.discount_amount, 0) AS payable
FROM
    orders o
    LEFT JOIN users u ON o.user_id = u.id
    LEFT JOIN coupon_redemptions cr ON o.id = cr.order_id
    LEFT JOIN coupons c ON cr.coupon_id = c.id;