namespace ComputerStore.Core.Entities;

// OrderDate is Vietnam wall-clock time (UTC+07), datetime2 without offset.
// Keep historical order timestamps unchanged; convert only when importing UTC data.
public static class StoreTime
{
    public const string SqlNow = "DATEADD(HOUR, 7, SYSUTCDATETIME())";
    public static DateTime Now => DateTime.SpecifyKind(DateTime.UtcNow.AddHours(7), DateTimeKind.Unspecified);
}
public static class OrderRules
{
    public const int DeliveryAddressMaxLength = 500;
    public const string Pending = "Chờ xử lý";
    public const string Confirmed = "Đã xác nhận";
    public const string Shipping = "Đang giao";
    public const string Completed = "Đã hoàn thành";
    public const string Cancelled = "Đã hủy";
    public static string Normalize(string? value) => value?.Trim() switch
    {
        "Hoàn thành" => Completed,
        "Đang giao hàng" => Shipping,
        var x => x ?? ""
    };
    public static bool IsKnown(string value) => Normalize(value) is Pending or Confirmed or Shipping or Completed or Cancelled;
    public static bool CanMove(string current, string next)
    {
        current = Normalize(current); next = Normalize(next);
        if (!IsKnown(current) || !IsKnown(next)) return false;
        return current == next || (current switch
        {
            Pending => next is Confirmed or Cancelled,
            Confirmed => next is Shipping or Cancelled,
            Shipping => next == Completed,
            _ => false
        });
    }
    // Preserve shipping/completed documents; deleting cannot bypass cancellation policy.
    public static bool CanDelete(string value) => Normalize(value) is Pending or Confirmed or Cancelled;
}
