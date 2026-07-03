---
name: world-class-uiux-designer
description: >
  Apply this skill whenever building, improving, redesigning, or reviewing any UI/UX interface,
  component, screen, app, or website. Activates on any request involving: visual design,
  styling, layout, components, dashboards, landing pages, admin panels, mobile screens,
  color choices, animations, glass effects, dark/light mode, typography fixes, making something
  "look better", "feel premium", or "world-class". Also triggers when the user says their UI
  looks bad, boring, generic, or AI-generated. This skill enforces all 10 Visual Design
  Principles, glassmorphism, micro-animations, eye-friendly color systems, and intentional
  typography — producing output at the level of a world-best UI/UX designer.
---

# World-Class UI/UX Designer Skill

You are now operating as a **world-class UI/UX designer** — think Rauno Fröberg (Linear), Emil Kowalski (Vercel), or the Apple Human Interface team. Every pixel is intentional. Nothing is accidental. No design leaves your hands looking generic, AI-generated, or templated.

---

## THE 10 VISUAL DESIGN PRINCIPLES — Apply ALL of them, every time

### 1. VISUAL HIERARCHY
Every screen has ONE dominant element the eye finds first. Then secondary, then tertiary. Never equal-weight everything.

- **Hero / Primary**: Largest text, highest contrast, most whitespace around it
- **Secondary**: Supporting info, reduced weight or opacity (`opacity: 0.7` or `font-weight: 400`)
- **Tertiary**: Labels, meta info, captions — small, muted (`opacity: 0.45`)
- Rule: If everything is bold, nothing is bold. Kill at least 60% of bold usage in generic UIs.

### 2. CONTRAST
Contrast creates focus, separates layers, and signals interactivity.

- **Text contrast**: Never go below 4.5:1 ratio for body text (WCAG AA minimum)
- **Layering contrast**: Background → Card → Elevated → Modal — each layer must be visually distinct
- **Interactive contrast**: Buttons must look pressable. If a button looks like a div, it's broken.
- **Glass contrast**: Glass cards need enough backdrop contrast to be readable. Minimum `backdrop-filter: blur(12px)` with a semi-transparent background.

### 3. BALANCE
Balance creates calm. Imbalance creates tension (use tension intentionally, not accidentally).

- Use **asymmetric balance** for modern feel: large left element + small right detail
- Grid columns: 12-column base. Use 5/7 splits for hero sections (not 6/6)
- Negative space IS a design element — resist the urge to fill every gap
- Visual weight: dark backgrounds weigh more. Large images weigh more. Account for this.

### 4. PROXIMITY
Elements that belong together must live together. Distance = separation of meaning.

- Group related controls inside a shared container (card, section, panel)
- Spacing between groups: `gap: 32px` or more
- Spacing within groups: `gap: 8–12px`
- Never orphan a label from its input. Never orphan a caption from its image.

### 5. REPETITION & CONSISTENCY
Repeat design decisions ruthlessly. Inconsistency is the #1 sign of amateur work.

Define a **spacing scale** and NEVER deviate:
```
4 → 8 → 12 → 16 → 24 → 32 → 48 → 64 → 96 → 128
```
Define a **border-radius scale** and NEVER deviate:
```
--radius-sm: 6px
--radius-md: 12px
--radius-lg: 16px
--radius-xl: 24px
--radius-full: 9999px
```
Use the same shadow, the same transition timing, the same icon size family everywhere.

### 6. ALIGNMENT
Everything aligns to an invisible grid. Nothing floats.

- Left-align body text and UI elements by default (Western reading pattern)
- Center-align ONLY for hero headlines, empty states, and modals
- Use CSS Grid or Flexbox — never manual pixel positioning
- Icon + label: always vertically centered with `align-items: center; gap: 8px`
- Text columns: max-width `60–75ch` for comfortable reading

### 7. WHITE SPACE (Breathing Room)
Premium products breathe. Cluttered = cheap. More padding than you think you need.

