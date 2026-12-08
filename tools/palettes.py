#!/usr/bin/env python3
"""Generate colors.toml for every theme in the Eras Collection and check contrast.

Usage: tools/palettes.py [--check]
  Writes themes/<slug>/colors.toml for each palette below.
  --check only verifies contrast and exits non-zero on failure.

Rules (from the Omarchy theme guide):
  foreground on background >= 7:1, accent and the ANSI colors >= 3:1.
"""
import os
import sys

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))

# Each palette: display name, mode, the 24 required keys, plus border gradient.
# Order of keys in the file follows Omarchy's stock themes.
PALETTES = {
    # Main theme: Midnights meets Lover.
    "taylor-swift": dict(
        era="The Eras Collection", mode="dark",
        accent="#BA9CF5", selection="#3A2C5A", muted="#6E5F8E",
        background="#100D1F", dark_background="#0C0A18", darker_background="#08080C", lighter_background="#191429",
        foreground="#F4EAF7", dark_foreground="#8E80AD", light_foreground="#D9CCE6", bright_foreground="#FFFFFF",
        red="#E8577A", yellow="#E8D5A3", orange="#F5A97F", green="#66B89B", cyan="#91D5F5", blue="#8FA8F7", magenta="#FF8BCB", brown="#A07D6B",
        bright_red="#FF7A9A", bright_yellow="#F5E6BE", bright_green="#8FD9BC", bright_cyan="#B8E6FA", bright_blue="#B0C3FF", bright_magenta="#FFB3DD",
        border="#BA9CF5 #FF8BCB #91D5F5 45deg", border_inactive="#241B38",
    ),
    "taylor-swift-debut": dict(
        era="Debut", mode="dark",
        accent="#3FC1A5", selection="#1E3B36", muted="#4F6E66",
        background="#0B1716", dark_background="#081211", darker_background="#050C0B", lighter_background="#13221F",
        foreground="#E8F3EC", dark_foreground="#7FA096", light_foreground="#CBE0D6", bright_foreground="#FFFFFF",
        red="#E0656B", yellow="#E3CF8A", orange="#E39A62", green="#66C78E", cyan="#5FD3C4", blue="#6FB3D9", magenta="#C79BD9", brown="#A88462",
        bright_red="#F0868B", bright_yellow="#F0E0A8", bright_green="#8EE0AE", bright_cyan="#8AE6DA", bright_blue="#95CCEB", bright_magenta="#DDBBEB",
        border="#3FC1A5 #9BE3C9 #E3CF8A 45deg", border_inactive="#1A2D29",
    ),
    "taylor-swift-fearless": dict(
        era="Fearless", mode="dark",
        accent="#E8C77A", selection="#3D3322", muted="#6E604A",
        background="#17130D", dark_background="#110E09", darker_background="#0B0906", lighter_background="#211B13",
        foreground="#F7EEDC", dark_foreground="#A8977A", light_foreground="#E6D9BF", bright_foreground="#FFFDF7",
        red="#E27365", yellow="#F2D58A", orange="#EBA65F", green="#A9C77D", cyan="#8FCBC0", blue="#8FB0D9", magenta="#D9A0B8", brown="#B08A5E",
        bright_red="#F09385", bright_yellow="#FBE6B0", bright_green="#C3DE9C", bright_cyan="#B0E0D7", bright_blue="#B3CAEB", bright_magenta="#EBBFD0",
        border="#F2D58A #E8C77A #F7EEDC 45deg", border_inactive="#2B2318",
    ),
    "taylor-swift-speak-now": dict(
        era="Speak Now", mode="dark",
        accent="#B57BE8", selection="#3A2558", muted="#6A5486",
        background="#130B21", dark_background="#0E0819", darker_background="#090511", lighter_background="#1D1230",
        foreground="#F1E8FA", dark_foreground="#9784B3", light_foreground="#DCCDEE", bright_foreground="#FFFFFF",
        red="#E8608A", yellow="#E8CB8A", orange="#E89A72", green="#7CC79B", cyan="#7FC9DE", blue="#8D9DF2", magenta="#D08AF0", brown="#A3806E",
        bright_red="#F584A6", bright_yellow="#F5DEAA", bright_green="#A0DDB8", bright_cyan="#A6DEEC", bright_blue="#B0BCFA", bright_magenta="#E3B0F7",
        border="#7B3FC4 #B57BE8 #E3B0F7 45deg", border_inactive="#271840",
    ),
    "taylor-swift-red": dict(
        era="Red", mode="dark",
        accent="#E0435A", selection="#46202A", muted="#7A5054",
        background="#180C0E", dark_background="#12090A", darker_background="#0C0607", lighter_background="#231315",
        foreground="#F5E9E2", dark_foreground="#A88A85", light_foreground="#E3D0C8", bright_foreground="#FFFAF6",
        red="#E8485F", yellow="#E8B86A", orange="#E8834A", green="#9CBF7A", cyan="#8CC3BC", blue="#8AA6D6", magenta="#D88AA6", brown="#B07450",
        bright_red="#F57386", bright_yellow="#F5D08F", bright_green="#B9D79B", bright_cyan="#AED9D3", bright_blue="#ADC2E8", bright_magenta="#EBAAC1",
        border="#C62D50 #E8834A #E8B86A 45deg", border_inactive="#33181C",
    ),
    "taylor-swift-1989": dict(
        era="1989", mode="dark",
        accent="#91D5F5", selection="#1F3A52", muted="#557087",
        background="#0D1724", dark_background="#09121C", darker_background="#060C13", lighter_background="#14212F",
        foreground="#EAF4FA", dark_foreground="#86A3B8", light_foreground="#CFE2EE", bright_foreground="#FFFFFF",
        red="#EF6F7C", yellow="#F2D88A", orange="#F2A66F", green="#7FD1A8", cyan="#91D5F5", blue="#7AA9F2", magenta="#E6A0D6", brown="#B08A6E",
        bright_red="#F7929C", bright_yellow="#F8E6B0", bright_green="#A3E3C2", bright_cyan="#BCE7FA", bright_blue="#A3C4FA", bright_magenta="#F2C2E6",
        border="#91D5F5 #F2D88A #E6A0D6 45deg", border_inactive="#1C2D3F",
    ),
    "taylor-swift-reputation": dict(
        era="Reputation", mode="dark",
        accent="#4FD18B", selection="#20302A", muted="#54605B",
        background="#08080C", dark_background="#050508", darker_background="#020204", lighter_background="#121318",
        foreground="#E6E8EA", dark_foreground="#8A8F96", light_foreground="#C8CDD2", bright_foreground="#FFFFFF",
        red="#E5484D", yellow="#D9C27A", orange="#E08A4F", green="#4FD18B", cyan="#5CC8C0", blue="#7E9BD9", magenta="#B48AD9", brown="#8F7A66",
        bright_red="#F2777B", bright_yellow="#E8D8A0", bright_green="#7DE6AB", bright_cyan="#86DED7", bright_blue="#A3B9EB", bright_magenta="#CCAAEB",
        border="#C8CDD2 #4FD18B #1B7A4E 45deg", border_inactive="#1A1C22",
    ),
    "taylor-swift-lover": dict(
        era="Lover", mode="light",
        accent="#C4357C", selection="#F7D3E6", muted="#D8BFD8",
        background="#FFF3F8", dark_background="#FBE6F0", darker_background="#F5D8E6", lighter_background="#FFF9FC",
        foreground="#3A2440", dark_foreground="#8C6E8F", light_foreground="#5E4463", bright_foreground="#2A1830",
        red="#C42F55", yellow="#A8710F", orange="#C25A1F", green="#2E8A5E", cyan="#1C7F9E", blue="#3D63C4", magenta="#B03C9C", brown="#8A5A3C",
        bright_red="#D9466C", bright_yellow="#A87412", bright_green="#3A9E6E", bright_cyan="#2A92B3", bright_blue="#5277D6", bright_magenta="#C453B0",
        border="#FF8BCB #BA9CF5 #91D5F5 45deg", border_inactive="#EBCFE0",
    ),
    "taylor-swift-folklore": dict(
        era="Folklore", mode="dark",
        accent="#C9C9C4", selection="#33332F", muted="#5E5E59",
        background="#131312", dark_background="#0E0E0D", darker_background="#090908", lighter_background="#1C1C1A",
        foreground="#E6E6E1", dark_foreground="#8F8F89", light_foreground="#CFCFC9", bright_foreground="#FAFAF7",
        red="#C98A86", yellow="#C9BC92", orange="#C9A386", green="#9DB39A", cyan="#9AB8B6", blue="#9AA8BF", magenta="#B3A0B8", brown="#9C8B78",
        bright_red="#DDA8A4", bright_yellow="#DDD3B0", bright_green="#B8CCB5", bright_cyan="#B8D0CE", bright_blue="#B8C3D6", bright_magenta="#CCBDD1",
        border="#E6E6E1 #8F8F89 #E6E6E1 45deg", border_inactive="#262624",
    ),
    "taylor-swift-evermore": dict(
        era="Evermore", mode="dark",
        accent="#D9914A", selection="#3D2B1D", muted="#6E5A48",
        background="#18120D", dark_background="#120D09", darker_background="#0C0906", lighter_background="#221A13",
        foreground="#F2E6D8", dark_foreground="#A6907B", light_foreground="#E0CFBC", bright_foreground="#FFF9F2",
        red="#D9694F", yellow="#E0B56A", orange="#D9914A", green="#9BAF72", cyan="#88B3A6", blue="#8FA3C2", magenta="#C4939C", brown="#A87850",
        bright_red="#E88C76", bright_yellow="#EDCB8F", bright_green="#B6C793", bright_cyan="#A8CBC0", bright_blue="#AEBED6", bright_magenta="#D8B0B7",
        border="#D9914A #E0B56A #8A5A36 45deg", border_inactive="#2E2219",
    ),
    "taylor-swift-midnights": dict(
        era="Midnights", mode="dark",
        accent="#9D8CF5", selection="#2A2A5C", muted="#5B5A8C",
        background="#0B1028", dark_background="#080C1F", darker_background="#050816", lighter_background="#131A38",
        foreground="#E9E6FA", dark_foreground="#8A87B3", light_foreground="#CFCBEE", bright_foreground="#FFFFFF",
        red="#EF6F8E", yellow="#E8D5A3", orange="#F2A07A", green="#7ACFAE", cyan="#7FC4F0", blue="#8299F5", magenta="#C78CF0", brown="#A3877A",
        bright_red="#F7929F", bright_yellow="#F5E6BE", bright_green="#9EE0C6", bright_cyan="#A8D9F7", bright_blue="#A8B8FA", bright_magenta="#DCB0F7",
        border="#18244D #9D8CF5 #E8D5A3 45deg", border_inactive="#1A2148",
    ),
    "taylor-swift-tortured-poets": dict(
        era="The Tortured Poets Department", mode="light",
        accent="#5C4F42", selection="#E3DCCB", muted="#C9C0AE",
        background="#F4EFE4", dark_background="#EAE3D4", darker_background="#DFD7C6", lighter_background="#FAF7F0",
        foreground="#26231F", dark_foreground="#7A7268", light_foreground="#45403A", bright_foreground="#141210",
        red="#9E3B32", yellow="#8A6A14", orange="#A3541F", green="#4E6B3A", cyan="#2F6B6B", blue="#3D527A", magenta="#7A4466", brown="#6B4E33",
        bright_red="#B0483E", bright_yellow="#9E7A1C", bright_green="#5C7D46", bright_cyan="#3A7D7D", bright_blue="#4A6290", bright_magenta="#8C527A",
        border="#26231F #7A7268 #26231F 45deg", border_inactive="#D6CEBD",
    ),
    "taylor-swift-showgirl": dict(
        era="The Life of a Showgirl", mode="dark",
        accent="#FF8A3D", selection="#43281A", muted="#755A48",
        background="#150F0B", dark_background="#100B08", darker_background="#0A0705", lighter_background="#211812",
        foreground="#FBEFE3", dark_foreground="#AD9480", light_foreground="#EBD9C6", bright_foreground="#FFFBF6",
        red="#EF5A5A", yellow="#F2C35C", orange="#FF8A3D", green="#3FC48A", cyan="#5CCFC0", blue="#7FA6E8", magenta="#E67FB5", brown="#B0784A",
        bright_red="#F78585", bright_yellow="#F8D88A", bright_green="#6EDCA8", bright_cyan="#8AE2D6", bright_blue="#A6C0F2", bright_magenta="#F2A6CE",
        border="#FF8A3D #F2C35C #3FC48A 45deg", border_inactive="#2E2118",
    ),
}

