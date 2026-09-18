import '../../../l10n/generated/app_localizations.dart';

String srdCategoryLabel(AppLocalizations l10n, String category) =>
    switch (category) {
      'class' => l10n.categoryClass,
      'subclass' => l10n.categorySubclass,
      'domain' => l10n.categoryDomain,
      'ancestry' => l10n.categoryAncestry,
      'community' => l10n.categoryCommunity,
      'ability' => l10n.categoryAbility,
      'weapon' => l10n.categoryWeapon,
      'armor' => l10n.categoryArmor,
      'item' => l10n.categoryItem,
      'consumable' => l10n.categoryConsumable,
      'transformation' => l10n.categoryTransformation,
      'motherboardAugment' => l10n.categoryMotherboardAugment,
      _ => category,
    };