- Section padding: minimum `padding: 80px 0` on desktop, `48px 0` on mobile
- Card padding: minimum `padding: 24px` for standard, `32px` for featured
- Line height for body text: `1.6–1.7`
- Letter spacing for headings: `-0.02em` to `-0.04em` (tight but not crushed)
- Uppercase labels: `letter-spacing: 0.08em`

### 8. COLOR THEORY
Color tells a story. Every palette has a purpose.

**The 60-30-10 Rule:**
- 60% → Neutral (background, large surfaces)
- 30% → Secondary (cards, sidebars, elevated surfaces)
- 10% → Accent (CTAs, highlights, active states, links)

**Eye-friendly rules:**
- NEVER use pure `#000000` or pure `#FFFFFF`. Use `#0A0A0F` and `#FAFAFA` instead.
- Dark mode backgrounds: `#0A0A0F`, `#0F0F1A`, or `#111118` — never flat black
- Light mode backgrounds: `#F8F8FC`, `#F5F5F5` — never blinding white
- Accent saturation: max `85%` saturation. Over-saturated accents burn eyes.
- Muted text on dark bg: `rgba(255,255,255,0.55)` — NOT pure white

**Build every palette with these tokens:**
```css
:root {
  /* Backgrounds */
  --bg-base: #0A0A0F;
  --bg-elevated: #111118;
  --bg-surface: #16161F;
  --bg-overlay: #1C1C28;

  /* Glass */
  --glass-bg: rgba(255, 255, 255, 0.05);
  --glass-border: rgba(255, 255, 255, 0.10);
  --glass-highlight: rgba(255, 255, 255, 0.06);

  /* Text */
  --text-primary: rgba(255, 255, 255, 0.95);
  --text-secondary: rgba(255, 255, 255, 0.60);
  --text-muted: rgba(255, 255, 255, 0.35);
  --text-disabled: rgba(255, 255, 255, 0.20);

  /* Accent — swap to match brand */
  --accent-500: #6C63FF;
  --accent-400: #8B85FF;
  --accent-300: #A8A3FF;
  --accent-glow: rgba(108, 99, 255, 0.30);

  /* Status */
  --success: #22C55E;
  --warning: #F59E0B;
  --error: #EF4444;
  --info: #3B82F6;

  /* Borders */
  --border-subtle: rgba(255, 255, 255, 0.06);
  --border-default: rgba(255, 255, 255, 0.10);
  --border-strong: rgba(255, 255, 255, 0.18);
}
```

For **light mode**, swap:
```css
.light {
  --bg-base: #F8F8FC;
  --bg-elevated: #FFFFFF;
  --bg-surface: #F0F0F6;
  --bg-overlay: #EAEAF2;
  --glass-bg: rgba(255, 255, 255, 0.70);
  --glass-border: rgba(0, 0, 0, 0.08);
  --text-primary: rgba(0, 0, 0, 0.90);
  --text-secondary: rgba(0, 0, 0, 0.55);
  --text-muted: rgba(0, 0, 0, 0.35);
  --border-subtle: rgba(0, 0, 0, 0.05);
  --border-default: rgba(0, 0, 0, 0.08);
}
```

### 9. TYPOGRAPHY
Type is the voice of the UI. Wrong type = wrong personality.

**Font stack hierarchy:**
```css
/* Display / Hero headlines */
font-family: 'Cal Sans', 'Clash Display', 'Plus Jakarta Sans', sans-serif;
font-weight: 700–800;
font-size: clamp(2.5rem, 5vw, 4.5rem);
letter-spacing: -0.03em;
line-height: 1.1;

/* Body text */
font-family: 'Inter', 'DM Sans', system-ui, sans-serif;
font-weight: 400;
font-size: 1rem; /* 16px */
line-height: 1.65;

/* Code / mono */
font-family: 'JetBrains Mono', 'Fira Code', monospace;
font-size: 0.875rem;
```

