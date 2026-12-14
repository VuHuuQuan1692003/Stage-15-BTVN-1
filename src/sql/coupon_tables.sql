-- Phần A (Mức AI: AI-0): ba bảng của mô-đun mã giảm giá và một chỉ mục.
-- Tệp chạy trên cơ sở dữ liệu đã có db/schema.sql và db/seed.sql, gửi một lần bằng mysql2 (không dùng DELIMITER).
-- Cột, kiểu, ràng buộc và hành vi khi xóa của từng bảng: bảng ở Phần A của đề bài.

-- Bảng coupons: id, code, discount_type, discount_value, max_uses, used_count, expires_at.

-- Bảng coupon_categories: coupon_id, category_id (quan hệ n-n giữa coupons và categories).

-- Bảng coupon_redemptions: id, coupon_id, order_id, discount_amount, redeemed_at.

-- Chỉ mục idx_redemptions_coupon_date trên coupon_redemptions (coupon_id, redeemed_at).
DROP TABLE IF EXISTS coupon_redemptions;

DROP TABLE IF EXISTS coupon_categories;

DROP TABLE IF EXISTS coupons;

CREATE TABLE coupons (
    id INT UNSIGNED NOT NULL AUTO_INCREMENT PRIMARY KEY,
    code VARCHAR(20) NOT NULL UNIQUE,
    discount_type ENUM('percent', 'amount') NOT NULL,
    discount_value INT UNSIGNED NOT NULL,
    max_uses INT UNSIGNED NOT NULL,
    used_count INT UNSIGNED NOT NULL DEFAULT 0,
    expires_at DATETIME NOT NULL,
    CHECK (discount_value > 0),
    CHECK (
        discount_type <> 'percent'
        OR discount_value <= 100
    ),
    CHECK (used_count <= max_uses)
) ENGINE = InnoDB;

CREATE TABLE coupon_categories (
    coupon_id INT UNSIGNED NOT NULL,
    category_id INT UNSIGNED NOT NULL,
    PRIMARY KEY (coupon_id, category_id),
    CONSTRAINT fk_cc_coupon FOREIGN KEY (coupon_id) REFERENCES coupons (id) ON DELETE CASCADE,
    CONSTRAINT fk_cc_category FOREIGN KEY (category_id) REFERENCES categories (id) ON DELETE RESTRICT
) ENGINE = InnoDB;

CREATE TABLE coupon_redemptions (
    id INT UNSIGNED NOT NULL AUTO_INCREMENT PRIMARY KEY,
    coupon_id INT UNSIGNED NOT NULL,
    order_id INT UNSIGNED NOT NULL UNIQUE,
    discount_amount INT UNSIGNED NOT NULL,
    redeemed_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT fk_cr_coupon FOREIGN KEY (coupon_id) REFERENCES coupons (id) ON DELETE RESTRICT,
    CONSTRAINT fk_cr_order FOREIGN KEY (order_id) REFERENCES orders (id) ON DELETE CASCADE,
    INDEX idx_redemptions_coupon_date (coupon_id, redeemed_at)
) ENGINE = InnoDB;