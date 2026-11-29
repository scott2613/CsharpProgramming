using ComputerStore.Application.DTOs.Dashboard;
using ComputerStore.Application.DTOs.Orders;
using ComputerStore.Application.Interfaces;
using ComputerStore.Infrastructure.Data;
using Microsoft.EntityFrameworkCore;
namespace ComputerStore.Infrastructure.Repositories;
public sealed class DashboardStore(ApplicationDbContext db) : IDashboardStore
{
 public Task<bool> IsAdminAsync(int actorId,CancellationToken ct)=>db.Users.AnyAsync(u=>u.UserId==actorId&&u.Role!=null&&u.Role.RoleName=="Admin",ct);
 public async Task<DashboardData> ReadAsync(DateTime from,DateTime until,CancellationToken ct)
 {
  // Giới hạn đơn theo ngày tại SQL; chỉ chiếu trường dùng cho dashboard.
  var orders=await db.Orders.AsNoTracking().Where(o=>o.OrderDate>=from&&o.OrderDate<until)
   .Select(o=>new OrderSummaryDto {OrderId=o.OrderId,UserId=o.UserId,OrderDate=o.OrderDate,Status=o.Status,TotalAmount=o.TotalAmount,
    CustomerName=o.CustomerName,CustomerPhone=o.CustomerPhone,DeliveryAddress=o.DeliveryAddress,PaymentMethod=o.PaymentMethod,
    OrderDetails=o.OrderDetails.Select(d=>new OrderLineDto{ProductId=d.ProductId,ProductName=d.Product!=null?d.Product.Name:"Sản phẩm đã ngừng bán",Quantity=d.Quantity,UnitPrice=d.UnitPrice}).ToList()}).ToListAsync(ct);
  var products=await db.Products.AsNoTracking().Select(p=>new DashboardProductDto{ProductId=p.ProductId,Name=p.Name,StockQuantity=p.StockQuantity}).ToListAsync(ct);
  var customers=await db.Users.CountAsync(u=>u.Role!=null&&u.Role.RoleName=="Customer",ct);
  return new DashboardData{Orders=orders,Products=products,CustomerCount=customers,LoadedAt=DateTimeOffset.UtcNow};
 }
}
