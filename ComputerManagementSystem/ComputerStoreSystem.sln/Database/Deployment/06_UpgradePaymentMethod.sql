-- Dừng API/Admin và sao lưu DB trước khi chạy. Không thay giá/trạng thái/tồn kho.
USE BMTDStoreDB;
GO
SET XACT_ABORT ON;
BEGIN TRY
 BEGIN TRANSACTION;
 IF OBJECT_ID(N'dbo.Orders',N'U') IS NULL THROW 51100,N'Thiếu bảng Orders.',1;
 DECLARE @RowCount bigint;
 SELECT @RowCount=COUNT_BIG(*) FROM dbo.Orders WITH(TABLOCKX,HOLDLOCK);
 IF COL_LENGTH(N'dbo.Orders',N'PaymentMethod') IS NULL
  EXEC(N'ALTER TABLE dbo.Orders ADD PaymentMethod nvarchar(16) NOT NULL CONSTRAINT DF_Orders_PaymentMethod DEFAULT N''UNKNOWN'' WITH VALUES;');
 -- Dynamic SQL để cột mới được biên dịch sau ALTER TABLE.
 EXEC sys.sp_executesql N'
 IF EXISTS(SELECT 1 FROM sys.columns WHERE object_id=OBJECT_ID(N''dbo.Orders'') AND name=N''PaymentMethod'' AND (system_type_id<>231 OR max_length<>32 OR is_nullable<>0))
  THROW 51101,N''PaymentMethod đã có nhưng kiểu/độ dài/nullability không khớp.'',1;
 IF EXISTS(SELECT 1 FROM dbo.Orders WHERE PaymentMethod COLLATE Latin1_General_100_BIN2 NOT IN(N''COD'',N''BANKING'',N''UNKNOWN''))
  THROW 51102,N''Có mã phương thức không được nhận diện; dừng, không tự đoán.'',1;
 DECLARE @Suffix TABLE(Suffix nvarchar(150) NOT NULL, Method nvarchar(16) NOT NULL);
 INSERT @Suffix VALUES
 (N'' [PTTT: Thanh toán khi nhận hàng (COD)]'',N''COD''),
 (N'' [PTTT: Chuyển khoản - chờ nhân viên xác nhận]'',N''BANKING'');
 -- Chỉ tách hậu tố chính xác do phiên bản trước tạo ra, không đoán từ trạng thái đơn.
 IF EXISTS(SELECT 1 FROM dbo.Orders o JOIN @Suffix s ON RIGHT(o.DeliveryAddress,LEN(s.Suffix)) COLLATE Latin1_General_100_BIN2=s.Suffix COLLATE Latin1_General_100_BIN2
  WHERE o.PaymentMethod<>N''UNKNOWN'' AND o.PaymentMethod<>s.Method)
  THROW 51103,N''Cột thanh toán và hậu tố địa chỉ mâu thuẫn; cần kiểm tra.'',1;
 UPDATE o SET PaymentMethod=s.Method,
  DeliveryAddress=LEFT(o.DeliveryAddress,LEN(o.DeliveryAddress)-LEN(s.Suffix))
 FROM dbo.Orders o JOIN @Suffix s
 ON RIGHT(o.DeliveryAddress,LEN(s.Suffix)) COLLATE Latin1_General_100_BIN2=s.Suffix COLLATE Latin1_General_100_BIN2;
 IF NOT EXISTS(SELECT 1 FROM sys.check_constraints WHERE parent_object_id=OBJECT_ID(N''dbo.Orders'') AND name=N''CK_Orders_PaymentMethod'')
  ALTER TABLE dbo.Orders WITH CHECK ADD CONSTRAINT CK_Orders_PaymentMethod
  CHECK(PaymentMethod COLLATE Latin1_General_100_BIN2 IN(N''COD'',N''BANKING'',N''UNKNOWN''));
 ALTER TABLE dbo.Orders WITH CHECK CHECK CONSTRAINT CK_Orders_PaymentMethod;
 ';
 COMMIT;
END TRY
BEGIN CATCH
 IF @@TRANCOUNT>0 ROLLBACK;
 THROW;
END CATCH;
GO
-- UNKNOWN được giữ cho lịch sử thiếu thông tin, không gán COD/BANKING bừa.
SELECT OrderId,PaymentMethod,DeliveryAddress FROM dbo.Orders ORDER BY OrderId;
