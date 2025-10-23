// File: lib/presentation/widgets/product_card_grid.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:intl/intl.dart';
import '../../data/models/product.dart';
import '../providers/cart_provider.dart'; // Để theo dõi trạng thái loading

class ProductCardGrid extends StatelessWidget {
  final Product product;
  final VoidCallback? onTap;
  final Future<void> Function(String productId, int quantity)? onAddToCartPressed;

  const ProductCardGrid({
    super.key,
    required this.product,
    this.onTap,
    this.onAddToCartPressed,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final currencyFormatter = NumberFormat.currency(locale: 'vi_VN', symbol: '₫');
    final cartProvider = context.watch<CartProvider>(); // Chỉ cần watch nếu nút thay đổi theo state
    final bool isAddingToCart = cartProvider.addItemStatus == CartOperationStatus.loading;
    // (Lưu ý: Nếu nhiều card cùng watch, có thể gây rebuild không cần thiết.
    //  Cân nhắc truyền isAddingToCart như một tham số nếu chỉ có 1 item được thêm 1 lúc)

    return Card(
      elevation: 3.0,
      clipBehavior: Clip.antiAlias, // Quan trọng để bo góc ảnh
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12.0),
      ),
      child: InkWell(
        onTap: onTap,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Expanded(
              flex: 3, // Tỷ lệ cho ảnh
              child: CachedNetworkImage(
                imageUrl: product.imageUrl ?? "https://placehold.co/300x400/E0E0E0/B0B0B0?text=N/A",
                placeholder: (context, url) => Container(color: Colors.grey[200], child: const Center(child: CircularProgressIndicator(strokeWidth: 2))),
                errorWidget: (context, url, error) => Container(color: Colors.grey[200], child: const Center(child: Icon(Icons.broken_image_outlined, color: Colors.grey, size: 30))),
                fit: BoxFit.cover,
              ),
            ),
            Expanded(
              flex: 2, // Tỷ lệ cho thông tin
              child: Padding(
                padding: const EdgeInsets.all(8.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.spaceBetween, // Căn chỉnh các phần tử
                  children: <Widget>[
                    Text(
                      product.name,
                      style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w600, height: 1.2),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          currencyFormatter.format(product.price),
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: theme.colorScheme.primary,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          product.isActive && product.stockQuantity > 0
                              ? 'Còn: ${product.stockQuantity}'
                              : (product.isActive ? 'Hết hàng' : 'Ngừng bán'),
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: product.isActive && product.stockQuantity > 0
                                ? Colors.green.shade800
                                : Colors.red.shade700,
                          ),
                        ),
                      ],
                    ),
                    if (product.isActive && product.stockQuantity > 0)
                      SizedBox(
                        width: double.infinity, // Nút chiếm hết chiều rộng của phần padding
                        child: ElevatedButton(
                          onPressed: (isAddingToCart || onAddToCartPressed == null)
                              ? null
                              : () => onAddToCartPressed!(product.id.toString(), 1),
                          style: ElevatedButton.styleFrom(
                              padding: const EdgeInsets.symmetric(vertical: 4),
                              backgroundColor: theme.colorScheme.secondary,
                              foregroundColor: theme.colorScheme.onSecondary,
                              tapTargetSize: MaterialTapTargetSize.shrinkWrap, // Giảm vùng nhấn
                              textStyle: theme.textTheme.labelMedium?.copyWith(fontWeight: FontWeight.bold)
                          ),
                          child: isAddingToCart
                              ? Container(
                              width: 14, height: 14,
                              child: CircularProgressIndicator(strokeWidth: 2, valueColor: AlwaysStoppedAnimation<Color>(theme.colorScheme.onSecondary))
                          )
                              : const Text('Thêm'),
                        ),
                      )
                    else
                      SizedBox(height: 40), // Giữ chiều cao tương ứng khi không có nút
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
