import '../entities/cart_item.entity.dart';
import '../repositories/cart.repository.dart';

class GetCartItemsUseCase {
  final CartRepository _repository;

  GetCartItemsUseCase(this._repository);

  Future<List<CartItemEntity>> call() async {
    return await _repository.getCartItems();
  }
}
