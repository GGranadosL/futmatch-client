"""Payment-info illustrations for Interfut (when the real charge happens).

Same art direction as guest_illustrations.py (flat grayscale scenes, one
brand-blue accent, plain SVG so Xcode keeps them as vectors), drawn for the
PaymentInfoPopup card instead of a full screen: shorter canvas, and the bottom
fades into the card colour (FMColors.surfaceContainerLowest), not the screen.

Usage: python3 docs/illustrations/payment_info_illustrations.py <out_dir>
Writes paymentInfoHold{,-dark}.svg, paymentInfoCharge{,-dark}.svg and
paymentInfoNoRefund{,-dark}.svg. Copy each pair into
FutMatch-Client/FutMatch-Client/Assets.xcassets/<name>.imageset/.
"""
import os
import sys

import guest_illustrations as g

W, H = 390, 230
# The popup card colour (FMColors.surfaceContainerLowest) — keep in sync.
CARD = {"light": "#FFFFFF", "dark": "#0A0F12"}


def palette(base, card):
    p = dict(base)
    p["bg"] = card
    return p


def scene(body, p):
    """Sky, a floor line and the bottom fade, sized for the popup card."""
    g.CW = W
    return g.svg("", p).replace(
        f'width="{W}" height="{g.H}" viewBox="0 0 {W} {g.H}"',
        f'width="{W}" height="{H}" viewBox="0 0 {W} {H}"',
    ).replace(
        f'<rect width="{W}" height="{g.H}" fill="url(#sky)"/>',
        f'<rect width="{W}" height="{H}" fill="url(#sky)"/>'
        f'<rect x="0" y="176" width="{W}" height="{H-176}" fill="{p["ground"]}"/>'
        f'<path d="M0 176 L{W} 176" stroke="{p["lite"]}" stroke-width="2" opacity="0.6"/>'
        + body,
    ).replace(
        f'<rect x="0" y="{g.H-70}" width="{W}" height="70" fill="url(#fade)"/>',
        f'<rect x="0" y="{H-56}" width="{W}" height="56" fill="url(#fade)"/>',
    )


def card(x, y, w, h, p, fill, rotate=0, chip=True):
    """A payment card seen from the front."""
    cx, cy = x + w / 2, y + h / 2
    out = [f'<g transform="rotate({rotate} {cx} {cy})">',
           f'<rect x="{x}" y="{y}" width="{w}" height="{h}" rx="12" fill="{fill}"/>',
           f'<rect x="{x}" y="{y+h*0.2:.1f}" width="{w}" height="{h*0.16:.1f}" fill="{p["deep"]}" opacity="0.55"/>']
    if chip:
        out.append(f'<rect x="{x+16}" y="{y+h*0.46:.1f}" width="26" height="19" rx="4" fill="{p["soft"]}"/>')
    out += [f'<rect x="{x+16}" y="{y+h-26:.1f}" width="{w*0.42:.1f}" height="7" rx="3.5" fill="{p["lite"]}" opacity="0.85"/>',
            f'<rect x="{x+w-48:.1f}" y="{y+h-26:.1f}" width="32" height="7" rx="3.5" fill="{p["lite"]}" opacity="0.6"/>',
            '</g>']
    return "".join(out)


def padlock(cx, cy, s, p, body="url(#accentV)"):
    """Padlock centred on (cx, cy); s scales a 40-wide lock."""
    w, h = 40 * s, 32 * s
    x, y = cx - w / 2, cy - h / 2 + 6 * s
    sw = 6 * s
    return (f'<path d="M{cx-12*s:.1f} {y:.1f} L{cx-12*s:.1f} {y-10*s:.1f} '
            f'A{12*s:.1f} {12*s:.1f} 0 0 1 {cx+12*s:.1f} {y-10*s:.1f} L{cx+12*s:.1f} {y:.1f}" '
            f'fill="none" stroke="{p["ink"]}" stroke-width="{sw:.1f}" stroke-linecap="round"/>'
            f'<rect x="{x:.1f}" y="{y:.1f}" width="{w:.1f}" height="{h:.1f}" rx="{7*s:.1f}" fill="{body}"/>'
            f'<circle cx="{cx}" cy="{y+h*0.42:.1f}" r="{4.5*s:.1f}" fill="{p["lite"]}"/>'
            f'<rect x="{cx-2*s:.1f}" y="{y+h*0.42:.1f}" width="{4*s:.1f}" height="{9*s:.1f}" rx="{2*s:.1f}" fill="{p["lite"]}"/>')


def shadow(cx, cy, rx, ry, p):
    return f'<ellipse cx="{cx}" cy="{cy}" rx="{rx}" ry="{ry}" fill="{p["shadow"]}" opacity="{p["shadow_op"]}"/>'


# --------------------------------------------------------------------------
# 1. Hold: the card is only held — a padlock on it, nothing charged yet
# --------------------------------------------------------------------------
def hold(p):
    b = [g.dots(p, [(40, 36), (96, 22), (300, 30), (356, 58)], 1.5, 0.6),
         g.sparkle(318, 72, 8, p["star"], 0.85),
         shadow(196, 186, 118, 9, p),
         card(112, 70, 170, 106, p, p["near"], rotate=-6),
         padlock(258, 72, 1.25, p),
         shadow(84, 188, 26, 5, p),
         g.soccer_ball(84, 164, 24, p, fill=p["mid"], line=p["lite"])]
    return scene("".join(b), p)


