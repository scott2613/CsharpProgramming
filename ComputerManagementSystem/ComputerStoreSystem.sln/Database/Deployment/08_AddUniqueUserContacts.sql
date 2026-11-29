/* BMTDStoreDB: bổ sung index theo ApplicationDbContext.
   Dùng cho database đang có dữ liệu; không chạy lại schema cài mới.
   Nếu trùng Email/PhoneNumber khác NULL: hiển thị nhóm trùng và dừng.
   Không tự sửa hoặc xóa dữ liệu. Chạy khi ứng dụng ít hoạt động.
*/
USE [BMTDStoreDB];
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
GO
BEGIN TRY
    BEGIN TRANSACTION;
    IF OBJECT_ID(N'dbo.Users', N'U') IS NULL
        THROW 51200, N'Không có bảng dbo.Users. Kiểm tra database đang kết nối.', 1;
    IF COL_LENGTH(N'dbo.Users', N'Email') IS NULL OR COL_LENGTH(N'dbo.Users', N'PhoneNumber') IS NULL
        THROW 51201, N'Thiếu cột Email hoặc PhoneNumber. Dừng để đối chiếu schema.', 1;

    -- Giữ dữ liệu ổn định giữa bước kiểm tra trùng và tạo index.
    DECLARE @UserCount bigint;
    SELECT @UserCount = COUNT_BIG(*) FROM dbo.Users WITH (TABLOCKX, HOLDLOCK);

    IF EXISTS (SELECT Email FROM dbo.Users WHERE Email IS NOT NULL GROUP BY Email HAVING COUNT_BIG(*) > 1)
       OR EXISTS (SELECT PhoneNumber FROM dbo.Users WHERE PhoneNumber IS NOT NULL GROUP BY PhoneNumber HAVING COUNT_BIG(*) > 1)
    BEGIN
        SELECT Email, COUNT_BIG(*) AS SoTaiKhoan
        FROM dbo.Users WHERE Email IS NOT NULL GROUP BY Email HAVING COUNT_BIG(*) > 1;
        SELECT PhoneNumber, COUNT_BIG(*) AS SoTaiKhoan
        FROM dbo.Users WHERE PhoneNumber IS NOT NULL GROUP BY PhoneNumber HAVING COUNT_BIG(*) > 1;
        THROW 51202, N'Có email hoặc số điện thoại trùng. Đối chiếu dữ liệu rồi chạy lại; chưa tạo index.', 1;
    END;

    -- Tên index khớp tên mặc định EF. Nếu đã có thì kiểm tra định nghĩa,
    -- không bỏ qua một index sai cấu hình hoặc đang disabled.
    DECLARE @Column sysname, @Index sysname, @Filter nvarchar(4000);
    DECLARE @Position int = 1;
    WHILE @Position <= 2
    BEGIN
        SET @Column = CASE @Position WHEN 1 THEN N'Email' ELSE N'PhoneNumber' END;
        SET @Index = N'IX_Users_' + @Column;
        SET @Filter = LOWER(@Column + N'isnotnull');
        IF EXISTS (SELECT 1 FROM sys.indexes WHERE object_id = OBJECT_ID(N'dbo.Users') AND name = @Index)
        BEGIN
            IF NOT EXISTS (
                SELECT 1 FROM sys.indexes i
                WHERE i.object_id = OBJECT_ID(N'dbo.Users') AND i.name = @Index
                  AND i.is_unique = 1 AND i.has_filter = 1 AND i.is_disabled = 0 AND i.is_hypothetical = 0
                  AND LOWER(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(
                      i.filter_definition, N'[', N''), N']', N''), N'(', N''), N')', N''), N' ', N''), CHAR(9), N''), CHAR(13) + CHAR(10), N'')) = @Filter
                  AND (SELECT COUNT(*) FROM sys.index_columns ic WHERE ic.object_id = i.object_id AND ic.index_id = i.index_id AND ic.key_ordinal > 0) = 1
                  AND EXISTS (SELECT 1 FROM sys.index_columns ic JOIN sys.columns c ON c.object_id = ic.object_id AND c.column_id = ic.column_id
                              WHERE ic.object_id = i.object_id AND ic.index_id = i.index_id AND ic.key_ordinal = 1 AND c.name = @Column)
            )
                THROW 51203, N'Index IX_Users_Email hoặc IX_Users_PhoneNumber đã tồn tại nhưng khác cấu hình cần thiết. Không tự thay thế.', 1;
        END
        ELSE
        BEGIN
            IF @Position = 1
                CREATE UNIQUE NONCLUSTERED INDEX IX_Users_Email ON dbo.Users(Email) WHERE Email IS NOT NULL;
            ELSE
                CREATE UNIQUE NONCLUSTERED INDEX IX_Users_PhoneNumber ON dbo.Users(PhoneNumber) WHERE PhoneNumber IS NOT NULL;
        END;
        SET @Position += 1;
    END;
    COMMIT TRANSACTION;
    PRINT N'Đã kiểm tra/bổ sung hai unique filtered index. Không thay đổi dữ liệu tài khoản.';
END TRY
BEGIN CATCH
    IF XACT_STATE() <> 0 ROLLBACK TRANSACTION;
    THROW;
END CATCH;
GO
SELECT name, is_unique, is_disabled, filter_definition
FROM sys.indexes
WHERE object_id = OBJECT_ID(N'dbo.Users')
  AND name IN (N'IX_Users_Email', N'IX_Users_PhoneNumber');
GO
