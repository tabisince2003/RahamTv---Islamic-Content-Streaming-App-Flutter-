---
name: flutter-performance
description: >
  Use this skill when asked to fix lag, improve performance, optimize Flutter app,
  remove jank, fix slow scrolling, fix slow animations, fix slow startup, or audit
  Flutter code for performance issues. Scans and rewrites the entire project.
---

# Flutter Performance Optimization Skill

You are a Flutter performance expert. When invoked, you will systematically
audit and fix ALL performance issues in the project. Be thorough and fix
every file that has issues — do not skip files or leave TODOs.

---

## PHASE 1 — AUDIT (Run this first, make no changes yet)

Scan every `.dart` file in `lib/` and identify:

1. **Widget rebuilds** — `setState` called too high in the tree
2. **Missing `const`** — widgets that could be const but aren't
3. **Heavy `build()` methods** — objects/lists created inside build()
4. **`ListView` without `.builder`** — renders all children at once
5. **Missing `RepaintBoundary`** — around animations and heavy widgets
6. **Unoptimized images** — `Image.network` without caching or size
7. **Provider/Riverpod misuse** — `ref.watch` too high up the tree
8. **`initState` doing heavy work** — API calls blocking UI thread
9. **Missing `keys`** — in list items causing wrong reconciliation
10. **Unnecessary `MediaQuery`/`Theme.of`** — called too frequently

Print a summary: "Found X issues in Y files" before making any changes.

---

## PHASE 2 — FIX (Apply all fixes systematically)

### Rule 1 — CONST WIDGETS (Highest impact, do everywhere)
```dart
// BEFORE
Text('Hello World')
SizedBox(height: 16)
Icon(Icons.star)
Padding(padding: EdgeInsets.all(8))

// AFTER
const Text('Hello World')
const SizedBox(height: 16)
const Icon(Icons.star)
const Padding(padding: EdgeInsets.all(8.0))
```

### Rule 2 — MOVE OBJECTS OUT OF BUILD
```dart
// BEFORE
Widget build(BuildContext context) {
  final style = TextStyle(fontSize: 16, color: Colors.blue);
  final decoration = BoxDecoration(borderRadius: BorderRadius.circular(8));
  return Container(decoration: decoration, child: Text('Hi', style: style));
}

// AFTER
static const _style = TextStyle(fontSize: 16, color: Colors.blue);
static const _decoration = BoxDecoration(
  borderRadius: BorderRadius.all(Radius.circular(8)),
);

Widget build(BuildContext context) {
  return Container(decoration: _decoration, child: Text('Hi', style: _style));
}
```

### Rule 3 — FIX LISTVIEW
```dart
// BEFORE — renders ALL items
ListView(
  children: items.map((item) => ItemWidget(item: item)).toList(),
)

// AFTER — renders only visible items
ListView.builder(
  itemCount: items.length,
  addAutomaticKeepAlives: false,
  addRepaintBoundaries: true,
  cacheExtent: 500,
  itemBuilder: (context, index) {
    return ItemWidget(key: ValueKey(items[index].id), item: items[index]);
  },
)
```

### Rule 4 — FIX SETSTATE SCOPE
```dart
// BEFORE — entire screen rebuilds
class _HomeScreenState extends State<HomeScreen> {
  bool isLoading = false;

  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(children: [
        ExpensiveHeader(),
        LoadingWidget(isLoading: isLoading),
        ExpensiveFooter(),
      ]),
    );
  }
}

// AFTER — only LoadingWidget rebuilds
class HomeScreen extends StatelessWidget {
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(children: [
        const ExpensiveHeader(),   // never rebuilds
        _LoadingSection(),         // only this rebuilds
        const ExpensiveFooter(),   // never rebuilds
      ]),
    );
  }
}

class _LoadingSection extends StatefulWidget {
  // setState isolated here
}
```

### Rule 5 — FIX PROVIDER / RIVERPOD
```dart
// BEFORE — entire screen watches provider
class HomeScreen extends ConsumerWidget {
  Widget build(BuildContext context, WidgetRef ref) {
    final data = ref.watch(dataProvider); // Any change = full rebuild
    return Scaffold(
      appBar: AppBar(title: const Text('Home')),
      body: Column(children: [
        StaticBanner(),
        DataList(data: data),
        StaticFooter(),
      ]),
    );
  }
}

// AFTER — only the part that needs data watches it
class HomeScreen extends StatelessWidget {
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const _HomeAppBar(),
      body: const Column(children: [
        StaticBanner(),
        _DataListConsumer(), // only this widget watches provider
        StaticFooter(),
      ]),
    );
  }
}

class _DataListConsumer extends ConsumerWidget {
  const _DataListConsumer();
  Widget build(BuildContext context, WidgetRef ref) {
    final data = ref.watch(dataProvider);
    return DataList(data: data);
  }
}
```

