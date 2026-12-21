import 'package:material_ui/material_ui.dart';

class NavMenu extends StatelessWidget {
  final int screen;
  final void Function(int) changeScreen;
  final ThemeMode themeMode;
  final void Function(ThemeMode) changeTheme;

  const NavMenu({
    super.key,
    required this.screen,
    required this.changeScreen,
    required this.themeMode,
    required this.changeTheme,
  });

  @override
  Widget build(BuildContext context) {
    return Drawer(
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            children: [
              ListTile(
                title: const Text(
                  'Menu',
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                trailing: IconButton(
                  icon: const Icon(Icons.close),
                  onPressed: () {
                    Navigator.pop(context);
                  },
                ),
              ),

              const SizedBox(height: 12),

              ListTile(
                leading: const Icon(Icons.inventory_2_outlined),
                title: const Text('Catalogue'),
                selected: screen == 0,
                selectedTileColor:
                    Theme.of(context).colorScheme.secondaryContainer,
                shape: const StadiumBorder(),
                onTap: () {
                  changeScreen(0);
                  Navigator.pop(context);
                },
              ),

              ListTile(
                leading: const Icon(Icons.swap_horiz),
                title: const Text('Loans'),
                selected: screen == 1,
                selectedTileColor:
                    Theme.of(context).colorScheme.secondaryContainer,
                shape: const StadiumBorder(),
                onTap: () {
                  changeScreen(1);
                  Navigator.pop(context);
                },
              ),

              ListTile(
                leading: const Icon(Icons.people_outline),
                title: const Text('Users'),
                selected: screen == 2,
                selectedTileColor:
                    Theme.of(context).colorScheme.secondaryContainer,
                shape: const StadiumBorder(),
                onTap: () {
                  changeScreen(2);
                  Navigator.pop(context);
                },
              ),

              const Spacer(),

              const Divider(),

              const SizedBox(height: 12),

              const Align(
                alignment: Alignment.centerLeft,
                child: Text('Theme'),
              ),

              const SizedBox(height: 10),

              DropdownButtonFormField<ThemeMode>(
                initialValue: themeMode,
                decoration: const InputDecoration(
                  border: OutlineInputBorder(),
                ),

                items: const [
                  DropdownMenuItem(
                    value: ThemeMode.light,
                    child: Row(
                      children: [
                        Icon(Icons.light_mode_outlined),
                        SizedBox(width: 10),
                        Text('Light'),
                      ],
                    ),
                  ),

                  DropdownMenuItem(
                    value: ThemeMode.dark,
                    child: Row(
                      children: [
                        Icon(Icons.dark_mode_outlined),
                        SizedBox(width: 10),
                        Text('Dark'),
                      ],
                    ),
                  ),
                ],

                onChanged: (value) {
                  if (value != null) {
                    changeTheme(value);
                  }
                },
              ),

              const SizedBox(height: 12),
            ],
          ),
        ),
      ),
    );
  }
}