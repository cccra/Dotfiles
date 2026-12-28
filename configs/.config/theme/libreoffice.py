#!/usr/bin/env python3
# Give LibreOffice icons in the colours of the palette, and let everything else in it follow
# the desktop. The `theme` command runs this.
#
#   libreoffice.py light|dark
#
# The colours of its windows are GTK's. LibreOffice takes them again while it runs, but only
# when its own themes are off. The icons are Sifr, LibreOffice's one-colour set, drawn again
# in the colours that `theme` writes to ~/.local/state/theme/libreoffice/.
#
# LibreOffice looks for icon sets when it starts, and keeps its settings in memory, to write
# them over the file. So all is set up while it is closed, and an open one is only told which
# of the two sets to show.
import colorsys
import hashlib
import os
import re
import shutil
import subprocess
import sys
import time
import zipfile

PROFILE = os.path.expanduser("~/.config/libreoffice/4")
SETTINGS = PROFILE + "/user/registrymodifications.xcu"
ICONS = os.path.expanduser("~/.local/state/theme/libreoffice")
SIFR = "/usr/lib/libreoffice/share/config/images_%s.zip"
SETS = {"light": ("palette_svg", "sifr_svg"), "dark": ("palette_dark_svg", "sifr_dark_svg")}
# Sifr's own colours, of its lines and of what is behind them.
SIFR_INK = {"light": "#2e3436", "dark": "#efefef"}
SIFR_PAPER = {"light": "#fafafa", "dark": "#242424"}

PIPE = "pipe,name=desktop-theme-%d;urp" % os.getuid()

MISC = "/org.openoffice.Office.Common/Misc"
APPEARANCE = "/org.openoffice.Office.Common/Appearance"
SCHEME = "/org.openoffice.Office.UI/ColorScheme"
ICON_PATH = ("/org.openoffice.Office.Paths/Paths/"
             "org.openoffice.Office.Paths:NamedPath['Iconset']")


# ── Icons ───────────────────────────────────────────────────────────

def rgb(colour):
    digits = colour[1:]
    if len(digits) == 3:
        digits = "".join(c * 2 for c in digits)
    return [int(digits[i:i + 2], 16) / 255 for i in (0, 2, 4)]


def recolour(colour, theme, palette):
    """The palette's version of one of Sifr's colours."""
    r, g, b = rgb(colour)
    if max(r, g, b) - min(r, g, b) < 0.1:
        # A grey: as far between the ink and the paper as it was.
        paper, ink = sum(rgb(SIFR_PAPER[theme])), sum(rgb(SIFR_INK[theme]))
        part = min(1, max(0, (r + g + b - paper) / (ink - paper)))
        mixed = [p + (i - p) * part for p, i in zip(rgb(palette["paper"]), rgb(palette["ink"]))]
        return "#" + "".join("%02x" % round(c * 255) for c in mixed)
    hue = colorsys.rgb_to_hls(r, g, b)[0] * 360
    if 15 <= hue < 75:
        return palette["amber"]
    if 75 <= hue < 170:
        return palette["green"]
    if 170 <= hue < 270:
        return palette["blue"]
    return palette["red"]


def recolour_svg(svg, theme, palette):
    svg = re.sub(r'((?:fill|stroke|stop-color)(?:="|:))(#(?:[0-9a-f]{6}|[0-9a-f]{3}))\b',
                 lambda m: m[1] + recolour(m[2], theme, palette), svg, flags=re.I)
    # What has no colour is black.
    head = re.search(r"<svg\b[^>]*>", svg)
    if head and " fill=" not in head[0]:
        svg = svg.replace("<svg", '<svg fill="%s"' % palette["ink"], 1)
    return svg


