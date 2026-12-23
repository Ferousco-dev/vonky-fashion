import 'package:flutter/material.dart';

import '../app/scope.dart';
import '../core/brand/colors.dart';
import '../core/layout/steps_back.dart';
import '../features/home/home_screen.dart';
import '../features/you/you_screen.dart';
import 'customers_page.dart';
import 'people_page.dart';
import 'sidebar.dart';

/// The app's frame on a desktop: a sidebar down the left that runs under
/// the window buttons, and the chosen page filling the rest.
class DeskShell extends StatefulWidget {
  const DeskShell({super.key});

  @override
  State<DeskShell> createState() => _DeskShellState();
}

class _DeskShellState extends State<DeskShell> {
  String _page = 'customers';

  @override
  Widget build(BuildContext context) {
    final account = AppScope.of(context).account;
    return ListenableBuilder(
      listenable: Listenable.merge([account?.changed]),
      builder: (context, _) {
        final admin = account?.me?.admin ?? false;
        // A worker who was on People when the role changed goes home.
        final page = _page == 'people' && !admin ? 'customers' : _page;
        final window = MediaQuery.of(context);
        return StepsBack(
          child: Material(
            color: VonkyColors.desk,
            child: Row(
              children: [
                Sidebar(
                  selected: page,
                  admin: admin,
                  onSelected: (id) => setState(() => _page = id),
                ),
                Expanded(
                  // The page floats on the window as a rounded panel.
                  child: Container(
                    margin: const EdgeInsets.fromLTRB(0, 8, 8, 8),
                    clipBehavior: Clip.antiAlias,
                    decoration: BoxDecoration(
                      color: VonkyColors.group,
                      borderRadius: BorderRadius.circular(24),
                      boxShadow: [
                        BoxShadow(
                          color: VonkyColors.panelShadow,
                          blurRadius: 32,
                          spreadRadius: -18,
                          offset: const Offset(0, 16),
                        ),
                      ],
                    ),
                    child: MediaQuery(
                      data: window.copyWith(
                        padding: window.padding.copyWith(top: 12),
                      ),
                      child: IndexedStack(
                        index: const [
                          'customers',
                          'cloths',
                          'people',
                          'you',
                        ].indexOf(page),
                        children: [
                          const CustomersPage(),
                          const HomeScreen(),
                          if (admin)
                            const PeoplePage()
                          else
                            const SizedBox.shrink(),
                          const YouScreen(),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