ORDER = ["mode", "accent", "selection", "muted",
         "background", "dark_background", "darker_background", "lighter_background",
         "foreground", "dark_foreground", "light_foreground", "bright_foreground",
         "red", "yellow", "orange", "green", "cyan", "blue", "magenta", "brown",
         "bright_red", "bright_yellow", "bright_green", "bright_cyan", "bright_blue", "bright_magenta"]
ANSI = ["red", "yellow", "orange", "green", "cyan", "blue", "magenta",
        "bright_red", "bright_yellow", "bright_green", "bright_cyan", "bright_blue", "bright_magenta"]


def lum(hex_color):
    h = hex_color.lstrip("#")
    out = []
    for i in (0, 2, 4):
        c = int(h[i:i + 2], 16) / 255
        out.append(c / 12.92 if c <= 0.03928 else ((c + 0.055) / 1.055) ** 2.4)
    return 0.2126 * out[0] + 0.7152 * out[1] + 0.0722 * out[2]


def contrast(a, b):
    la, lb = sorted((lum(a), lum(b)), reverse=True)
    return (la + 0.05) / (lb + 0.05)


def check(slug, p):
    errs = []
    bg = p["background"]
    c = contrast(p["foreground"], bg)
    if c < 7:
        errs.append(f"foreground {c:.2f}:1 < 7")
    for k in ["accent"] + ANSI:
        c = contrast(p[k], bg)
        if c < 3:
            errs.append(f"{k} {p[k]} {c:.2f}:1 < 3")
    return errs


