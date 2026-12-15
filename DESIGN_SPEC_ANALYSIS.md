# Hostel Manage — iOS Premium Prototype: Design & Structure Spec

Source analyzed: `hostel-manage-ios-premium-prototype.html` (2234 lines, single-file HTML/CSS/JS).
This document is the single source of truth for a pixel-perfect Flutter reimplementation. All values are pulled literally from the source — no paraphrasing of hex codes, px, ms, or cubic-bezier values.

---

## 1. Design Tokens

All tokens are CSS custom properties defined in `:root` (light) and overridden in `[data-theme="dark"]`.

### 1.1 Color tokens

| Token | Light | Dark |
|---|---|---|
| `--primary` | `#B4461A` | `#F2956A` |
| `--primary-strong` | `#8F3714` | `#F7B08E` |
| `--primary-btn` | `#BF4E1E` | `#C4531F` |
| `--primary-soft` | `#FCE9DC` | `rgba(242,149,106,.15)` |
| `--primary-ink` | `#8F3714` | `#F7B08E` |
| `--peach` | `#FFE9DA` | `#3A251A` |
| `--peach-2` | `#FFDCC4` | `#4A2E1F` |
| `--butter` | `#FFF3D6` | `#3A2F18` |
| `--mint` | `#E3F4EA` | `#1C3326` |
| `--sky` | `#E6F0F7` | `#1B2C38` |
| `--blush` | `#FBE7EC` | `#3A2026` |
| `--lilac` | `#F1E9F6` | `#30233A` |
| `--blue` | `#2F6690` | `#9CC3E0` |
| `--blue-soft` | `#E6F0F7` | `rgba(110,160,200,.15)` |
| `--navy` | `#2B1D14` | `#F6EEE6` |
| `--navy-2` | `#3B2A1F` | `#E9DCCF` |
| `--bg` | `#FBF6F0` | `#16110D` |
| `--card` | `#FFFFFF` | `#211913` |
| `--card-2` | `#FDF8F3` | `#29201A` |
| `--sunken` | `#F4ECE2` | `#1C1511` |
| `--text` | `#2B1D14` | `#F6EEE6` |
| `--text-2` | `#6B5A4E` | `#C4B4A6` |
| `--text-3` | `#8C7A6C` | `#A08E80` |
| `--border` | `#EBDFD2` | `#3B2F26` |
| `--hair` | `rgba(90,55,25,.08)` | `rgba(255,235,215,.08)` |
| `--success` | `#1E7149` | `#7DD3A0` |
| `--success-fill` | `#3FA36B` | (not redefined; stays `#3FA36B`) |
| `--success-soft` | `#E3F4EA` | `rgba(63,163,107,.16)` |
| `--warning` | `#9A520A` | `#F6C46E` |
| `--warning-fill` | `#EFA43A` | (not redefined) |
| `--warning-soft` | `#FFF1D9` | `rgba(239,164,58,.15)` |
| `--danger` | `#B42318` | `#F59A90` |
| `--danger-fill` | `#E0574D` | (not redefined) |
| `--danger-soft` | `#FDEBE8` | `rgba(224,87,77,.16)` |
| `--info` | `#2F6690` | `#9CC3E0` |
| `--info-soft` | `#E6F0F7` | `rgba(110,160,200,.15)` |
| `--violet` | `#7F3F70` | `#E0A9D3` |
| `--violet-soft` | `#F6E8F2` | `rgba(180,100,160,.16)` |
| `--teal` | `#1F6F69` | `#7FD6CC` |
| `--teal-soft` | `#E2F3F1` | `rgba(40,150,140,.16)` |
| `--tabbar-bg` | `rgba(255,255,255,.9)` | `rgba(33,25,19,.92)` |
| `--glass` | `rgba(255,255,255,.7)` | `rgba(255,235,215,.09)` |
| `--overlay` | `rgba(43,29,20,.36)` | `rgba(0,0,0,.55)` |
| `color-scheme` | `light` | `dark` |

Avatar palette (`.av-0`…`.av-7`, fixed per-user hash, not theme tokens but theme-aware):

| Class | Light bg / text | Dark bg / text |
|---|---|---|
| `.av-0` | `#FCE3D3` / `#8F3714` | `#5A2E1B` / `#FCE3D3` |
| `.av-1` | `#E2EEF6` / `#2F5A7D` | `#23415A` / `#E2EEF6` |
| `.av-2` | `#DFF1E6` / `#1E6B44` | `#1D4A33` / `#DFF1E6` |
| `.av-3` | `#FFEBC7` / `#86500F` | `#5A3E12` / `#FFEBC7` |
| `.av-4` | `#F9E1E7` / `#8C2F47` | `#5A2333` / `#F9E1E7` |
| `.av-5` | `#EEE3F4` / `#6A3A7E` | `#45284F` / `#EEE3F4` |
| `.av-6` | `#DDF1EE` / `#1E6660` | `#1D4A46` / `#DDF1EE` |
| `.av-7` | `#F6E6DA` / `#7A4A2A` | `#4F3322` / `#F6E6DA` |

Swipe-action background colors (fixed, not theme tokens): `.sa-blue #2F6690`, `.sa-amber #C9771C`, `.sa-green #2E8A57`, `.sa-red #C2362B`, `.sa-slate #7A685B`.

Chart bar colors (inline, not tokens): pending/overdue stack segments use `#EFA43A` (amber) and `#E0574D` (red) literally rather than via var().

### 1.2 Radii

| Token | Value |
|---|---|
| `--r-xs` | `10px` |
| `--r-sm` | `14px` |
| `--r-md` | `18px` |
| `--r-lg` | `24px` |
| `--r-xl` | `28px` |
| `--r-2xl` | `34px` |

Other radii used ad hoc (not tokenized): `999px` (pill/full), `30px` (`.bed-plan`, `.sheet` desktop, `.receipt`, `.dialog`), `20px` (`.field`, `.upload`), `22px` (`.bed-slot`, `.upload`, `.ch-opt`), `17px` (`.logo`).

### 1.3 Shadows

| Token | Light | Dark |
|---|---|---|
| `--sh-1` | `0 2px 10px -4px rgba(110,65,30,.10), 0 0 0 1px rgba(110,65,30,.045)` | `0 0 0 1px rgba(255,235,215,.06)` |
| `--sh-2` | `0 14px 34px -14px rgba(110,65,30,.22), 0 0 0 1px rgba(110,65,30,.05)` | `0 14px 30px -12px rgba(0,0,0,.6), 0 0 0 1px rgba(255,235,215,.07)` |
| `--sh-3` | `0 28px 60px -22px rgba(70,40,20,.35)` | (not redefined; stays as light value) |

Component-specific shadows (not tokens): `.btn-primary` → `0 10px 22px -10px rgba(191,78,30,.65)`; `.hero` → `0 18px 40px -22px rgba(191,78,30,.45)`; `#tabbar` → `0 14px 34px -12px rgba(110,65,30,.28), 0 0 0 1px var(--hair)`; `.logo` → `0 10px 24px -10px rgba(191,78,30,.75), inset 0 1px 0 rgba(255,255,255,.3)`; device frame (`body.framed .device`) → `0 0 0 11px #1E1712, 0 0 0 13px #4A3A2E, 0 50px 100px -30px rgba(70,40,20,.45)`.

### 1.4 Fonts

| Token | Value |
|---|---|
| `--font` | `"Nunito", ui-rounded, "SF Pro Rounded", -apple-system, BlinkMacSystemFont, "Segoe UI", system-ui, sans-serif` |
| `--font-d` | same stack (used for display/heading text — large titles, money figures, brand name, splash) |

Loaded weights (Google Fonts): Nunito 400, 500, 600, 700, 800, 900.
Base body: `font-size:15px; line-height:1.45`.

### 1.5 Easing curves

