import 'package:equipment_loan_v1_starter_app/widgets/catalogue/catalogue_item.dart';
import 'package:material_ui/material_ui.dart';
import 'dart:developer';

class CatalogueList extends StatelessWidget {
  final Map<String, String> equipment;
  final bool Function(String) isOnLoan;
  final bool saving;
  final bool storageReady;
  final void Function(String) onBorrow;

  const CatalogueList({
    super.key,
    required this.equipment,
    required this.isOnLoan,
    required this.saving,
    required this.storageReady,
    required this.onBorrow,
  });

  @override
  Widget build(BuildContext context) {
    final entries = Timeline.timeSync(
      'Convert equipment to list',
      () {
        return equipment.entries.toList();
      },
    );

    return ListView.builder(
      padding: const EdgeInsets.all(12),
      itemCount: entries.length,
      itemBuilder: (context, index) {
        final item = entries[index];
        final onLoan = isOnLoan(item.key);

        return CatalogueItem(
          itemId: item.key,
          itemName: item.value,
          onLoan: onLoan,
          canBorrow: !saving && storageReady && !onLoan,
          onBorrow: onBorrow,
        );
      },
    );
  }
}