# --------------------------------------------------------------------------
# 2. Charge: the clock reaches X hours before and the card is charged
# --------------------------------------------------------------------------
def charge(p):
    cx, cy, r = 108, 104, 52
    ticks = "".join(
        f'<rect x="{cx-2}" y="{cy-r+8}" width="4" height="9" rx="2" fill="{p["deep"]}" '
        f'transform="rotate({a} {cx} {cy})"/>' for a in range(0, 360, 30))
    b = [g.dots(p, [(40, 30), (190, 20), (352, 40)], 1.5, 0.6),
         shadow(cx, 186, 58, 7, p),
         f'<circle cx="{cx}" cy="{cy}" r="{r+8}" fill="{p["near"]}"/>',
         f'<circle cx="{cx}" cy="{cy}" r="{r}" fill="{p["lite"]}"/>',
         ticks,
         # hands at "6 hours before" — just a readable clock, not a literal time
         f'<path d="M{cx} {cy} L{cx} {cy-34}" stroke="{p["ink"]}" stroke-width="6" stroke-linecap="round"/>',
         f'<path d="M{cx} {cy} L{cx-24} {cy+14}" stroke="{p["accent"]}" stroke-width="6" stroke-linecap="round"/>',
         f'<circle cx="{cx}" cy="{cy}" r="6" fill="{p["ink"]}"/>',
         # dashed arc from the clock to the card
         f'<path d="M168 72 Q212 34 252 70" fill="none" stroke="{p["accent_lt"]}" stroke-width="4" '
         f'stroke-dasharray="7 7" stroke-linecap="round"/>',
         f'<path d="M244 58 L254 72 L238 74" fill="none" stroke="{p["accent_lt"]}" stroke-width="4" '
         f'stroke-linecap="round" stroke-linejoin="round"/>',
         shadow(290, 186, 82, 8, p),
         card(214, 92, 150, 92, p, "url(#accentV)", rotate=4),
         # charged badge
         f'<circle cx="352" cy="94" r="20" fill="{p["lite"]}"/>',
         f'<circle cx="352" cy="94" r="15" fill="{p["accent_dk"]}"/>',
         f'<path d="M345 94 L350 100 L360 88" fill="none" stroke="{p["lite"]}" stroke-width="4" '
         f'stroke-linecap="round" stroke-linejoin="round"/>']
    return scene("".join(b), p)


# --------------------------------------------------------------------------
# 3. No refund: you can still leave, but the money doesn't come back
# --------------------------------------------------------------------------
def no_refund(p):
    cx, cy, r = 268, 92, 44
    b = [g.dots(p, [(36, 28), (130, 18), (270, 20), (360, 44)], 1.5, 0.6),
         g.sparkle(54, 74, 7, p["star"], 0.8),
         shadow(160, 186, 100, 8, p),
         card(76, 84, 160, 98, p, p["near"], rotate=-5),
         # refund arrow (money going back to the card), crossed out
         f'<circle cx="{cx}" cy="{cy}" r="{r+10}" fill="{p["lite"]}"/>',
         f'<path d="M{cx+r*0.72:.1f} {cy-r*0.62:.1f} A{r*0.92:.1f} {r*0.92:.1f} 0 1 0 {cx+r*0.9:.1f} {cy+r*0.18:.1f}" '
         f'fill="none" stroke="{p["mid"]}" stroke-width="9" stroke-linecap="round"/>',
         f'<path d="M{cx+r*0.42:.1f} {cy-r*0.86:.1f} L{cx+r*0.78:.1f} {cy-r*0.6:.1f} L{cx+r*0.5:.1f} {cy-r*0.26:.1f}" '
         f'fill="none" stroke="{p["mid"]}" stroke-width="9" stroke-linecap="round" stroke-linejoin="round"/>',
         f'<path d="M{cx-r*0.72:.1f} {cy+r*0.72:.1f} L{cx+r*0.72:.1f} {cy-r*0.72:.1f}" '
         f'stroke="url(#accentV)" stroke-width="11" stroke-linecap="round"/>',
         # the player walks away: boot heading off to the right
         shadow(318, 190, 34, 5, p),
         g.boot(282, 178, 0.6, p, p["accent"], p["ink"], p["deep"], p["lite"]),
         shadow(44, 190, 20, 5, p),
         g.soccer_ball(44, 172, 18, p, fill=p["mid"], line=p["lite"])]
    return scene("".join(b), p)


def main(out):
    os.makedirs(out, exist_ok=True)
    for name, fn in (("paymentInfoHold", hold), ("paymentInfoCharge", charge), ("paymentInfoNoRefund", no_refund)):
        for suffix, base, card_key in (("", g.LIGHT, "light"), ("-dark", g.DARK, "dark")):
            with open(os.path.join(out, f"{name}{suffix}.svg"), "w") as f:
                f.write(fn(palette(base, CARD[card_key])))
    print("written to", out)


if __name__ == "__main__":
    main(sys.argv[1] if len(sys.argv) > 1 else ".")
