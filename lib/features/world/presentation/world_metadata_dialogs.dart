import 'package:material_ui/material_ui.dart';
import 'package:uuid/uuid.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../../shared/widgets/owned_dialog.dart';
import '../domain/world_entry.dart';

String worldPropertyTypeLabel(AppLocalizations l, WorldPropertyType type) =>
    switch (type) {
      WorldPropertyType.text => l.worldPropertyText,
      WorldPropertyType.number => l.worldPropertyNumber,
      WorldPropertyType.flag => l.worldPropertyFlag,
      WorldPropertyType.date => l.worldPropertyDate,
    };

Future<WorldProperty?> editWorldProperty(
  BuildContext context, {
  WorldProperty? property,
}) {
  final l = AppLocalizations.of(context)!;
  final name = TextEditingController(text: property?.name);
  final value = TextEditingController(text: property?.value.toString());
  var type = property?.type ?? WorldPropertyType.text;
  var flag = property?.value is bool ? property!.value as bool : false;
  final form = GlobalKey<FormState>();
  return showOwnedDialog<WorldProperty>(
    context,
    controllers: [name, value],
    builder: (context) => StatefulBuilder(
      builder: (context, update) => AlertDialog(
        title: Text(property == null ? l.worldAddProperty : l.edit),
        content: SizedBox(
          width: 420,
          child: SingleChildScrollView(
            child: Form(
              key: form,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextFormField(
                    controller: name,
                    autofocus: true,
                    maxLength: 80,
                    decoration: InputDecoration(labelText: l.worldPropertyName),
                    validator: (v) =>
                        v == null || v.trim().isEmpty ? l.nameRequired : null,
                  ),
                  DropdownButtonFormField<WorldPropertyType>(
                    initialValue: type,
                    isExpanded: true,
                    decoration: InputDecoration(labelText: l.worldPropertyType),
                    items: [
                      for (final item in WorldPropertyType.values)
                        DropdownMenuItem(
                          value: item,
                          child: Text(worldPropertyTypeLabel(l, item)),
                        ),
                    ],
                    onChanged: (item) =>
                        update(() => type = item ?? WorldPropertyType.text),
                  ),
                  const SizedBox(height: 12),
                  if (type == WorldPropertyType.flag)
                    SwitchListTile.adaptive(
                      contentPadding: EdgeInsets.zero,
                      title: Text(l.worldPropertyValue),
                      value: flag,
                      onChanged: (v) => update(() => flag = v),
                    )
                  else
                    TextFormField(
                      key: ValueKey(type),
                      controller: value,
                      keyboardType: type == WorldPropertyType.number
                          ? const TextInputType.numberWithOptions(
                              decimal: true,
                              signed: true,
                            )
                          : type == WorldPropertyType.date
                          ? TextInputType.datetime
                          : TextInputType.text,
                      decoration: InputDecoration(
                        labelText: l.worldPropertyValue,
                        hintText: type == WorldPropertyType.date
                            ? 'YYYY-MM-DD'
                            : null,
                      ),
                      validator: (text) {
                        if (type == WorldPropertyType.number) {
                          final number = num.tryParse(
                            (text ?? '').replaceAll(',', '.'),
                          );
                          if (number == null || !number.isFinite) {
                            return l.worldInvalidValue;
                          }
                        }
                        if (type == WorldPropertyType.date &&
                            !WorldProperty.validDate(text ?? '')) {
                          return l.worldInvalidValue;
                        }
                        return null;
                      },
                    ),
                ],
              ),
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(l.cancel),
          ),
          FilledButton(
            onPressed: () {
              if (!form.currentState!.validate()) return;
              final Object result = switch (type) {
                WorldPropertyType.number => num.parse(
                  value.text.replaceAll(',', '.'),
                ),
                WorldPropertyType.flag => flag,
                _ => value.text,
              };
              Navigator.pop(
                context,
                WorldProperty(
                  id: property?.id ?? const Uuid().v4(),
                  name: name.text.trim(),
                  type: type,
                  value: result,
                ),
              );
            },
            child: Text(l.save),
          ),
        ],
      ),
    ),
  );
}

Future<WorldBlock?> editWorldBlock(BuildContext context, {WorldBlock? block}) {
  final l = AppLocalizations.of(context)!;
  final title = TextEditingController(text: block?.title);
  final content = TextEditingController(text: block?.content);
  final form = GlobalKey<FormState>();
  return showOwnedDialog<WorldBlock>(
    context,
    controllers: [title, content],
    builder: (context) => AlertDialog(
      title: Text(block == null ? l.worldAddBlock : l.edit),
      content: SizedBox(
        width: 560,
        child: SingleChildScrollView(
          child: Form(
            key: form,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextFormField(
                  controller: title,
                  autofocus: true,
                  maxLength: 120,
                  decoration: InputDecoration(labelText: l.worldBlockTitle),
                  validator: (v) =>
                      v == null || v.trim().isEmpty ? l.nameRequired : null,
                ),
                TextFormField(
                  controller: content,
                  minLines: 4,
                  maxLines: 12,
                  decoration: InputDecoration(labelText: l.worldBlockContent),
                ),
              ],
            ),
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(l.cancel),
        ),
        FilledButton(
          onPressed: () {
            if (form.currentState!.validate()) {
              Navigator.pop(
                context,
                WorldBlock(
                  id: block?.id ?? const Uuid().v4(),
                  title: title.text.trim(),
                  content: content.text,
                ),
              );
            }
          },
          child: Text(l.save),
        ),
      ],
    ),
  );
}

Future<bool> confirmWorldFieldDelete(BuildContext context, String name) async {
  final l = AppLocalizations.of(context)!;
  return await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          title: Text(l.worldDeleteField(name)),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: Text(l.cancel),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(context, true),
              child: Text(l.delete),
            ),
          ],
        ),
      ) ??
      false;
}
