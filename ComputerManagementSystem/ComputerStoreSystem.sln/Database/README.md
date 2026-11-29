# Phân loại file SQL

- Deployment/01_CreateDatabase.sql: cài mới database/bảng, chỉ dùng khi chưa có bảng nghiệp vụ.
- Deployment/02_SeedData.sql: thêm dữ liệu tham chiếu, không có tài khoản/mật khẩu mẫu.
- Deployment/03_UpgradeDatabase.sql: file cũ chỉ SELECT hướng dẫn, không phải bản nâng cấp cuối.
- Deployment/04_CheckDatabase.sql: truy vấn kiểm tra dữ liệu, không nâng cấp schema.
- Deployment/06_UpgradePaymentMethod.sql: tách phương thức thanh toán từ dữ liệu cũ; chạy trước 09 nếu chưa từng áp dụng.
- Deployment/07_CheckPaymentMethod.sql: kiểm tra kết quả bước thanh toán.
- Deployment/08_AddUniqueUserContacts.sql: nâng unique index; có thể bỏ qua khi đã chạy đúng.
- Deployment/09_AlignStoreSchema.sql: nâng schema hiện tại, bảo toàn dữ liệu và đồng bộ migration history.
- Deployment/10_CheckFinalSchema.sql: kiểm tra sau nâng cấp/cài mới.
- BMTDStoreDB_Schema.sql: schema hiện tại, không phải dữ liệu backup; yêu cầu DB trống tồn tại sẵn.
- Catalog_Reset24Products.sql: script catalog cũ có thay đổi/xóa sản phẩm theo điều kiện; không cần chạy trong gói sửa này.
- BMTDStoreDB_DisplayTable.sql: xem dữ liệu bảng theo bản có sẵn.

Luồng DB hiện tại: backup → 08 (nếu chưa có) → 06/07 (nếu chưa áp dụng thanh toán) → 09 → 10.
Luồng DB mới: 01 → 02 → 10 → bootstrap Admin.
Không chạy tất cả file SQL theo số một cách máy móc; không chạy song song SQL upgrade và EF migration.
