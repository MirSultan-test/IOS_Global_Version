import 'package:com.grozziie.printer/utility/extension/provider_extension.dart';
import 'package:flutter/material.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import 'package:com.grozziie.printer/utility/extension.dart';
import 'package:com.grozziie.printer/utility/constants/colors.dart';

class CategoryNavigation extends StatelessWidget {
  final void Function(int)? onDestinationSelected;
  const CategoryNavigation({super.key, required this.onDestinationSelected});

  @override
  Widget build(BuildContext context) {
    List<Map<String, dynamic>> serverSaveCategoriesList = [
      {
        'icon': Icons.ac_unit,
        'label': AppLocalizations.of(context)!.general,
      },
      {
        'icon': Icons.shopping_bag,
        'label': AppLocalizations.of(context)!.retail,
      },
      {
        'icon': Icons.home_work,
        'label': AppLocalizations.of(context)!.home,
      },
      {
        'icon': Icons.factory_outlined,
        'label': AppLocalizations.of(context)!.office,
      },
      {
        'icon': Icons.connect_without_contact_rounded,
        'label': AppLocalizations.of(context)!.communication,
      },
    ];

    return NavigationRail(
      backgroundColor: Colors.white,
      indicatorColor: DColors.grey,
      selectedIndex: context.serverLabelModelProvider.selectedIndex,
      onDestinationSelected: onDestinationSelected,
      labelType: NavigationRailLabelType.all,
      destinations: [
        NavigationRailDestination(
          icon: const Icon(Icons.border_all),
          label: Text(AppLocalizations.of(context)!.allData),
        ),
        ...serverSaveCategoriesList.map(
          (category) {
            return NavigationRailDestination(
              icon: Icon(category['icon']), // Use different icons
              label: Text(
                category['label'],
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.labelSmall,
              ),
            );
          },
        ),
      ],
    );
  }
}
