/* BMTDStoreDB_Schema.sql — 27/11/2026
   Schema 8 bảng đồng bộ với bản sửa cuối; OrderDate lưu giờ Việt Nam UTC+07.
   Không phải bản export trực tiếp mới nhất từ máy bạn; tên constraint tự sinh có thể khác.
   Không chứa dữ liệu, tài khoản hoặc mật khẩu. Có unique filtered index Email/PhoneNumber.
   Database BMTDStoreDB phải tồn tại trước; chỉ thực thi trên database trống.
   Database đang sử dụng: chỉ lưu file này, KHÔNG chạy lại để cập nhật.
   Có chặn khi đã tồn tại bảng nghiệp vụ; không DROP hay ghi đè dữ liệu.
*/
USE master;
GO
IF DB_ID(N'BMTDStoreDB') IS NULL EXEC(N'CREATE DATABASE [BMTDStoreDB]');
GO
USE BMTDStoreDB;
GO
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
 IF OBJECT_ID(N'dbo.Roles',N'U') IS NOT NULL OR OBJECT_ID(N'dbo.Categories',N'U') IS NOT NULL OR OBJECT_ID(N'dbo.Users',N'U') IS NOT NULL OR OBJECT_ID(N'dbo.Products',N'U') IS NOT NULL OR OBJECT_ID(N'dbo.ProductImages',N'U') IS NOT NULL OR OBJECT_ID(N'dbo.Orders',N'U') IS NOT NULL OR OBJECT_ID(N'dbo.OrderDetails',N'U') IS NOT NULL OR OBJECT_ID(N'dbo.ShoppingCartItems',N'U') IS NOT NULL
 THROW 51000,N'Database đã có bảng nghiệp vụ. Không chạy script cài mới; dùng bộ kiểm tra trước.',1;
 CREATE TABLE dbo.Roles(
    RoleId int IDENTITY(1,1) NOT NULL CONSTRAINT PK_Roles PRIMARY KEY,
    RoleName nvarchar(50) NOT NULL
 );
 CREATE TABLE dbo.Categories(
    CategoryId int IDENTITY(1,1) NOT NULL CONSTRAINT PK_Categories PRIMARY KEY,
    Name nvarchar(100) NOT NULL,
    Description nvarchar(255) NULL
 );
 CREATE TABLE dbo.Users(
    UserId int IDENTITY(1,1) NOT NULL CONSTRAINT PK_Users PRIMARY KEY,
    Username nvarchar(50) NOT NULL,
    PasswordHash nvarchar(255) NOT NULL,
    FullName nvarchar(100) NOT NULL,
    Email nvarchar(100) NULL,
    PhoneNumber nvarchar(20) NULL,
    RoleId int NOT NULL REFERENCES dbo.Roles(RoleId),
    Address nvarchar(255) NOT NULL CONSTRAINT DF_Users_Address DEFAULT N''
 );
 CREATE TABLE dbo.Products(
    ProductId int IDENTITY(1,1) NOT NULL CONSTRAINT PK_Products PRIMARY KEY,
    CategoryId int NOT NULL REFERENCES dbo.Categories(CategoryId),
    Name nvarchar(200) NOT NULL,
    Specifications nvarchar(max) NULL,
    Price decimal(18,2) NOT NULL CHECK(Price>=0),
    StockQuantity int NOT NULL DEFAULT 5 CHECK(StockQuantity>=0),
    ImageUrl nvarchar(500) NULL
 );
 CREATE TABLE dbo.ProductImages(
    ProductId int NOT NULL CONSTRAINT PK_ProductImages PRIMARY KEY REFERENCES dbo.Products(ProductId) ON DELETE CASCADE,
    JpegBytes varbinary(max) NOT NULL
 );
 CREATE TABLE dbo.Orders(
    OrderId int IDENTITY(1,1) NOT NULL CONSTRAINT PK_Orders PRIMARY KEY,
    OrderDate datetime2(7) NOT NULL DEFAULT DATEADD(HOUR, 7, SYSUTCDATETIME()),
    CustomerName nvarchar(100) NOT NULL,
    CustomerPhone nvarchar(20) NOT NULL,
    DeliveryAddress nvarchar(500) NOT NULL,
    PaymentMethod nvarchar(16) NOT NULL CONSTRAINT DF_Orders_PaymentMethod DEFAULT N'UNKNOWN' CONSTRAINT CK_Orders_PaymentMethod CHECK(PaymentMethod COLLATE Latin1_General_100_BIN2 IN(N'COD',N'BANKING',N'UNKNOWN')),
    TotalAmount decimal(18,2) NOT NULL CHECK(TotalAmount>=0),
    Status nvarchar(50) NOT NULL DEFAULT N'Chờ xử lý',
    UserId int NULL REFERENCES dbo.Users(UserId)
 );
 CREATE TABLE dbo.OrderDetails(
    OrderDetailId int IDENTITY(1,1) NOT NULL CONSTRAINT PK_OrderDetails PRIMARY KEY,
    OrderId int NOT NULL REFERENCES dbo.Orders(OrderId) ON DELETE CASCADE,
    ProductId int NOT NULL REFERENCES dbo.Products(ProductId),
    Quantity int NOT NULL CHECK(Quantity>0),
    UnitPrice decimal(18,2) NOT NULL CHECK(UnitPrice>=0)
 );
 CREATE TABLE dbo.ShoppingCartItems(
    UserId int NOT NULL REFERENCES dbo.Users(UserId) ON DELETE CASCADE,
    ProductId int NOT NULL REFERENCES dbo.Products(ProductId) ON DELETE CASCADE,
    Quantity int NOT NULL CHECK(Quantity BETWEEN 1 AND 999), CONSTRAINT PK_ShoppingCartItems PRIMARY KEY(UserId,ProductId)
 );
 CREATE UNIQUE NONCLUSTERED INDEX IX_Users_Email
 ON dbo.Users(Email) WHERE Email IS NOT NULL;
 CREATE UNIQUE NONCLUSTERED INDEX IX_Users_PhoneNumber
 ON dbo.Users(PhoneNumber) WHERE PhoneNumber IS NOT NULL;
 CREATE UNIQUE NONCLUSTERED INDEX IX_Users_Username ON dbo.Users(Username);
 CREATE INDEX IX_Users_RoleId ON dbo.Users(RoleId);
 CREATE INDEX IX_Products_CategoryId ON dbo.Products(CategoryId);
 CREATE INDEX IX_Orders_UserId ON dbo.Orders(UserId);
 CREATE INDEX IX_OrderDetails_OrderId ON dbo.OrderDetails(OrderId);
 CREATE INDEX IX_OrderDetails_ProductId ON dbo.OrderDetails(ProductId);
 CREATE INDEX IX_ShoppingCartItems_ProductId ON dbo.ShoppingCartItems(ProductId);
IF OBJECT_ID(N'dbo.__EFMigrationsHistory',N'U') IS NULL
 CREATE TABLE dbo.__EFMigrationsHistory(MigrationId nvarchar(150) NOT NULL CONSTRAINT PK___EFMigrationsHistory PRIMARY KEY,ProductVersion nvarchar(32) NOT NULL);
IF NOT EXISTS(SELECT 1 FROM dbo.__EFMigrationsHistory WHERE MigrationId=N'20261005091327_InitialCreate')
 INSERT dbo.__EFMigrationsHistory VALUES(N'20261005091327_InitialCreate',N'9.0.20');
IF NOT EXISTS(SELECT 1 FROM dbo.__EFMigrationsHistory WHERE MigrationId=N'20261127080651_AlignStoreSchema')
 INSERT dbo.__EFMigrationsHistory VALUES(N'20261127080651_AlignStoreSchema',N'9.0.20');
 COMMIT;
END TRY
BEGIN CATCH
 IF @@TRANCOUNT>0 ROLLBACK;
 THROW;
END CATCH;
GO
