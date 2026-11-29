-- Chỉ khởi tạo dữ liệu tham chiếu; không tạo mật khẩu/tài khoản mặc định.
USE BMTDStoreDB;
GO
SET XACT_ABORT ON;
BEGIN TRY
 BEGIN TRANSACTION;
 IF EXISTS(SELECT 1 FROM dbo.Roles WHERE (RoleId=1 AND RoleName<>N'Admin') OR (RoleId=2 AND RoleName<>N'Customer'))
  THROW 51001,N'RoleId 1/2 đang mang nghĩa khác. Dừng để đối chiếu backend.',1;
 IF EXISTS(SELECT 1 FROM dbo.Roles WHERE (RoleName=N'Admin' AND RoleId<>1) OR (RoleName=N'Customer' AND RoleId<>2))
  THROW 51002,N'Tên vai trò có mã không khớp backend. Không tự đổi mã.',1;
 SET IDENTITY_INSERT dbo.Roles ON;
 IF NOT EXISTS(SELECT 1 FROM dbo.Roles WHERE RoleId=1) INSERT dbo.Roles(RoleId,RoleName) VALUES(1,N'Admin');
 IF NOT EXISTS(SELECT 1 FROM dbo.Roles WHERE RoleId=2) INSERT dbo.Roles(RoleId,RoleName) VALUES(2,N'Customer');
 SET IDENTITY_INSERT dbo.Roles OFF;
 INSERT dbo.Categories(Name,Description)
 SELECT s.Name,s.Description FROM (VALUES
 (N'Laptop',N'Máy tính xách tay'),(N'PC',N'Máy tính để bàn'),
 (N'All-in-One',N'Máy tính tích hợp màn hình'),(N'Mini PC',N'Máy tính nhỏ gọn')) s(Name,Description)
 WHERE NOT EXISTS(SELECT 1 FROM dbo.Categories c WHERE c.Name=s.Name);
 COMMIT;
END TRY
BEGIN CATCH
 IF @@TRANCOUNT>0 ROLLBACK;
 SET IDENTITY_INSERT dbo.Roles OFF;
 THROW;
END CATCH;
GO
