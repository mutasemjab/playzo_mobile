import 'package:flutter/services.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../data/countries.dart';
import '../../domain/dial_country.dart';
import '../../ui/kit.dart';

DialCountry countryFor(String? iso) => countries.firstWhere(
  (item) => item.iso == iso,
  orElse: () => countries.firstWhere((item) => item.iso == 'JO'),
);

Future<DialCountry?> selectCountry(BuildContext context, DialCountry current) =>
    showModalBottomSheet<DialCountry>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      showDragHandle: true,
      backgroundColor: context.colors.surface,
      builder: (_) => _Countries(current),
    );

class _Countries extends StatefulWidget {
  const _Countries(this.current);
  final DialCountry current;
  @override
  State<_Countries> createState() => _CountriesState();
}

class _CountriesState extends State<_Countries> {
  String query = '';
  @override
  Widget build(BuildContext context) {
    final l = context.l;
    final matches = countries.where((item) => item.matches(query)).toList()
      ..sort((a, b) => a.name(context.ar).compareTo(b.name(context.ar)));
    if (matches.remove(widget.current)) matches.insert(0, widget.current);
    return AnimatedPadding(
      duration: const Duration(milliseconds: 160),
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: SafeArea(
        top: false,
        child: SizedBox(
          height: MediaQuery.sizeOf(context).height * .77,
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 12),
                child: Column(
                  children: [
                    Text(l.choosePrefix, style: context.heading(21)),
                    const SizedBox(height: 14),
                    TextField(
                      autocorrect: false,
                      decoration: InputDecoration(
                        hintText: l.searchPrefix,
                        prefixIcon: const Icon(I.magnifyingGlass),
                      ),
                      onChanged: (text) => setState(() => query = text.trim()),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: matches.isEmpty
                    ? Center(child: Text(l.emptySearch))
                    : ListView.builder(
                        key: ValueKey(query),
                        keyboardDismissBehavior:
                            ScrollViewKeyboardDismissBehavior.onDrag,
                        itemCount: matches.length,
                        itemBuilder: (context, index) {
                          final item = matches[index];
                          final checked = item.iso == widget.current.iso;
                          return ListTile(
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: 22,
                              vertical: 3,
                            ),
                            selected: checked,
                            selectedTileColor: context.accent.withValues(
                              alpha: .08,
                            ),
                            leading: _Flag(item, 36),
                            title: Text(
                              item.name(context.ar),
                              style: const TextStyle(
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            subtitle: Text(
                              item.iso,
                              style: TextStyle(
                                color: context.muted,
                                fontSize: 11,
                              ),
                            ),
                            trailing: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                if (checked) ...[
                                  Icon(
                                    P.check,
                                    color: context.accent,
                                    size: 18,
                                  ),
                                  const SizedBox(width: 12),
                                ],
                                Text(
                                  item.prefix,
                                  textDirection: TextDirection.ltr,
                                  style: context.heading(18),
                                ),
                              ],
                            ),
                            onTap: () => Navigator.pop(context, item),
                          );
                        },
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Flag extends StatelessWidget {
  const _Flag(this.country, this.width);
  final DialCountry country;
  final double width;
  @override
  Widget build(BuildContext context) => ClipRRect(
    borderRadius: BorderRadius.circular(4),
    child: SvgPicture.asset(
      'assets/flags/${country.iso.toLowerCase()}.svg',
      width: width,
      height: width * .75,
      fit: BoxFit.cover,
      errorBuilder: (_, _, _) => Text(country.iso),
      excludeFromSemantics: true,
    ),
  );
}

class PhoneField extends StatelessWidget {
  const PhoneField(this.controller, this.country, this.change, {super.key});
  final TextEditingController controller;
  final DialCountry country;
  final ValueChanged<DialCountry> change;
  @override
  Widget build(BuildContext context) {
    final l = context.l;
    return Directionality(
      textDirection: TextDirection.ltr,
      child: TextFormField(
        key: const ValueKey('phone'),
        controller: controller,
        keyboardType: TextInputType.phone,
        autofillHints: const [AutofillHints.telephoneNumberNational],
        textInputAction: TextInputAction.next,
        inputFormatters: [
          FilteringTextInputFormatter.allow(RegExp(r'[+0-9٠-٩۰-۹ ().-]')),
          LengthLimitingTextInputFormatter(28),
        ],
        validator: (v) =>
            latinDigits(v ?? '').replaceAll(RegExp(r'[^0-9]'), '').length < 4
            ? l.badPhone
            : null,
        decoration: InputDecoration(
          labelText: l.phone,
          prefixIcon: Padding(
            padding: const EdgeInsets.only(right: 10),
            child: TextButton(
              key: const ValueKey('country-picker'),
              onPressed: () async {
                FocusScope.of(context).unfocus();
                final selected = await selectCountry(context, country);
                if (selected != null && context.mounted) change(selected);
              },
              child: Semantics(
                label: country.name(context.ar),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    _Flag(country, 26),
                    const SizedBox(width: 7),
                    Text(
                      country.prefix,
                      style: TextStyle(
                        fontFamily: 'Outfit',
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                        color: context.ink,
                      ),
                    ),
                    const Icon(P.caretDown, size: 15),
                    const SizedBox(width: 8),
                    Container(
                      height: 20,
                      width: 1,
                      color: context.muted.withValues(alpha: .4),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
