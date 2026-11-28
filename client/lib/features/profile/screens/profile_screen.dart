import 'dart:typed_data';

import 'package:material_ui/material_ui.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:client/app/theme/app_text_styles.dart';
import 'package:client/core/constants/app_constants.dart';
import 'package:client/core/errors/app_exception.dart';
import 'package:client/core/utils/date_utils.dart';
import 'package:client/core/widgets/app_card.dart';
import 'package:client/features/auth/providers/auth_provider.dart';
import 'package:client/features/profile/providers/profile_provider.dart';
import 'package:provider/provider.dart';

/// Profile screen showing account information and logout.
class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  bool _isSigningOut = false;
  bool _isUploadingAvatar = false;
  Uint8List? _avatarBytes;

  Future<void> _pickAvatar() async {
    if (_isUploadingAvatar) return;
    try {
      final image = await ImagePicker().pickImage(
        source: ImageSource.gallery,
        imageQuality: 85,
        maxWidth: 1200,
      );
      if (image == null) return;
      final bytes = await image.readAsBytes();
      if (!mounted) return;
      setState(() {
        _avatarBytes = bytes;
        _isUploadingAvatar = true;
      });
      await context.read<AuthProvider>().uploadProfileImage(
        bytes: bytes,
        fileName: image.name,
      );
      if (!mounted) return;
      setState(() => _avatarBytes = null);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Profile photo updated.')),
      );
    } on AppException catch (error) {
      if (!mounted) return;
      setState(() => _avatarBytes = null);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(error.message)),
      );
    } catch (_) {
      if (!mounted) return;
      setState(() => _avatarBytes = null);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Could not upload your profile photo.')),
      );
    } finally {
      if (mounted) setState(() => _isUploadingAvatar = false);
    }
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) context.read<ProfileProvider>().loadProfile();
    });
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final user = auth.user;
    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(title: const Text('Profile')),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              AppCard(
                padding: const EdgeInsets.fromLTRB(20, 24, 20, 20),
                color: colorScheme.surfaceContainerLow,
                borderRadius: BorderRadius.circular(24),
                child: Column(
                  children: [
                    SizedBox(
                      width: 104,
                      height: 104,
                      child: Stack(
                        alignment: Alignment.center,
                        children: [
                          CircleAvatar(
                            radius: 48,
                            backgroundColor: colorScheme.primaryContainer,
                            child: ClipOval(
                              child: SizedBox.expand(
                                child: _avatarBytes != null
                                    ? Image.memory(
                                        _avatarBytes!,
                                        fit: BoxFit.cover,
                                      )
                                    : (user?.avatarUrl?.isNotEmpty ?? false)
                                    ? Image.network(
                                        user!.avatarUrl!,
                                        fit: BoxFit.cover,
                                        errorBuilder: (_, _, _) => FaIcon(
                                          FontAwesomeIcons.user,
                                          size: 38,
                                          color: colorScheme.onPrimaryContainer,
                                        ),
                                      )
                                    : FaIcon(
                                        FontAwesomeIcons.user,
                                        size: 38,
                                        color: colorScheme.onPrimaryContainer,
                                      ),
                              ),
                            ),
                          ),
                          Positioned(
                            right: 0,
                            bottom: 0,
                            child: Semantics(
                              button: true,
                              label: 'Add profile photo',
                              child: Material(
                                color: colorScheme.primary,
                                elevation: 2,
                                shape: const CircleBorder(),
                                child: InkWell(
                                  customBorder: const CircleBorder(),
                                  onTap: _isUploadingAvatar ? null : _pickAvatar,
                                  child: SizedBox(
                                    width: 34,
                                    height: 34,
                                    child: Center(
                                      child: _isUploadingAvatar
                                          ? SizedBox.square(
                                              dimension: 16,
                                              child: CircularProgressIndicator(
                                                strokeWidth: 2,
                                                color: colorScheme.onPrimary,
                                              ),
                                            )
                                          : FaIcon(
                                              FontAwesomeIcons.plus,
                                              size: 13,
                                              color: colorScheme.onPrimary,
                                            ),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      user?.fullName ?? 'Unknown user',
                      style: AppTextStyles.headlineSmall(context)
                          .copyWith(fontWeight: FontWeight.w700),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 5),
                    Text(
                      user?.email ?? 'No email available',
                      style: AppTextStyles.bodyMedium(context)
                          .copyWith(color: colorScheme.onSurfaceVariant),
                      textAlign: TextAlign.center,
                    ),
                    if (user?.createdAt != null) ...[
                      const SizedBox(height: 16),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 8,
                        ),
                        decoration: BoxDecoration(
                          color: colorScheme.surfaceContainerHighest,
                          borderRadius: BorderRadius.circular(24),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            FaIcon(
                              FontAwesomeIcons.calendarCheck,
                              size: 13,
                              color: colorScheme.primary,
                            ),
                            const SizedBox(width: 8),
                            Text(
                              'Member since ${AppDateUtils.formatDate(user!.createdAt!)}',
                              style: AppTextStyles.labelSmall(
                                context,
                              ).copyWith(color: colorScheme.onSurfaceVariant),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: 28),
              Text(
                'Account',
                style: AppTextStyles.headlineSmall(context)
                    .copyWith(fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 4),
              Text(
                'Manage your personal details and security.',
                style: AppTextStyles.bodySmall(context)
                    .copyWith(color: colorScheme.onSurfaceVariant),
              ),
              const SizedBox(height: 16),
              AppCard(
                padding: const EdgeInsets.symmetric(vertical: 4),
                borderRadius: BorderRadius.circular(20),
                child: Column(
                  children: [
                    _ProfileListTile(
                      icon: FontAwesomeIcons.userPen,
                      title: 'Edit profile',
                      subtitle: 'Update your name and email',
                      onTap: () => context.push('/profile/edit'),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              OutlinedButton.icon(
                onPressed: _isSigningOut ? null : () => _confirmLogout(context),
                icon: _isSigningOut
                    ? SizedBox.square(
                        dimension: 18,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: colorScheme.error,
                        ),
                      )
                    : FaIcon(FontAwesomeIcons.arrowRightFromBracket, size: 16),
                label: Text(_isSigningOut ? 'Signing out…' : 'Sign out'),
                style: OutlinedButton.styleFrom(
                  foregroundColor: colorScheme.error,
                  side: BorderSide(
                    color: colorScheme.error.withValues(alpha: 0.45),
                  ),
                  backgroundColor: colorScheme.error.withValues(alpha: 0.06),
                  minimumSize: const Size.fromHeight(52),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                  textStyle: AppTextStyles.buttonMedium(context),
                ),
              ),
              const SizedBox(height: 20),
              Text(
                'v${AppConstants.version}',
                style: AppTextStyles.labelSmall(context)
                    .copyWith(color: colorScheme.onSurfaceVariant),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _confirmLogout(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Logout'),
        content: const Text('Are you sure you want to sign out?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            style: TextButton.styleFrom(
              foregroundColor: Theme.of(context).colorScheme.error,
            ),
            child: const Text('Logout'),
          ),
        ],
      ),
    );
    if (confirmed == true && context.mounted) {
      setState(() => _isSigningOut = true);
      await context.read<AuthProvider>().logout();
      if (context.mounted) {
        context.go('/login');
      }
    }
  }
}

/// Profile list tile row.
class _ProfileListTile extends StatelessWidget {
  const _ProfileListTile({
    required this.icon,
    required this.title,
    this.subtitle,
    required this.onTap,
  });

  final FaIconData icon;
  final String title;
  final String? subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      minLeadingWidth: 40,
      leading: Container(
        width: 40,
        height: 40,
        decoration: BoxDecoration(
          color: colorScheme.primaryContainer,
          borderRadius: BorderRadius.circular(13),
        ),
        alignment: Alignment.center,
        child: FaIcon(icon, size: 17, color: colorScheme.onPrimaryContainer),
      ),
      title: Text(
        title,
        style: AppTextStyles.bodyLarge(context)
            .copyWith(fontWeight: FontWeight.w600),
      ),
      subtitle: subtitle != null
          ? Text(
              subtitle!,
              style: AppTextStyles.bodySmall(
                context,
              ).copyWith(color: Theme.of(context).colorScheme.onSurfaceVariant),
            )
          : null,
      trailing: FaIcon(
        FontAwesomeIcons.chevronRight,
        size: 14,
        color: colorScheme.onSurfaceVariant,
      ),
      onTap: onTap,
    );
  }
}
