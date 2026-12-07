import 'package:flutter/material.dart';
import '../../models/customer_model.dart';
import 'new_order_screen.dart';

/// Convenience wrapper forwarding directly into [NewOrderScreen] pre-selected
/// with the provided customer.
class TakeOrderScreen extends StatelessWidget {
  const TakeOrderScreen({
    super.key,
    required this.customer,
  });

  final CustomerModel customer;

  @override
  Widget build(BuildContext context) {
    return NewOrderScreen(initialCustomer: customer);
  }
}