| Token | Value | Used for |
|---|---|---|
| `--ease` | `cubic-bezier(.2,.8,.2,1)` | general fades, color/background transitions, bar/ring growth, chart draws |
| `--spring` | `cubic-bezier(.32,.72,0,1)` | screen push/pop, sheet/dialog show, tab pill slide, toggle thumb, segmented pill, toast in |

### 1.6 Spacing / layout tokens

| Token | Value |
|---|---|
| `--sat` | `max(env(safe-area-inset-top), 14px)` (status-bar-safe top padding) |
| `--sab` | `max(env(safe-area-inset-bottom), 10px)` (home-indicator-safe bottom padding) |

Gap utility classes: `.gap4/6/8/10/12/16` map to `4px/6px/8px/10px/12px/16px`. Margin-top utilities: `.mt4/8/12/16/20/24`.

### 1.7 Responsive breakpoints

- `@media (min-width:760px)`: `#app .content` and `.sheet` capped to `max-width:760px`/`560px` and centered; `#tabbar` capped to `max-width:520px`.
- `@media (max-width:360px)`: shrinks `.large-title` to 27px, `.money-xl` to 26px, `.auth h1` to 28px, `#tabbar button` font to 9.5px, tabbar insets to 8px, `.dash-head .name` to 23px.
- `@media (min-width:600px)`: `.qa-grid` → 6 cols, `.fin-grid` → 4 cols, `.room-grid` → 3 cols (all `!important`).
- `@media (prefers-reduced-motion: reduce)` and manual `body.reduce-motion` class: forces all animation/transition durations to `.01ms`.

### 1.8 Device-frame chrome (prototype-only, not app UI)

`body.framed` simulates an iPhone frame for desktop preview: 390×844 device, 56px corner radius, fake island/statusbar/home-indicator. Not part of the real app and can be ignored for the Flutter port except as a reference for safe-area sizing (`--sat`/`--sab`).

---

## 2. Typography

| Class | Font-family | Size | Weight | Letter-spacing | Line-height | Notes |
|---|---|---|---|---|---|---|
| `.large-title` | `--font-d` | 30px (27px <360px) | 800 | -.02em | 1.12 | Screen big titles |
| `.subtitle` | inherit | 14px | 400 | — | — | `color:var(--text-2)` |
| `.h-sec h3` | inherit | 19px | 800 | -.015em | — | Section headers |
| `.h-sec .link` | inherit | 14px | 600 | — | — | `color:var(--primary)` |
| `.label` | inherit | 12px | 800 | .06em | — | uppercase, `color:var(--text-2)` |
| `.money-xl` | `--font-d` | 30px (26px <360px) | 800 | -.02em | 1.1 | Big currency figures |
| `.money-l` | inherit | 20px | 700 | -.02em | — | Secondary currency figures |
| `.small` | inherit | 13px | — | — | — | |
| `.xs` | inherit | 12px | — | — | — | |
| `.w6` / `.w7` | inherit | — | 600 / 700 | — | — | weight utilities |
| body | `--font` | 15px | 400 | — | 1.45 | base |
| `.brand .bn` | `--font-d` | 19px | 750 | -.02em | 1.1 | logo wordmark |
| `.brand .bt` | inherit | 11.5px | 600 | .06em | — | uppercase tagline |
| `.auth h1` | `--font-d` | 32px (28px <360px) | 780 | -.03em | 1.1 | login/otp/register headlines |
| `.auth .lead` | inherit | 15.5px | 400 | — | — | `color:var(--text-2)`, max-width 330px |
| `.dash-head .greet` | inherit | 15px | 600 | — | — | `color:var(--text-2)` |
| `.dash-head .name` | `--font-d` | 28px (23px <360px) | 900 | -.02em | 1.1 | dashboard owner name |
| `.splash .sname` | `--font-d` | 22px | 750 | -.02em | — | splash brand text |
| `.li .li-title` | inherit | 15px | 700 | — | 1.3 | list-row title |
| `.li .li-sub` | inherit | 13px | 400 | — | 1.35 | `color:var(--text-2)` |
| `.badge` | inherit | 11.5px | 650 | .01em | — | |
| `.chip` | inherit | 13.5px | 600 | — | — | |
| `.btn` | inherit | 16px | 750 | — | — | `.btn.sm`=14px/40px height, `.btn.md`=15px/48px height |
| `.field input/select/textarea` | inherit | 16px | — | — | — | |
| `.phone-field input` | inherit | 18px | 600 | .04em | — | |
| `.otp-boxes input` | inherit | 24px | 700 | — | — | centered |
| `.hero .hv` | inherit | 20px | 800 | -.01em | — | |
| `.hero .hk` | inherit | 12.5px | 600 | — | — | `color:var(--text-2)` |
| `.fin-tile` number (`.num`, 44px variants on home) | inherit | varies (28–44px contextually) | 800 | — | — | |
| `.sheet .sh-head h3` | inherit | 19px | 700 | -.015em | — | |
| `.dialog h3` | inherit | 18px | — | — | — | |
| `.dialog p` | inherit | 14.5px | — | — | — | `color:var(--text-2)` |
| `.toast` | inherit | 14px | 550 | — | — | |
| `.empty h4` | inherit | 17px | — | — | — | |
| `.empty p` | inherit | 14px | — | — | — | max-width 280px |
| `.menu-day` | inherit | 12px | 600 | — | — | `b` child = 18px |
| `#tabbar button` | inherit | 10.5px (9.5px <360px) | 600 | — | — | |
| `.status-steps .ss` | inherit | 11.5px | 600 | — | — | |
| `.cc` (phone country code) | inherit | 16px | 600 | — | — | |

---

## 3. Component CSS Specs

### 3.1 Cards & lists
- `.card` — `background:var(--card)`, `border-radius:var(--r-lg)` (24px), `box-shadow:var(--sh-1)`, bg-color transition `.3s var(--ease)`. `.card.pad` adds `padding:16px`.
- `.pressable` — `transition:transform .14s var(--ease), background-color .14s`; `:active{transform:scale(.975)}`.
- `.list` — same bg/radius/shadow as `.card`, `overflow:hidden` (clips row dividers to rounded corners).
- `.li` — flex row, `gap:12px`, `padding:12px 14px`, `min-height:60px`, `background:var(--card)`, active-state bg `var(--card-2)`, divider via `::before` pseudo-element (`left:66px` inset to clear avatar/tile, 1px `var(--hair)`). `.li.compact` → `min-height:52px, padding:10px 14px`. `.li.plain` dividers inset to `left:14px` instead of 66px.
- `.tile` — 42px circle (`.sm`=36px, `.lg`=52px), 8 color variants `t-indigo/t-blue/t-green/t-amber/t-red/t-violet/t-teal/t-slate` pairing a `*-soft` background with the matching ink color.
- `.avatar` — 42px circle (`.sm`=34px/12.5px font, `.lg`=76px/26px font), font-weight 700, initials-based, 8 `av-0..7` color classes (see §1.1).

### 3.2 Badges
- `.badge` — inline-flex, `height:22px`, `padding:0 8px`, `border-radius:999px`, `font-size:11.5px/650`. 7 color variants (`b-green/b-amber/b-red/b-blue/b-indigo/b-slate/b-violet`) each pairing a `*-soft` bg with the matching text color.
- `.concept` — dashed-border (`1px dashed var(--text-3)`) transparent badge, `height:20px/font-size:10.5px`, used to flag "proposed module" screens (Expenses, Deposits, Maintenance).

