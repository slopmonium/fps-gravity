# SCons profile for Antinormal's export templates (Godot 4.8-stable).
# Drafted by audit_project.py from the project's code, scenes and settings, checked against that
# Godot version's class reference. Every switched-off line says why; if the game starts using that
# feature, switch it back on and regenerate the build profiles.
# Option names are checked against the pinned Godot source by check_options.py.

target = "template_release"
production = "yes"  # Static C++ runtime, no debug symbols.
optimize = "size_extra"  # -Os / /O1, no forced inlining. Desktop templates are built for speed.
# optimize=speed for desktop, vulkan=no for the web, lto=full, d3d12=no and metal=no are passed on the command line by build-template.sh: a profile
# file can't set them reliably (see the playbook's gotchas).
deprecated = "no"  # no compatibility shims for removed APIs (no deprecated class used)

opengl3 = "yes"  # Compatibility renderer (OpenGL): the web, and PCs without Vulkan
vulkan = "yes"  # Forward+ on desktop
angle = "no"  # needs a prebuilt third-party SDK; native GL is used

disable_physics_2d = "yes"  # only 3D is used; the audit is misled by `collider`, which both have
disable_navigation_2d = "yes"  # 2D navigation not used
disable_navigation_3d = "yes"  # 3D navigation not used
disable_xr = "yes"  # XR not used
minizip = "no"  # no run-time ZIP/PCK packs (data is embedded)
accesskit = "no"  # screen-reader bridge; needs a prebuilt SDK. Turn on (and pin the SDK) if accessibility matters
sdl = "no"  # no gamepad input

modules_enabled_by_default = "no"  # Start from nothing; add what the game needs.
module_freetype_enabled = "yes"  # font rasterising; any text needs it
module_glslang_enabled = "yes"  # compiles shaders for Vulkan
module_gdscript_enabled = "yes"  # uses GDScript at tests/run.gd:17
module_jolt_physics_enabled = "yes"  # project selects Jolt
module_ogg_enabled = "yes"  # needed by vorbis
module_svg_enabled = "yes"  # the default theme's icons are SVGs rendered at run time (~140 KB)
module_text_server_fb_enabled = "yes"  # simple text layout, no HarfBuzz/ICU
module_vorbis_enabled = "yes"  # uses 42 .ogg file(s), e.g. assets/music/calm.ogg
module_webp_enabled = "yes"  # 16 .webp file(s), e.g. assets/rooms/atrium_around.webp

# Linux
x11 = "yes"
wayland = "yes"  # native Wayland
libdecor = "yes"
dbus = "yes"  # dark-mode/portal/screensaver support through D-Bus (libdbus loads at run time; costs nothing to build)
speechd = "no"  # no TTS
fontconfig = "no"  # no system fonts
udev = "no"  # no gamepad hotplug needed
alsa = "yes"  # audio
pulseaudio = "yes"  # audio

# Windows
# NOT IN THIS GODOT VERSION: winrt = "no"  # only used for Windows text-to-speech

# Web
javascript_eval = "yes"  # JavaScriptBridge.eval() at src/game/fullscreen.gd:11
