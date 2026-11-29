USE BMTDStoreDB;
GO
SELECT PaymentMethod,COUNT_BIG(*) AS SoDon FROM dbo.Orders GROUP BY PaymentMethod;
-- Cần đối chiếu thủ công các dòng UNKNOWN; không tự suy diễn là đã/chưa thu tiền.
SELECT OrderId,DeliveryAddress FROM dbo.Orders WHERE PaymentMethod='UNKNOWN' OR DeliveryAddress LIKE N'%[[]PTTT:%';
SELECT name,is_disabled,is_not_trusted FROM sys.check_constraints WHERE parent_object_id=OBJECT_ID('dbo.Orders') AND name='CK_Orders_PaymentMethod';
