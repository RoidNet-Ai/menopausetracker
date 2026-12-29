import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

/// Where a phone ends and a tablet begins, in logical pixels. Material's own
/// breakpoint, and the width a 7-inch tablet reports in portrait.
const double kTabletBreakpoint = 600;

/// Above this a page that has two halves shows them side by side instead of
/// stacked. A 7-inch tablet in portrait is 600 wide and stays one column; a
/// 10-inch canvas is 800 wide and splits.
const double kTwoPaneBreakpoint = 720;

/// The widest a list of cards is allowed to get. Above this the column is
/// centred with the page's own background either side, so a 12.9-inch iPad
/// (1032 dp) does not draw 1000-pixel-wide cards.
const double kReadableMaxWidth = 880;

/// The widest a column of running text is allowed to get: question text,
/// explanations, search results, form fields. Narrower than a card list on
/// purpose - a line of text past about 70 characters is hard to read, and a
/// 768-wide paragraph is about 110.
const double kTextMaxWidth = 680;

// Three things a capture taught us, kept here so they are not rediscovered at
// the price of a store frame each:
//
// 1. A pane with no action at its end pins its last card to the bottom of the
//    pane, because the column is asked to fill the height. That is right for a
//    settings page whose last row is a button and wrong for a list of cards: it
//    draws a card against the bottom edge with a gap above it. Pass
//    `fillHeight: false` when the pane has nothing to pin.
//
// 2. `Center()` on a page shorter than the screen floats it in the middle with
//    a hole above it, which reads as broken rather than as empty. Use
//    `Align(alignment: Alignment.topCenter)` - that is what FillListView and
//    MaxWidth do below.
//
// 3. At 800 dp - the 10-inch Play canvas - the 880 cap does NOTHING. The column
//    is already 768 wide, so it never reaches the cap. What fixes a stretched
//    tablet at that size is the 720 two-pane split, not a max width. The cap
//    only bites at 12.9-inch iPad (1032 dp). Do not document a max width as the
//    fix for a tablet; it is the fix for a very wide one.

bool isTabletWidth(BuildContext context) =>
    MediaQuery.sizeOf(context).width >= kTabletBreakpoint;

bool isTwoPaneWidth(BuildContext context) =>
    MediaQuery.sizeOf(context).width >= kTwoPaneBreakpoint;

/// Two panes side by side on a tablet, one column on a phone.
///
/// The page hands over its children and this widget owns the scrolling: on a
/// phone it is the one ListView the page always had, with the same children in
/// the same order, so the phone screen builds and scrolls exactly as it did
/// before. On a tablet each pane scrolls on its own.
class TwoPane extends StatelessWidget {
  const TwoPane({
    super.key,
    required this.padding,
    required this.left,
    required this.right,
    this.gap = 20,
    this.leftFlex = 5,
    this.rightFlex = 6,
    this.phoneChildren,
    this.fillHeight = true,
  });

  final EdgeInsetsGeometry padding;
  final List<Widget> left;
  final List<Widget> right;

  /// The phone page, when the two panes hold the same children in a different
  /// order. Without it the phone gets left then right.
  final List<Widget>? phoneChildren;
  final double gap;
  final int leftFlex;
  final int rightFlex;

  /// False when neither pane ends in the page's action: a pane of content with
  /// no action at its end stays top-aligned instead of pinning its last card
  /// to the bottom of the screen.
  final bool fillHeight;

  @override
  Widget build(BuildContext context) {
    if (!isTwoPaneWidth(context)) {
      return ListView(
        padding: padding,
        children: phoneChildren ?? [...left, ...right],
      );
    }
    return Row(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(
          flex: leftFlex,
          child: _FillPane(
            padding: padding,
            fillHeight: fillHeight,
            children: left,
          ),
        ),
        SizedBox(width: gap),
        Expanded(
          flex: rightFlex,
          child: _FillPane(
            padding: padding,
            fillHeight: fillHeight,
            children: right,
          ),
        ),
      ],
    );
  }
}

/// One tablet pane that fills the height it is given.
///
/// A pane with a few cards used to end halfway down a tall tablet and leave the
/// whole lower half empty. The children now spread over the full height (the
/// last at the bottom, where the page's action belongs), and a pane whose
/// content is taller than the screen scrolls exactly as before.
class _FillPane extends StatelessWidget {
  const _FillPane({
    required this.padding,
    required this.children,
    this.fillHeight = true,
  });

  final EdgeInsetsGeometry padding;
  final List<Widget> children;
  final bool fillHeight;

