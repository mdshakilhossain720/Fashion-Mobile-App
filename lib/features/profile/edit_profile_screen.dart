import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../app/theme/app_spacing.dart';
import '../../core/utils/context_ext.dart';
import '../../core/utils/feedback.dart';
import '../../core/utils/formatters.dart';
import '../../core/utils/validators.dart';
import '../../core/widgets/app_network_image.dart';
import '../../core/widgets/buttons.dart';
import '../../core/widgets/selectors.dart';
import '../../data/mock/mock_images.dart';
import '../../data/models/content.dart';
import '../auth/auth_provider.dart';
import 'widgets/profile_widgets.dart';

class EditProfileScreen extends ConsumerStatefulWidget {
  const EditProfileScreen({super.key});

  @override
  ConsumerState<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends ConsumerState<EditProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  late final DemoUser _original;
  late final TextEditingController _name;
  late final TextEditingController _email;
  late final TextEditingController _phone;
  String? _avatarUrl;
  Gender? _gender;
  DateTime? _dob;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    // The route is only reachable while signed in.
    _original = ref.read(authProvider)!;
    _name = TextEditingController(text: _original.name);
    _email = TextEditingController(text: _original.email);
    _phone = TextEditingController(text: _original.phone);
    _avatarUrl = _original.avatarUrl;
    _gender = _original.gender;
    _dob = _original.dateOfBirth;
    for (final c in [_name, _email, _phone]) {
      c.addListener(_onChanged);
    }
  }

  @override
  void dispose() {
    for (final c in [_name, _email, _phone]) {
      c.dispose();
    }
    super.dispose();
  }

  void _onChanged() => setState(() {});

  bool get _dirty =>
      _name.text.trim() != _original.name ||
      _email.text.trim() != _original.email ||
      _phone.text.trim() != _original.phone ||
      _avatarUrl != _original.avatarUrl ||
      _gender != _original.gender ||
      _dob != _original.dateOfBirth;

  DemoUser get _draft => _original.copyWith(
        name: _name.text.trim(),
        email: _email.text.trim(),
        phone: _phone.text.trim(),
        avatarUrl: _avatarUrl,
        clearAvatar: _avatarUrl == null,
        gender: _gender,
        clearGender: _gender == null,
        dateOfBirth: _dob,
        clearDateOfBirth: _dob == null,
      );

  String get _initials => DemoUser(
        name: _name.text.trim().isEmpty ? _original.name : _name.text,
        email: '',
      ).initials;

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    if (!_dirty) {
      context.pop();
      return;
    }
    setState(() => _saving = true);
    await ref.read(authProvider.notifier).updateProfile(_draft);
    if (!mounted) return;
    showAppSnack(context, 'Profile updated', icon: LucideIcons.circleCheck);
    // Navigator.pop bypasses PopScope, which would otherwise see edits.
    Navigator.of(context).pop();
  }

  Future<void> _pickDob() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _dob ?? DateTime(now.year - 25, now.month, now.day),
      firstDate: DateTime(now.year - 100),
      lastDate: DateTime(now.year - 13, now.month, now.day),
      helpText: 'Date of birth',
    );
    if (picked != null) setState(() => _dob = picked);
  }

  Future<void> _pickAvatar() async {
    final avatars = [
      MockAvatars.a1,
      MockAvatars.a2,
      MockAvatars.a3,
      MockAvatars.a4,
      MockAvatars.a5,
      MockAvatars.a6,
    ];
    await showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (sheet) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.page,
            0,
            AppSpacing.page,
            AppSpacing.xl,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Profile photo', style: sheet.text.titleLarge),
              const SizedBox(height: AppSpacing.lg),
              Wrap(
                spacing: AppSpacing.md,
                runSpacing: AppSpacing.md,
                children: [
                  for (final url in avatars)
                    Semantics(
                      button: true,
                      selected: url == _avatarUrl,
                      label: 'Avatar ${avatars.indexOf(url) + 1}',
                      child: InkWell(
                        customBorder: const CircleBorder(),
                        onTap: () {
                          setState(() => _avatarUrl = url);
                          Navigator.of(sheet).pop();
                        },
                        child: Container(
                          width: 64,
                          height: 64,
                          padding: const EdgeInsets.all(3),
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: url == _avatarUrl
                                  ? sheet.colors.accent
                                  : Colors.transparent,
                              width: 2,
                            ),
                          ),
                          child: ClipOval(
                            child: AppNetworkImage(url, compactFallback: true),
                          ),
                        ),
                      ),
                    ),
                ],
              ),
              if (_avatarUrl != null) ...[
                const SizedBox(height: AppSpacing.lg),
                ProfileTile(
                  icon: LucideIcons.trash2,
                  title: 'Remove photo',
                  destructive: true,
                  onTap: () {
                    setState(() => _avatarUrl = null);
                    Navigator.of(sheet).pop();
                  },
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _maybeDiscard() async {
    final discard = await confirmAction(
      context,
      title: 'Discard changes?',
      message: 'Your edits to your profile will not be saved.',
      confirmLabel: 'Discard',
      destructive: true,
    );
    if (discard && mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;

    return PopScope(
      canPop: !_dirty || _saving,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _maybeDiscard();
      },
      child: Scaffold(
        appBar: AppBar(title: const Text('Edit Profile')),
        body: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 560),
            child: Form(
              key: _formKey,
              child: ListView(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.page,
                  AppSpacing.lg,
                  AppSpacing.page,
                  AppSpacing.xxl,
                ),
                children: [
                  Center(
                    child: Stack(
                      children: [
                        ProfileAvatar(
                          initials: _initials,
                          url: _avatarUrl,
                          size: 104,
                        ),
                        Positioned(
                          right: 0,
                          bottom: 0,
                          child: CircleIconButton(
                            icon: LucideIcons.camera,
                            tooltip: 'Change photo',
                            size: 36,
                            iconSize: 17,
                            background: c.inverse,
                            foreground: c.onInverse,
                            onPressed: _saving ? null : _pickAvatar,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xl),
                  TextFormField(
                    controller: _name,
                    enabled: !_saving,
                    decoration: const InputDecoration(
                      labelText: 'Full name',
                      prefixIcon: Icon(LucideIcons.user, size: 18),
                    ),
                    textCapitalization: TextCapitalization.words,
                    textInputAction: TextInputAction.next,
                    autofillHints: const [AutofillHints.name],
                    validator: Validators.name,
                  ),
                  const SizedBox(height: AppSpacing.md),
                  TextFormField(
                    controller: _email,
                    enabled: !_saving,
                    decoration: const InputDecoration(
                      labelText: 'Email address',
                      prefixIcon: Icon(LucideIcons.mail, size: 18),
                    ),
                    keyboardType: TextInputType.emailAddress,
                    textInputAction: TextInputAction.next,
                    autofillHints: const [AutofillHints.email],
                    validator: Validators.email,
                  ),
                  const SizedBox(height: AppSpacing.md),
                  TextFormField(
                    controller: _phone,
                    enabled: !_saving,
                    decoration: const InputDecoration(
                      labelText: 'Phone number',
                      prefixIcon: Icon(LucideIcons.phone, size: 18),
                    ),
                    keyboardType: TextInputType.phone,
                    autofillHints: const [AutofillHints.telephoneNumber],
                    validator: Validators.phone,
                  ),
                  const SizedBox(height: AppSpacing.md),
                  // Read-only field that opens the date picker.
                  TextFormField(
                    key: ValueKey(_dob),
                    initialValue: _dob == null ? '' : formatDate(_dob!),
                    readOnly: true,
                    enabled: !_saving,
                    onTap: _pickDob,
                    decoration: InputDecoration(
                      labelText: 'Date of birth',
                      hintText: 'Optional',
                      prefixIcon: const Icon(LucideIcons.calendar, size: 18),
                      suffixIcon: _dob == null
                          ? null
                          : IconButton(
                              tooltip: 'Clear date of birth',
                              icon: const Icon(LucideIcons.x, size: 18),
                              onPressed: () => setState(() => _dob = null),
                            ),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  Text('Gender', style: context.text.titleSmall),
                  const SizedBox(height: AppSpacing.sm),
                  Wrap(
                    spacing: AppSpacing.sm,
                    runSpacing: AppSpacing.sm,
                    children: [
                      for (final g in Gender.values)
                        SelectChip(
                          label: g.label,
                          selected: _gender == g,
                          onTap: () => setState(
                            () => _gender = _gender == g ? null : g,
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.xxl),
                  CustomPrimaryButton(
                    label: 'Save Changes',
                    loading: _saving,
                    onPressed: _dirty ? _save : null,
                  ),
                  const SizedBox(height: AppSpacing.md),
                  CustomPrimaryButton(
                    label: 'Cancel',
                    variant: ButtonVariant.outlined,
                    onPressed: _saving
                        ? null
                        : () => _dirty ? _maybeDiscard() : context.pop(),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