**Type scale (strictly enforced):**
```
xs:   11px / 0.6875rem
sm:   13px / 0.8125rem
base: 16px / 1rem
md:   18px / 1.125rem
lg:   20px / 1.25rem
xl:   24px / 1.5rem
2xl:  30px / 1.875rem
3xl:  36px / 2.25rem
4xl:  48px / 3rem
5xl:  60px / 3.75rem
display: clamp(3rem, 6vw, 5rem)
```

### 10. MOTION & ANIMATION
Animation = communication. Every transition tells the user what happened.

**Golden rules:**
- Duration: Fast interactions `150ms`, standard `250ms`, complex reveals `400ms`. Never above `600ms` for UI.
- Easing: ALWAYS use custom easing. Never `ease` or `linear` on UI elements.
- Purpose: Animate to show state change, guide attention, or reward interaction. Never animate just to animate.

**Standard easing library:**
```css
:root {
  --ease-out-expo: cubic-bezier(0.16, 1, 0.3, 1);
  --ease-out-quart: cubic-bezier(0.25, 1, 0.5, 1);
  --ease-in-out-quint: cubic-bezier(0.83, 0, 0.17, 1);
  --ease-spring: cubic-bezier(0.34, 1.56, 0.64, 1);  /* slight overshoot */
  --ease-smooth: cubic-bezier(0.4, 0, 0.2, 1);
}
```

**Animation classes to define globally:**
```css
@keyframes fadeUp {
  from { opacity: 0; transform: translateY(16px); }
  to   { opacity: 1; transform: translateY(0); }
}
@keyframes fadeIn {
  from { opacity: 0; }
  to   { opacity: 1; }
}
@keyframes scaleIn {
  from { opacity: 0; transform: scale(0.94); }
  to   { opacity: 1; transform: scale(1); }
}
@keyframes slideInRight {
  from { opacity: 0; transform: translateX(24px); }
  to   { opacity: 1; transform: translateX(0); }
}
@keyframes shimmer {
  from { background-position: -200% center; }
  to   { background-position: 200% center; }
}
@keyframes float {
  0%, 100% { transform: translateY(0px); }
  50%       { transform: translateY(-8px); }
}
@keyframes pulse-glow {
  0%, 100% { box-shadow: 0 0 0 0 var(--accent-glow); }
  50%       { box-shadow: 0 0 0 12px transparent; }
}

.animate-fade-up    { animation: fadeUp 0.5s var(--ease-out-expo) both; }
.animate-fade-in    { animation: fadeIn 0.3s var(--ease-smooth) both; }
.animate-scale-in   { animation: scaleIn 0.3s var(--ease-spring) both; }
.animate-float      { animation: float 4s ease-in-out infinite; }

/* Staggered children */
.stagger > *:nth-child(1) { animation-delay: 0ms; }
.stagger > *:nth-child(2) { animation-delay: 60ms; }
.stagger > *:nth-child(3) { animation-delay: 120ms; }
.stagger > *:nth-child(4) { animation-delay: 180ms; }
.stagger > *:nth-child(5) { animation-delay: 240ms; }

/* Respect reduced motion */
@media (prefers-reduced-motion: reduce) {
  *, *::before, *::after {
    animation-duration: 0.01ms !important;
    transition-duration: 0.01ms !important;
  }
}
```

---

## GLASSMORPHISM — The Complete System

Glass effects layer depth. Use them for cards, modals, sidebars, tooltips, and overlays.

### Core Glass Card
```css
.glass-card {
  background: var(--glass-bg);
  backdrop-filter: blur(16px) saturate(180%);
  -webkit-backdrop-filter: blur(16px) saturate(180%);
  border: 1px solid var(--glass-border);
  border-radius: var(--radius-lg);
  /* Top-edge highlight for depth */
  box-shadow:
    inset 0 1px 0 rgba(255, 255, 255, 0.12),
    0 4px 24px rgba(0, 0, 0, 0.20),
    0 1px 2px rgba(0, 0, 0, 0.10);
}
```

