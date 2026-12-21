part of 'sidebar_nav_item.dart';

class _SidebarNavItemState extends State<SidebarNavItem> {
  bool _keyboardFocused = false;

  // The outline marks keyboard focus only: a click also focuses the item, and
  // the pointer does not need a ring.
  void _focusChanged(bool focused) {
    final keyboard =
        focused &&
        FocusManager.instance.highlightMode == FocusHighlightMode.traditional;
    if (keyboard != _keyboardFocused) {
      setState(() => _keyboardFocused = keyboard);
    }
  }

  @override
  Widget build(BuildContext context) {
    final label = widget.route.label(context.strings);
    final keys = shortcutLabelOf(widget.route);
    final fg = widget.selected ? context.colors.text : context.colors.muted;
    return Padding(
      padding: const EdgeInsets.only(bottom: WeSizes.unit / 2),
      child: Material(
        color: widget.selected ? context.colors.surface2 : Colors.transparent,
        borderRadius: BorderRadius.circular(8),
        child: Tooltip(
          message: keys == null
              ? label
              : context.strings.shell.routeShortcutTooltip(label, keys),
          child: InkWell(
            onFocusChange: _focusChanged,
            borderRadius: BorderRadius.circular(8),
            hoverColor: context.colors.surface2,
            onTap: widget.onTap,
            child: Container(
              height: 40,
              foregroundDecoration: _keyboardFocused
                  ? BoxDecoration(
                      border: Border.all(
                        color: context.colors.accent,
                        width: 2,
                      ),
                      borderRadius: BorderRadius.circular(8),
                    )
                  : null,
              padding: const EdgeInsets.symmetric(
                horizontal: WeSizes.unit * 1.5,
              ),
              decoration: widget.selected
                  ? BoxDecoration(
                      border: Border(
                        left: BorderSide(
                          color: context.colors.accent,
                          width: 3,
                        ),
                      ),
                    )
                  : null,
              child: Row(
                children: [
                  Icon(
                    widget.route.icon,
                    size: WeSizes.iconLarge,
                    color: widget.selected ? context.colors.accentHover : fg,
                  ),
                  const SizedBox(width: WeSizes.unit * 1.5),
                  Expanded(
                    child: Text(
                      label,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: fg,
                        fontWeight: widget.selected
                            ? FontWeight.w600
                            : FontWeight.w500,
                      ),
                    ),
                  ),
                  if (widget.badgeCount != null) ...[
                    const SizedBox(width: WeSizes.unit),
                    Semantics(
                      label: context.strings.alerts.activeCount(
                        widget.badgeCount!,
                      ),
                      child: ExcludeSemantics(
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: WeSizes.unit,
                            vertical: WeSizes.tight,
                          ),
                          decoration: BoxDecoration(
                            color: context.colors.danger.withValues(alpha: .15),
                            borderRadius: BorderRadius.circular(999),
                          ),
                          child: Text(
                            '${widget.badgeCount}',
                            style: Theme.of(context).textTheme.labelSmall
                                ?.copyWith(
                                  color: context.colors.danger,
                                  fontWeight: FontWeight.w600,
                                ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
