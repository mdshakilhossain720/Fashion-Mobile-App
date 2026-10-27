import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../app/theme/app_spacing.dart';
import '../../../core/utils/context_ext.dart';
import '../../../core/utils/feedback.dart';
import '../../../core/utils/validators.dart';
import '../../../core/widgets/buttons.dart';
import '../../../core/widgets/selectors.dart';
import '../../../data/models/address.dart';
import '../../auth/auth_provider.dart';
import '../address_provider.dart';

/// Opens the add/edit address form. Pass [existing] to edit.
/// Completes with the saved address, or `null` when dismissed.
Future<SavedAddress?> showAddressForm(
  BuildContext context, {
  SavedAddress? existing,
}) {
  return showModalBottomSheet<SavedAddress>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    useRootNavigator: true,
    showDragHandle: true,
    builder: (_) => AddressFormSheet(existing: existing),
  );
}

class AddressFormSheet extends ConsumerStatefulWidget {
  const AddressFormSheet({super.key, this.existing});

  final SavedAddress? existing;

  @override
  ConsumerState<AddressFormSheet> createState() => _AddressFormSheetState();
}

class _AddressFormSheetState extends ConsumerState<AddressFormSheet> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _name;
  late final TextEditingController _phone;
  late final TextEditingController _address;
  late final TextEditingController _area;
  late final TextEditingController _city;
  late final TextEditingController _postal;
  late AddressLabel _label;
  late bool _isDefault;
  bool _saving = false;

  bool get _editing => widget.existing != null;

  @override
  void initState() {
    super.initState();
    final a = widget.existing;
    final user = ref.read(authProvider);
    _name = TextEditingController(text: a?.fullName ?? user?.name ?? '');
    _phone = TextEditingController(text: a?.phone ?? user?.phone ?? '');
    _address = TextEditingController(text: a?.address ?? '');
    _area = TextEditingController(text: a?.area ?? '');
    _city = TextEditingController(text: a?.city ?? 'Dhaka');
    _postal = TextEditingController(text: a?.postalCode ?? '');
    _label = a?.label ?? AddressLabel.home;
    _isDefault = a?.isDefault ?? ref.read(addressesProvider).isEmpty;
  }

  @override
  void dispose() {
    for (final c in [_name, _phone, _address, _area, _city, _postal]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _saving = true);
    final notifier = ref.read(addressesProvider.notifier);
    final address = SavedAddress(
      id: widget.existing?.id ?? notifier.newId(),
      label: _label,
      fullName: _name.text.trim(),
      phone: _phone.text.trim(),
      address: _address.text.trim(),
      area: _area.text.trim(),
      city: _city.text.trim(),
      postalCode: _postal.text.trim(),
      isDefault: _isDefault,
    );
    await notifier.save(address);
    if (!mounted) return;
    Navigator.of(context).pop(address);
    showAppSnack(
      context,
      _editing ? 'Address updated' : 'Address saved',
      icon: LucideIcons.circleCheck,
    );
  }

  static String? _postalCode(String? v) {
    if (v == null || v.trim().isEmpty) return null;
    return RegExp(r'^\d{4}$').hasMatch(v.trim())
        ? null
        : 'Postal codes are 4 digits, e.g. 1213';
  }

  @override
  Widget build(BuildContext context) {
    final alreadyDefault = widget.existing?.isDefault ?? false;

    return Padding(
      padding: EdgeInsets.only(bottom: context.bottomInset),
      child: Form(
        key: _formKey,
        child: ListView(
          shrinkWrap: true,
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.page,
            0,
            AppSpacing.page,
            AppSpacing.xl,
          ),
          children: [
            Text(
              _editing ? 'Edit Address' : 'Add New Address',
              style: context.text.headlineSmall,
            ),
            const SizedBox(height: AppSpacing.lg),
            Wrap(
              spacing: AppSpacing.sm,
              children: [
                for (final l in AddressLabel.values)
                  SelectChip(
                    label: l.title,
                    selected: _label == l,
                    onTap: () => setState(() => _label = l),
                  ),
              ],
            ),
            const SizedBox(height: AppSpacing.lg),
            TextFormField(
              controller: _name,
              decoration: const InputDecoration(labelText: 'Full name'),
              textCapitalization: TextCapitalization.words,
              textInputAction: TextInputAction.next,
              autofillHints: const [AutofillHints.name],
              validator: Validators.name,
            ),
            const SizedBox(height: AppSpacing.md),
            TextFormField(
              controller: _phone,
              decoration: const InputDecoration(labelText: 'Phone number'),
              keyboardType: TextInputType.phone,
              textInputAction: TextInputAction.next,
              autofillHints: const [AutofillHints.telephoneNumber],
              validator: Validators.phone,
            ),
            const SizedBox(height: AppSpacing.md),
            TextFormField(
              controller: _address,
              decoration: const InputDecoration(
                labelText: 'Street address',
                hintText: 'House, road, block',
              ),
              textInputAction: TextInputAction.next,
              autofillHints: const [AutofillHints.streetAddressLine1],
              validator: (v) => Validators.minLength(v, 5, 'Address'),
            ),
            const SizedBox(height: AppSpacing.md),
            TextFormField(
              controller: _area,
              decoration: const InputDecoration(labelText: 'Area / Thana'),
              textCapitalization: TextCapitalization.words,
              textInputAction: TextInputAction.next,
              validator: (v) => Validators.required(v, 'Area'),
            ),
            const SizedBox(height: AppSpacing.md),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  flex: 3,
                  child: TextFormField(
                    controller: _city,
                    decoration: const InputDecoration(
                      labelText: 'City / District',
                    ),
                    textCapitalization: TextCapitalization.words,
                    textInputAction: TextInputAction.next,
                    autofillHints: const [AutofillHints.addressCity],
                    validator: (v) => Validators.required(v, 'City'),
                  ),
                ),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  flex: 2,
                  child: TextFormField(
                    controller: _postal,
                    decoration: const InputDecoration(
                      labelText: 'Postal code',
                      hintText: 'Optional',
                    ),
                    keyboardType: TextInputType.number,
                    inputFormatters: [
                      FilteringTextInputFormatter.digitsOnly,
                      LengthLimitingTextInputFormatter(4),
                    ],
                    autofillHints: const [AutofillHints.postalCode],
                    onFieldSubmitted: (_) => _submit(),
                    validator: _postalCode,
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.sm),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              value: _isDefault,
              // The only/default address can't be unset; pick another instead.
              onChanged: alreadyDefault
                  ? null
                  : (v) => setState(() => _isDefault = v),
              title: const Text('Set as default shipping address'),
              subtitle: alreadyDefault
                  ? const Text('Choose another address to change the default')
                  : null,
            ),
            const SizedBox(height: AppSpacing.lg),
            CustomPrimaryButton(
              label: _editing ? 'Save Changes' : 'Save Address',
              loading: _saving,
              onPressed: _submit,
            ),
          ],
        ),
      ),
    );
  }
}
