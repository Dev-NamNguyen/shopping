import '../repositories/cart.repository.dart';

class RemoveFromCartUseCase {
  final CartRepository repository;

  RemoveFromCartUseCase(this.repository);

  Future<void> call(String itemId) async {
    return await repository.removeItem(itemId);
  }
}