### 3.3 Buttons
- `.btn` — `height:54px`, `padding:0 22px`, `border-radius:999px`, `font-weight:750/16px`; `:active{transform:scale(.97)}`; `[disabled]{opacity:.45}`.
  - `.btn-primary` — bg `var(--primary-btn)`, white text, shadow `0 10px 22px -10px rgba(191,78,30,.65)`.
  - `.btn-dark` — bg `var(--navy)` / white text (inverted in dark theme: bg `#F6EEE6`/text `#2B1D14`).
  - `.btn-soft` — bg `var(--primary-soft)`, text `var(--primary)`.
  - `.btn-ghost` — bg `var(--card)`, text `var(--text)`, shadow `var(--sh-1)`.
  - `.btn-danger` — bg `var(--danger-soft)`, text `var(--danger)`.
  - `.btn-danger-solid` — bg `#C2362B`, white text.
  - `.btn-success` — bg `#1E7149`, white text.
  - Size variants: `.btn.sm` = 40px height/14px font; `.btn.md` = 48px height/15px font; default is effectively "lg" at 54px/16px.
  - `.btn .spinner` — 20px circle, `2.5px` border, white top-border spin, `.7s linear infinite` (keyframe `spin`: `to{transform:rotate(360deg)}`).
  - `.btn-row` — flex row `gap:10px`, children `flex:1`.
- `.sticky-foot` — absolute bottom bar, `padding:12px 16px calc(var(--sab)+12px)`, gradient fade background (`linear-gradient(to top, var(--bg) 70%, transparent)`), `z-index:15`, inner content capped `max-width:760px`.
- `.icon-btn` — 44×44px circle, `transition:background-color .15s, transform .15s`; `:active{transform:scale(.92); background:var(--sunken)}`; `.filled` variant adds `background:var(--card); box-shadow:var(--sh-1)`.
- `.back-btn` — 44px height row, chevron + label, `color:var(--primary)/font-weight:500/16px`; `:active{opacity:.6}`.

### 3.4 Chips & segmented controls
- `.seg` — CSS-grid auto-column track (`grid-auto-flow:column`), `background:var(--sunken)`, `padding:4px`, pill radius. Buttons 38px height/13.5px/700, inactive `color:var(--text-2)`, active `.on{color:var(--text)}`. Sliding highlight `.seg-pill` (absolute, `top/bottom:4px`, `background:var(--card)`, shadow `0 2px 6px rgba(90,55,25,.14)`, `transition:transform .28s var(--spring), width .28s var(--spring)`); dark theme `.seg-pill` bg `#3A2D24`.
- `.chips` — horizontal scroll row, `gap:8px`, scrollbar hidden.
- `.chip` — 36px height, `padding:0 14px`, bg `var(--card)`, shadow `var(--sh-1)`, `13.5px/600`. `.on` state → bg `var(--primary-btn)`, white text, shadow `0 6px 14px -8px rgba(191,78,30,.7)`. Optional `.cnt` count-pill (20px, `var(--sunken)` bg) inside.

### 3.5 Forms
- `.field` — floating-label pattern; `background:var(--card)`, `border-radius:20px`, `box-shadow:var(--sh-1)`. Input padding `27px 16px 9px` (room reserved for floated label at `top:8px/12px/600`). `:focus-within` → `box-shadow:0 0 0 2px var(--primary)`. `.err` → `box-shadow:0 0 0 1.5px var(--danger-fill)`. `.has-icon` shifts input/label padding to 44px left for a leading icon (`.f-ic`). `.f-suffix` for trailing content (e.g. currency/unit).
- `.f-err` — red text row with alert icon, 13px/500, margin `6px 4px 0`.
- `.select-btn` — same visual padding as a field but renders as a button that opens a sheet/picker; `.placeholder` state uses `var(--text-3)`.
- `.toggle` (iOS switch) — 51×31px track; `.tr` (track) bg `#E2D6C9` (dark `#4A3B30`) → `#3FA36B` when checked; `.th` (thumb) 27px circle, `translateX(20px)` when checked, `transition:transform .25s var(--spring)`.
- `.check-row` / `.cbox` — 22px rounded-7px checkbox (or `.radio` = circle), checked state bg/border `var(--primary-btn)`, inner checkmark icon fades/scales in (`opacity 0→1, scale .5→1`, `.15s`).
- `.upload` — dashed border (`1.5px dashed var(--text-3)`), `border-radius:22px`, `padding:18px`; `.done` state → solid success border + `var(--success-soft)` bg.
- `.stepper` (onboarding progress, NOT the +/- numeric stepper) — flex row of 4px-tall bar segments; active segment animates width via `grow` keyframe (`scaleX(0)→1`, `.35s var(--ease)`).
- `.phone-field` — pill-shaped compound input, 60px height, `.cc` country-code segment separated by `1px solid var(--border)`.
- `.otp-boxes` — 6-column grid, each box 58px height/24px font/700, centered; `.err`/`.ok` states tint all boxes' shadow red/green.
- `.channel` / `.ch-opt` — 2-col grid of 62px-min-height selectable cards, `.on` state → `box-shadow:0 0 0 2px var(--primary-btn)` + `var(--primary-soft)` bg, plus a filled radio-dot indicator.

### 3.6 Tab bar
- `#tabbar` — floating pill bar, `left/right:14px`, `height:68px`, pill radius, `background:var(--tabbar-bg)` with `backdrop-filter:saturate(1.8) blur(18px)`, 5-column grid, `padding:6px`. `.hidden` state slides down `translateY(140%)` + fades out (`.3s var(--spring)` transform, `.2s` opacity).
- `.t-pill` — sliding active-tab highlight, absolute inset `top/bottom:6px, left:6px`, `background:var(--primary-soft)`, `transition:transform .35s var(--spring)`.
- Tab buttons — icon scales to `1.06` + lifts `-1px` when active (`.25s var(--spring)`), scales to `.88` on press.
- `.t-badge` — 16px pill badge top-right of center, red fill, white 10px/700 text.

