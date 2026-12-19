# staggered-ui

A tiny Flutter package for staggered list entrance animations. Items in a
`ListView` fade and slide in one after another instead of popping in as a
block, which makes feeds, onboarding steps, and transaction histories feel
more deliberate on high-refresh displays.

> Demo GIF placeholder: record a short clip of the sample app and save it to
> `docs/demo.gif`, then embed it here.

## Why

Flutter ships great animation primitives, but wiring an `AnimationController`
and per-item `Interval`s for every list is repetitive. `staggered-ui` keeps the
timing math in one place (`StaggerCurve`) and exposes a drop-in
`StaggeredList` widget that works with lazy `ListView.builder` children.

## Install

Add the dependency from Git while the package is pre-publish:

```yaml
dependencies:
  flutter:
    sdk: flutter
  staggered_ui:
    git:
      url: https://github.com/scapepants/staggered-ui.git
      ref: main
```

Then run `flutter pub get`.

## Usage

```dart
import 'package:flutter/material.dart';
import 'package:staggered_ui/staggered_ui.dart';

class TransactionsScreen extends StatelessWidget {
  const TransactionsScreen({super.key, required this.items});

  final List<String> items;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: StaggeredList(
        itemCount: items.length,
        padding: const EdgeInsets.all(16),
        stagger: const StaggerCurve(
          itemDuration: Duration(milliseconds: 320),
          staggerDelay: Duration(milliseconds: 55),
          curve: Curves.easeOutCubic,
        ),
        itemBuilder: (context, index) => ListTile(title: Text(items[index])),
      ),
    );
  }
}
```

## API

- `StaggerCurve(itemDuration, staggerDelay, curve)` computes the total run
  time for a list and the normalized `Interval` for each item index.
- `StaggeredList(itemCount, itemBuilder, stagger, padding, offset, shrinkWrap,
  physics)` builds a lazy list where each child fades from 0 to 1 and slides
  from `offset` (in logical pixels) to its resting position.

When `itemCount` or the stagger configuration changes, the animation restarts
from the first item.

## Platform notes

- Pure Dart/Flutter widgets; no platform channels or plugins.
- Works on Android, iOS, web, macOS, Windows, and Linux where Flutter runs.
- Designed to stay smooth at 120Hz by animating only opacity and transform.
- Keep `staggerDelay` small (40-80ms) for long lists so the last item is not
  delayed excessively.

## Layout

```
lib/
  staggered_ui.dart          public exports
  src/
    stagger_curve.dart       timing and interval math
    staggered_list.dart      animated list widget
pubspec.yaml                 package manifest
```

## License

MIT. See `LICENSE`.
