-- CHỈ ĐỌC. Chạy sau 09 (nâng cấp) hoặc 01 + 02 (cài mới).
USE BMTDStoreDB;
GO
SET NOCOUNT ON;
SELECT @@SERVERNAME AS ServerName,DB_NAME() AS DatabaseName;
SELECT name FROM sys.tables WHERE schema_id=SCHEMA_ID(N'dbo') ORDER BY name;
SELECT TABLE_NAME,COLUMN_NAME,DATA_TYPE,CHARACTER_MAXIMUM_LENGTH,IS_NULLABLE
FROM INFORMATION_SCHEMA.COLUMNS WHERE TABLE_SCHEMA=N'dbo' AND TABLE_NAME IN(N'Users',N'Orders',N'Products',N'ProductImages',N'ShoppingCartItems') ORDER BY TABLE_NAME,ORDINAL_POSITION;
SELECT OBJECT_NAME(i.object_id) AS TableName,i.name,i.is_unique,i.is_disabled,i.filter_definition
FROM sys.indexes i WHERE i.name IN(N'IX_Users_Username',N'IX_Users_Email',N'IX_Users_PhoneNumber',N'IX_ShoppingCartItems_ProductId',N'IX_Orders_UserId');
SELECT OBJECT_NAME(f.parent_object_id) AS ChildTable,f.name,f.delete_referential_action_desc,f.update_referential_action_desc,f.is_disabled,f.is_not_trusted FROM sys.foreign_keys f ORDER BY ChildTable,f.name;
SELECT OBJECT_NAME(parent_object_id) AS TableName,name,definition,is_disabled,is_not_trusted FROM sys.check_constraints ORDER BY TableName,name;
SELECT dc.name,dc.definition FROM sys.default_constraints dc JOIN sys.columns c ON c.object_id=dc.parent_object_id AND c.column_id=dc.parent_column_id WHERE dc.parent_object_id=OBJECT_ID(N'dbo.Orders') AND c.name=N'OrderDate';
SELECT * FROM dbo.__EFMigrationsHistory ORDER BY MigrationId;
-- Các kết quả dưới cần đối chiếu, không tự UPDATE dữ liệu lịch sử.
SELECT OrderId,Status FROM dbo.Orders WHERE Status NOT IN(N'Chờ xử lý',N'Đã xác nhận',N'Đang giao',N'Đang giao hàng',N'Hoàn thành',N'Đã hoàn thành',N'Đã hủy');
SELECT OrderId,PaymentMethod FROM dbo.Orders WHERE PaymentMethod=N'UNKNOWN';
SELECT OrderId,UserId FROM dbo.Orders WHERE UserId IS NULL;
SELECT o.OrderId,o.TotalAmount,COALESCE(SUM(d.Quantity*d.UnitPrice),0) AS DetailTotal FROM dbo.Orders o LEFT JOIN dbo.OrderDetails d ON d.OrderId=o.OrderId GROUP BY o.OrderId,o.TotalAmount HAVING o.TotalAmount<>COALESCE(SUM(d.Quantity*d.UnitPrice),0);
GO
