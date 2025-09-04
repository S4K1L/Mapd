import 'package:flutter/material.dart';

class ProfileForm extends StatefulWidget {
  final String? email;
  final String? initialName;
  final String? initialPhone;
  final bool isEdit;
  final VoidCallback onSave;

  const ProfileForm({
    super.key,
    this.email,
    this.initialName,
    this.initialPhone,
    this.isEdit = false,
    required this.onSave,
  });

  @override
  State<ProfileForm> createState() => _ProfileFormState();
}

class _ProfileFormState extends State<ProfileForm> {
  late TextEditingController nameController;
  late TextEditingController phoneController;

  @override
  void initState() {
    super.initState();
    nameController = TextEditingController(text: widget.initialName ?? "");
    phoneController = TextEditingController(text: widget.initialPhone ?? "");
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        // ✅ Name
        TextField(
          controller: nameController,
          decoration: InputDecoration(labelText: "Name"),
        ),
        const SizedBox(height: 12),

        // ✅ Email (non-editable for edit mode)
        Row(
          children: [
            const Text("Email: "),
            Text(widget.email ?? "Not set"),
          ],
        ),
        const SizedBox(height: 12),

        // ✅ Phone
        TextField(
          controller: phoneController,
          decoration: InputDecoration(labelText: "Phone"),
        ),
        const SizedBox(height: 20),

        // ✅ Save Button
        ElevatedButton(
          onPressed: widget.onSave,
          child: Text(widget.isEdit ? "Update Profile" : "Create Profile"),
        ),
      ],
    );
  }
}
