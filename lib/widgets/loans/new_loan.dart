import 'package:equipment_loan_v1_starter_app/model/user.dart';
import 'package:material_ui/material_ui.dart';
import 'dart:io';
import 'package:image_picker/image_picker.dart';
import 'package:battery_plus/battery_plus.dart';

class NewLoan extends StatefulWidget {
  final List<User> users;
  final String itemName;
  final void Function(String userId, File? photo) onBorrow;

  const NewLoan({
    super.key,
    required this.users,
    required this.itemName,
    required this.onBorrow,
  });

  @override
  State<NewLoan> createState() {
    return _NewLoanState();
  }
}

class _NewLoanState extends State<NewLoan> {
  String? _selectedUserId;

  final _picker = ImagePicker();
  final _battery = Battery();

  File? _selectedPhoto;
  bool _takingPhoto = false;

  Future<void> _takePhoto() async {
    if (_takingPhoto) return;

    setState(() {
      _takingPhoto = true;
    });

    try {
      final batteryLevel = await _battery.batteryLevel; //retrieves current battery percentage

      if (!mounted) return;

      if (batteryLevel < 15) { //restrict camera access if % < 15
        showDialog(
          context: context,
          builder: (ctx) => AlertDialog(
            title: const Text('Low Battery'),
            content: Text(
              'Your battery level is $batteryLevel%. '
              'A minimum of 15% is required to use the camera.',
            ),
            actions: [
              TextButton(
                onPressed: () {
                  Navigator.pop(ctx);
                },
                child: const Text('OK'),
              ),
            ],
          ),
        );
        return;
      }

      final photo = await _picker.pickImage(
        source: ImageSource.camera, //opens camera
        imageQuality: 80, 
        requestFullMetadata: false,
      );

      if (!mounted || photo == null) return; //checks if admin closed the camera

      setState(() {
        _selectedPhoto = File(photo.path);
      });
    } catch (e) {
      if (!mounted) return;

      showDialog(
        context: context,
        builder: (ctx) => AlertDialog(
          title: const Text('Camera Unavailable'),
          content: const Text(
            'Could not access the camera or battery information. '
            'You can continue without a photograph.',
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(ctx);
              },
              child: const Text('OK'),
            ),
          ],
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          _takingPhoto = false;
        });
      }
    }
  }

  void _submitLoan() {
    if (_selectedUserId == null) {
      showDialog(
        context: context,
        builder: (ctx) => AlertDialog(
          title: const Text('Invalid Input'),
          content: const Text('Please select a user.'),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(ctx);
              },
              child: const Text('OK'),
            ),
          ],
        ),
      );
      return;
    }

    widget.onBorrow(_selectedUserId!, _selectedPhoto); //calling the callback

    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: Padding(
        padding: const EdgeInsets.all(16),

        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,

          children: [
            Text(
              'Borrow ${widget.itemName}',
              style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 16),

            DropdownButton<String>(
              value: _selectedUserId,
              hint: const Text('Select User'),
              isExpanded: true,

              items: widget.users.map((user) {
                return DropdownMenuItem(
                  value: user.userId,
                  child: Text('${user.fullName} · ${user.email}'),
                );
              }).toList(),

              onChanged: (value) {
                setState(() {
                  _selectedUserId = value;
                });
              },
            ),

            const SizedBox(height: 16),

            const Text(
              'Condition Photo (Optional)',
              style: TextStyle(
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 10),

            if (_selectedPhoto != null)
              Center(
                child: Image.file(
                  _selectedPhoto!,
                  height: 180,
                  width: double.infinity,
                  fit: BoxFit.contain,
                ),
              ),

            const SizedBox(height: 10),

            Wrap(
              spacing: 10,
              children: [
                OutlinedButton.icon(
                  onPressed: _takingPhoto ? null : _takePhoto,
                  icon: const Icon(Icons.camera_alt_outlined),
                  label: Text(
                    _selectedPhoto == null
                        ? 'Take Photo'
                        : 'Retake Photo',
                  ),
                ),

                if (_selectedPhoto != null)
                  TextButton(
                    onPressed: _takingPhoto
                        ? null
                        : () {
                            setState(() {
                              _selectedPhoto = null;
                            });
                          },
                    child: const Text('Remove Photo'),
                  ),
              ],
            ),
            
            const SizedBox(height: 16),

            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                ElevatedButton(
                  onPressed: _takingPhoto ? null : _submitLoan,
                  child: const Text('Borrow'),
                ),

                TextButton(
                  onPressed: () {
                    Navigator.pop(context);
                  },
                  child: const Text('Cancel'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}