using ComputerStore.Application.DTOs.Dashboard;
using ComputerStore.Application.Interfaces;
using ComputerStore.Application.Exceptions;
namespace ComputerStore.Application.Services;
public sealed class DashboardService(IDashboardStore store) : IDashboardService
{
 public async Task<DashboardSnapshot> GetAsync(int actorId,DateTime from,DateTime to,CancellationToken ct)
 {
  if(!await store.IsAdminAsync(actorId,ct)) throw new AccountOperationException("Chức năng dành cho Admin.",403);
  from=from.Date;to=to.Date;
  if(to<from||(to-from).TotalDays>365||to==DateTime.MaxValue.Date)
   throw new AccountOperationException("Chọn khoảng thời gian từ 1 đến 366 ngày.");
  var data=await store.ReadAsync(from,to.AddDays(1),ct);
  return new DashboardSnapshot { Report=DashboardCalculator.Calculate(data,from,to),CustomerCount=data.CustomerCount,
   LowStock=data.Products.Where(p=>p.StockQuantity<=3).OrderBy(p=>p.StockQuantity).ThenBy(p=>p.ProductId).ToList(),LoadedAt=data.LoadedAt };
 }
}
