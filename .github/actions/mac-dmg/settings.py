# Window layout for dmgbuild. Positions match background.swift.
import os

app = defines["app"]  # noqa: F821 (dmgbuild provides it)
files = [app]
symlinks = {"Applications": "/Applications"}
icon = defines["icon"]  # noqa: F821
background = defines["background"]  # noqa: F821
format = "UDZO"
compression_level = 9

window_rect = ((240, 160), (760, 520))
default_view = "icon-view"
show_toolbar = show_sidebar = show_status_bar = show_tab_view = show_pathbar = False
arrange_by = None
icon_size = 160
text_size = 14
icon_locations = {os.path.basename(app): (208, 254), "Applications": (552, 254)}
