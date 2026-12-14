# Testler için sahte tepsi uygulaması: StatusNotifierItem + dbusmenu.
# Gelen çağrıları $LOG'a yazar; "Çıkış" seçilince kapanır. Yalnızca özel veriyolunda çalışır.
import os

from gi.repository import Gio, GLib

SNI = """<node><interface name="org.kde.StatusNotifierItem">
<property name="Category" type="s" access="read"/>
<property name="Id" type="s" access="read"/>
<property name="Title" type="s" access="read"/>
<property name="Status" type="s" access="read"/>
<property name="IconName" type="s" access="read"/>
<property name="ItemIsMenu" type="b" access="read"/>
<property name="Menu" type="o" access="read"/>
<method name="Activate"><arg type="i" direction="in"/><arg type="i" direction="in"/></method>
</interface></node>"""

MENU = """<node><interface name="com.canonical.dbusmenu">
<property name="Version" type="u" access="read"/>
<property name="Status" type="s" access="read"/>
<method name="GetLayout"><arg type="i" direction="in"/><arg type="i" direction="in"/><arg type="as" direction="in"/>
<arg type="u" direction="out"/><arg type="(ia{sv}av)" direction="out"/></method>
<method name="GetGroupProperties"><arg type="ai" direction="in"/><arg type="as" direction="in"/>
<arg type="a(ia{sv})" direction="out"/></method>
<method name="Event"><arg type="i" direction="in"/><arg type="s" direction="in"/><arg type="v" direction="in"/><arg type="u" direction="in"/></method>
<method name="AboutToShow"><arg type="i" direction="in"/><arg type="b" direction="out"/></method>
</interface></node>"""


def text(label, **extra):
    props = {"label": GLib.Variant("s", label)}
    props.update(extra)
    return props


ENTRIES = {
    1: (text("Göster"), []),
    2: ({"type": GLib.Variant("s", "separator")}, []),
    3: (text("Durum", **{"children-display": GLib.Variant("s", "submenu")}), [4]),
    4: (text("Meşgul"), []),
    5: (text("Çıkış"), []),
}
ROOT = [1, 2, 3, 5]


def log(line):
    with open(os.environ["LOG"], "a", encoding="utf-8") as f:
        f.write("tray " + line + "\n")


def layout(ident):
    props, children = ENTRIES.get(ident, ({}, ROOT))
    return (ident, props, [GLib.Variant("(ia{sv}av)", layout(c)) for c in children])


def call(_bus, _sender, _path, _iface, method, params, invocation):
    args = params.unpack()
    if method == "Activate":
        log("Activate")
    elif method == "Event" and args[1] == "clicked":
        log(f"clicked {args[0]}")
        if args[0] == 5:
            GLib.timeout_add(100, loop.quit)
    if method == "GetLayout":
        invocation.return_value(GLib.Variant("(u(ia{sv}av))", (1, layout(args[0]))))
    elif method == "GetGroupProperties":
        found = [(i, ENTRIES[i][0]) for i in args[0] if i in ENTRIES]
        invocation.return_value(GLib.Variant("(a(ia{sv}))", (found,)))
    elif method == "AboutToShow":
        invocation.return_value(GLib.Variant("(b)", (False,)))
    else:
        invocation.return_value(None)


def read(_bus, _sender, _path, iface, name):
    if iface == "com.canonical.dbusmenu":
        return {"Version": GLib.Variant("u", 3), "Status": GLib.Variant("s", "normal")}[name]
    return {
        "Category": GLib.Variant("s", "ApplicationStatus"),
        "Id": GLib.Variant("s", "sahte"),
        "Title": GLib.Variant("s", "Sahte Uygulama"),
        "Status": GLib.Variant("s", "Active"),
        "IconName": GLib.Variant("s", "application-x-executable"),
        "ItemIsMenu": GLib.Variant("b", False),
        "Menu": GLib.Variant("o", "/MenuBar"),
    }[name]


def watcher_appeared(conn, *_):
    conn.call_sync(
        "org.kde.StatusNotifierWatcher", "/StatusNotifierWatcher", "org.kde.StatusNotifierWatcher",
        "RegisterStatusNotifierItem", GLib.Variant("(s)", ("/StatusNotifierItem",)),
        None, Gio.DBusCallFlags.NONE, -1, None,
    )


bus = Gio.bus_get_sync(Gio.BusType.SESSION)
bus.register_object("/StatusNotifierItem", Gio.DBusNodeInfo.new_for_xml(SNI).interfaces[0], call, read, None)
bus.register_object("/MenuBar", Gio.DBusNodeInfo.new_for_xml(MENU).interfaces[0], call, read, None)
Gio.bus_watch_name_on_connection(bus, "org.kde.StatusNotifierWatcher", Gio.BusNameWatcherFlags.NONE, watcher_appeared, None)
loop = GLib.MainLoop()
loop.run()
