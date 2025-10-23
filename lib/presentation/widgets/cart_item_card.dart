// File: lib/presentation/widgets/cart_item_card.dart
import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:intl/intl.dart';
import '../../data/models/cart.dart'; // Import CartItem model
// import '../providers/cart_provider.dart'; // Import CartProvider nếu cần gọi action từ đây
// import 'package:provider/provider.dart'; // Import Provider nếu cần

class CartItemCard extends StatelessWidget {
  final CartItem cartItem;
  final Function(int newQuantity)? onQuantityChanged; // Callback khi số lượng thay đổi
  final VoidCallback? onRemoveItem; // Callback khi xóa item

  const CartItemCard({
    super.key,
    required this.cartItem,
    this.onQuantityChanged,
    this.onRemoveItem,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final currencyFormatter = NumberFormat.currency(locale: 'vi_VN', symbol: '₫');
    final double imageSize = 80.0;

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
      elevation: 2.0,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12.0)),
      child: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Hình ảnh sản phẩm
            ClipRRect(
              borderRadius: BorderRadius.circular(8.0),
              child: CachedNetworkImage(
                imageUrl: cartItem.imageUrl ?? "https://placehold.co/100x100/E0E0E0/B0B0B0?text=N/A",
                placeholder: (context, url) => Container(
                  width: imageSize,
                  height: imageSize,
                  color: Colors.grey[200],
                  child: const Center(child: CircularProgressIndicator(strokeWidth: 2.0)),
                ),
                errorWidget: (context, url, error) => Container(
                  width: imageSize,
                  height: imageSize,
                  color: Colors.grey[200],
                  child: Icon(Icons.broken_image_outlined, color: Colors.grey[400], size: 40),
                ),
                width: imageSize,
                height: imageSize,
                fit: BoxFit.cover,
              ),
            ),
            const SizedBox(width: 12.0),
            // Thông tin sản phẩm và số lượng
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    cartItem.productName ?? 'Sản phẩm không tên',
                    style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 4.0),
                  Text(
                    'Đơn giá: ${currencyFormatter.format(cartItem.currentPrice ?? cartItem.priceAtAddition ?? 0)}',
                    style: theme.textTheme.bodySmall,
                  ),
                  if (cartItem.lineItemTotal != null)
                    Text(
                      'Tổng: ${currencyFormatter.format(cartItem.lineItemTotal)}',
                      style: theme.textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w600, color: theme.colorScheme.primary),
                    ),
                  const SizedBox(height: 8.0),
                  // Điều chỉnh số lượng
                  Row(
                    mainAxisAlignment: MainAxisAlignment.start,
                    children: [
                      const Text("SL: ", style: TextStyle(fontSize: 14)),
                      IconButton(
                        icon: const Icon(Icons.remove_circle_outline, size: 22),
                        padding: EdgeInsets.zero,
                        constraints: const BoxConstraints(),
                        color: cartItem.quantity <= 1 ? Colors.grey : theme.colorScheme.primary,
                        onPressed: cartItem.quantity > 1 && onQuantityChanged != null
                            ? () => onQuantityChanged!(cartItem.quantity - 1)
                            : null,
                      ),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 8.0),
                        child: Text(
                          '${cartItem.quantity}',
                          style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.add_circle_outline, size: 22),
                        padding: EdgeInsets.zero,
                        constraints: const BoxConstraints(),
                        color: theme.colorScheme.primary,
                        onPressed: onQuantityChanged != null
                            ? () => onQuantityChanged!(cartItem.quantity + 1)
                            : null,
                        // TODO: Có thể giới hạn số lượng tối đa dựa trên stockQuantity nếu có
                      ),
                    ],
                  ),
                ],
              ),
            ),
            // Nút xóa item
            if (onRemoveItem != null)
              IconButton(
                icon: Icon(Icons.delete_outline, color: Colors.red.shade400),
                tooltip: 'Xóa sản phẩm',
                onPressed: onRemoveItem,
              ),
          ],
        ),
      ),
    );
  }
}
