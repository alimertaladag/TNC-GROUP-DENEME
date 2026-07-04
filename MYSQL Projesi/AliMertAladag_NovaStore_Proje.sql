-- BÖLÜM 1: Veri Tabanı Tasarımı (Logical Design ve DDL)
-- 1. Veri Tabanı Oluşturma
CREATE DATABASE NovaStoreDB;
GO

USE NovaStoreDB;
GO

-- 2. Tablo Gereksinimleri
-- A. Categories Tablosu
CREATE TABLE Categories (
    CategoryID INT IDENTITY(1,1) PRIMARY KEY,
    CategoryName VARCHAR(50) NOT NULL
);

-- B. Products Tablosu
CREATE TABLE Products (
    ProductID INT IDENTITY(1,1) PRIMARY KEY,
    ProductName VARCHAR(100) NOT NULL,
    Price DECIMAL(10,2),
    Stock INT DEFAULT 0,
    CategoryID INT FOREIGN KEY REFERENCES Categories(CategoryID)
);

-- C. Customers Tablosu
CREATE TABLE Customers (
    CustomerID INT IDENTITY(1,1) PRIMARY KEY,
    FullName VARCHAR(50),
    City VARCHAR(20),
    Email VARCHAR(100) UNIQUE
);

-- D. Orders Tablosu
CREATE TABLE Orders (
    OrderID INT IDENTITY(1,1) PRIMARY KEY,
    CustomerID INT FOREIGN KEY REFERENCES Customers(CustomerID),
    OrderDate DATETIME DEFAULT GETDATE(),
    TotalAmount DECIMAL(10,2)
);

-- E. OrderDetails Tablosu (Ara Tablo)
CREATE TABLE OrderDetails (
    DetailID INT IDENTITY(1,1) PRIMARY KEY,
    OrderID INT FOREIGN KEY REFERENCES Orders(OrderID),
    ProductID INT FOREIGN KEY REFERENCES Products(ProductID),
    Quantity INT
);
GO

-- BÖLÜM 2: Veri Girişi (DML - Insert)
-- Görev 1: Kategoriler
INSERT INTO Categories (CategoryName) VALUES 
('Elektronik'), ('Giyim'), ('Kitap'), ('Kozmetik'), ('Ev ve Yaşam');

-- Görev 2: Ürünler
INSERT INTO Products (ProductName, Price, Stock, CategoryID) VALUES 
('Akıllı Telefon', 35000.00, 15, 1),
('Bluetooth Kulaklık', 1500.00, 50, 1),
('Kışlık Mont', 2000.00, 10, 2),
('Spor Ayakkabı', 1800.00, 25, 2),
('SQL Veri Tabanı Mantığı', 300.00, 40, 3),
('Bilim Kurgu Romanı', 150.00, 60, 3),
('Nemlendirici Krem', 450.00, 18, 4),
('Erkek Parfümü', 1200.00, 12, 4),
('Çalışma Masası', 2500.00, 8, 5),
('Masa Lambası', 400.00, 30, 5),
('Tişört', 250.00, 100, 2),
('Kahve Makinesi', 4500.00, 5, 1);

-- Görev 3: Müşteriler
INSERT INTO Customers (FullName, City, Email) VALUES 
('Ahmet Yılmaz', 'İstanbul', 'ahmet.y@test.com'),
('Ayşe Kaya', 'Ankara', 'ayse.k@test.com'),
('Mehmet Demir', 'İzmir', 'mehmet.d@test.com'),
('Fatma Şahin', 'Bursa', 'fatma.s@test.com'),
('Caner Çelik', 'Antalya', 'caner.c@test.com');

-- Görev 4: Siparişler ve Ara Tablo (Dummy Data)
-- Sipariş 1
INSERT INTO Orders (CustomerID, OrderDate, TotalAmount) VALUES (1, '2026-04-28 10:00:00', 35000.00);
INSERT INTO OrderDetails (OrderID, ProductID, Quantity) VALUES (1, 1, 1);

-- Sipariş 2
INSERT INTO Orders (CustomerID, OrderDate, TotalAmount) VALUES (2, '2026-04-29 14:30:00', 4000.00);
INSERT INTO OrderDetails (OrderID, ProductID, Quantity) VALUES (2, 3, 2);

