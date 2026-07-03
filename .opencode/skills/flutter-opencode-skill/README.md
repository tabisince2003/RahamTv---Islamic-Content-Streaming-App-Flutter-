# Flutter Performance — OpenCode Skill Setup

## Files included:
```
AGENTS.md                                    ← Project rules (root mein rakho)
.opencode/
  skills/
    flutter-performance/
      SKILL.md                               ← Performance optimization skill
  agents/
    flutter-auditor.md                       ← Dedicated audit agent
```

---

## Setup (3 steps)

### Step 1 — Files apni project mein copy karo
```bash
# Apni Flutter project ke root mein jao
cd your_flutter_project/

# Yahan se copy karo (ya manually rakho)
cp -r /path/to/downloaded/files/* .
```

### Step 2 — OpenCode mein project kholo
```bash
opencode .
```

### Step 3 — Performance fix karo (2 tarike)

**Tarika A — Skill use karo:**
```
Apni OpenCode chat mein likho:
"Use the flutter-performance skill to fix all performance issues"
```

**Tarika B — Dedicated agent use karo:**
```
OpenCode mein Tab se flutter-auditor agent select karo, phir likho:
"Audit and fix all performance issues in this project"
```

---

## Kya kya fix hoga automatically?

| Issue | Fix |
|-------|-----|
| Missing `const` widgets | Sab jagah `const` lagega |
| `ListView` without builder | `ListView.builder` mein convert |
| Objects in `build()` | `static const` pe move |
| `setState` too high | Neeche push karega |
| Provider watch too high | `ConsumerWidget` neeche banayega |
| No `RepaintBoundary` | Animations ke around lagayega |
| `Image.network` | `CachedNetworkImage` mein convert |
| Heavy startup | Lazy loading implement karega |
| No item keys | `ValueKey` add karega |
| Heavy computation | `compute()` mein move karega |

---

## Test karo
```bash
flutter run --profile
```
DevTools mein frames 16ms se neeche aane chahiye.