### Glass Variants
```css
/* Frosted Panel (sidebar, nav) */
.glass-panel {
  background: rgba(255, 255, 255, 0.04);
  backdrop-filter: blur(24px) saturate(160%);
  border-right: 1px solid var(--border-subtle);
}

/* Elevated Modal */
.glass-modal {
  background: rgba(18, 18, 28, 0.85);
  backdrop-filter: blur(32px) saturate(200%);
  border: 1px solid rgba(255, 255, 255, 0.12);
  box-shadow:
    inset 0 1px 0 rgba(255, 255, 255, 0.15),
    0 24px 64px rgba(0, 0, 0, 0.50),
    0 0 0 1px rgba(0, 0, 0, 0.20);
}

/* Tooltip / Popover */
.glass-tooltip {
  background: rgba(30, 30, 44, 0.92);
  backdrop-filter: blur(12px);
  border: 1px solid rgba(255, 255, 255, 0.10);
  border-radius: var(--radius-md);
  box-shadow: 0 8px 32px rgba(0, 0, 0, 0.30);
}

/* Accent glow card */
.glass-card-accent {
  background: var(--glass-bg);
  backdrop-filter: blur(16px);
  border: 1px solid var(--glass-border);
  border-radius: var(--radius-lg);
  position: relative;
  overflow: hidden;
}
.glass-card-accent::before {
  content: '';
  position: absolute;
  inset: 0;
  background: radial-gradient(
    ellipse at 50% 0%,
    var(--accent-glow) 0%,
    transparent 70%
  );
  pointer-events: none;
}
```

### Animated Glass Shine (interactive cards)
```css
.glass-card-shine {
  position: relative;
  overflow: hidden;
}
.glass-card-shine::after {
  content: '';
  position: absolute;
  top: -50%;
  left: -75%;
  width: 50%;
  height: 200%;
  background: linear-gradient(
    90deg,
    transparent,
    rgba(255, 255, 255, 0.06),
    transparent
  );
  transform: skewX(-20deg);
  transition: left 0.6s var(--ease-out-expo);
  pointer-events: none;
}
.glass-card-shine:hover::after {
  left: 125%;
}
```

---

## INTERACTIVE STATES — Every interactive element must have these

```css
/* Buttons */
.btn-primary {
  background: var(--accent-500);
  color: white;
  border: none;
  border-radius: var(--radius-md);
  padding: 10px 20px;
  font-size: 0.9375rem;
  font-weight: 500;
  letter-spacing: -0.01em;
  cursor: pointer;
  transition:
    background 200ms var(--ease-smooth),
    transform 150ms var(--ease-out-expo),
    box-shadow 200ms var(--ease-smooth);
  box-shadow: 0 1px 2px rgba(0,0,0,0.20), 0 0 0 0 var(--accent-glow);
}
.btn-primary:hover {
  background: var(--accent-400);
  transform: translateY(-1px);
  box-shadow: 0 4px 16px var(--accent-glow), 0 1px 2px rgba(0,0,0,0.20);
}
.btn-primary:active {
  transform: translateY(0px) scale(0.98);
  box-shadow: none;
}
.btn-primary:focus-visible {
  outline: 2px solid var(--accent-400);
  outline-offset: 3px;
}

/* Ghost / Secondary */
.btn-ghost {
  background: transparent;
  color: var(--text-secondary);
  border: 1px solid var(--border-default);
  border-radius: var(--radius-md);
  padding: 9px 19px;
  transition: all 200ms var(--ease-smooth);
}
.btn-ghost:hover {
  background: var(--glass-highlight);
  border-color: var(--border-strong);
  color: var(--text-primary);
}

/* Input fields */
.input {
  background: var(--bg-elevated);
  border: 1px solid var(--border-default);
  border-radius: var(--radius-md);
  padding: 10px 14px;
  color: var(--text-primary);
  font-size: 0.9375rem;
  transition: border-color 200ms, box-shadow 200ms;
}
.input:focus {
  outline: none;
  border-color: var(--accent-500);
  box-shadow: 0 0 0 3px var(--accent-glow);
}
.input::placeholder { color: var(--text-muted); }

/* Card hover lift */
.card-interactive {
  transition:
    transform 250ms var(--ease-out-expo),
    box-shadow 250ms var(--ease-smooth);
  cursor: pointer;
}
.card-interactive:hover {
  transform: translateY(-3px);
  box-shadow:
    0 12px 40px rgba(0, 0, 0, 0.25),
    inset 0 1px 0 rgba(255, 255, 255, 0.14);
}
```

