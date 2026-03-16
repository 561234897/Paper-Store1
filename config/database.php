<?php
// =====================================================
// config/database.php - اتصال PDO آمن بقاعدة البيانات
// =====================================================

class Database {
    private static $instance = null;
    private $connection;
    private $statement;
    
    private $host = 'localhost';
    private $dbname = 'waraq_bookstore';
    private $username = 'waraq_app';
    private $password = 'Waraq@2025Secure!';
    private $charset = 'utf8mb4';
    
    private function __construct() {
        try {
            $dsn = "mysql:host={$this->host};dbname={$this->dbname};charset={$this->charset}";
            $options = [
                PDO::ATTR_ERRMODE => PDO::ERRMODE_EXCEPTION,
                PDO::ATTR_DEFAULT_FETCH_MODE => PDO::FETCH_ASSOC,
                PDO::ATTR_EMULATE_PREPARES => false,
                PDO::MYSQL_ATTR_INIT_COMMAND => "SET NAMES utf8mb4 COLLATE utf8mb4_unicode_ci"
            ];
            
            $this->connection = new PDO($dsn, $this->username, $this->password, $options);
            
        } catch (PDOException $e) {
            error_log("Database connection failed: " . $e->getMessage());
            throw new Exception("Database connection error. Please try again later.");
        }
    }
    
    public static function getInstance() {
        if (self::$instance === null) {
            self::$instance = new self();
        }
        return self::$instance;
    }
    
    public function getConnection() {
        return $this->connection;
    }
    
    // تنفيذ استعلام مع المعاملات
    public function query($sql, $params = []) {
        try {
            $this->statement = $this->connection->prepare($sql);
            $this->statement->execute($params);
            return $this->statement;
        } catch (PDOException $e) {
            error_log("Query failed: " . $e->getMessage());
            throw new Exception("Query execution failed.");
        }
    }
    
    // جلب سجل واحد
    public function fetchOne($sql, $params = []) {
        return $this->query($sql, $params)->fetch();
    }
    
    // جلب جميع السجلات
    public function fetchAll($sql, $params = []) {
        return $this->query($sql, $params)->fetchAll();
    }
    
    // إدراج وإرجاع ID
    public function insert($sql, $params = []) {
        $this->query($sql, $params);
        return $this->connection->lastInsertId();
    }
    
    // بدء معاملة
    public function beginTransaction() {
        return $this->connection->beginTransaction();
    }
    
    // تأكيد المعاملة
    public function commit() {
        return $this->connection->commit();
    }
    
    // تراجع عن المعاملة
    public function rollback() {
        return $this->connection->rollback();
    }
    
    // منع الاستنساخ
    private function __clone() {}
    
    // منع إعادة الإنشاء
    public function __wakeup() {}
}