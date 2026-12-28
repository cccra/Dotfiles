#!/usr/bin/env python3
# Give LibreOffice the light or dark version of its icons, and let everything else in it
# follow the desktop. The `theme` command runs this.
#
#   libreoffice.py light|dark
#
# The colours are GTK's. LibreOffice takes them again while it runs, but only when its own
# themes are off, and it never changes an icon set that was chosen in its options.
#
# An open LibreOffice keeps its settings in memory and writes them over the file, so it is
# told the new ones. For a closed one, they go into the file.
import os
import re
import subprocess
import sys
import time

PROFILE = os.path.expanduser("~/.config/libreoffice/4/user/registrymodifications.xcu")
PIPE = "pipe,name=desktop-theme-%d;urp" % os.getuid()

MISC = "/org.openoffice.Office.Common/Misc"
APPEARANCE = "/org.openoffice.Office.Common/Appearance"
SCHEME = "/org.openoffice.Office.UI/ColorScheme"

DEFAULT_ICONS = "sifr_svg"
WITH_DARK_ICONS = ("breeze", "colibre", "sifr", "sukapura")


def icons_for(theme, chosen):
    """The version for `theme` of the icon set chosen in LibreOffice's options."""
    if chosen in ("", "auto"):
        chosen = DEFAULT_ICONS
    family = chosen.split("_")[0]
    if family not in WITH_DARK_ICONS:
        return chosen
    dark = "_dark" if theme == "dark" else ""
    return family + dark + ("_svg" if chosen.endswith("_svg") else "")


def settings(theme, chosen):
    return [
        (APPEARANCE, "ApplicationAppearance", 0),   # light or dark: as the desktop
        (APPEARANCE, "LibreOfficeTheme", 0),        # its own themes: off
        (SCHEME, "CurrentColorScheme", "COLOR_SCHEME_LIBREOFFICE_AUTOMATIC"),
        (MISC, "SymbolStyle", icons_for(theme, chosen)),
    ]


def tell_running(theme):
    import uno
    from com.sun.star.beans import PropertyValue
    from com.sun.star.connection import NoConnectException

    local = uno.getComponentContext()
    resolver = local.ServiceManager.createInstanceWithContext(
        "com.sun.star.bridge.UnoUrlResolver", local)

    def connect():
        return resolver.resolve("uno:%s;StarOffice.ComponentContext" % PIPE)

    try:
        context = connect()
    except NoConnectException:
        # A second soffice hands this to the one that runs, which then listens until it quits.
        subprocess.run(["soffice", "--accept=" + PIPE], timeout=20, check=True)
        for attempt in range(50):
            try:
                context = connect()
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

    for path, name, value in settings(theme, access(MISC).SymbolStyle or ""):
        node = access(path)
        if node.getByName(name) != value:
            node.replaceByName(name, value)
            node.commitChanges()


def write_file(theme):
    with open(PROFILE, encoding="utf-8") as f:
        old = f.read()

    def item(path, name):
        return re.compile(r'<item oor:path="%s"><prop oor:name="%s"[^>]*>(?:<value>([^<]*)</value>)?</prop></item>\n?'
                          % (re.escape(path), name))

    new = old
    chosen = item(MISC, "SymbolStyle").search(old)
    for path, name, value in settings(theme, chosen and chosen[1] or ""):
        line = ('<item oor:path="%s"><prop oor:name="%s" oor:op="fuse"><value>%s</value></prop></item>\n'
                % (path, name, value))
        found = item(path, name)
        if found.search(new):
            new = found.sub(line, new, count=1)
        else:
            new = new.replace("</oor:items>", line + "</oor:items>")
    if new != old:
        with open(PROFILE + ".new", "w", encoding="utf-8") as f:
            f.write(new)
        os.chmod(PROFILE + ".new", os.stat(PROFILE).st_mode & 0o777)
        os.replace(PROFILE + ".new", PROFILE)


if len(sys.argv) != 2 or sys.argv[1] not in ("light", "dark"):
    sys.exit("usage: libreoffice.py light|dark")
if subprocess.run(["pgrep", "-u", str(os.getuid()), "-x", "soffice.bin"], stdout=subprocess.DEVNULL).returncode == 0:
    tell_running(sys.argv[1])
elif os.path.exists(PROFILE):
    write_file(sys.argv[1])
