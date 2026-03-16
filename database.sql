-- =====================================================
-- وَرَق | Digital Bookstore - قاعدة البيانات الرئيسية
-- =====================================================

-- إنشاء قاعدة البيانات
CREATE DATABASE IF NOT EXISTS waraq_bookstore
CHARACTER SET utf8mb4
COLLATE utf8mb4_unicode_ci;

USE waraq_bookstore;

-- =====================================================
-- الجداول الرئيسية
-- =====================================================

-- 1. جدول المستخدمين
CREATE TABLE users (
    id INT PRIMARY KEY AUTO_INCREMENT,
    email VARCHAR(255) UNIQUE NOT NULL,
    password_hash VARCHAR(255) NOT NULL,
    full_name VARCHAR(100) NOT NULL,
    phone VARCHAR(20),
    birth_date DATE,
    gender ENUM('male', 'female', 'other') DEFAULT 'other',
    avatar_url TEXT,
    role ENUM('admin', 'customer', 'author') DEFAULT 'customer',
    is_active BOOLEAN DEFAULT TRUE,
    email_verified BOOLEAN DEFAULT FALSE,
    email_verification_token VARCHAR(255),
    reset_password_token VARCHAR(255),
    reset_password_expires DATETIME,
    last_login DATETIME,
    last_ip VARCHAR(45),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    
    INDEX idx_email (email),
    INDEX idx_role (role),
    INDEX idx_created (created_at)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- 2. جدول العناوين
CREATE TABLE addresses (
    id INT PRIMARY KEY AUTO_INCREMENT,
    user_id INT NOT NULL,
    address_type ENUM('home', 'work', 'other') DEFAULT 'home',
    country VARCHAR(50) NOT NULL,
    city VARCHAR(50) NOT NULL,
    district VARCHAR(50),
    street TEXT,
    building VARCHAR(50),
    apartment VARCHAR(50),
    postal_code VARCHAR(20),
    is_default BOOLEAN DEFAULT FALSE,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    
    FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE,
    INDEX idx_user_default (user_id, is_default)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- 3. جدول المؤلفين
CREATE TABLE authors (
    id INT PRIMARY KEY AUTO_INCREMENT,
    user_id INT UNIQUE,
    name VARCHAR(100) NOT NULL,
    name_ar VARCHAR(100),
    bio TEXT,
    bio_ar TEXT,
    photo_url TEXT,
    nationality VARCHAR(50),
    birth_year INT,
    death_year INT,
    website VARCHAR(255),
    email VARCHAR(255),
    is_featured BOOLEAN DEFAULT FALSE,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    
    FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE SET NULL,
    INDEX idx_featured (is_featured),
    INDEX idx_name (name)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- 4. جدول التصنيفات
CREATE TABLE categories (
    id INT PRIMARY KEY AUTO_INCREMENT,
    parent_id INT NULL,
    name VARCHAR(50) NOT NULL,
    name_ar VARCHAR(50) NOT NULL,
    slug VARCHAR(60) UNIQUE NOT NULL,
    description TEXT,
    description_ar TEXT,
    icon VARCHAR(50),
    color VARCHAR(7) DEFAULT '#c9a84c',
    cover_image TEXT,
    sort_order INT DEFAULT 0,
    is_active BOOLEAN DEFAULT TRUE,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    
    FOREIGN KEY (parent_id) REFERENCES categories(id) ON DELETE SET NULL,
    INDEX idx_parent (parent_id),
    INDEX idx_slug (slug),
    INDEX idx_active (is_active)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- 5. جدول الكتب
CREATE TABLE books (
    id INT PRIMARY KEY AUTO_INCREMENT,
    title VARCHAR(255) NOT NULL,
    title_ar VARCHAR(255) NOT NULL,
    slug VARCHAR(270) UNIQUE NOT NULL,
    isbn VARCHAR(20),
    description TEXT,
    description_ar TEXT,
    short_description VARCHAR(500),
    short_description_ar VARCHAR(500),
    author_id INT NOT NULL,
    price DECIMAL(10,2) NOT NULL,
    price_old DECIMAL(10,2),
    discount_percent INT DEFAULT 0,
    pages INT,
    language ENUM('ar', 'en', 'both') DEFAULT 'ar',
    publication_year INT,
    publisher VARCHAR(100),
    cover_color_start VARCHAR(7) DEFAULT '#1e4d40',
    cover_color_end VARCHAR(7) DEFAULT '#27695a',
    cover_image TEXT,
    file_pdf TEXT,
    file_epub TEXT,
    file_mobi TEXT,
    file_sample TEXT,
    file_size_mb DECIMAL(5,2),
    is_featured BOOLEAN DEFAULT FALSE,
    is_bestseller BOOLEAN DEFAULT FALSE,
    is_new BOOLEAN DEFAULT TRUE,
    is_active BOOLEAN DEFAULT TRUE,
    in_stock BOOLEAN DEFAULT TRUE,
    stock_quantity INT DEFAULT 999,
    views_count INT DEFAULT 0,
    sales_count INT DEFAULT 0,
    rating_avg DECIMAL(2,1) DEFAULT 0,
    rating_count INT DEFAULT 0,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    
    FOREIGN KEY (author_id) REFERENCES authors(id) ON DELETE RESTRICT,
    INDEX idx_slug (slug),
    INDEX idx_featured (is_featured),
    INDEX idx_bestseller (is_bestseller),
    INDEX idx_new (is_new),
    INDEX idx_active (is_active),
    INDEX idx_price (price),
    INDEX idx_rating (rating_avg),
    INDEX idx_sales (sales_count),
    INDEX idx_created (created_at),
    
    FULLTEXT INDEX ft_search (title, title_ar, description, description_ar)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- 6. جدول ربط الكتب بالتصنيفات
CREATE TABLE book_categories (
    book_id INT NOT NULL,
    category_id INT NOT NULL,
    PRIMARY KEY (book_id, category_id),
    FOREIGN KEY (book_id) REFERENCES books(id) ON DELETE CASCADE,
    FOREIGN KEY (category_id) REFERENCES categories(id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- 7. جدول الوسوم
CREATE TABLE tags (
    id INT PRIMARY KEY AUTO_INCREMENT,
    name VARCHAR(50) NOT NULL,
    name_ar VARCHAR(50) NOT NULL,
    slug VARCHAR(60) UNIQUE NOT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- 8. جدول ربط الكتب بالوسوم
CREATE TABLE book_tags (
    book_id INT NOT NULL,
    tag_id INT NOT NULL,
    PRIMARY KEY (book_id, tag_id),
    FOREIGN KEY (book_id) REFERENCES books(id) ON DELETE CASCADE,
    FOREIGN KEY (tag_id) REFERENCES tags(id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- 9. جدول سلة المشتريات
CREATE TABLE carts (
    id INT PRIMARY KEY AUTO_INCREMENT,
    user_id INT NOT NULL,
    session_id VARCHAR(100),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    
    FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE,
    INDEX idx_user (user_id),
    INDEX idx_session (session_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- 10. جدول عناصر السلة
CREATE TABLE cart_items (
    id INT PRIMARY KEY AUTO_INCREMENT,
    cart_id INT NOT NULL,
    book_id INT NOT NULL,
    quantity INT DEFAULT 1,
    price_at_time DECIMAL(10,2) NOT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    
    FOREIGN KEY (cart_id) REFERENCES carts(id) ON DELETE CASCADE,
    FOREIGN KEY (book_id) REFERENCES books(id) ON DELETE CASCADE,
    UNIQUE KEY unique_cart_book (cart_id, book_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- 11. جدول الطلبات
CREATE TABLE orders (
    id INT PRIMARY KEY AUTO_INCREMENT,
    order_number VARCHAR(20) UNIQUE NOT NULL,
    user_id INT NOT NULL,
    address_id INT,
    subtotal DECIMAL(10,2) NOT NULL,
    tax DECIMAL(10,2) DEFAULT 0,
    discount DECIMAL(10,2) DEFAULT 0,
    total DECIMAL(10,2) NOT NULL,
    status ENUM(
        'pending', 'processing', 'completed', 'cancelled', 
        'refunded', 'failed'
    ) DEFAULT 'pending',
    payment_method ENUM('credit_card', 'paypal', 'bank_transfer', 'wallet') NOT NULL,
    payment_status ENUM('pending', 'paid', 'failed', 'refunded') DEFAULT 'pending',
    payment_id VARCHAR(255),
    notes TEXT,
    admin_notes TEXT,
    ip_address VARCHAR(45),
    user_agent TEXT,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    
    FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE RESTRICT,
    FOREIGN KEY (address_id) REFERENCES addresses(id) ON DELETE SET NULL,
    INDEX idx_order_number (order_number),
    INDEX idx_user_status (user_id, status),
    INDEX idx_created (created_at)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- 12. جدول عناصر الطلب
CREATE TABLE order_items (
    id INT PRIMARY KEY AUTO_INCREMENT,
    order_id INT NOT NULL,
    book_id INT NOT NULL,
    quantity INT NOT NULL,
    price_at_time DECIMAL(10,2) NOT NULL,
    discount_at_time DECIMAL(10,2) DEFAULT 0,
    download_token VARCHAR(100) UNIQUE,
    download_limit INT DEFAULT 5,
    download_count INT DEFAULT 0,
    downloads_remaining INT DEFAULT 5,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    
    FOREIGN KEY (order_id) REFERENCES orders(id) ON DELETE CASCADE,
    FOREIGN KEY (book_id) REFERENCES books(id) ON DELETE RESTRICT,
    INDEX idx_order (order_id),
    INDEX idx_token (download_token)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- 13. جدول سجل التحميلات
CREATE TABLE downloads (
    id INT PRIMARY KEY AUTO_INCREMENT,
    order_item_id INT NOT NULL,
    user_id INT NOT NULL,
    book_id INT NOT NULL,
    ip_address VARCHAR(45),
    user_agent TEXT,
    downloaded_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    
    FOREIGN KEY (order_item_id) REFERENCES order_items(id) ON DELETE CASCADE,
    FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE,
    FOREIGN KEY (book_id) REFERENCES books(id) ON DELETE CASCADE,
    INDEX idx_user (user_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- 14. جدول المراجعات والتقييمات
CREATE TABLE reviews (
    id INT PRIMARY KEY AUTO_INCREMENT,
    book_id INT NOT NULL,
    user_id INT NOT NULL,
    order_id INT,
    rating TINYINT NOT NULL CHECK (rating BETWEEN 1 AND 5),
    title VARCHAR(255),
    comment TEXT,
    is_verified_purchase BOOLEAN DEFAULT FALSE,
    is_approved BOOLEAN DEFAULT FALSE,
    helpful_count INT DEFAULT 0,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    
    FOREIGN KEY (book_id) REFERENCES books(id) ON DELETE CASCADE,
    FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE,
    FOREIGN KEY (order_id) REFERENCES orders(id) ON DELETE SET NULL,
    UNIQUE KEY unique_user_book (user_id, book_id),
    INDEX idx_book_rating (book_id, rating),
    INDEX idx_approved (is_approved)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- 15. جدول الإعجابات بالمراجعات
CREATE TABLE review_helpful (
    review_id INT NOT NULL,
    user_id INT NOT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (review_id, user_id),
    FOREIGN KEY (review_id) REFERENCES reviews(id) ON DELETE CASCADE,
    FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- 16. جدول المفضلة
CREATE TABLE wishlists (
    user_id INT NOT NULL,
    book_id INT NOT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (user_id, book_id),
    FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE,
    FOREIGN KEY (book_id) REFERENCES books(id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- 17. جدول القسائم والكوبونات
CREATE TABLE coupons (
    id INT PRIMARY KEY AUTO_INCREMENT,
    code VARCHAR(50) UNIQUE NOT NULL,
    description TEXT,
    discount_type ENUM('percentage', 'fixed') NOT NULL,
    discount_value DECIMAL(10,2) NOT NULL,
    min_purchase DECIMAL(10,2) DEFAULT 0,
    max_discount DECIMAL(10,2),
    usage_limit INT DEFAULT 1,
    usage_count INT DEFAULT 0,
    per_user_limit INT DEFAULT 1,
    start_date DATETIME NOT NULL,
    end_date DATETIME NOT NULL,
    is_active BOOLEAN DEFAULT TRUE,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    
    INDEX idx_code (code),
    INDEX idx_dates (start_date, end_date),
    INDEX idx_active (is_active)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- 18. جدول استخدام القسائم
CREATE TABLE coupon_usage (
    id INT PRIMARY KEY AUTO_INCREMENT,
    coupon_id INT NOT NULL,
    user_id INT NOT NULL,
    order_id INT,
    used_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    
    FOREIGN KEY (coupon_id) REFERENCES coupons(id) ON DELETE CASCADE,
    FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE,
    FOREIGN KEY (order_id) REFERENCES orders(id) ON DELETE SET NULL,
    INDEX idx_coupon_user (coupon_id, user_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- 19. جدول الاشتراكات البريدية
CREATE TABLE newsletter_subscribers (
    id INT PRIMARY KEY AUTO_INCREMENT,
    email VARCHAR(255) UNIQUE NOT NULL,
    user_id INT,
    name VARCHAR(100),
    is_active BOOLEAN DEFAULT TRUE,
    subscribed_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    unsubscribed_at TIMESTAMP NULL,
    unsubscribe_token VARCHAR(255) UNIQUE,
    
    FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE SET NULL,
    INDEX idx_email (email),
    INDEX idx_active (is_active)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- 20. جدول الرسائل
CREATE TABLE messages (
    id INT PRIMARY KEY AUTO_INCREMENT,
    user_id INT,
    name VARCHAR(100) NOT NULL,
    email VARCHAR(255) NOT NULL,
    subject VARCHAR(255) NOT NULL,
    message TEXT NOT NULL,
    status ENUM('unread', 'read', 'replied') DEFAULT 'unread',
    replied_at TIMESTAMP NULL,
    replied_by INT,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    
    FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE SET NULL,
    FOREIGN KEY (replied_by) REFERENCES users(id) ON DELETE SET NULL,
    INDEX idx_status (status),
    INDEX idx_created (created_at)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- =====================================================
-- الإجراءات المخزنة
-- =====================================================

-- إجراء لتحديث متوسط التقييمات
DELIMITER //
CREATE PROCEDURE UpdateBookRating(IN bookId INT)
BEGIN
    UPDATE books b
    SET 
        rating_avg = (
            SELECT COALESCE(AVG(rating), 0)
            FROM reviews
            WHERE book_id = bookId AND is_approved = TRUE
        ),
        rating_count = (
            SELECT COUNT(*)
            FROM reviews
            WHERE book_id = bookId AND is_approved = TRUE
        )
    WHERE b.id = bookId;
END//
DELIMITER ;

-- إجراء لإنشاء طلب جديد
DELIMITER //
CREATE PROCEDURE CreateOrder(
    IN p_user_id INT,
    IN p_address_id INT,
    IN p_payment_method ENUM('credit_card', 'paypal', 'bank_transfer', 'wallet'),
    OUT p_order_id INT
)
BEGIN
    DECLARE v_cart_id INT;
    DECLARE v_subtotal DECIMAL(10,2);
    DECLARE v_order_number VARCHAR(20);
    
    -- الحصول على سلة المستخدم
    SELECT id INTO v_cart_id FROM carts WHERE user_id = p_user_id LIMIT 1;
    
    -- حساب المجموع
    SELECT SUM(ci.quantity * ci.price_at_time) INTO v_subtotal
    FROM cart_items ci
    WHERE ci.cart_id = v_cart_id;
    
    -- إنشاء رقم طلب فريد
    SET v_order_number = CONCAT('ORD-', DATE_FORMAT(NOW(), '%Y%m%d'), '-', LPAD(FLOOR(RAND() * 10000), 4, '0'));
    
    -- إنشاء الطلب
    INSERT INTO orders (order_number, user_id, address_id, subtotal, total, payment_method)
    VALUES (v_order_number, p_user_id, p_address_id, v_subtotal, v_subtotal, p_payment_method);
    
    SET p_order_id = LAST_INSERT_ID();
    
    -- نقل عناصر السلة إلى الطلب
    INSERT INTO order_items (order_id, book_id, quantity, price_at_time)
    SELECT p_order_id, ci.book_id, ci.quantity, ci.price_at_time
    FROM cart_items ci
    WHERE ci.cart_id = v_cart_id;
    
    -- تفريغ السلة
    DELETE FROM cart_items WHERE cart_id = v_cart_id;
    
    -- تحديث مبيعات الكتب
    UPDATE books b
    SET sales_count = sales_count + (
        SELECT SUM(quantity)
        FROM order_items oi
        WHERE oi.order_id = p_order_id AND oi.book_id = b.id
    )
    WHERE b.id IN (SELECT book_id FROM order_items WHERE order_id = p_order_id);
END//
DELIMITER ;

-- =====================================================
-- المشغلات (Triggers)
-- =====================================================

-- تحديث تقييم الكتاب بعد إضافة مراجعة
DELIMITER //
CREATE TRIGGER after_review_insert
AFTER INSERT ON reviews
FOR EACH ROW
BEGIN
    IF NEW.is_approved = TRUE THEN
        CALL UpdateBookRating(NEW.book_id);
    END IF;
END//
DELIMITER ;

-- تحديث تقييم الكتاب بعد تحديث المراجعة
DELIMITER //
CREATE TRIGGER after_review_update
AFTER UPDATE ON reviews
FOR EACH ROW
BEGIN
    IF NEW.is_approved != OLD.is_approved OR NEW.rating != OLD.rating THEN
        CALL UpdateBookRating(NEW.book_id);
    END IF;
END//
DELIMITER ;

-- إنشاء سلة افتراضية للمستخدم الجديد
DELIMITER //
CREATE TRIGGER after_user_insert
AFTER INSERT ON users
FOR EACH ROW
BEGIN
    INSERT INTO carts (user_id, session_id) VALUES (NEW.id, NULL);
END//
DELIMITER ;

-- =====================================================
-- البيانات الأولية
-- =====================================================

-- إضافة التصنيفات الرئيسية
INSERT INTO categories (name, name_ar, slug, icon, color, sort_order) VALUES
('Technology', 'تقنية', 'technology', '💻', '#1a3a5c', 1),
('Business', 'أعمال', 'business', '📈', '#5c1a1a', 2),
('Self Development', 'تنمية ذاتية', 'self-development', '🌱', '#1e4d40', 3),
('Literature', 'أدب', 'literature', '📜', '#5c3a1a', 4),
('Science', 'علوم', 'science', '🔬', '#1a1a3e', 5),
('History', 'تاريخ', 'history', '🏛️', '#4a3728', 6),
('Philosophy', 'فلسفة', 'philosophy', '🧠', '#3a1a5c', 7),
('Religion', 'دين', 'religion', '🕋', '#2d5c1a', 8),
('Arts', 'فنون', 'arts', '🎨', '#8b4513', 9),
('Children', 'أطفال', 'children', '🧸', '#c94c4c', 10);

-- إضافة بعض التصنيفات الفرعية
INSERT INTO categories (parent_id, name, name_ar, slug, icon, color, sort_order) VALUES
(1, 'Programming', 'برمجة', 'programming', '👨‍💻', '#1f5580', 1),
(1, 'AI & Data', 'ذكاء اصطناعي', 'ai-data', '🤖', '#2c3e50', 2),
(2, 'Entrepreneurship', 'ريادة أعمال', 'entrepreneurship', '🚀', '#7a2222', 1),
(2, 'Marketing', 'تسويق', 'marketing', '📊', '#8b4513', 2),
(3, 'Productivity', 'إنتاجية', 'productivity', '⚡', '#27695a', 1),
(3, 'Motivation', 'تحفيز', 'motivation', '💪', '#27ae60', 2),
(4, 'Novels', 'روايات', 'novels', '📖', '#7a4e22', 1),
(4, 'Poetry', 'شعر', 'poetry', '📝', '#8b6914', 2);

-- إضافة بعض المؤلفين
INSERT INTO authors (name, name_ar, bio, nationality, is_featured) VALUES
('Mark Manson', 'مارك مانسون', 'American author and blogger known for his self-help books', 'American', TRUE),
('Ahmed Almutairi', 'أحمد المطيري', 'Saudi software engineer and technical author', 'Saudi', TRUE),
('Peter Thiel', 'بيتر ثيل', 'German-American entrepreneur and author', 'American', TRUE),
('Stephen Hawking', 'ستيفن هوكينج', 'British theoretical physicist', 'British', TRUE),
('Gabriel Garcia Marquez', 'غابريال ماركيز', 'Colombian novelist', 'Colombian', TRUE),
('Charles Duhigg', 'تشارلز دوهيغ', 'American journalist and author', 'American', TRUE),
('Fyodor Dostoevsky', 'فيودور دوستويفسكي', 'Russian novelist', 'Russian', TRUE),
('Daniel Kahneman', 'دانيال كانيمان', 'Israeli-American psychologist', 'Israeli-American', TRUE),
('Ibn Khaldun', 'ابن خلدون', 'Arab historian and philosopher', 'Tunisian', TRUE);

-- إضافة بعض الكتب
INSERT INTO books (
    title, title_ar, slug, description, description_ar, 
    author_id, price, price_old, pages, cover_color_start, cover_color_end,
    is_featured, is_bestseller, is_new
) VALUES
('The Subtle Art of Not Giving a F*ck', 'فن عدم المبالاة', 'subtle-art-not-giving-fck',
 'A counterintuitive approach to living a good life',
 'كتاب يقدم منهجاً ثورياً لعيش حياة هادئة بالتركيز على ما يستحق الاهتمام',
 1, 9.99, 14.99, 212, '#1e4d40', '#27695a', TRUE, TRUE, FALSE),

('Python for Beginners', 'بايثون للمبتدئين', 'python-for-beginners',
 'Comprehensive guide to learn Python from scratch',
 'دليلك الشامل لتعلم لغة Python من الصفر حتى الاحتراف مع أمثلة عملية',
 2, 12.99, NULL, 380, '#1a3a5c', '#1f5580', TRUE, FALSE, TRUE),

('Zero to One', 'الشركة الناشئة', 'zero-to-one',
 'Notes on startups, or how to build the future',
 'كيف تبني شركة تغير العالم من منظور أحد أبرز رواد الأعمال',
 3, 10.99, 15.99, 210, '#5c1a1a', '#7a2222', TRUE, TRUE, FALSE);

-- ربط الكتب بالتصنيفات
INSERT INTO book_categories (book_id, category_id) VALUES
(1, 3), (1, 6),
(2, 1), (2, 1),
(3, 2), (3, 2);

-- إضافة بعض الوسوم
INSERT INTO tags (name, name_ar, slug) VALUES
('bestseller', 'الأكثر مبيعاً', 'bestseller'),
('new', 'جديد', 'new'),
('sale', 'خصم', 'sale'),
('classic', 'كلاسيكي', 'classic'),
('arabic', 'عربي', 'arabic');

-- ربط الكتب بالوسوم
INSERT INTO book_tags (book_id, tag_id) VALUES
(1, 1), (2, 2), (3, 3);

-- إضافة كوبونات
INSERT INTO coupons (code, description, discount_type, discount_value, min_purchase, start_date, end_date) VALUES
('WELCOME15', 'خصم 15% للعملاء الجدد', 'percentage', 15.00, 0, NOW(), DATE_ADD(NOW(), INTERVAL 30 DAY)),
('SUMMER10', 'خصم 10% على جميع الكتب', 'percentage', 10.00, 0, NOW(), DATE_ADD(NOW(), INTERVAL 60 DAY)),
('FIXED5', 'خصم 5$ على أي كتاب', 'fixed', 5.00, 10, NOW(), DATE_ADD(NOW(), INTERVAL 90 DAY));

-- =====================================================
-- المستخدمين والصلاحيات
-- =====================================================

-- إنشاء مستخدم للتطبيق
CREATE USER IF NOT EXISTS 'waraq_app'@'localhost' IDENTIFIED BY 'Waraq@2025Secure!';
GRANT SELECT, INSERT, UPDATE, DELETE ON waraq_bookstore.* TO 'waraq_app'@'localhost';

-- إنشاء مستخدم للإدارة
CREATE USER IF NOT EXISTS 'waraq_admin'@'localhost' IDENTIFIED BY 'Admin@2025Strong!';
GRANT ALL PRIVILEGES ON waraq_bookstore.* TO 'waraq_admin'@'localhost';

FLUSH PRIVILEGES;

-- =====================================================
-- عرض حالة قاعدة البيانات
-- =====================================================

SELECT '✅ قاعدة بيانات وَرَق جاهزة للاستخدام!' AS Status;
SELECT CONCAT('📊 عدد الجداول: ', COUNT(*)) AS Tables_Count FROM information_schema.tables WHERE table_schema = 'waraq_bookstore';