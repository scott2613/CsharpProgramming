using System.ComponentModel.DataAnnotations;

namespace ComputerStore.Application.DTOs.Orders;

public sealed class OrderLineRequest
{
    [Range(1, int.MaxValue)] public int ProductId { get; set; }
    [Range(1, 999)] public int Quantity { get; set; }
}

public sealed class PlaceOrderRequest
{
    [Required, StringLength(100)] public string CustomerName { get; set; } = "";
    [Required, Phone, StringLength(20)] public string CustomerPhone { get; set; } = "";
    [StringLength(ComputerStore.Core.Entities.OrderRules.DeliveryAddressMaxLength)] public string? DeliveryAddress { get; set; }
    [StringLength(ComputerStore.Core.Entities.OrderRules.DeliveryAddressMaxLength)] public string? CustomerAddress { get; set; }
    public string PaymentMethod { get; set; } = "COD";
    // So sánh giá đã hiển thị với giá DB; không dùng làm giá thanh toán.
    public decimal? ExpectedTotal { get; set; }
    [Required, MinLength(1), MaxLength(100)]
    public List<OrderLineRequest> OrderDetails { get; set; } = new();
}

public sealed class OrderStatusRequest
{
    [Required, StringLength(30)] public string Status { get; set; } = "";
}
public sealed class OrderShippingRequest
{
    [StringLength(100)] public string? CustomerName { get; set; }
    [Phone, StringLength(20)] public string? CustomerPhone { get; set; }
    [StringLength(ComputerStore.Core.Entities.OrderRules.DeliveryAddressMaxLength)] public string? DeliveryAddress { get; set; }
}
public sealed class OrderSummaryDto
{
    public int OrderId { get; set; }
    public int? UserId { get; set; }
    public string CustomerName { get; set; } = "";
    public string CustomerPhone { get; set; } = "";
    public string DeliveryAddress { get; set; } = "";
    public string PaymentMethod { get; set; } = "UNKNOWN";
    public string PaymentMethodDisplay => ComputerStore.Core.Entities.PaymentMethods.Display(PaymentMethod);
    public string FinalAddress => DeliveryAddress;
    public DateTime OrderDate { get; set; }
    public decimal TotalAmount { get; set; }
    public string Status { get; set; } = "";
    public List<OrderLineDto> OrderDetails { get; set; } = new();
}
public sealed class OrderLineDto
{
    public int OrderDetailId { get; set; }
    public int OrderId { get; set; }
    public int ProductId { get; set; }
    public string ProductName { get; set; } = "";
    public int Quantity { get; set; }
    public decimal UnitPrice { get; set; }
    public decimal TotalPrice => UnitPrice * Quantity;
}
// Compatibility facade; Core rules are shared with WinForms.
public static class OrderStatuses
{
    public const string Pending = ComputerStore.Core.Entities.OrderRules.Pending;
    public const string Confirmed = ComputerStore.Core.Entities.OrderRules.Confirmed;
    public const string Shipping = ComputerStore.Core.Entities.OrderRules.Shipping;
    public const string Completed = ComputerStore.Core.Entities.OrderRules.Completed;
    public const string Cancelled = ComputerStore.Core.Entities.OrderRules.Cancelled;
    public static string Normalize(string? value) => ComputerStore.Core.Entities.OrderRules.Normalize(value);
    public static bool CanMove(string current, string next) => ComputerStore.Core.Entities.OrderRules.CanMove(current, next);
}
