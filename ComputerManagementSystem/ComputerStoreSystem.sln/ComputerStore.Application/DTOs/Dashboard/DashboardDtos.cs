using System;
using System.Collections.Generic;

namespace ComputerStore.Application.DTOs.Dashboard;
using ComputerStore.Application.DTOs.Orders;

// Một lượt tải hoàn chỉnh. Giao diện chỉ thay dữ liệu sau khi cả ba API thành công.
public sealed class DashboardData
{
    public List<OrderSummaryDto> Orders { get; init; } = new();
    public List<DashboardProductDto> Products { get; init; } = new();
    public int CustomerCount { get; init; }
    public DateTimeOffset LoadedAt { get; init; }
}

public sealed class DashboardReport
{
    public decimal Revenue { get; init; }
    public int OrderCount { get; init; }
    public int PendingCount { get; init; }
    public int CompletedCount { get; init; }
    public List<DashboardValue> DailyRevenue { get; init; } = new();
    public List<DashboardValue> OrderStatuses { get; init; } = new();
    public List<DashboardBestSeller> BestSellers { get; init; } = new();
    public List<OrderSummaryDto> RecentOrders { get; init; } = new();
}

public sealed record DashboardValue(string Label, decimal Value);
public sealed record DashboardBestSeller(int ProductId, string ProductName, long Quantity, decimal Revenue);

public sealed class DashboardProductDto
{
 public int ProductId {get;set;}
 public string Name {get;set;} = "";
 public int StockQuantity {get;set;}
}
public sealed class DashboardSnapshot
{
 public DashboardReport Report {get;set;} = new();
 public List<DashboardProductDto> LowStock {get;set;} = new();
 public int CustomerCount {get;set;}
 public DateTimeOffset LoadedAt {get;set;}
}
