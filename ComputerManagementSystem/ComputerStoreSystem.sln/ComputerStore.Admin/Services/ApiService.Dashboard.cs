using System;
using System.Threading;
using System.Threading.Tasks;
namespace ComputerStore.Admin.Services;
public partial class ApiService
{
 public async Task<DashboardSnapshot> GetDashboardDataAsync(DateTime from,DateTime to,CancellationToken ct)
 {
  var path="dashboard?from="+from.ToString("yyyy-MM-dd",System.Globalization.CultureInfo.InvariantCulture)+"&to="+to.ToString("yyyy-MM-dd",System.Globalization.CultureInfo.InvariantCulture);
  return await ReadOrderJsonAsync<DashboardSnapshot>(path,ct)
   ?? throw new InvalidOperationException(LastError??"Không tải được dashboard.");
 }
}
