import 'package:flutter/material.dart';
import 'package:memoria/core/theme/app_spacing.dart';

/// The one search-field style used both as Home's tap-to-navigate teaser and
/// as the live, editable field on the results screen.
class AppSearchField extends StatelessWidget {
  const AppSearchField({
    super.key,
    this.controller,
    this.readOnly = false,
    this.autofocus = false,
    this.hintText = 'Search your documents…',
    this.onTap,
    this.onSubmitted,
    this.onChanged,
    this.trailing,
  });

  final TextEditingController? controller;
  final bool readOnly;
  final bool autofocus;
  final String hintText;
  final VoidCallback? onTap;
  final ValueChanged<String>? onSubmitted;
  final ValueChanged<String>? onChanged;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      readOnly: readOnly,
      autofocus: autofocus,
      onTap: onTap,
      onSubmitted: onSubmitted,
      onChanged: onChanged,
      textInputAction: TextInputAction.search,
      style: Theme.of(context).textTheme.bodyLarge,
      decoration: InputDecoration(
        hintText: hintText,
        prefixIcon: const Padding(
          padding: EdgeInsets.only(left: AppSpacing.sm),
          child: Icon(Icons.search_rounded),
        ),
        prefixIconConstraints: const BoxConstraints(minWidth: 48),
        suffixIcon: trailing,
      ),
    );
  }
}