-- Sipariş 3
INSERT INTO Orders (CustomerID, OrderDate, TotalAmount) VALUES (1, '2026-05-01 09:15:00', 450.00);
INSERT INTO OrderDetails (OrderID, ProductID, Quantity) VALUES (3, 7, 1);

-- Sipariş 4
INSERT INTO Orders (CustomerID, OrderDate, TotalAmount) VALUES (3, '2026-05-01 16:45:00', 4500.00);
INSERT INTO OrderDetails (OrderID, ProductID, Quantity) VALUES (4, 12, 1);

-- Sipariş 5
INSERT INTO Orders (CustomerID, OrderDate, TotalAmount) VALUES (4, '2026-05-02 11:20:00', 300.00);
INSERT INTO OrderDetails (OrderID, ProductID, Quantity) VALUES (5, 5, 1);

-- Sipariş 6
INSERT INTO Orders (CustomerID, OrderDate, TotalAmount) VALUES (5, '2026-04-25 13:00:00', 1800.00);
INSERT INTO OrderDetails (OrderID, ProductID, Quantity) VALUES (6, 4, 1);

-- Sipariş 7
INSERT INTO Orders (CustomerID, OrderDate, TotalAmount) VALUES (2, '2026-05-02 10:10:00', 150.00);
INSERT INTO OrderDetails (OrderID, ProductID, Quantity) VALUES (7, 6, 1);

-- Sipariş 8
INSERT INTO Orders (CustomerID, OrderDate, TotalAmount) VALUES (1, '2026-05-02 15:00:00', 1500.00);
INSERT INTO OrderDetails (OrderID, ProductID, Quantity) VALUES (8, 2, 1);
GO

-- BÖLÜM 3: Sorgulama ve Analiz (DQL - Select ve Joins)
-- 1. Temel Listeleme
SELECT ProductName, Stock 
FROM Products 
WHERE Stock < 20 
ORDER BY Stock DESC;

-- 2. Veri Birleştirme (JOIN)
SELECT c.FullName, c.City, o.OrderDate, o.TotalAmount 
FROM Customers c
INNER JOIN Orders o ON c.CustomerID = o.CustomerID;

-- 3. Çoklu Birleştirme ve Detay Raporu
SELECT p.ProductName, p.Price, cat.CategoryName 
FROM Customers c
JOIN Orders o ON c.CustomerID = o.CustomerID
JOIN OrderDetails od ON o.OrderID = od.OrderID
JOIN Products p ON od.ProductID = p.ProductID
JOIN Categories cat ON p.CategoryID = cat.CategoryID
WHERE c.FullName = 'Ahmet Yılmaz';

-- 4. Gruplama ve Aggregate Fonksiyonlar
SELECT cat.CategoryName, COUNT(p.ProductID) AS UrunAdedi 
FROM Categories cat
LEFT JOIN Products p ON cat.CategoryID = p.CategoryID
GROUP BY cat.CategoryName;

-- 5. Ciro Analizi
SELECT c.FullName, SUM(o.TotalAmount) AS ToplamCiro 
FROM Customers c
JOIN Orders o ON c.CustomerID = o.CustomerID
GROUP BY c.FullName
ORDER BY ToplamCiro DESC;

-- 6. Zaman Analizi
SELECT OrderID, OrderDate, DATEDIFF(day, OrderDate, GETDATE()) AS GecenGun 
FROM Orders;
GO

-- BÖLÜM 4: İleri Seviye Veri Tabanı Nesneleri
-- 1. View (Görünüm) Oluşturma
CREATE VIEW vw_SiparisOzet AS
SELECT c.FullName AS MusteriAdi, o.OrderDate AS SiparisTarihi, p.ProductName AS UrunAdi, od.Quantity AS Adet
FROM Customers c
JOIN Orders o ON c.CustomerID = o.CustomerID
JOIN OrderDetails od ON o.OrderID = od.OrderID
JOIN Products p ON od.ProductID = p.ProductID;
GO

-- 2. Yedekleme (Backup)
BACKUP DATABASE NovaStoreDB
TO DISK = 'C:\Yedek\NovaStoreDB.bak';
GO