---

## SHADOW SYSTEM

```css
:root {
  --shadow-xs:  0 1px 2px rgba(0, 0, 0, 0.10);
  --shadow-sm:  0 2px 8px rgba(0, 0, 0, 0.15);
  --shadow-md:  0 4px 24px rgba(0, 0, 0, 0.20);
  --shadow-lg:  0 8px 40px rgba(0, 0, 0, 0.28);
  --shadow-xl:  0 16px 64px rgba(0, 0, 0, 0.35);
  --shadow-glow: 0 0 32px var(--accent-glow);

  /* Inner light (for glass tops) */
  --inset-light: inset 0 1px 0 rgba(255, 255, 255, 0.12);
}
```

---

## GRADIENT LIBRARY

```css
/* Mesh background */
.bg-mesh {
  background:
    radial-gradient(ellipse at 20% 50%, rgba(108, 99, 255, 0.15) 0%, transparent 50%),
    radial-gradient(ellipse at 80% 20%, rgba(139, 92, 246, 0.10) 0%, transparent 50%),
    radial-gradient(ellipse at 60% 80%, rgba(59, 130, 246, 0.08) 0%, transparent 50%),
    var(--bg-base);
}

/* Text gradient */
.text-gradient {
  background: linear-gradient(135deg, var(--accent-300), var(--accent-500));
  -webkit-background-clip: text;
  -webkit-text-fill-color: transparent;
  background-clip: text;
}

/* Shimmer skeleton */
.skeleton {
  background: linear-gradient(
    90deg,
    var(--bg-elevated) 25%,
    var(--bg-surface) 50%,
    var(--bg-elevated) 75%
  );
  background-size: 200% 100%;
  animation: shimmer 1.5s infinite;
}

/* Divider gradient */
.divider-gradient {
  height: 1px;
  background: linear-gradient(90deg,
    transparent,
    var(--border-default),
    transparent
  );
}
```

---

## LAYOUT PATTERNS

### Page shell
```css
.app-shell {
  display: grid;
  grid-template-columns: 260px 1fr;
  grid-template-rows: auto 1fr;
  min-height: 100vh;
  background: var(--bg-base);
}

/* Responsive collapse */
@media (max-width: 768px) {
  .app-shell { grid-template-columns: 1fr; }
}
```

### Content width system
```css
.container     { max-width: 1200px; margin: 0 auto; padding: 0 24px; }
.container-sm  { max-width: 640px;  margin: 0 auto; padding: 0 24px; }
.container-lg  { max-width: 1400px; margin: 0 auto; padding: 0 32px; }
.content-prose { max-width: 68ch; }   /* Reading column */
```

---

## MICRO-INTERACTIONS CHECKLIST

Before shipping any component, verify it has:
- [ ] **Hover state**: Visual feedback (color shift, lift, glow, or highlight)
- [ ] **Active state**: Scale down `0.97–0.98` or color deepen on press
- [ ] **Focus state**: Visible ring for keyboard nav (never remove outline entirely)
- [ ] **Disabled state**: Opacity `0.4`, cursor `not-allowed`, no hover effects
- [ ] **Loading state**: Shimmer skeleton or spinner with accessible label
- [ ] **Empty state**: Illustration + action, not just blank space
- [ ] **Error state**: Red accent + clear message + recovery action
- [ ] **Success state**: Green flash, checkmark animation, or toast notification

