using ComputerStore.Application.DTOs.Dashboard;
namespace ComputerStore.Application.Interfaces;
public interface IDashboardStore
{
 Task<bool> IsAdminAsync(int actorId,CancellationToken ct);
 Task<DashboardData> ReadAsync(DateTime from,DateTime until,CancellationToken ct);
}
public interface IDashboardService
{
 Task<DashboardSnapshot> GetAsync(int actorId,DateTime from,DateTime to,CancellationToken ct);
}
