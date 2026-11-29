-- Bước 1 chưa thay đổi schema nghiệp vụ, vì schema bạn xuất đã có 8 bảng chính.
-- Cố ý không ALTER, DROP, UPDATE hoặc reset dữ liệu.
-- Bước thanh toán sau cần cập nhật SQL + Core + Infrastructure + Application cùng gói.
USE BMTDStoreDB;
GO
SELECT N'Chưa có migration nghiệp vụ trong bước 1. Chạy 04_CheckDatabase.sql để rà soát.' AS HuongDan;
