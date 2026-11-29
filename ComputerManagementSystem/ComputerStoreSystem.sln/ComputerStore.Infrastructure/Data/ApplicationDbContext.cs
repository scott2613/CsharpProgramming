using ComputerStore.Core.Entities;
using Microsoft.EntityFrameworkCore;
namespace ComputerStore.Infrastructure.Data;

public class ApplicationDbContext(DbContextOptions<ApplicationDbContext> options) : DbContext(options)
{
    public DbSet<Product> Products => Set<Product>();
    public DbSet<Category> Categories => Set<Category>();
    public DbSet<Order> Orders => Set<Order>();
    public DbSet<OrderDetail> OrderDetails => Set<OrderDetail>();
    public DbSet<User> Users => Set<User>();
    public DbSet<Role> Roles => Set<Role>();
    public DbSet<ShoppingCartItem> ShoppingCartItems => Set<ShoppingCartItem>();
    public DbSet<ProductImage> ProductImages => Set<ProductImage>();
    protected override void OnModelCreating(ModelBuilder model)
    {
        base.OnModelCreating(model);
        model.Entity<Role>(r => {
            r.ToTable("Roles"); r.Property(x => x.RoleName).HasMaxLength(50).IsRequired();
            r.HasData(new Role { RoleId = 1, RoleName = "Admin" }, new Role { RoleId = 2, RoleName = "Customer" });
        });
        model.Entity<Category>(c => {
            c.ToTable("Categories"); c.Property(x => x.Name).HasMaxLength(100).IsRequired();
            c.Property(x => x.Description).HasMaxLength(255);
            // Stable IDs for new databases only; upgrade SQL never rewrites existing category names.
            c.HasData(new Category { CategoryId=1,Name="Laptop",Description="Máy tính xách tay" },
                new Category { CategoryId=2,Name="PC",Description="Máy tính để bàn" },
                new Category { CategoryId=3,Name="All-in-One",Description="Máy tính tích hợp màn hình" },
                new Category { CategoryId=4,Name="Mini PC",Description="Máy tính nhỏ gọn" });
        });
        model.Entity<User>(u => {
            u.ToTable("Users"); u.Property(x => x.Username).HasMaxLength(50).IsRequired();
            u.Property(x => x.FullName).HasMaxLength(100).IsRequired();
            u.Property(x => x.PasswordHash).HasMaxLength(255).IsRequired();
            u.Property(x => x.Email).HasMaxLength(100); u.Property(x => x.PhoneNumber).HasMaxLength(20);
            u.Property(x => x.Address).HasMaxLength(255).HasDefaultValue("").IsRequired();
            u.HasIndex(x => x.Username).IsUnique();
            u.HasIndex(x => x.Email).IsUnique().HasFilter("[Email] IS NOT NULL");
            u.HasIndex(x => x.PhoneNumber).IsUnique().HasFilter("[PhoneNumber] IS NOT NULL");
            u.HasOne(x => x.Role).WithMany(r => r.Users).HasForeignKey(x => x.RoleId).OnDelete(DeleteBehavior.Restrict);
        });
        model.Entity<Product>(p => {
            p.ToTable("Products", t => {
                t.HasCheckConstraint("CK_Products_Price_Nonnegative", "[Price] >= 0");
                t.HasCheckConstraint("CK_Products_Stock_Nonnegative", "[StockQuantity] >= 0");
            });
            p.Property(x => x.Name).HasMaxLength(200).IsRequired();
            p.Property(x => x.Price).HasColumnType("decimal(18,2)");
            p.Property(x => x.ImageUrl).HasMaxLength(500); p.Property(x => x.StockQuantity).HasDefaultValue(5);
            p.HasOne(x => x.Category).WithMany(c => c.Products).HasForeignKey(x => x.CategoryId).OnDelete(DeleteBehavior.Restrict);
        });
        model.Entity<ProductImage>(i => {
            i.ToTable("ProductImages"); i.HasKey(x => x.ProductId); i.Property(x => x.ProductId).ValueGeneratedNever();
            i.Property(x => x.JpegBytes).HasColumnType("varbinary(max)").IsRequired();
            i.HasOne<Product>().WithOne().HasForeignKey<ProductImage>(x => x.ProductId).OnDelete(DeleteBehavior.Cascade);
        });
        model.Entity<Order>(o => {
            o.ToTable("Orders", t => {
                t.HasCheckConstraint("CK_Orders_Total_Nonnegative", "[TotalAmount] >= 0");
                t.HasCheckConstraint("CK_Orders_PaymentMethod", "[PaymentMethod] COLLATE Latin1_General_100_BIN2 IN(N'COD',N'BANKING',N'UNKNOWN')");
            });
            o.Property(x => x.CustomerName).HasMaxLength(100).IsRequired();
            o.Property(x => x.CustomerPhone).HasMaxLength(20).IsRequired();
            o.Property(x => x.DeliveryAddress).HasMaxLength(OrderRules.DeliveryAddressMaxLength).IsRequired();
            o.Property(x => x.OrderDate).HasColumnType("datetime2(7)").HasDefaultValueSql(StoreTime.SqlNow);
            o.Property(x => x.TotalAmount).HasColumnType("decimal(18,2)");
            o.Property(x => x.Status).HasMaxLength(50).HasDefaultValue(OrderRules.Pending).IsRequired();
            o.Property(x => x.PaymentMethod).HasMaxLength(16).HasDefaultValue(PaymentMethods.Unknown).IsRequired();
            o.HasOne(x => x.User).WithMany().HasForeignKey(x => x.UserId).OnDelete(DeleteBehavior.Restrict);
        });
        model.Entity<OrderDetail>(d => {
            d.ToTable("OrderDetails", t => {
                t.HasCheckConstraint("CK_OrderDetails_PositiveQuantity", "[Quantity] > 0");
                t.HasCheckConstraint("CK_OrderDetails_UnitPrice_Nonnegative", "[UnitPrice] >= 0");
            });
            d.Property(x => x.UnitPrice).HasColumnType("decimal(18,2)");
            d.HasOne(x => x.Order).WithMany(o => o.OrderDetails).HasForeignKey(x => x.OrderId).OnDelete(DeleteBehavior.Cascade);
            d.HasOne(x => x.Product).WithMany(p => p.OrderDetails).HasForeignKey(x => x.ProductId).OnDelete(DeleteBehavior.Restrict);
        });
        model.Entity<ShoppingCartItem>(c => {
            c.ToTable("ShoppingCartItems", t => t.HasCheckConstraint("CK_ShoppingCartItems_Quantity", "[Quantity] BETWEEN 1 AND 999"));
            c.HasKey(x => new { x.UserId, x.ProductId }); c.HasIndex(x => x.ProductId);
            c.HasOne<User>().WithMany().HasForeignKey(x => x.UserId).OnDelete(DeleteBehavior.Cascade);
            c.HasOne<Product>().WithMany().HasForeignKey(x => x.ProductId).OnDelete(DeleteBehavior.Cascade);
        });
    }
}
