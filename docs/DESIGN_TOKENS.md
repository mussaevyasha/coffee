# brewclub design tokens

Warm boutique espresso style, ported from the React prototype
(`Coffee Subscription App Design (1)/src/App.tsx`).

## Palette (customer app — dark)

| Token          | Hex       | Use |
|----------------|-----------|-----|
| bg             | `#1A0F0A` | screen background |
| bgDeep         | `#0D0704` | behind splash / nav shadow |
| surface        | `#2D1A11` | cards, inputs |
| surfaceAlt     | `#1E1208` | bottom nav, alt cards |
| border         | `#3D2415` | card borders, dividers |
| borderStrong   | `#5C3318` | input borders, disabled text |
| cream          | `#F5EDD8` | primary text, QR card bg |
| muted          | `#A08060` | secondary text |
| amber          | `#D47C3A` | primary accent, CTA |
| amberLight     | `#E8954D` | gradient end for CTA (amber→amberLight 135°) |
| green          | `#7A9E7E` | success / «Открыто» |
| red            | `#C4756A` | danger / «Закрыто» / delete |

CTA buttons: gradient amber→amberLight, radius 16, dark text `#1A0F0A`, weight 600,
soft glow shadow `#D47C3A44` blur 24 offset(0,8). Cards: surface, radius 20, border 1.5 `#3D2415`.
Inputs: surface, radius 14, border 1.5 borderStrong, focus border amber. Chips: radius 20.

## Palette (barista app — light/cream, inverted)

| Token        | Hex       |
|--------------|-----------|
| bg           | `#F5EDD8` |
| surface      | `#FFFFFF` (with warm tint `#FDF8EC` ok) |
| border       | `#E4D5B8` |
| text         | `#1A0F0A` |
| muted        | `#8A6F52` |
| amber        | `#D47C3A` (accents, scan button) |
| espresso     | `#2D1A11` (headers, dark buttons) |
| green        | `#5E8862` |
| red          | `#B85C50` |

## Typography (both apps, google_fonts)

- Headings / numerals: **Playfair Display**, SemiBold/Bold, tight line-height (≈1.15).
- Body/UI: **Inter** (supports Kazakh Cyrillic ә ғ қ ң ө ұ ү һ і).
- Overline labels: Inter 12, letterSpacing 0.5–2, color muted, UPPERCASE.
- Logo wordmark: Playfair Display — `brew` in cream + `club` in amber (customer);
  barista app: `brewclub staff` espresso + amber.

## Motion

- Splash: cup SVG-ish (CustomPainter or stacked containers), 3 steam trails rising/fading
  (staggered), ripple rings, logo fade-up at ~1.6 s, total ≈2.5 s.
- Curves: `Curves.easeOutBack` for entrances (matching cubic-bezier(0.34,1.56,0.64,1)),
  `easeOut` elsewhere. Donut fill: 1.2 s easeOutBack-ish.
- QR: countdown ring (sweep), horizontal scan-line loop 2.2 s, refresh = fade to 0.4 + back.
- Bottom nav center button: 64×64, radius 20 (customer QR) / circle (barista scan), elevated
  −24 above bar, glow when active, subtle pulse.
- Tab switch: fade-through 200 ms. Haptics: light impact on scan success/confirm.