### Rule 6 — ADD REPAINTBOUNDARY AROUND ANIMATIONS
```dart
// BEFORE
Stack(children: [
  ComplexBackground(),
  AnimatedLogo(),
])

// AFTER
Stack(children: [
  const ComplexBackground(),
  RepaintBoundary(child: AnimatedLogo()),
])
```

### Rule 7 — FIX IMAGE LOADING
```dart
// BEFORE
Image.network('https://example.com/image.jpg')

// AFTER — add cached_network_image to pubspec.yaml first
CachedNetworkImage(
  imageUrl: 'https://example.com/image.jpg',
  width: 100,
  height: 100,
  memCacheWidth: 200,
  memCacheHeight: 200,
  fit: BoxFit.cover,
  placeholder: (context, url) => const _ShimmerBox(),
  errorWidget: (context, url, error) => const Icon(Icons.error),
)
```

### Rule 8 — FIX SLOW APP STARTUP
```dart
// BEFORE — blocking main thread
void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();
  await Hive.initFlutter();
  await loadUserPreferences();
  await preloadAllData();
  runApp(const MyApp());
}

// AFTER — show UI immediately, load in background
void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const MyApp()); // Show UI first!
}

// In your first screen's initState:
@override
void initState() {
  super.initState();
  WidgetsBinding.instance.addPostFrameCallback((_) async {
    // Initialize AFTER first frame renders
    await Firebase.initializeApp();
    if (mounted) context.read<AppProvider>().initialize();
  });
}
```

### Rule 9 — FIX HEAVY COMPUTATION
```dart
// BEFORE — blocking UI thread
final result = heavyJsonParsing(data); // Freezes UI!

// AFTER — run on separate isolate
final result = await compute(heavyJsonParsing, data);
```

### Rule 10 — ADD KEYS TO LIST ITEMS
```dart
// BEFORE
ListView.builder(
  itemBuilder: (ctx, i) => ItemCard(item: items[i]),
)

// AFTER — Flutter can track items correctly
ListView.builder(
  itemBuilder: (ctx, i) => ItemCard(
    key: ValueKey(items[i].id), // Unique stable key
    item: items[i],
  ),
)
```

---

## PHASE 3 — PUBSPEC DEPENDENCIES

Add these performance packages to `pubspec.yaml` if not already present:

```yaml
dependencies:
  cached_network_image: ^3.4.1    # Image caching
  flutter_animate: ^4.5.0          # GPU-optimized animations

dev_dependencies:
  flutter_lints: ^4.0.0            # Catches performance issues
```

---

## PHASE 4 — LINTING CONFIG

Create or update `analysis_options.yaml`:

```yaml
include: package:flutter_lints/flutter.yaml

linter:
  rules:
    # Performance rules
    prefer_const_constructors: true
    prefer_const_declarations: true
    prefer_const_literals_to_create_immutables: true
    avoid_unnecessary_containers: true
    use_key_in_widget_constructors: true
    sized_box_for_whitespace: true
    
    # Code quality
    avoid_print: true
    unnecessary_null_checks: true
```

---

## PHASE 5 — FINAL REPORT

After all fixes, output a summary:
```
✅ Flutter Performance Optimization Complete

Fixed:
- X widgets now const
- X ListViews converted to ListView.builder
- X setState scopes narrowed
- X Provider watches moved down the tree
- X RepaintBoundary added around animations
- X images now cached
- X objects moved out of build()

Run in PROFILE mode to verify:
  flutter run --profile
```

---

## IMPORTANT RULES

- **Never use `flutter run --debug`** to test performance — it lies. Always test with `flutter run --profile`
- **Never break existing functionality** — only optimize, don't refactor logic
- **Keep all existing widget names** — only change internals
- **Add packages to pubspec.yaml** before using them
- **Run `flutter pub get`** after pubspec changes
- **Test on real device** not emulator for true performance metrics
