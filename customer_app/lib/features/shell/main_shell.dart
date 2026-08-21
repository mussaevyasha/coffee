import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme.dart';
import '../../l10n/gen/app_localizations.dart';
import '../cafes/ui/cafes_tab.dart';
import '../coffee/ui/coffee_tab.dart';
import '../profile/ui/profile_tab.dart';
import '../qr/ui/qr_tab.dart';
import '../subscription/ui/subscription_tab.dart';

/// Current bottom tab index (0 Cafes, 1 Subscription, 2 QR, 3 Coffee, 4 Profile).
final currentTabProvider = StateProvider<int>((ref) => 2);

class MainShell extends ConsumerWidget {
  const MainShell({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tab = ref.watch(currentTabProvider);
    final l10n = AppLocalizations.of(context);

    const tabs = [
      CafesTab(),
      SubscriptionTab(),
      QrTab(),
      CoffeeTab(),
      ProfileTab(),
    ];

    return Scaffold(
      extendBody: true,
      body: AnimatedSwitcher(
        duration: const Duration(milliseconds: 200),
        switchInCurve: Curves.easeOut,
        switchOutCurve: Curves.easeIn,
        child: KeyedSubtree(
          key: ValueKey<int>(tab),
          child: tabs[tab],
        ),
      ),
      bottomNavigationBar: _BottomNav(
        current: tab,
        onTap: (i) => ref.read(currentTabProvider.notifier).state = i,
        labels: [
          l10n.tabCafes,
          l10n.tabSubscription,
          l10n.tabQr,
          l10n.tabCoffee,
          l10n.tabProfile,
        ],
      ),
    );
  }
}

class _BottomNav extends StatelessWidget {
  const _BottomNav({
    required this.current,
    required this.onTap,
    required this.labels,
  });

  final int current;
  final ValueChanged<int> onTap;
  final List<String> labels;

  @override
  Widget build(BuildContext context) {
    const icons = [
      Icons.storefront_rounded,
      Icons.card_membership_rounded,
      Icons.qr_code_2_rounded,
      Icons.coffee_rounded,
      Icons.person_rounded,
    ];

    return Container(
      decoration: const BoxDecoration(
        color: AppColors.surfaceAlt,
        border: Border(top: BorderSide(color: AppColors.border)),
      ),
      child: SafeArea(
        top: false,
        child: SizedBox(
          height: 68,
          child: Row(
            children: List.generate(5, (i) {
              if (i == 2) {
                return Expanded(child: _QrNavButton(
                  label: labels[2],
                  active: current == 2,
                  onTap: () => onTap(2),
                ));
              }
              final active = current == i;
              return Expanded(
                child: InkResponse(
                  onTap: () => onTap(i),
                  radius: 36,
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        width: 40,
                        height: 34,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color:
                              active ? AppColors.surface : Colors.transparent,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: active
                                ? AppColors.borderStrong
                                : Colors.transparent,
                            width: 1.5,
                          ),
                        ),
                        child: Icon(
                          icons[i],
                          size: 21,
                          color:
                              active ? AppColors.amber : AppColors.borderStrong,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        labels[i],
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppText.body(
                          size: 10,
                          color: active
                              ? AppColors.amber
                              : AppColors.borderStrong,
                          weight:
                              active ? FontWeight.w600 : FontWeight.w400,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }),
          ),
        ),
      ),
    );
  }
}

/// Elevated central QR button — 64×64, radius 20, lifted above the bar,
/// amber gradient with glow + subtle pulse when active.
class _QrNavButton extends StatefulWidget {
  const _QrNavButton({
    required this.label,
    required this.active,
    required this.onTap,
  });

  final String label;
  final bool active;
  final VoidCallback onTap;

  @override
  State<_QrNavButton> createState() => _QrNavButtonState();
}

class _QrNavButtonState extends State<_QrNavButton>
    with SingleTickerProviderStateMixin {
  late final AnimationController _pulse;

  @override
  void initState() {
    super.initState();
    _pulse = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2000),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _pulse.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: widget.onTap,
      behavior: HitTestBehavior.opaque,
      // Stack with Clip.none: the 64px button visually floats above the bar
      // without contributing its full height to layout (a Column here overflows
      // the 68px nav slot on devices with a compact safe area).
      child: SizedBox(
        height: 68,
        child: Stack(
          clipBehavior: Clip.none,
          alignment: Alignment.topCenter,
          children: [
            Positioned(
              top: -18,
              child: AnimatedBuilder(
              animation: _pulse,
              builder: (context, child) {
                final pulseT = widget.active ? _pulse.value : 0.0;
                return Container(
                  width: 64,
                  height: 64,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    gradient: AppColors.ctaGradient,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: AppColors.surfaceAlt, width: 3),
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.amber.withValues(
                          alpha: widget.active ? 0.5 + 0.2 * pulseT : 0.27,
                        ),
                        blurRadius: widget.active ? 24 + 8 * pulseT : 24,
                        offset: const Offset(0, 8),
                      ),
                    ],
                  ),
                  child: child,
                );
              },
                child: const Icon(
                  Icons.qr_code_2_rounded,
                  size: 32,
                  color: AppColors.bg,
                ),
              ),
            ),
            Positioned(
              bottom: 6,
              child: Text(
                widget.label,
                style: AppText.body(
                  size: 10,
                  color:
                      widget.active ? AppColors.amber : AppColors.borderStrong,
                  weight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
