DROP PROCEDURE IF EXISTS sp_apply_coupon;

CREATE PROCEDURE sp_apply_coupon(
    IN p_order_id INT UNSIGNED,
    IN p_code VARCHAR(20),
    OUT p_discount INT UNSIGNED
)
BEGIN
    DECLARE v_coupon_id INT UNSIGNED;
    DECLARE v_discount_type VARCHAR(20);
    DECLARE v_discount_value INT UNSIGNED;
    DECLARE v_expires_at DATETIME;
    DECLARE v_used_count INT UNSIGNED;
    DECLARE v_max_uses INT UNSIGNED;

    DECLARE v_order_exists INT DEFAULT 0;
    DECLARE v_has_cat_rule INT DEFAULT 0;
    DECLARE v_eligible_amount BIGINT UNSIGNED DEFAULT 0;

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        RESIGNAL;
    END;

    START TRANSACTION;

    SELECT id, discount_type, discount_value, expires_at, used_count, max_uses
    INTO v_coupon_id, v_discount_type, v_discount_value, v_expires_at, v_used_count, v_max_uses
    FROM coupons
    WHERE code = p_code
    FOR UPDATE;

    IF v_coupon_id IS NULL THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Mã giảm giá không tồn tại';
    END IF;

    IF v_expires_at <= NOW() THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Mã giảm giá đã hết hạn';
    END IF;

    SELECT COUNT(*) INTO v_order_exists
    FROM orders
    WHERE id = p_order_id;

    IF v_order_exists = 0 THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Đơn hàng không tồn tại';
    END IF;

    SELECT COUNT(*) INTO v_has_cat_rule
    FROM coupon_categories
    WHERE coupon_id = v_coupon_id;

    IF v_has_cat_rule > 0 THEN
        SELECT COALESCE(SUM(oi.quantity * oi.unit_price), 0)
        INTO v_eligible_amount
        FROM order_items oi
        JOIN products p ON oi.product_id = p.id
        JOIN coupon_categories cc ON cc.coupon_id = v_coupon_id AND cc.category_id = p.category_id
        WHERE oi.order_id = p_order_id;
    ELSE
        SELECT COALESCE(SUM(oi.quantity * oi.unit_price), 0)
        INTO v_eligible_amount
        FROM order_items oi
        WHERE oi.order_id = p_order_id;
    END IF;

    IF v_eligible_amount <= 0 THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Đơn hàng không có sản phẩm thuộc danh mục áp dụng';
    END IF;

    IF v_used_count >= v_max_uses THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Mã giảm giá đã hết lượt sử dụng';
    END IF;

    IF v_discount_type = 'percent' THEN
        SET p_discount = FLOOR(v_eligible_amount * v_discount_value / 100);
    ELSE
        SET p_discount = LEAST(v_discount_value, v_eligible_amount);
    END IF;

    UPDATE coupons
    SET used_count = used_count + 1
    WHERE id = v_coupon_id;

    INSERT INTO coupon_redemptions (coupon_id, order_id, discount_amount)
    VALUES (v_coupon_id, p_order_id, p_discount);

    COMMIT;
END;