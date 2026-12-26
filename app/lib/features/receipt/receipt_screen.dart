import 'dart:async';
import 'dart:ui' as ui;

import 'package:flutter/cupertino.dart';
import 'package:flutter/rendering.dart';

import '../../app/scope.dart';
import '../../core/brand/colors.dart';
import '../../core/platform/paper_out.dart';
import '../../core/widgets/toast.dart';
import '../../data/models.dart';
import '../../data/receipt.dart';
import 'receipt_history.dart';
import 'receipt_bar.dart';
import 'receipt_form.dart';
import 'receipt_paper.dart';

/// The receipt slides out of a slot like paper from a till. Tap anything
/// to change it. Sharing, printing or closing keeps it as a new version.
class ReceiptScreen extends StatefulWidget {
  const ReceiptScreen({super.key, required this.piece, this.view});

  final Piece piece;

  /// An earlier version to look at, or null.
  final Receipt? view;

  @override
  State<ReceiptScreen> createState() => _ReceiptScreenState();
}

class _ReceiptScreenState extends State<ReceiptScreen>
    with SingleTickerProviderStateMixin {
  late final _out = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1100),
  );
  final _paper = GlobalKey();
  ReceiptForm? _form;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_form != null) return;
    final scope = AppScope.of(context);
    final shop = scope.account?.me?.shopName;
    final view = widget.view;
    final last = scope.store.receipts(widget.piece.id).firstOrNull?.receipt;
    _form = view != null
        ? ReceiptForm.kept(view, locked: true)
        : last != null
        ? ReceiptForm.kept(last, locked: !scope.can('receipts'))
        : ReceiptForm(shop: shop ?? 'Vonky Fashion', piece: widget.piece);
    if (MediaQuery.disableAnimationsOf(context)) {
      _out.value = 1;
    } else {
      _out.forward();
    }
  }

  @override
  void dispose() {
    _out.dispose();
    _form!.dispose();
    super.dispose();
  }

  /// Keeps a new version if anything changed, and the price on the cloth.
  void _keep() {
    final form = _form!;
    if (form.locked) return;
    final scope = AppScope.of(context);
    scope.store.keepReceipt(widget.piece.id, form.read());
    if (scope.can('edit_amounts') && form.total != widget.piece.amount) {
      scope.store.setAmount(widget.piece.id, form.total);
    }
  }

  Future<void> _send({required bool share}) async {
    FocusManager.instance.primaryFocus?.unfocus();
    _keep();
    await WidgetsBinding.instance.endOfFrame;
    final box =
        _paper.currentContext!.findRenderObject()! as RenderRepaintBoundary;
    final image = await box.toImage(pixelRatio: 3);
    final data = await image.toByteData(format: ui.ImageByteFormat.png);
    image.dispose();
    if (!mounted) return;
    final sent = await PaperOut.send(data!.buffer.asUint8List(), share: share);
    if (!sent && mounted) Toast.done(context, 'Could not open that.');
  }

  @override
  Widget build(BuildContext context) {
    final form = _form!;
    final pad = MediaQuery.paddingOf(context);
    final keyboard = MediaQuery.viewInsetsOf(context).bottom;
    return PopScope<void>(
      // However it closes: the X, Esc or the phone's back button.
      onPopInvokedWithResult: (closed, _) => closed ? _keep() : null,
      child: ColoredBox(
        color: VonkyColors.group,
        child: Padding(
          padding: EdgeInsets.only(top: pad.top + 8, bottom: keyboard),
          child: Column(
            children: [
              ReceiptBar(
                onClose: Navigator.of(context).pop,
                onEarlier: form.locked
                    ? null
                    : earlierVersions(context, widget.piece),
                onShare: () => _send(share: true),
                onPrint: () => _send(share: false),
              ),
              Expanded(
                child: ClipRect(
                  child: SingleChildScrollView(
                    keyboardDismissBehavior:
                        ScrollViewKeyboardDismissBehavior.onDrag,
                    padding: EdgeInsets.only(bottom: pad.bottom + 32),
                    child: Center(
                      child: AnimatedBuilder(
                        animation: _out,
                        builder: (context, child) => FractionalTranslation(
                          translation: Offset(
                            0,
                            Curves.easeOutCubic.transform(_out.value) - 1,
                          ),
                          child: child,
                        ),
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          child: RepaintBoundary(
                            key: _paper,
                            child: ReceiptPaper(form: form),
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
      ),
    );
  }
}
