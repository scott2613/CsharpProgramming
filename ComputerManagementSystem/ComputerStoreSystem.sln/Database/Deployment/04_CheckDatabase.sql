-- CHỈ ĐỌC: có thể chạy trên database đang sử dụng.
USE BMTDStoreDB;
GO
SELECT TABLE_NAME,COLUMN_NAME,DATA_TYPE,CHARACTER_MAXIMUM_LENGTH,IS_NULLABLE
FROM INFORMATION_SCHEMA.COLUMNS WHERE TABLE_SCHEMA='dbo' ORDER BY TABLE_NAME,ORDINAL_POSITION;
SELECT OBJECT_NAME(parent_object_id) AS TableName,name,type_desc FROM sys.objects
WHERE type IN ('PK','UQ','F','C','D') ORDER BY TableName,type_desc;
SELECT OBJECT_NAME(parent_object_id) AS TableName,name,is_disabled,is_not_trusted FROM sys.foreign_keys;
SELECT OBJECT_NAME(parent_object_id) AS TableName,name,is_disabled,is_not_trusted FROM sys.check_constraints;
SELECT o.OrderId,o.UserId FROM dbo.Orders o LEFT JOIN dbo.Users u ON u.UserId=o.UserId WHERE o.UserId IS NOT NULL AND u.UserId IS NULL;
SELECT d.OrderDetailId FROM dbo.OrderDetails d LEFT JOIN dbo.Orders o ON o.OrderId=d.OrderId LEFT JOIN dbo.Products p ON p.ProductId=d.ProductId WHERE o.OrderId IS NULL OR p.ProductId IS NULL;
SELECT p.ProductId FROM dbo.Products p LEFT JOIN dbo.Categories c ON c.CategoryId=p.CategoryId WHERE c.CategoryId IS NULL;
SELECT u.UserId FROM dbo.Users u LEFT JOIN dbo.Roles r ON r.RoleId=u.RoleId WHERE r.RoleId IS NULL;
SELECT i.ProductId FROM dbo.ProductImages i LEFT JOIN dbo.Products p ON p.ProductId=i.ProductId WHERE p.ProductId IS NULL;
SELECT c.UserId,c.ProductId FROM dbo.ShoppingCartItems c LEFT JOIN dbo.Users u ON u.UserId=c.UserId LEFT JOIN dbo.Products p ON p.ProductId=c.ProductId WHERE u.UserId IS NULL OR p.ProductId IS NULL;
SELECT ProductId,Price,StockQuantity FROM dbo.Products WHERE Price<0 OR StockQuantity<0;
SELECT * FROM dbo.OrderDetails WHERE Quantity<=0 OR UnitPrice<0;
SELECT * FROM dbo.ShoppingCartItems WHERE Quantity NOT BETWEEN 1 AND 999;
SELECT o.OrderId,o.TotalAmount,COALESCE(d.DetailTotal,0) AS DetailTotal
FROM dbo.Orders o OUTER APPLY(SELECT SUM(CAST(od.Quantity AS decimal(10,0))*od.UnitPrice) AS DetailTotal FROM dbo.OrderDetails od WHERE od.OrderId=o.OrderId)d
WHERE o.TotalAmount<>COALESCE(d.DetailTotal,0);
-- Các dòng sau là tín hiệu rà soát; không tự sửa/xóa dữ liệu.
SELECT Email,COUNT_BIG(*) AS CountUsers FROM dbo.Users WHERE Email IS NOT NULL GROUP BY Email HAVING COUNT_BIG(*)>1;
SELECT PhoneNumber,COUNT_BIG(*) AS CountUsers FROM dbo.Users WHERE PhoneNumber IS NOT NULL GROUP BY PhoneNumber HAVING COUNT_BIG(*)>1;
SELECT OrderId,ProductId,COUNT_BIG(*) AS CountLines FROM dbo.OrderDetails GROUP BY OrderId,ProductId HAVING COUNT_BIG(*)>1;
