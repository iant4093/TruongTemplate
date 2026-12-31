import os
app = defines["app"]; name = os.path.basename(app)[:-4]
files = [app]; symlinks = {"Applications": "/Applications"}
icon = defines["icon"]; background = defines["bg"]
W, H = int(defines["w"]), int(defines["h"])
window_rect = ((240, 160), (W, H))
default_view = "icon-view"
show_status_bar = show_tab_view = show_toolbar = show_pathbar = show_sidebar = False
arrange_by = None; label_pos = "bottom"; text_size = 14; icon_size = int(defines["s"])
icon_locations = {name + ".app": (int(defines["lx"]), int(defines["y"])), "Applications": (int(defines["rx"]), int(defines["y"]))}
hide_extension = [name + ".app"]
format = "UDZO"