def make_icons(theme):
    """Draw the set again if the palette, LibreOffice or this file has changed."""
    name, source = SETS[theme]
    source = SIFR % source
    target = "%s/images_%s.zip" % (ICONS, name)
    with open("%s/%s.conf" % (ICONS, theme)) as f:
        colours = f.read()
    with open(__file__, "rb") as f:
        made_from = [colours.encode(), f.read(), str(os.stat(source).st_mtime_ns).encode()]
    stamp = hashlib.sha256(b"\0".join(made_from)).hexdigest().encode()
    if os.path.exists(target):
        with zipfile.ZipFile(target) as old:
            if old.comment == stamp:
                return

    palette = dict(line.split() for line in colours.splitlines())
    with zipfile.ZipFile(source) as sifr, \
            zipfile.ZipFile(target + ".new", "w", zipfile.ZIP_DEFLATED, compresslevel=1) as new:
        names = set(sifr.namelist())
        for entry in names:
            data = sifr.read(entry)
            if entry.endswith(".svg"):
                data = recolour_svg(data.decode(), theme, palette).encode()
            elif entry.endswith(".png") and entry[:-4] + ".svg" in names:
                continue        # it would be shown before the drawing
            new.writestr(entry, data)
        new.comment = stamp
    # The icons that LibreOffice has drawn from the old set.
    shutil.rmtree("%s/cache/%s" % (PROFILE, name), ignore_errors=True)
    os.replace(target + ".new", target)


# ── Settings ────────────────────────────────────────────────────────

def write_settings(theme):
    with open(SETTINGS, encoding="utf-8") as f:
        old = f.read()

    new = old
    for path, name, value in [
        (APPEARANCE, "ApplicationAppearance", "0"),     # light or dark: as the desktop
        (APPEARANCE, "LibreOfficeTheme", "0"),          # its own themes: off
        (SCHEME, "CurrentColorScheme", "COLOR_SCHEME_LIBREOFFICE_AUTOMATIC"),
        (ICON_PATH, "UserPaths", "<it>file://%s</it>" % ICONS),
        (MISC, "SymbolStyle", SETS[theme][0]),
    ]:
        line = ('<item oor:path="%s"><prop oor:name="%s" oor:op="fuse"><value>%s</value></prop></item>\n'
                % (path, name, value))
        found = re.compile(r'<item oor:path="%s"><prop oor:name="%s".*?</item>\n?'
                           % (re.escape(path).replace("'", "(?:'|&apos;)"), name))
        if found.search(new):
            new = found.sub(lambda _: line, new, count=1)
        else:
            new = new.replace("</oor:items>", line + "</oor:items>")
    if new != old:
        with open(SETTINGS + ".new", "w", encoding="utf-8") as f:
            f.write(new)
        os.chmod(SETTINGS + ".new", os.stat(SETTINGS).st_mode & 0o777)
        os.replace(SETTINGS + ".new", SETTINGS)


def soffice(option):
    """Hand an option to the LibreOffice that runs."""
    subprocess.run(["soffice", option], timeout=20, check=True)


def tell_running(theme):
    import uno
    from com.sun.star.beans import PropertyValue
    from com.sun.star.connection import NoConnectException

    local = uno.getComponentContext()
    resolver = local.ServiceManager.createInstanceWithContext(
        "com.sun.star.bridge.UnoUrlResolver", local)

    # It listens only for as long as this takes.
    soffice("--accept=" + PIPE)
    try:
        for attempt in range(50):
            try:
                context = resolver.resolve("uno:%s;StarOffice.ComponentContext" % PIPE)
                break
            except NoConnectException:
                time.sleep(0.1)
        else:
            sys.exit("libreoffice.py: LibreOffice does not answer")

        provider = context.ServiceManager.createInstanceWithContext(
            "com.sun.star.configuration.ConfigurationProvider", context)

        def access(path):
            return provider.createInstanceWithArguments(
                "com.sun.star.configuration.ConfigurationUpdateAccess",
                (PropertyValue(Name="nodepath", Value=path),))

        if "file://" + ICONS not in (access(ICON_PATH).UserPaths or ()):
            sys.exit("libreoffice.py: close LibreOffice and run `theme apply` once, to set it up")
        node = access(MISC)
        if node.SymbolStyle != SETS[theme][0]:
            node.SymbolStyle = SETS[theme][0]
            node.commitChanges()
    finally:
        soffice("--unaccept=" + PIPE)


if len(sys.argv) != 2 or sys.argv[1] not in SETS:
    sys.exit("usage: libreoffice.py light|dark")
if subprocess.run(["pgrep", "-u", str(os.getuid()), "-x", "soffice.bin"], stdout=subprocess.DEVNULL).returncode == 0:
    tell_running(sys.argv[1])
elif os.path.exists(SETTINGS):
    for each in SETS:
        make_icons(each)
    write_settings(sys.argv[1])
