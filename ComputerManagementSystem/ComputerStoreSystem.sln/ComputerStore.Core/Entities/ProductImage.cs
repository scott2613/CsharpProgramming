namespace ComputerStore.Core.Entities;
public sealed class ProductImage
{
    public int ProductId { get; set; }
    public byte[] JpegBytes { get; set; } = Array.Empty<byte>();
}
