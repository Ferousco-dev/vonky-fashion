import 'package:flutter/widgets.dart';

import '../../app/scope.dart';
import '../../app/shell.dart';
import '../../core/widgets/toast.dart';
import 'shop_screen.dart';
import 'sign_in_screen.dart';

/// Decides what to show: sign in, team set-up, or the app itself.
/// With no server set (local use), the app opens straight away.
class Gate extends StatefulWidget {
  const Gate({super.key});

  @override
  State<Gate> createState() => _GateState();
}

class _GateState extends State<Gate> {
  ValueNotifier<String?>? _notice;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final notice = AppScope.of(context).session?.notice;
    if (notice == _notice) return;
    _notice?.removeListener(_say);
    _notice = notice?..addListener(_say);
  }

  @override
  void dispose() {
    _notice?.removeListener(_say);
    super.dispose();
  }

  /// Shows what the sync has to tell the person, once.
  void _say() {
    final words = _notice?.value;
    if (words == null || !mounted) return;
    _notice!.value = null;
    Toast.problem(context, words);
  }

  @override
  Widget build(BuildContext context) {
    final account = AppScope.of(context).account;
    if (account == null) return const Shell();
    if (!account.signedIn) return const SignInScreen();
    if (account.me?.shopId == null) return const ShopScreen();
    return const Shell();
  }
}
