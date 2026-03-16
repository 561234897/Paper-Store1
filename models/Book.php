<?php
// =====================================================
// models/Book.php - نموذج الكتاب مع العمليات المتقدمة
// =====================================================

require_once __DIR__ . '/../config/database.php';

class Book {
    private $db;
    
    public function __construct() {
        $this->db = Database::getInstance();
    }
    
    // جلب الكتب مع التصفية والبحث
    public function getBooks($filters = [], $page = 1, $perPage = 12) {
        $offset = ($page - 1) * $perPage;
        
        $sql = "SELECT 
                    b.*, 
                    a.name as author_name,
                    a.name_ar as author_name_ar,
                    COALESCE(
                        (SELECT GROUP_CONCAT(c.name_ar SEPARATOR ' | ') 
                         FROM book_categories bc 
                         JOIN categories c ON bc.category_id = c.id 
                         WHERE bc.book_id = b.id),
                        ''
                    ) as categories
                FROM books b
                LEFT JOIN authors a ON b.author_id = a.id
                WHERE b.is_active = 1";
        
        $params = [];
        
        // تطبيق التصفية
        if (!empty($filters['category'])) {
            $sql .= " AND b.id IN (
                SELECT book_id FROM book_categories 
                WHERE category_id = :category_id
            )";
            $params[':category_id'] = $filters['category'];
        }
        
        if (!empty($filters['author'])) {
            $sql .= " AND b.author_id = :author_id";
            $params[':author_id'] = $filters['author'];
        }
        
        if (!empty($filters['search'])) {
            $sql .= " AND MATCH(b.title, b.title_ar, b.description, b.description_ar) 
                     AGAINST(:search IN NATURAL LANGUAGE MODE)";
            $params[':search'] = $filters['search'];
        }
        
        if (!empty($filters['min_price'])) {
            $sql .= " AND b.price >= :min_price";
            $params[':min_price'] = $filters['min_price'];
        }
        
        if (!empty($filters['max_price'])) {
            $sql .= " AND b.price <= :max_price";
            $params[':max_price'] = $filters['max_price'];
        }
        
        if (!empty($filters['featured'])) {
            $sql .= " AND b.is_featured = 1";
        }
        
        if (!empty($filters['bestseller'])) {
            $sql .= " AND b.is_bestseller = 1";
        }
        
        // ترتيب النتائج
        $orderBy = "b.created_at DESC";
        if (!empty($filters['sort'])) {
            switch ($filters['sort']) {
                case 'price_asc':
                    $orderBy = "b.price ASC";
                    break;
                case 'price_desc':
                    $orderBy = "b.price DESC";
                    break;
                case 'rating':
                    $orderBy = "b.rating_avg DESC";
                    break;
                case 'popular':
                    $orderBy = "b.sales_count DESC";
                    break;
                case 'title':
                    $orderBy = "b.title_ar ASC";
                    break;
            }
        }
        
        $sql .= " ORDER BY {$orderBy} LIMIT :limit OFFSET :offset";
        
        // تنفيذ الاستعلام
        $stmt = $this->db->query($sql, $params + [
            ':limit' => $perPage,
            ':offset' => $offset
        ]);
        
        return $stmt->fetchAll();
    }
    
    // جلب كتاب واحد مع التفاصيل الكاملة
    public function getBook($id, $slug = null) {
        $sql = "SELECT 
                    b.*,
                    a.id as author_id,
                    a.name as author_name,
                    a.name_ar as author_name_ar,
                    a.bio_ar as author_bio,
                    a.photo_url as author_photo,
                    a.nationality as author_nationality,
                    (
                        SELECT JSON_ARRAYAGG(
                            JSON_OBJECT(
                                'id', c.id,
                                'name', c.name_ar,
                                'slug', c.slug
                            )
                        )
                        FROM book_categories bc
                        JOIN categories c ON bc.category_id = c.id
                        WHERE bc.book_id = b.id
                    ) as categories,
                    (
                        SELECT JSON_ARRAYAGG(
                            JSON_OBJECT(
                                'id', t.id,
                                'name',