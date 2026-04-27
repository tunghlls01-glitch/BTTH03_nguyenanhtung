CREATE DATABASE BTTH03;
USE BTTH03;

CREATE TABLE customers (
    id INT PRIMARY KEY AUTO_INCREMENT,
    full_name VARCHAR(100) NOT NULL,
    phone VARCHAR(15) UNIQUE,
    address VARCHAR(255),
    customer_type ENUM('Normal', 'VIP') DEFAULT 'Normal'
);
CREATE TABLE products (
    id INT PRIMARY KEY AUTO_INCREMENT,
    product_name VARCHAR(100) NOT NULL,
    category VARCHAR(50),
    price DECIMAL(10,2) CHECK (price >= 0),
    stock INT DEFAULT 0 CHECK (stock >= 0)
);
CREATE TABLE orders (
    id INT PRIMARY KEY AUTO_INCREMENT,
    customer_id INT,
    order_date DATE,
    status ENUM('completed', 'cancelled') DEFAULT 'completed',
    FOREIGN KEY (customer_id) REFERENCES customers(id)
);
CREATE TABLE order_details (
    id INT PRIMARY KEY AUTO_INCREMENT,
    order_id INT,
    product_id INT,
    quantity INT CHECK (quantity > 0),
    total_price DECIMAL(10,2),
    FOREIGN KEY (order_id) REFERENCES orders(id),
    FOREIGN KEY (product_id) REFERENCES products(id)
);
INSERT INTO customers (full_name, phone, address, customer_type) 
VALUES
('Nguyen Van A', '0901', 'HCM', 'VIP'),
('Tran Thi B', '0902', 'HN', 'VIP'),
('Le Van C', '0903', 'DN', 'Normal'),
('Pham Thi D', '0904', 'HCM', 'Normal'),
('Hoang Van E', '0905', 'HN', 'Normal'),
('Vo Thi F', '0906', 'DN', 'Normal'), 
('Dang Van G', '0907', 'HCM', 'Normal'); 
INSERT INTO products (product_name, category, price, stock) 
VALUES
('Sữa', 'Thực phẩm', 10000, 100),
('Bánh mì', 'Thực phẩm', 5000, 50),
('Táo', 'Thực phẩm', 3000, 0), 
('Dầu gội', 'Chăm sóc cá nhân', 20000, 30),
('Xà phòng', 'Chăm sóc cá nhân', 8000, 40),
('Kem đánh răng', 'Chăm sóc cá nhân', 15000, 25),
('Coca Cola', 'Đồ uống', 7000, 60),
('Pepsi', 'Đồ uống', 7000, 70),
('Nước lọc', 'Đồ uống', 2000, 200),
('Nước ép', 'Đồ uống', 12000, 80);
INSERT INTO orders (customer_id, order_date, status) 
VALUES
(1, '2025-01-01', 'completed'),
(2, '2025-01-02', 'completed'),
(3, '2025-01-03', 'cancelled'),
(4, '2025-01-04', 'completed'),
(5, '2025-01-05', 'completed');
INSERT INTO order_details (order_id, product_id, quantity, total_price) 
VALUES
(1, 1, 2, 20),
(1, 2, 1, 5),
(2, 3, 5, 15),
(2, 4, 1, 20),
(3, 5, 2, 16),
(3, 6, 1, 15),
(4, 7, 3, 21),
(4, 8, 2, 14),
(4, 9, 5, 10),
(5, 10, 1, 12),
(5, 1, 1, 10),
(5, 2, 2, 10);
UPDATE products
SET stock = stock - 5
WHERE id = 1;
-- tiếp btth 02
-- đồ uống giá 10000 đến 50000 và vẫn còn trong kho 
SELECT product_name, price
FROM products 
WHERE (category = 'Đồ uống') AND (price BETWEEN 10000 AND 50000) AND (stock > 0);
-- tìm khách hàng họ 'Nguyễn' địa chỉ Hà Nội
SELECT full_name, address 
FROM customers
WHERE (full_name LIKE ('Nguyễn%')) AND (address = 'HN');
-- Ngày mua mới nhất lên đầu
SELECT o.id, o.order_date, o.status, c.full_name
FROM orders o
JOIN customers c
ON o.id = c.id
ORDER BY o.order_date DESC;
-- in biên lai: gồm tên khách, ngày mua, tên sản phẩm, số lượng mua, đơn giá.
SELECT c.full_name, o.order_date, p.product_name, od.quantity, od.total_price
FROM customers c
JOIN orders o
ON o.customer_id = c.id
JOIN order_details od 
ON od.order_id = o.id
JOIN products p 
ON od.product_id = p.id;
-- khách hàng chưa mua bất kì đơn nào
SELECT * 
FROM customers c
WHERE NOT EXISTS(SELECT customer_id
				FROM orders o
				WHERE o.customer_id = c.id);
-- tiếp bài thực hành số 3
-- tính tổng tiền siêu thị (trạng thái completed)
SELECT SUM(od.total_price) AS 'tổng giá tiền siêu thị'
FROM order_details od
JOIN orders o
on od.order_id = o.id
WHERE o.status = 'completed';
-- mỗi danh mục bao nhiêu mạt hàng và giá trung bình mỗi danh mục đó
SELECT p.category, COUNT(*) AS 'Số lượng sản phẩm', AVG(p.price) AS 'Giá trung bình'
FROM products p 
WHERE p.stock > 0
GROUP BY p.category;
-- tìm khách chi 500000 trạng thái completed 
SELECT c.full_name, SUM(od.total_price) AS 'tổng tiền chi' 
FROM customers c
JOIN orders o ON o.customer_id = c.id
JOIN order_details od ON od.order_id = o.id
WHERE o.status = 'completed'
GROUP BY c.id, c.full_name
HAVING SUM(od.total_price) > 500000;
-- tìm sản phẩm có giá cao hơn giá trung bình toàn bộ cửa hàng
SELECT product_name, price
FROM products
WHERE price > (SELECT AVG(price)
				FROM products);



