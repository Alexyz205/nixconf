"""Seed Blender 5.x preferences (home-manager activation).

Runs with --factory-startup so the profile is reset to Blender defaults plus
the nixconf best-practice settings. Project .blend files and the startup file
are not touched.
"""

import os

import bpy

prefs = bpy.context.preferences


def set_pref(group, name, value):
    try:
        setattr(group, name, value)
    except Exception:
        pass


# Interface: useful feedback, no developer/debug chrome.
set_pref(prefs.view, "show_tooltips_python", True)
set_pref(prefs.view, "show_statusbar_memory", True)
set_pref(prefs.view, "show_statusbar_stats", True)
set_pref(prefs.view, "show_developer_ui", False)
set_pref(prefs.view, "smooth_view", 200)
set_pref(prefs.view, "use_save_prompt", True)
set_pref(prefs.view, "use_text_antialiasing", True)
set_pref(prefs.view, "use_mouse_over_open", False)

# Editing: deeper undo history, safe global undo.
set_pref(prefs.edit, "undo_steps", 64)
set_pref(prefs.edit, "undo_memory_limit", 0)
set_pref(prefs.edit, "use_global_undo", True)

# Files: autosave, two rolling backups, compression, no auto-run scripts.
set_pref(prefs.filepaths, "auto_save_time", 5)
set_pref(prefs.filepaths, "use_auto_save_temporary_files", True)
set_pref(prefs.filepaths, "save_version", 2)
set_pref(prefs.filepaths, "use_file_compression", True)
set_pref(prefs.filepaths, "use_load_ui", True)
set_pref(prefs.filepaths, "use_relative_paths", True)
set_pref(prefs.filepaths, "use_scripts_auto_execute", False)

# System: OpenGL is the stable Blender 5.2 LTS backend on Linux.
set_pref(prefs.system, "gpu_backend", "OPENGL")
set_pref(prefs.system, "viewport_aa", "8")
set_pref(prefs.system, "use_gpu_subdivision", True)

# Navigation: Blender-style turntable with cursor-aware zoom/depth.
set_pref(prefs.inputs, "view_rotate_method", "TURNTABLE")
set_pref(prefs.inputs, "use_auto_perspective", True)
set_pref(prefs.inputs, "use_zoom_to_mouse", True)
set_pref(prefs.inputs, "use_mouse_depth_navigate", True)
set_pref(prefs.inputs, "use_rotate_around_active", True)
set_pref(prefs.inputs, "invert_zoom_wheel", False)
set_pref(prefs.inputs, "invert_mouse_zoom", False)
set_pref(prefs.inputs, "view_zoom_method", "DOLLY")
set_pref(prefs.inputs, "view_zoom_axis", "VERTICAL")

# Active nixconf interface theme (installed as a user preset).
try:
    theme = os.path.join(
        bpy.utils.user_resource("SCRIPTS", path="presets/interface_theme", create=True),
        "Catppuccin Macchiato.xml",
    )
    if os.path.exists(theme):
        bpy.ops.script.execute_preset(
            filepath=theme,
            menu_idname="USERPREF_MT_interface_theme_presets",
        )
except Exception:
    pass

# Cycles: prefer OptiX on RTX hardware, fall back to CUDA, else stay on CPU.
try:
    cycles = prefs.addons["cycles"].preferences
    for kind in ("OPTIX", "CUDA"):
        try:
            cycles.compute_device_type = kind
            cycles.get_devices()
            gpu_devices = [device for device in cycles.devices if device.type == kind]
            if gpu_devices:
                for device in cycles.devices:
                    device.use = device.type == kind
                break
        except Exception:
            continue
    else:
        cycles.compute_device_type = "NONE"
except Exception:
    pass

bpy.ops.wm.save_userpref()