### 3.7 Sheets, dialogs, toasts
- `.sheet` — bottom sheet, `border-radius:34px 34px 0 0` (28px on desktop where it's centered/floating with `bottom:24px`), `max-height:92%`, `box-shadow:var(--sh-3)`, `transform:translateY(100%)→none` on `.show`, `transition:.38s var(--spring)`.
- `.dialog` — centered modal, `width:min(320px,86%)`, `border-radius:30px`, starts `scale(.96)/opacity:0/translate(-50%,-46%)`, show state `scale(1)/opacity:1/translate(-50%,-50%)`, `transition:.24s var(--spring)`.
- `.scrim` — full-bleed overlay, `background:var(--overlay)`, fades `opacity 0→1` over `.3s var(--ease)`.
- `.toast` — pill, dark bg (`#2B1D14`, inverted in dark theme to `#F6EEE6`/dark text), `14px/550`, enter animation `toastIn .32s var(--spring)` (`translateY(-16px) scale(.96) → none`), exit `toastOut .22s var(--ease)` (fades + `translateY(-10px)`).
- `.check-anim` (success checkmark) — SVG circle + path, both stroke-drawn via `stroke-dasharray/dashoffset` animated by shared `draw` keyframe: circle `.5s .05s var(--ease)`, checkmark path `.35s .4s var(--ease)` (starts after circle finishes).

### 3.8 Swipe rows
- `.swipe` — overflow-hidden wrapper; `.sw-actions` absolutely positioned right-side action buttons, each `76px` wide, colored per `sa-*` class; `.sw-front` (the visible row content) uses `touch-action:pan-y` and `transition:transform .3s var(--spring)` (disabled mid-drag via `.dragging` class).

### 3.9 Skeletons / pull-to-refresh
- `.sk` — shimmering gradient placeholder, `background-size:200% 100%`, `animation:shimmer 1.1s linear infinite` (background-position sweeps 200%→-200%).
- `.ptr` (pull-to-refresh spinner) — 36px circle, appears via `opacity:0→1 / translateY(-30px) scale(.6) → none`; `.spin` state spins the inner icon `.8s linear infinite`.

### 3.10 Dashboard-specific
- `.hero` — gradient card (`linear-gradient(155deg, var(--peach), var(--peach-2))`), 30px radius, decorative blurred circle (`.h-grid`).
- `.ring` (donut/progress ring) — 96px SVG, rotated -90deg so progress starts at 12 o'clock; `circle{transition:stroke-dashoffset 1.1s var(--ease)}` animates the fill on mount (`animateRings()` in JS).
- `.bar` / `.stackbar` — flat progress bars; fill `<i>` elements animate in via shared `grow` keyframe (`scaleX(0→1)`, transform-origin left, `.9s var(--ease)` for `.bar`, same for `.stackbar i`).
- `.fin-tile` / `.qa` — 24px-radius stat/action cards; `.qa .tile` scales to `.88` on press (spring).
- `.chart-card` + `.cbar`/`.cbar-grow`/`.cline` — SVG bar/line charts; bars grow from baseline via `barUp` keyframe (`scaleY(0→1)`, `transform-box:fill-box`, `transform-origin:bottom`, `.8s var(--ease)`); lines draw via the same `draw` dasharray technique (`stroke-dasharray:900`, `1.2s var(--ease)`).
- `.chart-tip` — floating tooltip on chart tap/scrub, dark pill, `opacity` toggled via `.show` class, `.15s` transition.

### 3.11 Rooms
- `.bed` — 22px circle (occupied/vacant/notice/maintenance tones: `.occ` solid primary, `.vac` dashed success border, `.ntc` solid warning, `.mnt` diagonal-stripe pattern via `repeating-linear-gradient`).
- `.bed-plan` — 2-col grid of `.bed-slot` cards (22px radius, min-height 118px), with a decorative `.plan-door` notch at the bottom center.
- `.room-card` — 24px-radius card showing a bed-icon row + occupancy/price summary.

### 3.12 Auth-specific
- `.auth-bg` / `.orb` — decorative blurred circles behind the login hero, fade/scale in via `orbIn` keyframe (`.8 scale→1, opacity 0→1`, `1.2s .1s var(--ease)`).
- `.logo` — 48px rounded-17px square, gradient `linear-gradient(150deg,#E2733C,#B4461A)`, inset highlight.
- `.splash` — full-screen cover, logo pops in (`splashIn`: `scale(.6)→1`, `.7s var(--spring)`), name fades in after a delay (`fadeIn .5s .25s var(--ease)`).
- `.shake` — form-error feedback, `20%/60%{translateX(-6px)} 40%/80%{translateX(6px)}` over `.4s`.

### 3.13 Misc interactive
- `.accordion` — CSS grid-rows trick for height animation: `.acc-body{grid-template-rows:0fr}` → `.open .acc-body{grid-template-rows:1fr}`, `.3s var(--ease)`, inner `> div{overflow:hidden}` clips content; chevron rotates 180deg (`.25s var(--ease)`).
- `.stagger > *` — list entrance stagger: each child fades in (`fadeIn .38s var(--ease)`) with incremental `animation-delay` (0, .03s, .06s, .09s, .12s, .15s, then `.18s` for 7th+ via `:nth-child(n+7)`).
- `.theme-fade *` — global override forcing all elements to cross-fade `background-color/color/border-color` over `.3s var(--ease)` during a light/dark theme switch.
- `.offline-bar` — floating pill banner (demo "simulate offline" toggle in Settings), same `toastIn` entrance as toasts.

---

## 4. Animation Inventory (all `@keyframes`)

| Keyframe | Definition | Duration/Easing (as applied) | Trigger |
|---|---|---|---|
| `pushIn` | `from{translateX(100%)} to{none}` | `.34s var(--spring)` via `.screen.enter` | New screen pushed onto nav stack (`push()`) |
| `pushOut` | `from{none} to{translateX(100%)}` | `.3s var(--spring)` via `.screen.leave` | Screen popped off stack (`pop()`) |
| `underOut` | `from{none} to{translateX(-28%); filter:brightness(.96)}` | `.34s var(--spring)` via `.screen.under` | Previous screen dims/shifts left when a new one pushes over it |
| `underIn` | `from{translateX(-28%)} to{none}` | `.3s var(--spring)` via `.screen.under-back` | Previous screen returns to front on pop |
| `fadeIn` | `from{opacity:0; translateY(6px)} to{opacity:1; none}` | `.22s var(--ease)` via `.screen.fade`; also reused for `.count-in`, `.stagger > *` | Tab switch (cross-fade, not push/pop); generic content entrance |
| `spin` | `to{rotate(360deg)}` | `.7s linear infinite` (`.btn .spinner`); `.8s linear infinite` (`.ptr.spin .ic`) | Loading spinners |
| `grow` | `from{scaleX(0)} to{none}` | `.35s var(--ease)` (`.stepper span.on::after`); `.9s var(--ease)` (`.bar > i`, `.stackbar i`) | Progress bar / stepper fill on render |
| `toastIn` | `from{opacity:0; translateY(-16px) scale(.96)} to{opacity:1; none}` | `.32s var(--spring)` | Toast appears (also `.offline-bar`) |
| `toastOut` | `to{opacity:0; translateY(-10px)}` | `.22s var(--ease)` via `.toast.out` | Toast auto-dismiss (after 2400ms) |
| `draw` | `to{stroke-dashoffset:0}` | `.5s .05s var(--ease)` (success circle); `.35s .4s var(--ease)` (success checkmark path); `1.2s var(--ease)` (`.cline` chart line) | Success-sheet checkmark draw-in; line-chart draw-in |
| `shimmer` | `from{bg-position:200% 0} to{bg-position:-200% 0}` | `1.1s linear infinite` | Skeleton loading placeholders |
| `barUp` | `from{scaleY(0)} to{none}` | `.8s var(--ease)` | Bar-chart bars growing in on render |
| `splashIn` | `from{scale(.6);opacity:0} to{none;opacity:1}` | `.7s var(--spring)` | App splash screen logo entrance |
| `orbIn` | `from{opacity:0; scale(.8) translateY(10px)} to{opacity:1;none}` | `1.2s .1s var(--ease)` | Login-screen decorative background orbs |
| `shake` | `20%,60%{translateX(-6px)} 40%,80%{translateX(6px)}` | `.4s` (default ease) | Invalid form submission (phone field, OTP boxes) |

### Notable non-keyframe transitions (durations/easings worth preserving in Flutter)
- Screen/app background color: `.3s var(--ease)` (theme switch cross-fade, also applied per-screen and on `#app`).
- Topbar solid/transparent switch: `background-color .2s, box-shadow .2s` (scroll-triggered).
- `.pressable:active`: `transform .14s var(--ease)` scale to `.975`.
- `.btn:active`: `transform .14s var(--ease)` scale to `.97`.
- Icon-button press: `background-color .15s, transform .15s`, scale `.92`.
- Toggle thumb slide: `transform .25s var(--spring)`.
- Segmented pill slide: `transform .28s var(--spring), width .28s var(--spring)`.
- Tab pill slide: `transform .35s var(--spring)`.
- Sheet/dialog show: `.38s var(--spring)` / `.24s var(--spring)` respectively.
- Ring progress fill: `stroke-dashoffset 1.1s var(--ease)`.
- Accordion expand/collapse: `grid-template-rows .3s var(--ease)`, chevron rotate `.25s var(--ease)`.
- Swipe row drag release snap-back: `transform .3s var(--spring)` (disabled live during drag via `.dragging`).

---

## 5. Screen Inventory

All screens are keyed in a `SCREENS` registry object (`SCREENS.<name> = { render(params){ return {...} }, after(el,params,entry){...} }`). The router calls `.render()` to get a definition object consumed by `renderEntry()`/`shellHTML()`.

Legend: **Tab** = reachable as one of the 5 bottom-tab roots. **TB** = has standard topbar scroll-chrome. **Tabbar** = bottom tab bar visible. **Sticky** = has a sticky footer bar. **Large** = uses the big scrollable `.large-title` header (vs. compact nav-bar title).

| Screen (SCREENS key) | Tab | Tabbar | Large | Sticky | Purpose |
|---|---|---|---|---|---|
| `login` | — | no (raw) | — | — | Phone-number entry to request OTP |
| `otp` | — | no (raw) | — | — | 6-digit OTP verification |
| `register` | — | no | yes | yes | 3-step hostel onboarding wizard |
| `home` | ✅ | yes | no (flush) | — | Main dashboard: rent collection, occupancy, quick actions, trends |
| `tenants` | ✅ | yes | yes | — | Tenant list with search/filter/sort |
| `tenant` | — | no | no | — | Tenant profile detail (tabs: Overview/Payments/Documents) |
| `tenantForm` | — | no | yes* | yes | Add/edit tenant (4-section form) |
| `payments` | ✅ | yes | yes | — | Rent-collection dashboard + payment list |
| `paymentDetail` | — | no | no | — | Single payment receipt |
| `search` | — | no | no | — | Global search (tenants/rooms/complaints/payments) |
| `notifications` | — | no | yes | — | Notification inbox |
| `activity` | — | no | yes | — | Chronological activity/audit log |
| `ops` | ✅ | yes | yes | — | Operations hub (gate pass/complaints/mess/staff launcher) |
| `gatepass` | — | no | yes | — | Gate pass request queue (filterable) |
| `gatepassDetail` | — | no | no | — | Single gate pass detail/approval |
| `complaints` | — | no | yes | — | Complaint list (filterable) |
| `complaintDetail` | — | no | no | — | Complaint detail + status workflow + activity log |
| `kyc` | — | no | yes | — | KYC verification hub |
| `kycDoc` | — | no | no | — | Individual KYC document viewer/approval |
| `rooms` | — | no | yes | — | Rooms & beds grid overview |
| `room` | — | no | no | — | Single room detail + bed-plan visualization |
| `roomForm` | — | no | yes* | yes | Add/edit room |
| `food` | — | no | yes | — | Weekly mess menu |
| `staff` | — | no | yes | — | Staff directory |
| `expenses` | — | no | yes | — | Expense tracking (concept/proposed module) |
| `deposits` | — | no | yes | — | Security deposit tracking (concept module) |
| `maintenance` | — | no | yes | — | Planned maintenance schedule (concept module, static data) |
| `reports` | — | no | yes | — | Financial/occupancy reports + chart downloads |
| `more` | ✅ | yes | yes | — | "More" tab hub — navigation to all secondary screens |
| `checkouts` | — | no | yes | — | Upcoming/recent tenant check-outs |
| `hostels` | — | no | yes | — | Multi-property list/switcher |
| `settings` | — | no | yes | — | App preferences (theme, notifications, rent automation, language) |
| `profile` | — | no | no | — | Owner profile view |
| `help` | — | no | yes | — | Support/FAQ |
| `states` | — | no | yes | — | QA/design "states gallery" (dev tool, not end-user screen) |
| `stateDemo` | — | no | yes | — | Renders a selected state preview from `states` |

\* `tenantForm`/`roomForm` are `modal:!entity` — modal (true large/sheet-like push) when adding new, non-modal when editing an existing record.

All screens except `login`/`otp` (which are `raw:true`, fully custom full-bleed layouts) go through the shared shell: topbar (back button or tab-root left content, optional large-title block, optional right-side buttons), scrollable `.content`, optional sticky footer. Tabbar is shown only when `App.authed` is true and the current screen's def does NOT have `raw`, `sticky`, `modal`, or an explicit `hideTab` flag.

### Screen notes (selected)

- **`home`**: header with avatar/greeting/property-switcher, owner-only financial hero (ring/stackbar/money), occupancy + free-beds stat tiles, 6-item horizontal quick-action scroller, "Needs attention" flagged-items grid, rent/occupancy trend charts (bar + line), recent-activity timeline. Staff role sees a locked placeholder instead of the financial hero. Has 3 render branches: skeleton-loading, new/unconfigured-hostel onboarding checklist, and the full dashboard.
- **`tenants`**: search bar, filter chips (status), sort-by sheet, infinite-scroll "load more" pagination, empty state when hostel has no tenants yet.
- **`tenant`**: segmented Overview/Payments/Documents tabs; Overview has Rent/Stay/Personal/Emergency-contact cards + active-only action rows (change room, give notice, check out) which open sheets (bed picker, notice-date sheet, checkout-settlement sheet).
- **`tenantForm`**: 4 sections — Personal, Room & rent, Emergency contact, KYC documents — with full inline validation.
- **`payments`**: month navigator hero with stacked collected/pending/overdue progress bar, segmented Received/Pending/Overdue view, swipeable tenant rows in pending/overdue views (Remind / Mark paid swipe actions).
- **`paymentDetail`**: faux-receipt layout (`.receipt` with die-cut dashed-circle bottom edge), void-payment destructive action.
- **`gatepass`/`gatepassDetail`**: approve/reject workflow with QR code rendering on approval, entry/exit timeline log.
- **`complaints`/`complaintDetail`**: priority+category+status badges, `.status-steps` workflow stepper (Reported → In progress → Resolved), inline note/comment form.
- **`kyc`/`kycDoc`**: aggregate verification progress bar + per-document viewer with a fake government-ID preview, reject-reason picker, simulated upload flow.
- **`rooms`/`room`/`roomForm`**: visual bed-plan grid (`.bed-plan`/`.bed-slot`) color-coded by occupied/vacant/notice/maintenance; room form has a live bed-capacity preview.
- **`reports`**: 6-month bar chart (rent collected) + line chart (occupancy %), with a list of demo-downloadable PDF reports.
- **`more`**: the catch-all navigation hub grouping Property management / Tenant management / Finance / Operations / Administration / Prototype-only tools, each row showing a live count badge from a `sel.*` selector.
- **`states`/`stateDemo`**: a developer/QA-only catalogue of every loading/empty/error/success UI state in the app (skeleton, 5 empty-state variants, no-results, network-error-with-retry, offline banner, form-validation errors, 2 success-sheet variants, destructive-confirm dialog, new-hostel onboarding) — useful as a canonical list of all loading/empty/error patterns to replicate in Flutter.

---

## 6. Navigation Structure

### 6.1 Tab bar

5 tabs, defined in a literal `TABS` array:

```js
const TABS = [
  { id:'home',     label:'Home',       icon:'home',  root:'home' },
  { id:'tenants',  label:'Tenants',    icon:'users', root:'tenants' },
  { id:'payments', label:'Payments',   icon:'wallet',root:'payments' },
  { id:'ops',      label:'Operations', icon:'ops',   root:'ops' },
  { id:'more',     label:'More',       icon:'grid',  root:'more' },
];
```

The `ops` tab button carries a live `.t-badge` showing `sel.gpPending(db).length + sel.complaintsOpen(db).filter(open).length`.

### 6.2 Navigation stack mechanics

Global state: `App.stack` (array of entry objects `{name, params, depth, el, def, dirty}`), `App.tab`, `App.ui` (per-screen UI state cache).

- **`push(name, params)`** — mounts a new screen, adds class `enter` (plays `pushIn`) to it, adds class `under` (plays `underOut`, dims + shifts left 28%) to the previous top screen, which is hidden via `visibility:hidden` after 360ms if no longer top.
- **`pop()`** — the screen being removed gets class `leave` (plays `pushOut`) and is deleted from DOM after 320ms; the revealed screen goes from `under` to `under-back` (plays `underIn`), is un-hidden, and is lazily re-rendered first if it had been marked `dirty` by `refresh()`.
- **`switchTab(tab, force)`** — tapping an already-active tab (at stack depth 1) just scrolls to top; otherwise wipes `#views`, resets `App.stack`, mounts the tab's root screen fresh with class `fade` (cross-fade, not push/pop) — this is the ONLY place the `fade` animation is used, making tab switches visually distinct from stack push/pop.
- **`go(name, params)`** — the universal "navigate anywhere" entry point used by all `data-go` clicks: if `name` matches a tab root screen, forces a `switchTab` (fade transition, with params merged into `App.ui[name]`); otherwise falls through to `push` (slide transition).
- **No browser History API / no `pushState`/`popstate`** — navigation is a pure in-memory stack with custom CSS animations; there is no real browser-back integration. The closest analog is a global `Escape` keydown handler: cancels an open dialog → else closes an open sheet → else calls `pop()`.
- **`refresh()`** re-renders only the current top screen and marks the rest of the stack `dirty` (lazy re-render on next reveal); **`rerenderAll()`** re-renders the whole stack immediately.

### 6.3 Screen definition keys (consumed by the shell renderer)

| Key | Meaning |
|---|---|
| `raw` | Bypasses the shared shell entirely; bare `<div class="auth">body</div>`, no tabbar (login/otp only) |
| `title` | Topbar center title + large-title text + aria-label |
| `subtitle` | Text under the large title (only shown when `large !== false`) |
| `body` | Main HTML content |
| `large` | `false` suppresses the big title block and lowers the "topbar goes solid" scroll threshold |
| `flush` | Combined with `large:false`, removes default `.page` top padding |
| `sticky` | HTML for a sticky footer bar; also forces tabbar hidden |
| `right` / `left` | HTML injected into topbar's right/left slot (`left` only used on tab-root screens with no back button) |
| `backLabel` | Text next to the back chevron (default "Back") |
| `modal` | Screen gets an "×" close button instead of "‹" back chevron; implies tabbar hidden |
| `hideTab` | Explicit force-hide of tabbar |
| `ptr` | Enables pull-to-refresh |
| `after` (on the registry entry, sibling to `render`) | Post-mount lifecycle hook for DOM wiring that can't be expressed as static HTML (e.g. chart tap handlers, ring animation, autofocus) |

`hideTab(def)` exact logic: `!!(def.raw || def.sticky || def.modal || def.hideTab)`.

### 6.4 Bottom sheets

`openSheet({title, body, onMount, foot, id})` — builds a scrim + `.sheet` (role="dialog"), appends to `#overlay`, shown via double-`requestAnimationFrame` + `.show` class toggle (forces a layout reflow so the CSS transition fires). **Sheets can stack** — each call pushes onto a `sheetStack` array; `closeSheet()` pops the top one. Drag-to-dismiss: pointer-drag on the grab handle or header, downward-only, released via distance (>110px) or velocity (>0.6px/ms) threshold; otherwise snaps back. Tapping the scrim also dismisses. Sheet-embedded `data-go` links with a `data-sheet` attribute auto-close their sheet before navigating.

Triggered by: tenant bed-picker, give-notice, checkout-settlement, sort-tenants, country-code picker, new-gate-pass form, new-complaint form, KYC reject-reason/upload, property switcher, language picker, edit-meal, edit-profile, success confirmations (`successSheet()`), and more.

### 6.5 Dialogs

`confirmDlg({title, msg, ok, cancel, tone, icon, danger})` — Promise-based confirm/alert replacement; centered `.dialog` (role="alertdialog") over a scrim, resolves `true`/`false` based on which button (`data-dlg="1"`/`"0"`) was clicked or whether the scrim/Escape cancelled it. Used for destructive confirmations (void payment, reset demo data, delete room).

### 6.6 Toasts

`toast(msg, kind)` appends a `.toast` pill to `#toasts`; 4 kind variants (success/info/error/warn) each with a fixed icon+color; auto-dismisses after 2400ms (fade+slide out over 240ms). No queue/cap — multiple toasts simply stack.

### 6.7 Global event delegation

A single `document.addEventListener('click', ...)` drives virtually all interaction via `data-*` attributes:
- `data-tab="x"` → `switchTab(x)`
- `data-go="screenName"` (+ any other `data-*` on the element, auto-forwarded as params) → `go(screenName, params)`; auto-closes an enclosing sheet if `data-sheet` present
- `data-a="actionName"` → looks up and invokes a handler in a global `A` registry
- Companion registries: `I` (input events, via `data-i`), `F` (form submits, via `data-f` on `<form>`), and `change` events also route through `A` via `data-c`
- Swipe-row guard clauses run first (prevents a drag-release or a tap on an already-open swipe row from triggering navigation)
- `keydown` makes `role="button"` elements with `data-a`/`data-go` activate on Enter/Space, and implements the Escape-to-dismiss chain described in §6.2

---

## 7. Forms Inventory

### 7.1 `login`
- Mobile number — `tel`, numeric, max 11 chars, placeholder "98250 41873", `+91` fixed prefix button (opens country sheet)
- Staff ID (optional, staff-mode only) — text, placeholder "e.g. UN-STF-014"
- Send-code-via channel — radiogroup: WhatsApp (recommended) / SMS
- Validation: required; must be exactly 10 digits; must start with 6/7/8/9 → errors: "Enter your 10-digit mobile number" / "Mobile number must be 10 digits (you entered N)" / "Indian mobile numbers start with 6, 7, 8 or 9". On error: field shakes + red outline, inline `.f-err`.

### 7.2 `otp`
- 6 single-digit boxes with auto-advance-on-input, backspace-back, and paste-distribute support
- Demo code: **482913** (hardcoded `OTP_CODE` constant)
- Resend timer: 30s countdown before "Resend code" becomes available
- Validation: wrong code → shake + red state + "That code is incorrect..." message, boxes cleared/refocused

### 7.3 `register` (3-step wizard)
State object: `App.reg = { step, owner, phone, email, hostel, type, city, area, floors, rooms, share, rent, mess }`.
- **Step 1 — Owner details**: Full name* (text, required), Mobile number* (numeric, 10-digit regex validated), Email (optional, `type=email`)
- **Step 2 — Hostel details**: Hostel name* (text, required), Hostel type (segmented: Boys/Girls/Co-living), City (prefilled text), Area (text), Full address (textarea)
- **Step 3 — Rooms & pricing**: Floors (+/- stepper, clamped 1–12), Rooms per floor (+/- stepper, clamped 1–20), Default sharing (segmented: Single/Double/Triple/Quad), Default rent per bed/month (numeric, ₹-prefixed), Mess/food service (toggle) — live-computed "N beds will be created" summary
- Validation per step: step1 requires non-empty name + valid 10-digit phone; step2 requires non-empty hostel name; errors highlight the field + focus it + show `.f-err`.

### 7.4 `tenantForm` (add/edit, 4 sections)
1. **Personal details**: Full name* (text), Mobile number* (numeric, 10-digit, +91 prefix), Email (optional), Occupation (segmented: Student/Working professional), College/university or Company & location (text w/ datalist suggestions from STUDY/WORK pools)
2. **Room & rent**: Room and bed* (opens bed-picker sheet), Monthly rent (₹)* (numeric), Deposit (₹) (numeric, defaults to 2× rent), Check-in date (date), Rent due day (select 1–28), Food plan (toggle)
3. **Emergency contact**: Guardian name (text), Guardian mobile (numeric, 10-digit), Relation (select: Father/Mother/Brother/Local guardian)
4. **KYC documents**: 3 upload buttons — Aadhaar card, College/company ID, Passport photo (simulated upload with file-name/size display)
Validation (`F.saveTenant`): name required; phone regex `/^[6-9]\d{9}$/`; bed must be chosen; rent must be > 0. Errors aggregated into a "Please fix N fields" card with a bulleted list, plus per-field `.err` styling.

### 7.5 `roomForm` (add/edit)
- Room number* (text, required, readonly when editing, uniqueness-checked when adding), Floor (select: Ground/Floor N)
- Sharing capacity (segmented: Single/Double/Triple/Quad) with live bed-icon preview
- Rent per bed/month* (numeric, ₹-prefixed, must be > 0)
- Air-conditioned (toggle), Attached bathroom (toggle)
- Decorative amenity chips (Wi-Fi, Study table, Wardrobe, Balcony, Geyser — first 3 pre-checked, non-functional)

### 7.6 Sheet-embedded forms
- **Give notice** (tenant screen): Notice/leaving date (`type=date`, min = today), optional reason (text)
- **Checkout settlement** (tenant screen): read-only settlement breakdown (deposit held, unpaid rent, damages, refund amount) + 2 required confirmation checkboxes + "Check out & free bed" destructive action
- **New gate pass**: Tenant (select), Type (segmented: Late entry/Night out/Weekend home visit/Medical), Leaving/Returning (`datetime-local` × 2), Reason* (text)
- **New complaint**: Issue title (text), Raised by (tenant select), Category (radio chips), Priority (segmented: low/medium/high), Details (textarea), Add photo (non-functional demo upload)
- **KYC reject**: radio list of rejection reasons (blurry / name mismatch / expired / wrong type)
- **KYC upload**: 3-option picker (camera/photos/files) → simulated progress bar
- **Edit meal** (food screen): menu text (textarea), "Notify tenants about the change" (checkbox)
- **Edit profile**: Full name, Email, Mobile (readonly, OTP-change hint)
- **Sort tenants**: radio list (Name A–Z / Room number / Rent high-low / Dues high-low / Recently joined)
- **Language** (settings): radio list (English / ગુજરાતી / हिन्दी)

---

## 8. SVG Icons

Icons are **inline SVG generated by a JS helper**, not a sprite sheet and not individually hand-written `<svg>` tags per use.

- `ICONS` — a plain JS object (`{name: 'raw inner-SVG markup'}`) mapping ~85 icon names to bare path/circle/rect strings (no outer `<svg>` wrapper), authored as a Lucide-style outline icon set on a 24×24 grid with 1.8 stroke width (per the source comment: *"Outline icon set (Lucide-style, 24px grid, 1.8 stroke)"*).
- `ic(name, size=20, sw=1.8, extra='')` wraps the raw path string in a full `<svg class="ic" width=size height=size viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width=sw stroke-linecap="round" stroke-linejoin="round" aria-hidden="true" extra>`. Because `stroke="currentColor"`, icon color always inherits from the surrounding CSS `color` — this is how icons automatically re-tint for tile/badge color variants and dark mode. Unknown names fall back to an empty icon rather than erroring.
- A separate one-off `LOGO(s=26)` function renders the fixed brand mark (house/key shape, viewBox `0 0 32 32`) with hardcoded colors (not `currentColor`) — distinct from the `ic()`/`ICONS` system.
- The fake iOS status bar (signal/wifi/battery) uses its own hand-written inline `<svg>`s directly in the HTML markup, not sourced from `ICONS`.
- Full icon-name list (for reference, not exhaustive path data): `home, users, wallet, ops, grid, search, bell, right, left, down, up, plus, x, check, userPlus, userCheck, userMinus, user, bed, door, send, qr, chart, idcard, alert, msg, chat, sms, phone, food, wrench, gear, building, pin, calendar, clock, file, upload, download, filter, sort, moon, sun, logout, login, shield, help, receipt, rupee, trendUp, trendDown, more, edit, trash, wifiOff, refresh, eye, camera, image, arrowRight, arrowUR, arrowDL, key, briefcase, vault, card, cash, bank, upi, snow, zap, checkCircle, xCircle, info, globe, lock, swap, layers, history, megaphone, share, mail, pie, sparkle, exit, enter, list, coffee, sunrise, sunset, ticket`.

**Flutter port implication**: this maps cleanly onto a shared `AppIcon` widget wrapping a fixed `IconData` (or vector-path) lookup table + a `color: currentColor`-equivalent (inherit from `IconTheme`/`DefaultTextStyle`), size, and stroke-width parameters — i.e. recreate `ic()` as a single parametrized widget rather than per-screen bespoke icons.

---

## 9. Demo/Mock Data Structure

All demo data is generated once by `buildDB()` using a deterministic seeded PRNG (`rng(seed)`, a mulberry32-style generator seeded with `20261214`), so the dataset is reproducible across reloads. "Today" is hardcoded to `new Date(2026, 11, 14, 10, 24)` (Dec 14, 2026).

### 9.1 Top-level `db` shape

```js
db = {
  version: 1,
  owner: { name, first, phone, email, role },
  currentProp: 'p1',
  properties: [...],
  rooms: [], tenants: [], payments: [], complaints: [], gatepasses: [],
  notifications: [], activity: [], staff: [], expenses: [], menu: {},
  reminders: [],               // declared but not populated by seed data
  seq: { pay, ten, cmp, gp, room },  // auto-increment counters for generated IDs
}
```

### 9.2 Properties (multi-tenancy unit — a single hostel/PG)

Fields: `id, name, short, area, city, type, since, floors[], roomsPerFloor` (+ `isNew:true` for an empty/just-onboarded property).
`type` enum: `'Boys PG' | 'Girls hostel' | 'Co-living'`.
3 seeded properties: `p1` (Urban Nest Premium PG, Gota, since 2021, 4 floors×8 rooms), `p2` (Urban Nest Girls Hostel, Vastrapur, since 2023, 2 floors×8 rooms), `p3` (Skyline Residency, Navrangpura, `isNew:true`, 0 floors/rooms — represents a freshly-registered, unconfigured hostel used by the onboarding/register flow).

### 9.3 Rooms

Fields: `id ('${propId}-${num}'), prop, num, floor, floorLabel, cap (3|4), ac (bool), price (number), attached (bool), beds[]`.
Pricing logic observed: cap-3+AC → ₹8000; cap-3 no-AC → ₹7000; cap-4+AC → ₹6500; cap-4 no-AC → ₹6000 (per-bed monthly rent).

### 9.4 Beds (nested in `room.beds[]`)

Fields: `id ('${roomId}-${label}'), room, label ('A'|'B'|'C'|'D'), state, tenant (id|null)`.
`state` enum: `'vac' | 'occ' | 'mnt'`.

### 9.5 Tenants

Active tenant fields:
```js
{ id, prop, name, first, phone, av (0-7 avatar index), room, bed, rent, deposit (=rent*2),
  join, dueDay, group ('overdue'|'due'|'paid'|'left' — internal gen bucket),
  occupation ('Student'|'Working'), org, guardian:{name,phone,rel}, email, blood, home,
  notice (ISO date|null), agreementEnd (ISO date), status ('active'|'left'), balance (number),
  kyc: [{type, status, date, file, note?}], food (bool) }
```
- `blood` enum: `['B+','O+','A+','AB+','O-']`.
- `home` (hometown) enum: 10 Gujarat/India city names.
- `guardian.rel`: `'Father'` for active tenants (empty for former).
- `kyc[].type` from `DOC_TYPES = ['Aadhaar card','College / company ID','Police verification','Passport photo']`; `kyc[].status` enum: `'verified'|'pending'|'missing'|'rejected'` (rejected carries a `note`, e.g. "Image is blurry — please re-upload"); `file`: `'photo.jpg'` or `'scan.pdf'`.
- Former tenants (`status:'left'`): `room:null, bed:null, lastRoom` (string), `left` (ISO date), `group:'left'`, empty guardian/email, all `kyc` pre-verified.
- Rent range observed: ₹6000–9000 in ₹500 increments; deposit = 2× rent (₹12,000–18,000).
- Property `p1`: 94 occupied beds, 7 overdue, 13 due, 6 former tenants, 7 KYC-pending, 4 KYC-missing. Property `p2`: 58 occupied, 3 overdue, 6 due, 2 former, 3 KYC-pending, 2 KYC-missing.

### 9.6 Payments

Fields: `{ id ('PAY-N'), prop, tenant, amount, date (ISO), month ('Nov 2026'), mi (month index 6-11, i.e. Jul–Dec 2026), method, ref, type, status }`.
- `method` enum (weighted ~60/20/10/10): `'UPI' | 'Cash' | 'Bank transfer' | 'Card'`; `ref` format varies by method (UPI = 12-digit string, NEFT+8digits, card = masked 4 digits, cash = receipt number).
- `type`: `'Rent'` (only value seeded; enum is extensible). `status`: `'success'` (only value seeded).
- December payments only exist for tenants in the `'paid'` group.

### 9.7 Complaints

Built via a `cmp(prop, title, cat, pri, status, ti, room, created, extra)` helper. Fields: `{ id ('CMP-N'), prop, title, cat, priority, status, tenant, room, created (ISO), assignee (staff id|null), desc, log:[{at,text,who}], resolved (ISO, if resolved) }`.
- `cat` enum: `Electrical | Plumbing | Internet | Furniture | Food | Housekeeping`.
- `priority` enum: `high | medium | low`. `status` enum: `open | progress | resolved`.
- 11 seeded complaints (9 for p1, 2 for p2).

### 9.8 Gate passes

Fields: `{ id ('GP-N'), prop, tenant, type, out (ISO), in (ISO), reason, status, created (ISO), actualOut (ISO|null), actualIn (ISO|null), note }`.
- `type` enum: `Weekend home visit | Late entry | Night out | Medical`.
- `status` enum: `pending | approved | rejected`. 11 seeded (10 p1, 1 p2).

### 9.9 Notifications

Fields: `{ id ('N'+n), prop, kind, title, body, at (ISO), read (bool), link }`.
- `kind` enum: `gatepass | complaint | payment | kyc | overdue | checkout | agreement | system`.
- `link`: deep-link target object, e.g. `{screen:'gatepass'}`, `{screen:'complaintDetail', id}`, `{screen:'payments', filter:'overdue'}`.

### 9.10 Staff

Literal array (7 entries): `{ id, prop, name, role, phone, shift, av, on (bool, on-duty) }`.
`role` enum: `Warden | Electrician & maintenance | Head cook | Housekeeping | Security guard | Maintenance`.

### 9.11 Expenses

Literal array (5 entries, all `prop:'p1'`): `{ id, prop, title, cat, amount, date, method }`.
`cat` enum: `Utilities | Mess | Payroll | Maintenance`. `method` reuses the payments method enum.

### 9.12 Activity feed

Fields: `{ prop, kind, text (HTML string with inline `<b>` tags), at (ISO), link }`.
`kind` enum: `payment | complaint | gatepass | checkout | tenant`. 7 seeded entries.

### 9.13 Menu / meal counts

`db.menu` keyed by day abbreviation (`Mon`…`Sun`) → `{ breakfast, lunch, snacks, dinner }` (free-text dish descriptions). `db.mealCounts = { breakfast, lunch, snacks, dinner }` (headcount per meal, e.g. `{breakfast:81, lunch:58, snacks:72, dinner:88}`).

### 9.14 Derived data — no separate collections for these

- **"Notice to vacate"** is just a field on the tenant object (`tenant.notice`), not its own collection — `checkouts`/`deposits` screens derive their lists by filtering tenants.
- **"Maintenance" (beds)** is simply `bed.state === 'mnt'`; the `maintenance` *screen* is a separate concept-only static list (preventive-maintenance schedule), unrelated to bed state.
- `db.reminders` is declared empty and populated at runtime (e.g. `A.remindOne` pushes `{at, to:[tenantId]}`).

### 9.15 Canonical cross-entity status enum registry (`STATUS` lookup table)

A single `STATUS` object maps every status/priority value used anywhere in the app to display metadata `{t: label, c: badge-css-class, i: icon-name}`:

```js
STATUS = {
  paid, due, overdue, left,                 // tenant/payment status
  verified, pending, missing, rejected,     // KYC status
  open, progress, resolved,                 // complaint status
  approved, gp_pending,                     // gate pass status
  high, medium, low,                        // complaint priority
  notice,                                   // tenant on-notice flag
}
```
This is the authoritative single enum source to port into a Flutter `enum` + a `StatusChip`-style widget mapping each value to its label/color/icon.

### 9.16 Selector layer (`sel`)

A pure-function selector layer (`sel.prop`, `sel.tenants(db, all?)`, `sel.rooms`, `sel.room`, `sel.tenant`, `sel.tStatus(t)` — derives paid/overdue/due from `balance`+`dueDay`, rule: `dueDay<=9 → overdue else due`, `sel.beds`, `sel.occ` (bed stats: total/occ/vac/mnt/pct), `sel.fin` (expected/collected/pending/overdue/pct for current month), `sel.monthly` (6-month trend array), `sel.kycPending`, `sel.kycIssue`, `sel.complaintsOpen`, `sel.gpPending`, `sel.notices`, `sel.agreements`, `sel.unread`) sits between the raw `db` and every screen's `render()` — this is effectively the "repository/query layer" that a real backend API should replicate 1:1 as endpoints/DTOs for the Flutter app.

---

## 10. Ambiguities / Open Items Flagged for Review

1. **`db.reminders` persistence** — declared as an empty array in the seed data and only populated at runtime (e.g., tapping "Remind"); there's no seeded reminder history to model against. A real API will need its own reminder-log schema design from scratch.
2. **"Concept" / proposed modules** — `expenses`, `deposits`, and `maintenance` screens are explicitly tagged in the UI as proposed/not-yet-real modules (`conceptTag()` badge) with mostly static or minimally-interactive data. Treat these as lower-fidelity / least-validated specs — their "Add" buttons are non-functional demo toasts, so the real data model/CRUD behavior for these three is undefined and will need product input before Flutter implementation.
3. **Payment `type`/`status` enum extensibility** — only `'Rent'`/`'success'` values are ever seeded, so the full real-world enum (e.g. other payment types, failed/refunded status) is unconfirmed from the prototype alone.
4. **No real backend/auth** — login/OTP is fully mocked (fixed demo code `482913`, `rng`-seeded data, no network calls). All "API" behavior in this prototype is client-side mutation of the in-memory `db` object followed by a `save()` (likely `localStorage`, defined earlier in the file outside the ranges directly quoted here) — exact persistence calls (`loadDB()`/`save()`/`savePrefs()`) were referenced by multiple call sites but their own implementations were outside the specifically-sampled line ranges; a final pass should confirm there is nothing unusual in them (expected: plain `localStorage.getItem/setItem` JSON serialization).
5. **Bootstrap/device-frame code** (`body.framed`, `.side` dev panel, `?frame=`/`?screen=` query params, `sidePanel()`, `jump()`) is prototype-only tooling for desktop preview/dev navigation and should be excluded entirely from the Flutter app — flagged here explicitly so it isn't mistaken for a real feature (e.g. a "side panel" nav).
6. **`more` screen's tabbar flag** — unlike nearly every other secondary screen (which explicitly set `tabbar:false`), `more.render()` does not set the flag at all. Since it's one of the 5 tab roots this is very likely intentional (tab roots keep the tabbar), but it's worth a quick visual confirmation against the live prototype rather than inferring purely from the omission.
7. **Exact pixel values for `.fin-tile`/home stat numbers** — the auth/dashboard extraction noted the big numbers on home's occupancy/free-beds tiles use contextual sizing (not a single fixed class); an implementer should re-check the literal `font-size` on `.fin-tile b.num` / the 44px figure mentioned for "Free beds" directly in the source rather than relying solely on this summary.
