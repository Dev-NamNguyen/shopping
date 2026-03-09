import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:vnb_ban_hang/core/res/app.context.extension.dart';
import 'package:vnb_ban_hang/core/widgets/layouts/base.scafford.dart';
import 'package:vnb_ban_hang/features/order/data/models/order.model.dart';
import 'package:vnb_ban_hang/features/order/presentation/viewmodels/lookup.viewmodel.dart';
import 'package:vnb_ban_hang/features/order/presentation/viewmodels/order.viewmodel.dart';
import 'package:vnb_ban_hang/features/transaction/presentation/widgets/transaction_card.dart';

class LookupScreen extends StatefulWidget {
  final LookupState lookupState;
  const LookupScreen({super.key, this.lookupState = LookupState.order});

  @override
  State<LookupScreen> createState() => _LookupScreenState();
}

class _LookupScreenState extends State<LookupScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  late LookupViewModel _lookupViewModel;

  final List<String> _statusTabs =
      LookupState.values.map((e) => e.value).toList();

  @override
  void initState() {
    super.initState();
    _tabController = TabController(
      length: LookupState.values.length,
      vsync: this,
    );
    _tabController.addListener(() {});

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _lookupViewModel = context.read<LookupViewModel>();
      if (_statusTabs.contains(_lookupViewModel.currentTab.value)) {
        final idx = _statusTabs.indexOf(_lookupViewModel.currentTab.value);
        if (idx >= 0 && idx < _tabController.length) {
          setState(() {
            _tabController.index = idx;
          });
        }
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    _lookupViewModel = context.watch<LookupViewModel>();

    final colors = context.resources.colors;

    return BaseScafford(
      title: 'Tra cứu',
      appBarBottom: TabBar(
        controller: _tabController,
        isScrollable: true,
        dividerHeight: 0.5,
        dividerColor: Colors.black.withOpacity(0.1),
        indicatorColor: colors.themeColor,
        labelColor: colors.themeColor,
        tabAlignment: TabAlignment.start,
        unselectedLabelColor: Colors.grey,
        tabs: _statusTabs.map((e) => Tab(text: e)).toList(),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: TabBarView(
          controller: _tabController,
          children: _statusTabs.map((status) {
            if (status == LookupState.order.value) {
              return const OrderLookupWidget();
            } else if (status == LookupState.guarantee.value) {
              return const GuaranteeLookupWidget();
            } else {
              return const SizedBox.shrink();
            }
          }).toList(),
        ),
      ),
    );
  }
}

class OrderLookupWidget extends StatefulWidget {
  const OrderLookupWidget({super.key});

  @override
  State<OrderLookupWidget> createState() => _OrderLookupWidgetState();
}

class _OrderLookupWidgetState extends State<OrderLookupWidget> {
  @override
  Widget build(BuildContext context) {
    final _formKey = GlobalKey<FormState>();
    final _orderIdController = TextEditingController();
    final _phoneController = TextEditingController();

    bool _loading = false;
    OrderModel? _order;
    String? _error;

    Future<void> _lookup() async {
      // if (!_formKey.currentState!.validate()) return;
      // setState(() {
      //   _loading = true;
      //   _error = null;
      //   _order = null;
      // });

      try {
        final orderVM = context.read<OrderViewModel>();
        final order = await orderVM.getOrderByIdForGuest(
          orderId: _orderIdController.text.trim(),
          phone: _phoneController.text.trim(),
        );
        setState(() => _order = order);
        if (order == null) {
          setState(() {
            _error =
                'Không tìm thấy đơn hàng. Vui lòng kiểm tra lại thông tin.';
          });
        }
      } catch (e) {
        setState(() {
          _error = 'Không thể tra cứu đơn hàng: $e';
        });
      } finally {
        if (mounted) {
          setState(() => _loading = false);
        }
      }
    }

    @override
    void dispose() {
      _orderIdController.dispose();
      _phoneController.dispose();
      super.dispose();
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Dành cho khách chưa đăng nhập',
          style: TextStyle(fontSize: 12, color: Colors.black54),
        ),
        const SizedBox(height: 16),
        Form(
          key: _formKey,
          child: Column(
            children: [
              TextFormField(
                controller: _phoneController,
                keyboardType: TextInputType.phone,
                decoration: const InputDecoration(
                  labelText: 'Số điện thoại',
                  hintText: 'SĐT đã dùng khi đặt hàng',
                  border: OutlineInputBorder(),
                ),
                validator: (v) => (v == null || v.trim().length < 9)
                    ? 'Số điện thoại không hợp lệ'
                    : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _orderIdController,
                decoration: const InputDecoration(
                  labelText: 'Mã đơn hàng',
                  hintText: 'VD: ORD123456',
                  border: OutlineInputBorder(),
                ),
                // validator: (v) => (v == null || v.trim().isEmpty)
                //     ? 'Vui lòng nhập mã đơn hàng'
                //     : null,
              ),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _loading ? null : _lookup,
                  child: _loading
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Text('Tra cứu'),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        if (_error != null)
          Text(_error!, style: const TextStyle(color: Colors.red)),
        if (_order != null) ...[
          const SizedBox(height: 8),
          TransactionCard(order: _order!),
        ],
      ],
    );
  }
}

class GuaranteeLookupWidget extends StatelessWidget {
  const GuaranteeLookupWidget({super.key});

  @override
  Widget build(BuildContext context) {
    final colors = context.resources.colors;
    return Container(
      child: Center(
        child: Text(
          'Chức năng tra cứu bảo hành sẽ được cập nhật trong thời gian tới.',
          style: TextStyle(color: colors.itemColor),
        ),
      ),
    );
  }
}
