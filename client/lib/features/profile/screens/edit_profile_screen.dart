import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';
import 'package:client/core/errors/app_exception.dart';
import 'package:client/core/utils/validators.dart';
import 'package:client/core/widgets/app_button.dart';
import 'package:client/core/widgets/app_text_field.dart';
import 'package:client/core/widgets/app_snackbar.dart';
import 'package:client/features/auth/providers/auth_provider.dart';
import 'package:provider/provider.dart';

/// Edit profile screen.
///
class EditProfileScreen extends StatefulWidget {
  const EditProfileScreen({super.key});

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    final user = context.read<AuthProvider>().user;
    _nameController = TextEditingController(text: user?.fullName ?? '');
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isSaving = true);
    try {
      await context.read<AuthProvider>().updateProfile(
        fullName: _nameController.text.trim(),
      );
      if (!mounted) return;
      AppSnackBar.show(context, message: 'Profile updated.');
      context.pop();
    } on AppException catch (error) {
      if (mounted) {
        AppSnackBar.show(context, message: error.message, isError: true);
      }
    } catch (_) {
      if (mounted) {
        AppSnackBar.show(
          context,
          message: 'Failed to update profile.',
          isError: true,
        );
      }
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Edit Profile')),
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: ListView(
            padding: const EdgeInsets.all(20),
            children: [
              AppTextField(
                controller: _nameController,
                label: 'Full name',
                hint: 'John Doe',
                textInputAction: TextInputAction.next,
                validator: Validators.fullName,
              ),
              const SizedBox(height: 16),
              const SizedBox(height: 32),
              AppButton(
                text: 'Save changes',
                onPressed: _isSaving ? null : _save,
                isLoading: _isSaving,
                fullWidth: true,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
