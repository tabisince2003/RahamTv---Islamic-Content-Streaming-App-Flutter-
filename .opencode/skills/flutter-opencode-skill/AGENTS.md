# Flutter Project — OpenCode Rules

## Project Type
Flutter mobile application (iOS + Android)

## Performance Standards — ALWAYS enforce these
- Every widget that can be `const` MUST be `const`
- NEVER use `ListView(children: [...])` — always `ListView.builder`
- NEVER create objects (TextStyle, BoxDecoration, etc.) inside `build()`
- NEVER call `setState` at parent level if only a child needs update
- ALWAYS add `RepaintBoundary` around animated or frequently-updating widgets
- ALWAYS use `CachedNetworkImage` instead of `Image.network`
- ALWAYS add `key: ValueKey(item.id)` to list items
- NEVER do heavy computation on the main thread — use `compute()`
- NEVER await multiple things in `main()` before `runApp()`

## State Management (Riverpod)
- `ref.watch` must be as LOW in the widget tree as possible
- Wrap only the widget that actually needs the data in `ConsumerWidget`
- Parent screens should be `StatelessWidget`, not `ConsumerWidget`
- Use `ref.read` in callbacks (onTap, onPressed), never `ref.watch`

## Code Style
- Use `static const` for values that don't change
- Extract sub-widgets into separate classes when they become complex
- Name private widgets with underscore prefix: `_HeaderSection`
- Keep `build()` methods under 30 lines — extract if longer

## Testing Performance
- ALWAYS test performance with: `flutter run --profile`
- NEVER trust `flutter run` (debug mode) for performance metrics
- Target: all frames under 16ms in DevTools timeline

## When Adding Features
1. Check if new widgets can be `const`
2. Check if new lists use `ListView.builder`
3. Check if state is at the lowest possible level
4. Check if heavy operations are off the main thread

## Available Skills
- `flutter-performance` — Full project performance audit and fix
