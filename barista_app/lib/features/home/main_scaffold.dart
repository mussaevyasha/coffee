import 'package:brewclub_barista/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../core/theme.dart';
import '../menu/menu_screen.dart';
import '../scan/scanner_screen.dart';
import '../shift/shift_providers.dart';
import '../shift/shift_screen.dart';

class MainScaffold extends ConsumerStatefulWidget {
  const MainScaffold({super.key});

  @override
  ConsumerState<MainScaffold> createState() => _MainScaffoldState();
}

class _MainScaffoldState extends ConsumerState<MainScaffold>
    with SingleTickerProviderStateMixin {
  int _index = 0;
  late final AnimationController _pulse;

  @override
  void initState() {
    super.initState();
    _pulse = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1800),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _pulse.dispose();
    super.dispose();
  }

  Future<void> _openScanner() async {
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => const ScannerScreen(),
        fullscreenDialog: true,
      ),
    );
    // Refresh today's list when returning from the scanner.
    ref.invalidate(todayShiftProvider);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      extendBody: true,
      body: AnimatedSwitcher(
        duration: const Duration(milliseconds: 200),
        child: IndexedStack(
          key: ValueKey(_index),
          index: _index,
          children: const [ShiftScreen(), MenuScreen()],
        ),
      ),
      bottomNavigationBar: _BottomBar(
        index: _index,
        pulse: _pulse,
        onTab: (i) => setState(() => _index = i),
        onScan: _openScanner,
        shiftLabel: l10n.tabShift,
        scanLabel: l10n.tabScan,
        menuLabel: l10n.tabMenu,
      ),
    );
  }
}

class _BottomBar extends StatelessWidget {
  const _BottomBar({
    required this.index,
    required this.pulse,
    required this.onTab,
    required this.onScan,
    required this.shiftLabel,
    required this.scanLabel,
    required this.menuLabel,
  });

  final int index;
  final AnimationController pulse;
  final ValueChanged<int> onTab;
  final VoidCallback onScan;
  final String shiftLabel;
  final String scanLabel;
  final String menuLabel;

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.of(context).padding.bottom;
    return SizedBox(
      height: 64 + 32 + bottomInset,
      child: Stack(
        alignment: Alignment.bottomCenter,
        clipBehavior: Clip.none,
        children: [
          // The bar itself.
          Container(
            height: 64 + bottomInset,
            padding: EdgeInsets.only(bottom: bottomInset),
            decoration: const BoxDecoration(
              color: BaristaColors.surfaceWarm,
              border: Border(
                top: BorderSide(color: BaristaColors.border, width: 1.5),
              ),
              boxShadow: [
                BoxShadow(
                  color: Color(0x1A1A0F0A),
                  blurRadius: 20,
                  offset: Offset(0, -4),
                ),
              ],
            ),
            child: Row(
              children: [
                Expanded(
                  child: _NavItem(
                    icon: Icons.receipt_long_outlined,
                    activeIcon: Icons.receipt_long,
                    label: shiftLabel,
                    selected: index == 0,
                    onTap: () => onTab(0),
                  ),
                ),
                // Room for the floating scan button.
                const SizedBox(width: 88),
                Expanded(
                  child: _NavItem(
                    icon: Icons.coffee_outlined,
                    activeIcon: Icons.coffee,
                    label: menuLabel,
                    selected: index == 1,
                    onTap: () => onTab(1),
                  ),
                ),
              ],
            ),
          ),
          // Big elevated circular amber scan button, floating above the bar.
          Positioned(
            bottom: bottomInset + 24,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                AnimatedBuilder(
                  animation: pulse,
                  builder: (context, child) {
                    final glow = 0.28 + 0.18 * pulse.value;
                    final scale = 1.0 + 0.03 * pulse.value;
                    return Transform.scale(
                      scale: scale,
                      child: Container(
                        width: 72,
                        height: 72,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          gradient: const LinearGradient(
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                            colors: [
                              BaristaColors.amber,
                              BaristaColors.amberLight,
                            ],
                          ),
                          border: Border.all(
                            color: BaristaColors.surfaceWarm,
                            width: 4,
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: BaristaColors.amber
                                  .withValues(alpha: glow),
                              blurRadius: 24,
                              offset: const Offset(0, 8),
                            ),
                          ],
                        ),
                        child: child,
                      ),
                    );
                  },
                  child: Material(
                    color: Colors.transparent,
                    shape: const CircleBorder(),
                    clipBehavior: Clip.antiAlias,
                    child: InkWell(
                      onTap: onScan,
                      child: const Icon(
                        Icons.qr_code_scanner,
                        size: 32,
                        color: BaristaColors.espresso,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  scanLabel.toUpperCase(),
                  style: GoogleFonts.inter(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 1.2,
                    color: BaristaColors.amber,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  const _NavItem({
    required this.icon,
    required this.activeIcon,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final IconData icon;
  final IconData activeIcon;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = selected ? BaristaColors.espresso : BaristaColors.muted;
    return InkResponse(
      onTap: onTap,
      radius: 42,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(selected ? activeIcon : icon, color: color, size: 26),
          const SizedBox(height: 3),
          Text(
            label,
            style: GoogleFonts.inter(
              fontSize: 12,
              fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}
