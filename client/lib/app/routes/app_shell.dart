import 'package:material_ui/material_ui.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:flutter_floating_bottom_bar/flutter_floating_bottom_bar.dart';
import 'package:go_router/go_router.dart';
import 'package:client/features/ai_chat/widgets/ai_agent_logo.dart';

/// Adds the floating primary navigation to the main authenticated sections.
class AppShell extends StatelessWidget {
  const AppShell({super.key, required this.location, required this.child});

  final String location;
  final Widget child;

  static const _routes = [
    '/home',
    '/todos',
    '/ai-chat',
    '/profile',
    '/settings',
  ];
  static const _labels = ['Home', 'Tasks', 'AI Agent', 'Profile', 'Settings'];
  static const _icons = [
    FontAwesomeIcons.house,
    FontAwesomeIcons.listCheck,
    FontAwesomeIcons.robot,
    FontAwesomeIcons.user,
    FontAwesomeIcons.gear,
  ];

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final selectedIndex = _routes
        .indexOf(location)
        .clamp(0, _routes.length - 1)
        .toInt();

    return ColoredBox(
      color: Theme.of(context).scaffoldBackgroundColor,
      child: SizedBox.expand(
        child: BottomBar(
          layout: const BottomBarLayout.adaptive(maxWidth: 520),
          theme: BottomBarThemeData(
            surface: BottomBarSurface.solid(color: colorScheme.surface),
            barDecoration: BoxDecoration(
              color: colorScheme.surface,
              border: Border.all(color: colorScheme.outlineVariant),
              boxShadow: [
                BoxShadow(
                  color: colorScheme.shadow.withValues(alpha: 0.12),
                  blurRadius: 24,
                  offset: const Offset(0, 8),
                ),
              ],
            ),
          ),
          body:
              location == '/ai-chat' ||
                  location == '/ai-chat/new' ||
                  location == '/home' ||
                  location == '/todos' ||
                  location == '/profile' ||
                  location == '/settings'
              ? _AiChatBodyPadding(child: child)
              : BottomBarBodyPadding(child: child),
          child: BottomBarItems(
            selectedIndex: selectedIndex,
            indicator: const BottomBarIndicator.tint(),
            labelBehavior: BottomBarLabelBehavior.alwaysHide,
            onSelected: (index) => context.go(_routes[index]),
            children: List.generate(
              _routes.length,
              (index) => BottomBarItem(
                icon: index == 2
                    ? const AiAgentLogo(size: 24, iconSize: 13)
                    : FaIcon(_icons[index]),
                selectedIcon: index == 2
                    ? const AiAgentLogo(size: 24, iconSize: 13)
                    : FaIcon(_icons[index], size: 20),
                label: Text(_labels[index]),
                selected: index == selectedIndex,
                selectedColor: colorScheme.primary,
                semanticLabel: _labels[index],
                tooltip: _labels[index],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Lets the chat composer sit closer to the floating bar while keeping its
/// full layout inside the page bounds.
class _AiChatBodyPadding extends StatelessWidget {
  const _AiChatBodyPadding({required this.child});

  final Widget child;
  static const _composerOverlap = 44.0;

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<double>(
      valueListenable: BottomBarScope.of(context).barHeight,
      child: child,
      builder: (context, barHeight, child) {
        final bottomPadding = (barHeight - _composerOverlap).clamp(
          0.0,
          double.infinity,
        );
        return Padding(
          padding: EdgeInsets.only(bottom: bottomPadding),
          child: child,
        );
      },
    );
  }
}
