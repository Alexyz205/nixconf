"""Seed FreeCAD 1.x preferences (home-manager activation).

The recolored preference pack is copied to user.cfg first; this script then
applies the nixconf best-practice defaults: metric mm, autosave, Blender-style
navigation, Part/PartDesign/Sketcher safety defaults, theme, and workbench.
The home-manager activation resets user.cfg/system.cfg once per preset version.
"""

import FreeCAD

units = FreeCAD.ParamGet("User parameter:BaseApp/Preferences/Units")
units.SetInt("UserSchema", 0)
units.SetBool("IgnoreProjectSchema", True)
units.SetInt("Decimals", 2)

document = FreeCAD.ParamGet("User parameter:BaseApp/Preferences/Document")
document.SetBool("AutoSaveEnabled", True)
document.SetInt("AutoSaveTimeout", 15)
document.SetBool("SaveThumbnail", True)
document.SetBool("CreateBackupFiles", True)
document.SetInt("CountBackupFiles", 2)
document.SetInt("CompressionLevel", 7)

view = FreeCAD.ParamGet("User parameter:BaseApp/Preferences/View")
view.SetString("NavigationStyle", "Gui::BlenderNavigationStyle")
# OrbitStyle 0 = Turntable, RotationMode 1 = Drag at cursor.
view.SetInt("OrbitStyle", 0)
view.SetInt("RotationMode", 1)
view.SetBool("ZoomAtCursor", True)
view.SetBool("InvertZoom", True)
view.SetBool("DisableTouchTilt", True)
view.SetFloat("Sensitivity", 2.0)
view.SetFloat("ZoomStep", 0.2)
view.SetBool("ResetCursorPosition", False)
view.SetBool("Orthographic", True)
view.SetString("NewDocumentCameraOrientation", "Isometric")
view.SetFloat("NewDocumentCameraScale", 100.0)
view.SetBool("UseVBO", True)
view.SetInt("RenderCache", 0)
view.SetInt("AntiAliasing", 4)
view.SetBool("ShowNaviCube", True)
view.SetBool("ShowRotationCenter", True)
view.SetBool("UseNavigationAnimations", True)
view.SetBool("UseSpinningAnimations", False)
view.SetInt("AnimationDuration", 500)
view.SetBool("EnableLongPressClarifySelection", True)
view.SetFloat("LongPressTimeout", 1.0)
view.SetBool("ShowAxisCross", False)
view.SetBool("ShowFPS", False)
view.SetBool("CornerCoordSystem", True)
view.SetInt("CornerCoordSystemSize", 10)
view.SetFloat("PickRadius", 5.0)
view.SetInt("MarkerSize", 9)
view.SetInt("TransparentObjectRenderType", 0)

navicube = FreeCAD.ParamGet("User parameter:BaseApp/Preferences/NaviCube")
navicube.SetInt("CornerNaviCube", 1)
navicube.SetInt("CubeSize", 132)
navicube.SetInt("InactiveOpacity", 50)
navicube.SetBool("NaviRotateToNearest", True)
navicube.SetBool("ShowCS", True)
navicube.SetInt("NaviStepByTurn", 8)

part = FreeCAD.ParamGet("User parameter:BaseApp/Preferences/Mod/Part")
part.SetBool("ParametricRefine", True)

part_boolean = FreeCAD.ParamGet("User parameter:BaseApp/Preferences/Mod/Part/Boolean")
part_boolean.SetBool("CheckModel", True)
part_boolean.SetBool("RefineModel", True)

part_design = FreeCAD.ParamGet("User parameter:BaseApp/Preferences/Mod/PartDesign")
part_design.SetBool("RefineModel", True)
part_design.SetBool("SwitchToTask", True)
part_design.SetBool("SwitchToWB", True)
part_design.SetBool("NewSketchUseAttachmentDialog", False)

sketcher = FreeCAD.ParamGet("User parameter:BaseApp/Preferences/Mod/Sketcher")
sketcher.SetBool("AutoRemoveRedundants", True)
sketcher.SetBool("RecalculateInitialSolutionWhileDragging", True)
sketcher.SetBool("LeaveSketchWithEscape", True)

sketcher_general = FreeCAD.ParamGet("User parameter:BaseApp/Preferences/Mod/Sketcher/General")
sketcher_general.SetBool("NotifyConstraintSubstitutions", True)
sketcher_general.SetBool("UnifiedCoincident", True)

main_window = FreeCAD.ParamGet("User parameter:BaseApp/Preferences/MainWindow")
main_window.SetString("StyleSheet", "CatppuccinNights.qss")
main_window.SetString("OverlayActiveStyleSheet", "CatppuccinNights_Overlay.qss")

general = FreeCAD.ParamGet("User parameter:BaseApp/Preferences/General")
general.SetString("AutoloadModule", "PartDesignWorkbench")
general.SetBool("ShowSplasher", False)
general.SetBool("ShowSplasherMessages", False)

FreeCAD.saveParameter()
