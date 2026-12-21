import 'package:material_ui/material_ui.dart';

class CatalogueItem extends StatelessWidget {
  final String itemId;
  final String itemName;
  final bool onLoan;
  final bool canBorrow;
  final void Function(String) onBorrow;

  const CatalogueItem({
    super.key,
    required this.itemId,
    required this.itemName,
    required this.onLoan,
    required this.canBorrow,
    required this.onBorrow,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: ListTile(
        title: Text(itemName),

        subtitle: Text(
          '$itemId · ${onLoan ? 'On loan' : 'Available'}',
        ),

        trailing: TextButton(
          onPressed: canBorrow ? () => onBorrow(itemId) : null,
          child: const Text('Borrow'),
        ),
      ),
    );
  }
}