def render(slug, p):
    lines = [f"# Taylor Swift: The Eras Collection" + ("" if slug == "taylor-swift" else f" - {p['era']}"), "# Generated by tools/palettes.py. Edit there, not here.", ""]
    groups = [ORDER[:1], ORDER[1:4], ORDER[4:8], ORDER[8:12], ORDER[12:20], ORDER[20:]]
    for g in groups:
        for k in g:
            lines.append(f'{k} = "{p[k]}"')
        lines.append("")
    lines.append(f'hyprland_active_border = "{p["border"]}"')
    lines.append(f'hyprland_inactive_border = "{p["border_inactive"]}"')
    return "\n".join(lines) + "\n"


def main():
    only_check = "--check" in sys.argv
    failed = False
    for slug, p in PALETTES.items():
        errs = check(slug, p)
        status = "ok" if not errs else "FAIL: " + "; ".join(errs)
        print(f"{slug:32} fg {contrast(p['foreground'], p['background']):5.2f}:1  {status}")
        failed |= bool(errs)
        if not only_check:
            d = os.path.join(ROOT, "themes", slug)
            os.makedirs(d, exist_ok=True)
            with open(os.path.join(d, "colors.toml"), "w") as f:
                f.write(render(slug, p))
    sys.exit(1 if failed else 0)


if __name__ == "__main__":
    main()