  @override
  Widget build(BuildContext context) {
    final insets = padding.resolve(Directionality.of(context));
    return LayoutBuilder(
      builder: (context, constraints) {
        // The last child is the page's action and it belongs at the bottom,
        // where the thumb is. Everything above it is content, and content
        // stacks from the top. Spreading the slack between every child put half
        // a page of nothing under the intro line of a page that passes three
        // children, and no gap at all on a page that passes ten: the hole was a
        // function of the child count. Two children here means one gap, and it
        // sits where it was meant to.
        final Widget body;
        if (children.isEmpty) {
          body = const SizedBox.shrink();
        } else if (children.length == 1) {
          body = children.first;
        } else if (!fillHeight) {
          body = Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: children,
          );
        } else {
          body = Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: children.sublist(0, children.length - 1),
              ),
              children.last,
            ],
          );
        }
        return SingleChildScrollView(
          child: Padding(
            padding: insets,
            child: ConstrainedBox(
              constraints: BoxConstraints(
                minHeight: fillHeight
                    ? constraints.maxHeight - insets.vertical
                    : 0,
              ),
              child: body,
            ),
          ),
        );
      },
    );
  }
}

/// A page list that fills a tablet instead of ending halfway down it.
///
/// On a phone this is the ListView the page always had. On a tablet the column
/// is capped at a readable width and centred, so a wide screen gets margins
/// instead of 1000-pixel-wide cards. With [fillHeight] the column also fills
/// the screen and the last child rests at the bottom, which is what a page
/// ending in its one action wants; a page whose last child is just another card
/// passes false and stays top-aligned.
class FillListView extends StatelessWidget {
  const FillListView({
    super.key,
    required this.padding,
    required this.children,
    this.maxWidth = kReadableMaxWidth,
    this.fillHeight = true,
  });

  final EdgeInsetsGeometry padding;
  final List<Widget> children;
  final double maxWidth;
  final bool fillHeight;

  @override
  Widget build(BuildContext context) {
    if (!isTabletWidth(context)) {
      return ListView(padding: padding, children: children);
    }
    // Top-aligned, not centred: a short page inside a centred box floats in
    // the middle of a tablet with a hole above it, which reads as broken.
    return Align(
      alignment: Alignment.topCenter,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: maxWidth),
        child: _FillPane(
          padding: padding,
          fillHeight: fillHeight,
          children: children,
        ),
      ),
    );
  }
}

/// A single child capped at a readable width and centred, for a page that is a
/// Column rather than a list (a quiz, a form with a pinned action bar).
///
/// On a phone the child is untouched: the cap is wider than the screen.
class MaxWidth extends StatelessWidget {
  const MaxWidth({super.key, required this.child, this.maxWidth = kTextMaxWidth});

  final Widget child;
  final double maxWidth;

  @override
  Widget build(BuildContext context) {
    if (!isTabletWidth(context)) return child;
    return Center(
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: maxWidth),
        child: child,
      ),
    );
  }
}

/// A list of cards as one column on a phone and as a grid of columns on a
/// tablet, so a wide screen fills with content instead of stretching one
/// column of cards across it.
///
/// Each row is measured to its tallest card, so a row of cards shares one
/// bottom edge. Reading order stays start to end in both directions.
class CardGrid extends StatelessWidget {
  const CardGrid({
    super.key,
    required this.children,
    this.minItemWidth = 320,
    this.gap = 0,
  });

  final List<Widget> children;

  /// The narrowest a column may get. The number of columns is what fits.
  final double minItemWidth;
  final double gap;

  @override
  Widget build(BuildContext context) {
    if (!isTwoPaneWidth(context)) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: children,
      );
    }
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        final columns = math.max(
          1,
          ((width + gap) / (minItemWidth + gap)).floor(),
        );
        if (columns < 2) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: children,
          );
        }
        final rows = <List<Widget>>[];
        for (var i = 0; i < children.length; i += columns) {
          rows.add(children.sublist(i, math.min(i + columns, children.length)));
        }
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (var r = 0; r < rows.length; r++) ...[
              if (r > 0) SizedBox(height: gap),
              IntrinsicHeight(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    for (var c = 0; c < columns; c++) ...[
                      if (c > 0) SizedBox(width: gap),
                      Expanded(
                        child: c < rows[r].length
                            ? rows[r][c]
                            : const SizedBox.shrink(),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ],
        );
      },
    );
  }
}

/// An action on a card row. On a phone it is the icon alone, as it always was;
/// on a tablet it carries its word beside the icon, because a word is easier to
/// read and easier to hit than a 20-pixel glyph.
class RowAction extends StatelessWidget {
  const RowAction({
    super.key,
    required this.icon,
    required this.label,
    required this.onPressed,
  });

  final IconData icon;
  final String label;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    if (!isTabletWidth(context)) {
      return IconButton(tooltip: label, icon: Icon(icon), onPressed: onPressed);
    }
    return TextButton.icon(
      onPressed: onPressed,
      icon: Icon(icon),
      label: Text(label),
      style: TextButton.styleFrom(
        minimumSize: const Size(0, 48),
        padding: const EdgeInsets.symmetric(horizontal: 14),
        textStyle: Theme.of(context).textTheme.labelLarge,
      ),
    );
  }
}
