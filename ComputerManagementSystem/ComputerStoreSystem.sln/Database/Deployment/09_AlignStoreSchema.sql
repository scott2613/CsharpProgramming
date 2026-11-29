/* NÂNG CẤP DATABASE HIỆN CÓ. Sao lưu DB và tạm dừng Web/Admin trước khi chạy.
 Không xóa dữ liệu; không đổi giờ lịch sử; không tự gán UserId theo số điện thoại.
 Thay default ngày đặt chỉ ảnh hưởng bản ghi mới. Dừng/rollback nếu dữ liệu sai.
 Sau khi đồng bộ thành công mới ghi nhận migration history để EF không tạo lại bảng.
 Không chạy đồng thời với Update-Database. Có thể chạy lại khi schema không bị đổi ngoài gói.
*/
USE BMTDStoreDB;
GO
SET NOCOUNT ON;
SET XACT_ABORT ON;
SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
SET ANSI_PADDING ON;
SET ANSI_WARNINGS ON;
SET ARITHABORT ON;
SET CONCAT_NULL_YIELDS_NULL ON;
SET NUMERIC_ROUNDABORT OFF;
BEGIN TRY
 BEGIN TRANSACTION;
 EXEC(N'IF OBJECT_ID(N''dbo.__EFMigrationsHistory'',N''U'') IS NOT NULL
BEGIN
 IF EXISTS(SELECT 1 FROM dbo.__EFMigrationsHistory WHERE MigrationId NOT IN(N''20261005091327_InitialCreate'',N''20261127080651_AlignStoreSchema''))
 THROW 51306,N''Có migration ngoài phiên bản ZIP này. Dừng để dùng đúng source tương ứng.'',1;
END;');
 EXEC(N'IF OBJECT_ID(N''dbo.Users'',N''U'') IS NULL OR OBJECT_ID(N''dbo.Products'',N''U'') IS NULL OR OBJECT_ID(N''dbo.Orders'',N''U'') IS NULL OR OBJECT_ID(N''dbo.OrderDetails'',N''U'') IS NULL OR OBJECT_ID(N''dbo.Roles'',N''U'') IS NULL OR OBJECT_ID(N''dbo.Categories'',N''U'') IS NULL
 THROW 51300,N''Thiếu bảng lõi. Database mới dùng 01_CreateDatabase.sql; không chạy nâng cấp.'',1;
DECLARE @n bigint;
SELECT @n=COUNT_BIG(*) FROM dbo.Users WITH (TABLOCKX,HOLDLOCK);
SELECT @n=COUNT_BIG(*) FROM dbo.Products WITH (TABLOCKX,HOLDLOCK);
SELECT @n=COUNT_BIG(*) FROM dbo.Orders WITH (TABLOCKX,HOLDLOCK);
SELECT @n=COUNT_BIG(*) FROM dbo.OrderDetails WITH (TABLOCKX,HOLDLOCK);
SELECT @n=COUNT_BIG(*) FROM dbo.Categories WITH (TABLOCKX,HOLDLOCK);
SELECT @n=COUNT_BIG(*) FROM dbo.Roles WITH (TABLOCKX,HOLDLOCK);
IF COL_LENGTH(N''dbo.Users'',N''Address'') IS NULL ALTER TABLE dbo.Users ADD Address nvarchar(255) NOT NULL CONSTRAINT DF_Users_Address DEFAULT N'''' WITH VALUES;
IF COL_LENGTH(N''dbo.Orders'',N''UserId'') IS NULL ALTER TABLE dbo.Orders ADD UserId int NULL;
IF COL_LENGTH(N''dbo.Orders'',N''PaymentMethod'') IS NULL ALTER TABLE dbo.Orders ADD PaymentMethod nvarchar(16) NOT NULL CONSTRAINT DF_Orders_PaymentMethod DEFAULT N''UNKNOWN'' WITH VALUES;
IF OBJECT_ID(N''dbo.ProductImages'',N''U'') IS NULL CREATE TABLE dbo.ProductImages(ProductId int NOT NULL CONSTRAINT PK_ProductImages PRIMARY KEY,JpegBytes varbinary(max) NOT NULL);
IF OBJECT_ID(N''dbo.ShoppingCartItems'',N''U'') IS NULL CREATE TABLE dbo.ShoppingCartItems(UserId int NOT NULL,ProductId int NOT NULL,Quantity int NOT NULL,CONSTRAINT PK_ShoppingCartItems PRIMARY KEY(UserId,ProductId));');
 EXEC(N'IF EXISTS(SELECT 1 FROM dbo.[Roles] WHERE DATALENGTH([RoleName]) > 100 OR [RoleName] IS NULL) THROW 51301,N''Roles.RoleName: dữ liệu NULL/quá dài. Không tự cắt dữ liệu.'',1;');
 EXEC(N'IF EXISTS(SELECT 1 FROM dbo.[Categories] WHERE DATALENGTH([Name]) > 200 OR [Name] IS NULL) THROW 51301,N''Categories.Name: dữ liệu NULL/quá dài. Không tự cắt dữ liệu.'',1;');
 EXEC(N'IF EXISTS(SELECT 1 FROM dbo.[Categories] WHERE DATALENGTH([Description]) > 510) THROW 51301,N''Categories.Description: dữ liệu NULL/quá dài. Không tự cắt dữ liệu.'',1;');
 EXEC(N'IF EXISTS(SELECT 1 FROM dbo.[Users] WHERE DATALENGTH([Username]) > 100 OR [Username] IS NULL) THROW 51301,N''Users.Username: dữ liệu NULL/quá dài. Không tự cắt dữ liệu.'',1;');
 EXEC(N'IF EXISTS(SELECT 1 FROM dbo.[Users] WHERE DATALENGTH([PasswordHash]) > 510 OR [PasswordHash] IS NULL) THROW 51301,N''Users.PasswordHash: dữ liệu NULL/quá dài. Không tự cắt dữ liệu.'',1;');
 EXEC(N'IF EXISTS(SELECT 1 FROM dbo.[Users] WHERE DATALENGTH([FullName]) > 200 OR [FullName] IS NULL) THROW 51301,N''Users.FullName: dữ liệu NULL/quá dài. Không tự cắt dữ liệu.'',1;');
 EXEC(N'IF EXISTS(SELECT 1 FROM dbo.[Users] WHERE DATALENGTH([Email]) > 200) THROW 51301,N''Users.Email: dữ liệu NULL/quá dài. Không tự cắt dữ liệu.'',1;');
 EXEC(N'IF EXISTS(SELECT 1 FROM dbo.[Users] WHERE DATALENGTH([PhoneNumber]) > 40) THROW 51301,N''Users.PhoneNumber: dữ liệu NULL/quá dài. Không tự cắt dữ liệu.'',1;');
 EXEC(N'IF EXISTS(SELECT 1 FROM dbo.[Users] WHERE DATALENGTH([Address]) > 510 OR [Address] IS NULL) THROW 51301,N''Users.Address: dữ liệu NULL/quá dài. Không tự cắt dữ liệu.'',1;');
 EXEC(N'IF EXISTS(SELECT 1 FROM dbo.[Products] WHERE DATALENGTH([Name]) > 400 OR [Name] IS NULL) THROW 51301,N''Products.Name: dữ liệu NULL/quá dài. Không tự cắt dữ liệu.'',1;');
 EXEC(N'IF EXISTS(SELECT 1 FROM dbo.[Products] WHERE DATALENGTH([ImageUrl]) > 1000) THROW 51301,N''Products.ImageUrl: dữ liệu NULL/quá dài. Không tự cắt dữ liệu.'',1;');
 EXEC(N'IF EXISTS(SELECT 1 FROM dbo.[Orders] WHERE DATALENGTH([CustomerName]) > 200 OR [CustomerName] IS NULL) THROW 51301,N''Orders.CustomerName: dữ liệu NULL/quá dài. Không tự cắt dữ liệu.'',1;');
 EXEC(N'IF EXISTS(SELECT 1 FROM dbo.[Orders] WHERE DATALENGTH([CustomerPhone]) > 40 OR [CustomerPhone] IS NULL) THROW 51301,N''Orders.CustomerPhone: dữ liệu NULL/quá dài. Không tự cắt dữ liệu.'',1;');
 EXEC(N'IF EXISTS(SELECT 1 FROM dbo.[Orders] WHERE DATALENGTH([DeliveryAddress]) > 1000 OR [DeliveryAddress] IS NULL) THROW 51301,N''Orders.DeliveryAddress: dữ liệu NULL/quá dài. Không tự cắt dữ liệu.'',1;');
 EXEC(N'IF EXISTS(SELECT 1 FROM dbo.[Orders] WHERE DATALENGTH([Status]) > 100 OR [Status] IS NULL) THROW 51301,N''Orders.Status: dữ liệu NULL/quá dài. Không tự cắt dữ liệu.'',1;');
 EXEC(N'IF EXISTS(SELECT 1 FROM dbo.[Orders] WHERE DATALENGTH([PaymentMethod]) > 32 OR [PaymentMethod] IS NULL) THROW 51301,N''Orders.PaymentMethod: dữ liệu NULL/quá dài. Không tự cắt dữ liệu.'',1;');
 EXEC(N'IF EXISTS(SELECT 1 FROM dbo.Users GROUP BY Username HAVING COUNT_BIG(*)>1)
 OR EXISTS(SELECT 1 FROM dbo.Users WHERE Email IS NOT NULL GROUP BY Email HAVING COUNT_BIG(*)>1)
 OR EXISTS(SELECT 1 FROM dbo.Users WHERE PhoneNumber IS NOT NULL GROUP BY PhoneNumber HAVING COUNT_BIG(*)>1)
 THROW 51302,N''Trùng Username/Email/PhoneNumber. Chạy 08 để xem nhóm trùng; không tự gộp tài khoản.'',1;
IF EXISTS(SELECT 1 FROM dbo.Products WHERE Price<0 OR StockQuantity<0)
 OR EXISTS(SELECT 1 FROM dbo.OrderDetails WHERE Quantity<=0 OR UnitPrice<0)
 OR EXISTS(SELECT 1 FROM dbo.Orders WHERE TotalAmount<0 OR PaymentMethod COLLATE Latin1_General_100_BIN2 NOT IN(N''COD'',N''BANKING'',N''UNKNOWN''))
 OR EXISTS(SELECT 1 FROM dbo.ShoppingCartItems WHERE Quantity NOT BETWEEN 1 AND 999)
 THROW 51303,N''Dữ liệu kho/giá/số lượng/thanh toán không hợp lệ. Dừng để đối chiếu.'',1;');
 EXEC(N'IF EXISTS(SELECT 1 FROM sys.columns WHERE object_id=OBJECT_ID(N''dbo.Roles'') AND name=N''RoleName'' AND (system_type_id<>231 OR max_length<>100 OR is_nullable<>0)) ALTER TABLE dbo.[Roles] ALTER COLUMN [RoleName] nvarchar(50) NOT NULL;');
 EXEC(N'IF EXISTS(SELECT 1 FROM sys.columns WHERE object_id=OBJECT_ID(N''dbo.Categories'') AND name=N''Name'' AND (system_type_id<>231 OR max_length<>200 OR is_nullable<>0)) ALTER TABLE dbo.[Categories] ALTER COLUMN [Name] nvarchar(100) NOT NULL;');
 EXEC(N'IF EXISTS(SELECT 1 FROM sys.columns WHERE object_id=OBJECT_ID(N''dbo.Categories'') AND name=N''Description'' AND (system_type_id<>231 OR max_length<>510 OR is_nullable<>1)) ALTER TABLE dbo.[Categories] ALTER COLUMN [Description] nvarchar(255) NULL;');
 EXEC(N'IF EXISTS(SELECT 1 FROM sys.columns WHERE object_id=OBJECT_ID(N''dbo.Users'') AND name=N''Username'' AND (system_type_id<>231 OR max_length<>100 OR is_nullable<>0)) ALTER TABLE dbo.[Users] ALTER COLUMN [Username] nvarchar(50) NOT NULL;');
 EXEC(N'IF EXISTS(SELECT 1 FROM sys.columns WHERE object_id=OBJECT_ID(N''dbo.Users'') AND name=N''PasswordHash'' AND (system_type_id<>231 OR max_length<>510 OR is_nullable<>0)) ALTER TABLE dbo.[Users] ALTER COLUMN [PasswordHash] nvarchar(255) NOT NULL;');
 EXEC(N'IF EXISTS(SELECT 1 FROM sys.columns WHERE object_id=OBJECT_ID(N''dbo.Users'') AND name=N''FullName'' AND (system_type_id<>231 OR max_length<>200 OR is_nullable<>0)) ALTER TABLE dbo.[Users] ALTER COLUMN [FullName] nvarchar(100) NOT NULL;');
 EXEC(N'IF EXISTS(SELECT 1 FROM sys.columns WHERE object_id=OBJECT_ID(N''dbo.Users'') AND name=N''Email'' AND (system_type_id<>231 OR max_length<>200 OR is_nullable<>1)) ALTER TABLE dbo.[Users] ALTER COLUMN [Email] nvarchar(100) NULL;');
 EXEC(N'IF EXISTS(SELECT 1 FROM sys.columns WHERE object_id=OBJECT_ID(N''dbo.Users'') AND name=N''PhoneNumber'' AND (system_type_id<>231 OR max_length<>40 OR is_nullable<>1)) ALTER TABLE dbo.[Users] ALTER COLUMN [PhoneNumber] nvarchar(20) NULL;');
 EXEC(N'IF EXISTS(SELECT 1 FROM sys.columns WHERE object_id=OBJECT_ID(N''dbo.Users'') AND name=N''Address'' AND (system_type_id<>231 OR max_length<>510 OR is_nullable<>0)) ALTER TABLE dbo.[Users] ALTER COLUMN [Address] nvarchar(255) NOT NULL;');
 EXEC(N'IF EXISTS(SELECT 1 FROM sys.columns WHERE object_id=OBJECT_ID(N''dbo.Products'') AND name=N''Name'' AND (system_type_id<>231 OR max_length<>400 OR is_nullable<>0)) ALTER TABLE dbo.[Products] ALTER COLUMN [Name] nvarchar(200) NOT NULL;');
 EXEC(N'IF EXISTS(SELECT 1 FROM sys.columns WHERE object_id=OBJECT_ID(N''dbo.Products'') AND name=N''ImageUrl'' AND (system_type_id<>231 OR max_length<>1000 OR is_nullable<>1)) ALTER TABLE dbo.[Products] ALTER COLUMN [ImageUrl] nvarchar(500) NULL;');
 EXEC(N'IF EXISTS(SELECT 1 FROM sys.columns WHERE object_id=OBJECT_ID(N''dbo.Orders'') AND name=N''CustomerName'' AND (system_type_id<>231 OR max_length<>200 OR is_nullable<>0)) ALTER TABLE dbo.[Orders] ALTER COLUMN [CustomerName] nvarchar(100) NOT NULL;');
 EXEC(N'IF EXISTS(SELECT 1 FROM sys.columns WHERE object_id=OBJECT_ID(N''dbo.Orders'') AND name=N''CustomerPhone'' AND (system_type_id<>231 OR max_length<>40 OR is_nullable<>0)) ALTER TABLE dbo.[Orders] ALTER COLUMN [CustomerPhone] nvarchar(20) NOT NULL;');
 EXEC(N'IF EXISTS(SELECT 1 FROM sys.columns WHERE object_id=OBJECT_ID(N''dbo.Orders'') AND name=N''DeliveryAddress'' AND (system_type_id<>231 OR max_length<>1000 OR is_nullable<>0)) ALTER TABLE dbo.[Orders] ALTER COLUMN [DeliveryAddress] nvarchar(500) NOT NULL;');
 EXEC(N'IF EXISTS(SELECT 1 FROM sys.columns WHERE object_id=OBJECT_ID(N''dbo.Orders'') AND name=N''Status'' AND (system_type_id<>231 OR max_length<>100 OR is_nullable<>0)) ALTER TABLE dbo.[Orders] ALTER COLUMN [Status] nvarchar(50) NOT NULL;');
 EXEC(N'IF EXISTS(SELECT 1 FROM sys.columns WHERE object_id=OBJECT_ID(N''dbo.Orders'') AND name=N''PaymentMethod'' AND (system_type_id<>231 OR max_length<>32 OR is_nullable<>0)) ALTER TABLE dbo.[Orders] ALTER COLUMN [PaymentMethod] nvarchar(16) NOT NULL;');
 EXEC(N'DECLARE @df sysname;
SELECT @df=dc.name FROM sys.default_constraints dc JOIN sys.columns c ON c.object_id=dc.parent_object_id AND c.column_id=dc.parent_column_id
WHERE dc.parent_object_id=OBJECT_ID(N''dbo.Orders'') AND c.name=N''OrderDate'';
IF @df IS NOT NULL EXEC(N''ALTER TABLE dbo.Orders DROP CONSTRAINT ''+QUOTENAME(@df));
ALTER TABLE dbo.Orders ADD CONSTRAINT DF_Orders_OrderDate DEFAULT DATEADD(HOUR,7,SYSUTCDATETIME()) FOR OrderDate;');
 EXEC(N'IF NOT EXISTS(SELECT 1 FROM sys.default_constraints dc JOIN sys.columns c ON c.object_id=dc.parent_object_id AND c.column_id=dc.parent_column_id WHERE dc.parent_object_id=OBJECT_ID(N''dbo.Users'') AND c.name=N''Address'') ALTER TABLE dbo.Users ADD CONSTRAINT DF_Users_Address DEFAULT N'''' FOR Address;');
 EXEC(N'IF NOT EXISTS(SELECT 1 FROM sys.default_constraints dc JOIN sys.columns c ON c.object_id=dc.parent_object_id AND c.column_id=dc.parent_column_id WHERE dc.parent_object_id=OBJECT_ID(N''dbo.Products'') AND c.name=N''StockQuantity'') ALTER TABLE dbo.Products ADD CONSTRAINT DF_Products_StockQuantity DEFAULT 5 FOR StockQuantity;');
 EXEC(N'IF NOT EXISTS(SELECT 1 FROM sys.default_constraints dc JOIN sys.columns c ON c.object_id=dc.parent_object_id AND c.column_id=dc.parent_column_id WHERE dc.parent_object_id=OBJECT_ID(N''dbo.Orders'') AND c.name=N''Status'') ALTER TABLE dbo.Orders ADD CONSTRAINT DF_Orders_Status DEFAULT N''Chờ xử lý'' FOR Status;');
 EXEC(N'IF NOT EXISTS(SELECT 1 FROM sys.default_constraints dc JOIN sys.columns c ON c.object_id=dc.parent_object_id AND c.column_id=dc.parent_column_id WHERE dc.parent_object_id=OBJECT_ID(N''dbo.Orders'') AND c.name=N''PaymentMethod'') ALTER TABLE dbo.Orders ADD CONSTRAINT DF_Orders_PaymentMethod DEFAULT N''UNKNOWN'' FOR PaymentMethod;');
 EXEC(N'IF EXISTS(SELECT 1 FROM sys.check_constraints WHERE parent_object_id=OBJECT_ID(N''dbo.Products'') AND name=N''CK_Products_Price_Nonnegative'') ALTER TABLE dbo.Products DROP CONSTRAINT CK_Products_Price_Nonnegative;
ALTER TABLE dbo.Products WITH CHECK ADD CONSTRAINT CK_Products_Price_Nonnegative CHECK(Price>=0);
ALTER TABLE dbo.Products CHECK CONSTRAINT CK_Products_Price_Nonnegative;');
 EXEC(N'IF EXISTS(SELECT 1 FROM sys.check_constraints WHERE parent_object_id=OBJECT_ID(N''dbo.Products'') AND name=N''CK_Products_Stock_Nonnegative'') ALTER TABLE dbo.Products DROP CONSTRAINT CK_Products_Stock_Nonnegative;
ALTER TABLE dbo.Products WITH CHECK ADD CONSTRAINT CK_Products_Stock_Nonnegative CHECK(StockQuantity>=0);
ALTER TABLE dbo.Products CHECK CONSTRAINT CK_Products_Stock_Nonnegative;');
 EXEC(N'IF EXISTS(SELECT 1 FROM sys.check_constraints WHERE parent_object_id=OBJECT_ID(N''dbo.OrderDetails'') AND name=N''CK_OrderDetails_PositiveQuantity'') ALTER TABLE dbo.OrderDetails DROP CONSTRAINT CK_OrderDetails_PositiveQuantity;
ALTER TABLE dbo.OrderDetails WITH CHECK ADD CONSTRAINT CK_OrderDetails_PositiveQuantity CHECK(Quantity>0);
ALTER TABLE dbo.OrderDetails CHECK CONSTRAINT CK_OrderDetails_PositiveQuantity;');
 EXEC(N'IF EXISTS(SELECT 1 FROM sys.check_constraints WHERE parent_object_id=OBJECT_ID(N''dbo.OrderDetails'') AND name=N''CK_OrderDetails_UnitPrice_Nonnegative'') ALTER TABLE dbo.OrderDetails DROP CONSTRAINT CK_OrderDetails_UnitPrice_Nonnegative;
ALTER TABLE dbo.OrderDetails WITH CHECK ADD CONSTRAINT CK_OrderDetails_UnitPrice_Nonnegative CHECK(UnitPrice>=0);
ALTER TABLE dbo.OrderDetails CHECK CONSTRAINT CK_OrderDetails_UnitPrice_Nonnegative;');
 EXEC(N'IF EXISTS(SELECT 1 FROM sys.check_constraints WHERE parent_object_id=OBJECT_ID(N''dbo.Orders'') AND name=N''CK_Orders_Total_Nonnegative'') ALTER TABLE dbo.Orders DROP CONSTRAINT CK_Orders_Total_Nonnegative;
ALTER TABLE dbo.Orders WITH CHECK ADD CONSTRAINT CK_Orders_Total_Nonnegative CHECK(TotalAmount>=0);
ALTER TABLE dbo.Orders CHECK CONSTRAINT CK_Orders_Total_Nonnegative;');
 EXEC(N'IF EXISTS(SELECT 1 FROM sys.check_constraints WHERE parent_object_id=OBJECT_ID(N''dbo.Orders'') AND name=N''CK_Orders_PaymentMethod'') ALTER TABLE dbo.Orders DROP CONSTRAINT CK_Orders_PaymentMethod;
ALTER TABLE dbo.Orders WITH CHECK ADD CONSTRAINT CK_Orders_PaymentMethod CHECK(PaymentMethod COLLATE Latin1_General_100_BIN2 IN(N''COD'',N''BANKING'',N''UNKNOWN''));
ALTER TABLE dbo.Orders CHECK CONSTRAINT CK_Orders_PaymentMethod;');
 EXEC(N'IF EXISTS(SELECT 1 FROM sys.check_constraints WHERE parent_object_id=OBJECT_ID(N''dbo.ShoppingCartItems'') AND name=N''CK_ShoppingCartItems_Quantity'') ALTER TABLE dbo.ShoppingCartItems DROP CONSTRAINT CK_ShoppingCartItems_Quantity;
ALTER TABLE dbo.ShoppingCartItems WITH CHECK ADD CONSTRAINT CK_ShoppingCartItems_Quantity CHECK(Quantity BETWEEN 1 AND 999);
ALTER TABLE dbo.ShoppingCartItems CHECK CONSTRAINT CK_ShoppingCartItems_Quantity;');
 EXEC(N'DECLARE @drops nvarchar(max)=N'''';
SELECT @drops=@drops+N''ALTER TABLE dbo.[Users] DROP CONSTRAINT ''+QUOTENAME(fk.name)+N'';''
FROM sys.foreign_keys fk JOIN sys.foreign_key_columns fkc ON fkc.constraint_object_id=fk.object_id
JOIN sys.columns c ON c.object_id=fkc.parent_object_id AND c.column_id=fkc.parent_column_id
WHERE fk.parent_object_id=OBJECT_ID(N''dbo.Users'') AND c.name=N''RoleId'';
IF LEN(@drops)>0 EXEC(@drops);
ALTER TABLE dbo.[Users] WITH CHECK ADD CONSTRAINT [FK_Users_Roles_RoleId] FOREIGN KEY([RoleId]) REFERENCES dbo.[Roles]([RoleId]) ON DELETE NO ACTION;');
 EXEC(N'DECLARE @drops nvarchar(max)=N'''';
SELECT @drops=@drops+N''ALTER TABLE dbo.[Products] DROP CONSTRAINT ''+QUOTENAME(fk.name)+N'';''
FROM sys.foreign_keys fk JOIN sys.foreign_key_columns fkc ON fkc.constraint_object_id=fk.object_id
JOIN sys.columns c ON c.object_id=fkc.parent_object_id AND c.column_id=fkc.parent_column_id
WHERE fk.parent_object_id=OBJECT_ID(N''dbo.Products'') AND c.name=N''CategoryId'';
IF LEN(@drops)>0 EXEC(@drops);
ALTER TABLE dbo.[Products] WITH CHECK ADD CONSTRAINT [FK_Products_Categories_CategoryId] FOREIGN KEY([CategoryId]) REFERENCES dbo.[Categories]([CategoryId]) ON DELETE NO ACTION;');
 EXEC(N'DECLARE @drops nvarchar(max)=N'''';
SELECT @drops=@drops+N''ALTER TABLE dbo.[Orders] DROP CONSTRAINT ''+QUOTENAME(fk.name)+N'';''
FROM sys.foreign_keys fk JOIN sys.foreign_key_columns fkc ON fkc.constraint_object_id=fk.object_id
JOIN sys.columns c ON c.object_id=fkc.parent_object_id AND c.column_id=fkc.parent_column_id
WHERE fk.parent_object_id=OBJECT_ID(N''dbo.Orders'') AND c.name=N''UserId'';
IF LEN(@drops)>0 EXEC(@drops);
ALTER TABLE dbo.[Orders] WITH CHECK ADD CONSTRAINT [FK_Orders_Users_UserId] FOREIGN KEY([UserId]) REFERENCES dbo.[Users]([UserId]) ON DELETE NO ACTION;');
 EXEC(N'DECLARE @drops nvarchar(max)=N'''';
SELECT @drops=@drops+N''ALTER TABLE dbo.[OrderDetails] DROP CONSTRAINT ''+QUOTENAME(fk.name)+N'';''
FROM sys.foreign_keys fk JOIN sys.foreign_key_columns fkc ON fkc.constraint_object_id=fk.object_id
JOIN sys.columns c ON c.object_id=fkc.parent_object_id AND c.column_id=fkc.parent_column_id
WHERE fk.parent_object_id=OBJECT_ID(N''dbo.OrderDetails'') AND c.name=N''OrderId'';
IF LEN(@drops)>0 EXEC(@drops);
ALTER TABLE dbo.[OrderDetails] WITH CHECK ADD CONSTRAINT [FK_OrderDetails_Orders_OrderId] FOREIGN KEY([OrderId]) REFERENCES dbo.[Orders]([OrderId]) ON DELETE CASCADE;');
 EXEC(N'DECLARE @drops nvarchar(max)=N'''';
SELECT @drops=@drops+N''ALTER TABLE dbo.[OrderDetails] DROP CONSTRAINT ''+QUOTENAME(fk.name)+N'';''
FROM sys.foreign_keys fk JOIN sys.foreign_key_columns fkc ON fkc.constraint_object_id=fk.object_id
JOIN sys.columns c ON c.object_id=fkc.parent_object_id AND c.column_id=fkc.parent_column_id
WHERE fk.parent_object_id=OBJECT_ID(N''dbo.OrderDetails'') AND c.name=N''ProductId'';
IF LEN(@drops)>0 EXEC(@drops);
ALTER TABLE dbo.[OrderDetails] WITH CHECK ADD CONSTRAINT [FK_OrderDetails_Products_ProductId] FOREIGN KEY([ProductId]) REFERENCES dbo.[Products]([ProductId]) ON DELETE NO ACTION;');
 EXEC(N'DECLARE @drops nvarchar(max)=N'''';
SELECT @drops=@drops+N''ALTER TABLE dbo.[ProductImages] DROP CONSTRAINT ''+QUOTENAME(fk.name)+N'';''
FROM sys.foreign_keys fk JOIN sys.foreign_key_columns fkc ON fkc.constraint_object_id=fk.object_id
JOIN sys.columns c ON c.object_id=fkc.parent_object_id AND c.column_id=fkc.parent_column_id
WHERE fk.parent_object_id=OBJECT_ID(N''dbo.ProductImages'') AND c.name=N''ProductId'';
IF LEN(@drops)>0 EXEC(@drops);
ALTER TABLE dbo.[ProductImages] WITH CHECK ADD CONSTRAINT [FK_ProductImages_Products_ProductId] FOREIGN KEY([ProductId]) REFERENCES dbo.[Products]([ProductId]) ON DELETE CASCADE;');
 EXEC(N'DECLARE @drops nvarchar(max)=N'''';
SELECT @drops=@drops+N''ALTER TABLE dbo.[ShoppingCartItems] DROP CONSTRAINT ''+QUOTENAME(fk.name)+N'';''
FROM sys.foreign_keys fk JOIN sys.foreign_key_columns fkc ON fkc.constraint_object_id=fk.object_id
JOIN sys.columns c ON c.object_id=fkc.parent_object_id AND c.column_id=fkc.parent_column_id
WHERE fk.parent_object_id=OBJECT_ID(N''dbo.ShoppingCartItems'') AND c.name=N''UserId'';
IF LEN(@drops)>0 EXEC(@drops);
ALTER TABLE dbo.[ShoppingCartItems] WITH CHECK ADD CONSTRAINT [FK_ShoppingCartItems_Users_UserId] FOREIGN KEY([UserId]) REFERENCES dbo.[Users]([UserId]) ON DELETE CASCADE;');
 EXEC(N'DECLARE @drops nvarchar(max)=N'''';
SELECT @drops=@drops+N''ALTER TABLE dbo.[ShoppingCartItems] DROP CONSTRAINT ''+QUOTENAME(fk.name)+N'';''
FROM sys.foreign_keys fk JOIN sys.foreign_key_columns fkc ON fkc.constraint_object_id=fk.object_id
JOIN sys.columns c ON c.object_id=fkc.parent_object_id AND c.column_id=fkc.parent_column_id
WHERE fk.parent_object_id=OBJECT_ID(N''dbo.ShoppingCartItems'') AND c.name=N''ProductId'';
IF LEN(@drops)>0 EXEC(@drops);
ALTER TABLE dbo.[ShoppingCartItems] WITH CHECK ADD CONSTRAINT [FK_ShoppingCartItems_Products_ProductId] FOREIGN KEY([ProductId]) REFERENCES dbo.[Products]([ProductId]) ON DELETE CASCADE;');
 EXEC(N'IF NOT EXISTS(SELECT 1 FROM sys.indexes WHERE object_id=OBJECT_ID(N''dbo.Users'') AND name=N''IX_Users_Username'') CREATE UNIQUE INDEX IX_Users_Username ON dbo.Users(Username);');
 EXEC(N'IF EXISTS(SELECT 1 FROM sys.indexes WHERE object_id=OBJECT_ID(N''dbo.Users'') AND name=N''IX_Users_Username'' AND (is_disabled=1 OR is_unique<>1 OR has_filter<>0)) THROW 51304,N''Index IX_Users_Username khác cấu hình hoặc bị tắt; không tự thay thế.'',1;');
 EXEC(N'IF NOT EXISTS(SELECT 1 FROM sys.indexes WHERE object_id=OBJECT_ID(N''dbo.Users'') AND name=N''IX_Users_Email'') CREATE UNIQUE INDEX IX_Users_Email ON dbo.Users(Email) WHERE Email IS NOT NULL;');
 EXEC(N'IF EXISTS(SELECT 1 FROM sys.indexes WHERE object_id=OBJECT_ID(N''dbo.Users'') AND name=N''IX_Users_Email'' AND (is_disabled=1 OR is_unique<>1 OR has_filter<>1)) THROW 51304,N''Index IX_Users_Email khác cấu hình hoặc bị tắt; không tự thay thế.'',1;');
 EXEC(N'IF NOT EXISTS(SELECT 1 FROM sys.indexes WHERE object_id=OBJECT_ID(N''dbo.Users'') AND name=N''IX_Users_PhoneNumber'') CREATE UNIQUE INDEX IX_Users_PhoneNumber ON dbo.Users(PhoneNumber) WHERE PhoneNumber IS NOT NULL;');
 EXEC(N'IF EXISTS(SELECT 1 FROM sys.indexes WHERE object_id=OBJECT_ID(N''dbo.Users'') AND name=N''IX_Users_PhoneNumber'' AND (is_disabled=1 OR is_unique<>1 OR has_filter<>1)) THROW 51304,N''Index IX_Users_PhoneNumber khác cấu hình hoặc bị tắt; không tự thay thế.'',1;');
 EXEC(N'IF NOT EXISTS(SELECT 1 FROM sys.indexes WHERE object_id=OBJECT_ID(N''dbo.Users'') AND name=N''IX_Users_RoleId'') CREATE INDEX IX_Users_RoleId ON dbo.Users(RoleId);');
 EXEC(N'IF EXISTS(SELECT 1 FROM sys.indexes WHERE object_id=OBJECT_ID(N''dbo.Users'') AND name=N''IX_Users_RoleId'' AND (is_disabled=1 OR is_unique<>0 OR has_filter<>0)) THROW 51304,N''Index IX_Users_RoleId khác cấu hình hoặc bị tắt; không tự thay thế.'',1;');
 EXEC(N'IF NOT EXISTS(SELECT 1 FROM sys.indexes WHERE object_id=OBJECT_ID(N''dbo.Products'') AND name=N''IX_Products_CategoryId'') CREATE INDEX IX_Products_CategoryId ON dbo.Products(CategoryId);');
 EXEC(N'IF EXISTS(SELECT 1 FROM sys.indexes WHERE object_id=OBJECT_ID(N''dbo.Products'') AND name=N''IX_Products_CategoryId'' AND (is_disabled=1 OR is_unique<>0 OR has_filter<>0)) THROW 51304,N''Index IX_Products_CategoryId khác cấu hình hoặc bị tắt; không tự thay thế.'',1;');
 EXEC(N'IF NOT EXISTS(SELECT 1 FROM sys.indexes WHERE object_id=OBJECT_ID(N''dbo.Orders'') AND name=N''IX_Orders_UserId'') CREATE INDEX IX_Orders_UserId ON dbo.Orders(UserId);');
 EXEC(N'IF EXISTS(SELECT 1 FROM sys.indexes WHERE object_id=OBJECT_ID(N''dbo.Orders'') AND name=N''IX_Orders_UserId'' AND (is_disabled=1 OR is_unique<>0 OR has_filter<>0)) THROW 51304,N''Index IX_Orders_UserId khác cấu hình hoặc bị tắt; không tự thay thế.'',1;');
 EXEC(N'IF NOT EXISTS(SELECT 1 FROM sys.indexes WHERE object_id=OBJECT_ID(N''dbo.OrderDetails'') AND name=N''IX_OrderDetails_OrderId'') CREATE INDEX IX_OrderDetails_OrderId ON dbo.OrderDetails(OrderId);');
 EXEC(N'IF EXISTS(SELECT 1 FROM sys.indexes WHERE object_id=OBJECT_ID(N''dbo.OrderDetails'') AND name=N''IX_OrderDetails_OrderId'' AND (is_disabled=1 OR is_unique<>0 OR has_filter<>0)) THROW 51304,N''Index IX_OrderDetails_OrderId khác cấu hình hoặc bị tắt; không tự thay thế.'',1;');
 EXEC(N'IF NOT EXISTS(SELECT 1 FROM sys.indexes WHERE object_id=OBJECT_ID(N''dbo.OrderDetails'') AND name=N''IX_OrderDetails_ProductId'') CREATE INDEX IX_OrderDetails_ProductId ON dbo.OrderDetails(ProductId);');
 EXEC(N'IF EXISTS(SELECT 1 FROM sys.indexes WHERE object_id=OBJECT_ID(N''dbo.OrderDetails'') AND name=N''IX_OrderDetails_ProductId'' AND (is_disabled=1 OR is_unique<>0 OR has_filter<>0)) THROW 51304,N''Index IX_OrderDetails_ProductId khác cấu hình hoặc bị tắt; không tự thay thế.'',1;');
 EXEC(N'IF NOT EXISTS(SELECT 1 FROM sys.indexes WHERE object_id=OBJECT_ID(N''dbo.ShoppingCartItems'') AND name=N''IX_ShoppingCartItems_ProductId'') CREATE INDEX IX_ShoppingCartItems_ProductId ON dbo.ShoppingCartItems(ProductId);');
 EXEC(N'IF EXISTS(SELECT 1 FROM sys.indexes WHERE object_id=OBJECT_ID(N''dbo.ShoppingCartItems'') AND name=N''IX_ShoppingCartItems_ProductId'' AND (is_disabled=1 OR is_unique<>0 OR has_filter<>0)) THROW 51304,N''Index IX_ShoppingCartItems_ProductId khác cấu hình hoặc bị tắt; không tự thay thế.'',1;');
 EXEC(N'IF NOT EXISTS(SELECT 1 FROM sys.indexes i WHERE i.object_id=OBJECT_ID(N''dbo.Users'') AND i.name=N''IX_Users_Username''
 AND (SELECT COUNT(*) FROM sys.index_columns ic WHERE ic.object_id=i.object_id AND ic.index_id=i.index_id AND ic.key_ordinal>0)=1
 AND EXISTS(SELECT 1 FROM sys.index_columns ic JOIN sys.columns c ON c.object_id=ic.object_id AND c.column_id=ic.column_id WHERE ic.object_id=i.object_id AND ic.index_id=i.index_id AND ic.key_ordinal=1 AND c.name=N''Username'')) THROW 51305,N''Index IX_Users_Username có key/filter khác dự kiến. Không tự thay thế.'',1;');
 EXEC(N'IF NOT EXISTS(SELECT 1 FROM sys.indexes i WHERE i.object_id=OBJECT_ID(N''dbo.Users'') AND i.name=N''IX_Users_Email''
 AND (SELECT COUNT(*) FROM sys.index_columns ic WHERE ic.object_id=i.object_id AND ic.index_id=i.index_id AND ic.key_ordinal>0)=1
 AND EXISTS(SELECT 1 FROM sys.index_columns ic JOIN sys.columns c ON c.object_id=ic.object_id AND c.column_id=ic.column_id WHERE ic.object_id=i.object_id AND ic.index_id=i.index_id AND ic.key_ordinal=1 AND c.name=N''Email'') AND LOWER(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(i.filter_definition,N''['',N''''),N'']'',N''''),N''('',N''''),N'')'',N''''),N'' '',N''''),CHAR(9),N''''),CHAR(13)+CHAR(10),N''''))=N''emailisnotnull'' ) THROW 51305,N''Index IX_Users_Email có key/filter khác dự kiến. Không tự thay thế.'',1;');
 EXEC(N'IF NOT EXISTS(SELECT 1 FROM sys.indexes i WHERE i.object_id=OBJECT_ID(N''dbo.Users'') AND i.name=N''IX_Users_PhoneNumber''
 AND (SELECT COUNT(*) FROM sys.index_columns ic WHERE ic.object_id=i.object_id AND ic.index_id=i.index_id AND ic.key_ordinal>0)=1
 AND EXISTS(SELECT 1 FROM sys.index_columns ic JOIN sys.columns c ON c.object_id=ic.object_id AND c.column_id=ic.column_id WHERE ic.object_id=i.object_id AND ic.index_id=i.index_id AND ic.key_ordinal=1 AND c.name=N''PhoneNumber'') AND LOWER(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(i.filter_definition,N''['',N''''),N'']'',N''''),N''('',N''''),N'')'',N''''),N'' '',N''''),CHAR(9),N''''),CHAR(13)+CHAR(10),N''''))=N''phonenumberisnotnull'' ) THROW 51305,N''Index IX_Users_PhoneNumber có key/filter khác dự kiến. Không tự thay thế.'',1;');
 EXEC(N'IF NOT EXISTS(SELECT 1 FROM sys.indexes i WHERE i.object_id=OBJECT_ID(N''dbo.Users'') AND i.name=N''IX_Users_RoleId''
 AND (SELECT COUNT(*) FROM sys.index_columns ic WHERE ic.object_id=i.object_id AND ic.index_id=i.index_id AND ic.key_ordinal>0)=1
 AND EXISTS(SELECT 1 FROM sys.index_columns ic JOIN sys.columns c ON c.object_id=ic.object_id AND c.column_id=ic.column_id WHERE ic.object_id=i.object_id AND ic.index_id=i.index_id AND ic.key_ordinal=1 AND c.name=N''RoleId'')) THROW 51305,N''Index IX_Users_RoleId có key/filter khác dự kiến. Không tự thay thế.'',1;');
 EXEC(N'IF NOT EXISTS(SELECT 1 FROM sys.indexes i WHERE i.object_id=OBJECT_ID(N''dbo.Products'') AND i.name=N''IX_Products_CategoryId''
 AND (SELECT COUNT(*) FROM sys.index_columns ic WHERE ic.object_id=i.object_id AND ic.index_id=i.index_id AND ic.key_ordinal>0)=1
 AND EXISTS(SELECT 1 FROM sys.index_columns ic JOIN sys.columns c ON c.object_id=ic.object_id AND c.column_id=ic.column_id WHERE ic.object_id=i.object_id AND ic.index_id=i.index_id AND ic.key_ordinal=1 AND c.name=N''CategoryId'')) THROW 51305,N''Index IX_Products_CategoryId có key/filter khác dự kiến. Không tự thay thế.'',1;');
 EXEC(N'IF NOT EXISTS(SELECT 1 FROM sys.indexes i WHERE i.object_id=OBJECT_ID(N''dbo.Orders'') AND i.name=N''IX_Orders_UserId''
 AND (SELECT COUNT(*) FROM sys.index_columns ic WHERE ic.object_id=i.object_id AND ic.index_id=i.index_id AND ic.key_ordinal>0)=1
 AND EXISTS(SELECT 1 FROM sys.index_columns ic JOIN sys.columns c ON c.object_id=ic.object_id AND c.column_id=ic.column_id WHERE ic.object_id=i.object_id AND ic.index_id=i.index_id AND ic.key_ordinal=1 AND c.name=N''UserId'')) THROW 51305,N''Index IX_Orders_UserId có key/filter khác dự kiến. Không tự thay thế.'',1;');
 EXEC(N'IF NOT EXISTS(SELECT 1 FROM sys.indexes i WHERE i.object_id=OBJECT_ID(N''dbo.OrderDetails'') AND i.name=N''IX_OrderDetails_OrderId''
 AND (SELECT COUNT(*) FROM sys.index_columns ic WHERE ic.object_id=i.object_id AND ic.index_id=i.index_id AND ic.key_ordinal>0)=1
 AND EXISTS(SELECT 1 FROM sys.index_columns ic JOIN sys.columns c ON c.object_id=ic.object_id AND c.column_id=ic.column_id WHERE ic.object_id=i.object_id AND ic.index_id=i.index_id AND ic.key_ordinal=1 AND c.name=N''OrderId'')) THROW 51305,N''Index IX_OrderDetails_OrderId có key/filter khác dự kiến. Không tự thay thế.'',1;');
 EXEC(N'IF NOT EXISTS(SELECT 1 FROM sys.indexes i WHERE i.object_id=OBJECT_ID(N''dbo.OrderDetails'') AND i.name=N''IX_OrderDetails_ProductId''
 AND (SELECT COUNT(*) FROM sys.index_columns ic WHERE ic.object_id=i.object_id AND ic.index_id=i.index_id AND ic.key_ordinal>0)=1
 AND EXISTS(SELECT 1 FROM sys.index_columns ic JOIN sys.columns c ON c.object_id=ic.object_id AND c.column_id=ic.column_id WHERE ic.object_id=i.object_id AND ic.index_id=i.index_id AND ic.key_ordinal=1 AND c.name=N''ProductId'')) THROW 51305,N''Index IX_OrderDetails_ProductId có key/filter khác dự kiến. Không tự thay thế.'',1;');
 EXEC(N'IF NOT EXISTS(SELECT 1 FROM sys.indexes i WHERE i.object_id=OBJECT_ID(N''dbo.ShoppingCartItems'') AND i.name=N''IX_ShoppingCartItems_ProductId''
 AND (SELECT COUNT(*) FROM sys.index_columns ic WHERE ic.object_id=i.object_id AND ic.index_id=i.index_id AND ic.key_ordinal>0)=1
 AND EXISTS(SELECT 1 FROM sys.index_columns ic JOIN sys.columns c ON c.object_id=ic.object_id AND c.column_id=ic.column_id WHERE ic.object_id=i.object_id AND ic.index_id=i.index_id AND ic.key_ordinal=1 AND c.name=N''ProductId'')) THROW 51305,N''Index IX_ShoppingCartItems_ProductId có key/filter khác dự kiến. Không tự thay thế.'',1;');
 EXEC(N'IF OBJECT_ID(N''dbo.__EFMigrationsHistory'',N''U'') IS NULL CREATE TABLE dbo.__EFMigrationsHistory(MigrationId nvarchar(150) NOT NULL CONSTRAINT PK___EFMigrationsHistory PRIMARY KEY,ProductVersion nvarchar(32) NOT NULL);
IF NOT EXISTS(SELECT 1 FROM dbo.__EFMigrationsHistory WHERE MigrationId=N''20261005091327_InitialCreate'') INSERT dbo.__EFMigrationsHistory VALUES(N''20261005091327_InitialCreate'',N''9.0.20'');
IF NOT EXISTS(SELECT 1 FROM dbo.__EFMigrationsHistory WHERE MigrationId=N''20261127080651_AlignStoreSchema'') INSERT dbo.__EFMigrationsHistory VALUES(N''20261127080651_AlignStoreSchema'',N''9.0.20'');');
 COMMIT;
END TRY
BEGIN CATCH
 IF XACT_STATE()<>0 ROLLBACK;
 THROW;
END CATCH;
GO