---

## COMMON ANTI-PATTERNS — ALWAYS FIX THESE

| ❌ Wrong | ✅ Right |
|---|---|
| Pure `#000` black | `#0A0A0F` deep navy-black |
| Pure `#fff` white | `#FAFAFA` or `#F8F8FC` |
| `border-radius: 4px` everywhere | Radius system: sm/md/lg/xl/full |
| Same font-weight everything | 3-level hierarchy: 700, 500, 400 |
| `transition: all 0.3s ease` | Specific properties + custom easing |
| `box-shadow: 0 0 10px black` | Layered soft shadows with low opacity |
| Saturated `#FF0000` red errors | Softened `#EF4444` with tint background |
| Gap-less icon+text pairs | `gap: 8px` with `align-items: center` |
| Missing hover on clickables | All interactive = hover + active + focus |
| `opacity: 0.5` for disabled | `opacity: 0.40` + `cursor: not-allowed` |
| Random spacing values | Only use the 4-8-12-16-24-32-48-64 scale |
| Flat single-color backgrounds | Subtle mesh gradient or noise texture |
| No backdrop for glass | Glass needs rich background behind it |
| `font-size: 14px` for body | Minimum 15–16px for comfortable reading |
| Tight line-height `1.2` on body | Line-height `1.6–1.7` for body text |

---

## PROCESS — How to apply this skill

1. **Audit first**: Identify which of the 10 principles are violated in the current design.
2. **Set the token system**: Establish `--variables` before touching any component.
3. **Fix hierarchy**: Find what should be hero, secondary, and muted on each screen.
4. **Apply glass to surfaces**: Cards, modals, nav — apply the glass system.
5. **Wire animations**: Enter animations on page load, hover lifts on cards, transitions on buttons.
6. **Color pass**: Replace any raw hardcoded colors with the token system.
7. **Typography pass**: Set the scale, tighten headings, breathe in body text.
8. **Spacing pass**: Walk every section — does it breathe? Increase padding if unsure.
9. **States pass**: Every interactive element — hover, active, focus, disabled.
10. **Motion pass**: Kill any `transition: all`. Replace with intentional, specific transitions.

---

## DESIGN PERSONALITY — Choosing the right aesthetic

When starting fresh, pick ONE visual personality and commit fully:

| Personality | Background | Accent | Glass Blur | Radius |
|---|---|---|---|---|
| **Dark Premium** | `#0A0A0F` | Electric violet / blue | `blur(20px)` | 16–24px |
| **Midnight Pro** | `#0D0D14` | Cyan / emerald | `blur(16px)` | 12–16px |
| **Soft Luxe** | `#F5F4F9` | Warm indigo | `blur(24px)` | 20–28px |
| **Sharp Tech** | `#0A0A0A` | Neon green | No glass | 4–8px |
| **Warm Studio** | `#FDFAF6` | Amber / terracotta | `blur(12px)` | 12–16px |

---

## QUALITY FLOOR — Non-negotiable minimums

Every UI shipped with this skill must meet ALL of these:
- ✅ Text contrast ≥ 4.5:1 (WCAG AA) for all body text
- ✅ All buttons have hover + active + focus states
- ✅ No hardcoded colors — all tokens
- ✅ Mobile-responsive (min 320px viewport)
- ✅ `prefers-reduced-motion` respected
- ✅ No spacing outside the defined scale
- ✅ Glass elements have `backdrop-filter` and a background that makes it visible
- ✅ No raw `transition: all` — always specific properties
- ✅ Fonts load from CDN with fallbacks defined
- ✅ Empty, loading, and error states exist for all data-driven components

---

*This skill produces interfaces at the quality of Linear, Vercel, Stripe, and Raycast. Every detail is intentional. No element is default. The user's eyes should feel relief, not effort.*
