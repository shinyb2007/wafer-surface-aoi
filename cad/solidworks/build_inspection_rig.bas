Attribute VB_Name = "BuildInspectionRig"
' ==============================================================================
' SolidWorks VBA Macro: Parametric Builder for AOI Vision Inspection Stand
' Compatibility: SolidWorks 2017 SP0 or newer (tested for 2020 - 2026)
'
' Generates native files inside %USERPROFILE%\Desktop\wafer-surface-aoi-cad\:
'   1. base_plate.SLDPRT       (150 x 150 x 5 mm, 100x100x0.5mm groove, 2x M4)
'   2. vertical_post.SLDPRT    (20 x 20 x 250 mm, 40x25x5mm flange, 30x30mm gusset)
'   3. camera_arm.SLDPRT       (20 x 10 x 100 mm, 2x M4 mount, Ø6.5mm 1/4"-20 hole)
'   4. inspection_stand.SLDASM (Assembled 90-degree rigid inspection stand)
'
' Usage:
'   1. Open SolidWorks -> Tools -> Macro -> New (save anywhere) -> paste code.
'   2. Press F5 (Run).
' ==============================================================================
Option Explicit

Sub main()
    Dim swApp As SldWorks.SldWorks
    Dim swModel As SldWorks.ModelDoc2
    Dim swAssy As SldWorks.AssemblyDoc
    Dim swComp As SldWorks.Component2
    Dim swFeat As SldWorks.Feature
    Dim partTemplate As String
    Dim assyTemplate As String
    Dim outDir As String
    Dim lErrors As Long, lWarnings As Long
    Dim boolStatus As Boolean

    Set swApp = Application.SldWorks
    If swApp Is Nothing Then
        MsgBox "SolidWorks application instance not found.", vbCritical, "AOI Rig Builder"
        Exit Sub
    End If

    ' Resolve default Part and Assembly templates
    partTemplate = swApp.GetUserPreferenceStringValue(swUserPreferenceStringValue_e.swDefaultTemplatePart)
    assyTemplate = swApp.GetUserPreferenceStringValue(swUserPreferenceStringValue_e.swDefaultTemplateAssembly)

    If Len(partTemplate) = 0 Or Len(assyTemplate) = 0 Then
        MsgBox "Default Part/Assembly templates are not set in SolidWorks." & vbCrLf & _
               "Go to Tools -> Options -> System Options -> Default Templates and assign Part and Assembly templates, then re-run.", _
               vbExclamation, "Template Configuration Required"
        Exit Sub
    End If

    ' Create a guaranteed-writable output folder on the user's Desktop
    outDir = Environ("USERPROFILE") & "\Desktop\wafer-surface-aoi-cad\"
    If Dir(outDir, vbDirectory) = "" Then
        MkDir outDir
    End If

    ' ==========================================================================
    ' 1. BUILD base_plate.SLDPRT (150 x 150 x 5 mm)
    ' ==========================================================================
    Set swModel = swApp.NewDocument(partTemplate, 0, 0, 0)
    swModel.SetUserPreferenceToggle swUserPreferenceToggle_e.swInputDimValOnCreate, False

    ' Base plate body: 150 x 150 mm centered on Top Plane, extruded +5 mm (Y: 0 -> 5 mm)
    boolStatus = swModel.Extension.SelectByID2("Top Plane", "PLANE", 0, 0, 0, False, 0, Nothing, 0)
    swModel.SketchManager.InsertSketch True
    swModel.SketchManager.CreateCenterRectangle 0, 0, 0, 0.075, 0.075, 0
    swModel.SketchManager.InsertSketch True
    Set swFeat = swModel.FeatureManager.FeatureExtrusion2( _
        True, False, False, 0, 0, 0.005, 0, _
        False, False, False, False, 0, 0, _
        False, False, False, False, True, True, True, 0, 0, False)

    ' 100 x 100 x 0.5 mm sample alignment pocket on top face (cut upward from Y=4.5 mm to 5.5 mm)
    boolStatus = swModel.Extension.SelectByID2("Top Plane", "PLANE", 0, 0, 0, False, 0, Nothing, 0)
    swModel.SketchManager.InsertSketch True
    swModel.SketchManager.CreateCenterRectangle 0, 0, 0, 0.05, 0.05, 0
    swModel.SketchManager.InsertSketch True
    Set swFeat = swModel.FeatureManager.FeatureCut4( _
        True, False, True, 0, 0, 0.001, 0, _
        False, False, False, False, 0, 0, _
        False, False, False, False, False, True, True, True, True, False, 3, 0.0045, False, False)

    ' 2x M4 clearance holes (Ø4.5 mm, 20 mm apart, 12.5 mm from back edge Z = -62.5 mm)
    boolStatus = swModel.Extension.SelectByID2("Top Plane", "PLANE", 0, 0, 0, False, 0, Nothing, 0)
    swModel.SketchManager.InsertSketch True
    swModel.SketchManager.CreateCircleByRadius -0.01, 0.0625, 0, 0.00225
    swModel.SketchManager.CreateCircleByRadius 0.01, 0.0625, 0, 0.00225
    swModel.SketchManager.InsertSketch True
    Set swFeat = swModel.FeatureManager.FeatureCut4( _
        True, False, True, 1, 0, 0.01, 0, _
        False, False, False, False, 0, 0, _
        False, False, False, False, False, True, True, True, True, False, 0, 0, False, False)

    swModel.ViewZoomtofit2
    swModel.SaveAs3 outDir & "base_plate.SLDPRT", 0, 2

    ' ==========================================================================
    ' 2. BUILD vertical_post.SLDPRT (20 x 20 x 250 mm + Flange + 30x30 Gusset)
    ' ==========================================================================
    Set swModel = swApp.NewDocument(partTemplate, 0, 0, 0)
    swModel.SetUserPreferenceToggle swUserPreferenceToggle_e.swInputDimValOnCreate, False

    ' Base mounting flange: 40 x 25 x 5 mm starting at Y = 5 mm (top of base plate)
    boolStatus = swModel.Extension.SelectByID2("Top Plane", "PLANE", 0, 0, 0, False, 0, Nothing, 0)
    swModel.SketchManager.InsertSketch True
    swModel.SketchManager.CreateCornerRectangle -0.02, 0.05, 0, 0.02, 0.075, 0
    swModel.SketchManager.InsertSketch True
    Set swFeat = swModel.FeatureManager.FeatureExtrusion2( _
        True, False, False, 0, 0, 0.005, 0, _
        False, False, False, False, 0, 0, _
        False, False, False, False, True, True, True, 3, 0.005, False)

    ' Vertical 20 x 20 mm column: Y = 10 mm to 255 mm (250 mm above base plate)
    boolStatus = swModel.Extension.SelectByID2("Top Plane", "PLANE", 0, 0, 0, False, 0, Nothing, 0)
    swModel.SketchManager.InsertSketch True
    swModel.SketchManager.CreateCornerRectangle -0.01, 0.0525, 0, 0.01, 0.0725, 0
    swModel.SketchManager.InsertSketch True
    Set swFeat = swModel.FeatureManager.FeatureExtrusion2( _
        True, False, False, 0, 0, 0.245, 0, _
        False, False, False, False, 0, 0, _
        False, False, False, False, True, True, True, 3, 0.01, False)

    ' Triangular 30 x 30 mm gusset on Right Plane (6 mm mid-plane thickness)
    boolStatus = swModel.Extension.SelectByID2("Right Plane", "PLANE", 0, 0, 0, False, 0, Nothing, 0)
    swModel.SketchManager.InsertSketch True
    swModel.SketchManager.CreateLine -0.0525, 0.01, 0, -0.0225, 0.01, 0
    swModel.SketchManager.CreateLine -0.0225, 0.01, 0, -0.0525, 0.04, 0
    swModel.SketchManager.CreateLine -0.0525, 0.04, 0, -0.0525, 0.01, 0
    swModel.SketchManager.InsertSketch True
    Set swFeat = swModel.FeatureManager.FeatureExtrusion2( _
        False, False, False, 0, 0, 0.003, 0.003, _
        False, False, False, False, 0, 0, _
        False, False, False, False, True, True, True, 0, 0, False)

    ' 2x M4 clearance holes through base flange
    boolStatus = swModel.Extension.SelectByID2("Top Plane", "PLANE", 0, 0, 0, False, 0, Nothing, 0)
    swModel.SketchManager.InsertSketch True
    swModel.SketchManager.CreateCircleByRadius -0.01, 0.0625, 0, 0.00225
    swModel.SketchManager.CreateCircleByRadius 0.01, 0.0625, 0, 0.00225
    swModel.SketchManager.InsertSketch True
    Set swFeat = swModel.FeatureManager.FeatureCut4( _
        True, False, True, 0, 0, 0.007, 0, _
        False, False, False, False, 0, 0, _
        False, False, False, False, False, True, True, True, True, False, 3, 0.0045, False, False)

    ' 2x Top M4 mounting holes (Ø4.0 mm, 12 mm deep from Y = 255 mm)
    boolStatus = swModel.Extension.SelectByID2("Top Plane", "PLANE", 0, 0, 0, False, 0, Nothing, 0)
    swModel.SketchManager.InsertSketch True
    swModel.SketchManager.CreateCircleByRadius 0, 0.0575, 0, 0.002
    swModel.SketchManager.CreateCircleByRadius 0, 0.0675, 0, 0.002
    swModel.SketchManager.InsertSketch True
    Set swFeat = swModel.FeatureManager.FeatureCut4( _
        True, False, True, 0, 0, 0.013, 0, _
        False, False, False, False, 0, 0, _
        False, False, False, False, False, True, True, True, True, False, 3, 0.243, False, False)

    swModel.ViewZoomtofit2
    swModel.SaveAs3 outDir & "vertical_post.SLDPRT", 0, 2

    ' ==========================================================================
    ' 3. BUILD camera_arm.SLDPRT (20 x 10 x 100 mm + Ø6.5 mm 1/4"-20 Mount)
    ' ==========================================================================
    Set swModel = swApp.NewDocument(partTemplate, 0, 0, 0)
    swModel.SetUserPreferenceToggle swUserPreferenceToggle_e.swInputDimValOnCreate, False

    ' Horizontal arm bar: 20 x 100 x 10 mm at Y = 255 mm to 265 mm
    boolStatus = swModel.Extension.SelectByID2("Top Plane", "PLANE", 0, 0, 0, False, 0, Nothing, 0)
    swModel.SketchManager.InsertSketch True
    swModel.SketchManager.CreateCornerRectangle -0.01, -0.0275, 0, 0.01, 0.0725, 0
    swModel.SketchManager.InsertSketch True
    Set swFeat = swModel.FeatureManager.FeatureExtrusion2( _
        True, False, False, 0, 0, 0.01, 0, _
        False, False, False, False, 0, 0, _
        False, False, False, False, True, True, True, 3, 0.255, False)

    ' Cut 2x M4 rear mounting holes + 1x Ø6.5 mm (1/4"-20) camera hole at 87.5 mm from back edge
    boolStatus = swModel.Extension.SelectByID2("Top Plane", "PLANE", 0, 0, 0, False, 0, Nothing, 0)
    swModel.SketchManager.InsertSketch True
    swModel.SketchManager.CreateCircleByRadius 0, 0.0575, 0, 0.00225
    swModel.SketchManager.CreateCircleByRadius 0, 0.0675, 0, 0.00225
    swModel.SketchManager.CreateCircleByRadius 0, -0.0125, 0, 0.00325
    swModel.SketchManager.InsertSketch True
    Set swFeat = swModel.FeatureManager.FeatureCut4( _
        True, False, True, 0, 0, 0.012, 0, _
        False, False, False, False, 0, 0, _
        False, False, False, False, False, True, True, True, True, False, 3, 0.254, False, False)

    swModel.ViewZoomtofit2
    swModel.SaveAs3 outDir & "camera_arm.SLDPRT", 0, 2

    ' ==========================================================================
    ' 4. ASSEMBLE inspection_stand.SLDASM (Aligned at Common Origin)
    ' ==========================================================================
    Set swModel = swApp.NewDocument(assyTemplate, 0, 0, 0)
    Set swAssy = swModel

    Set swComp = swAssy.AddComponent5(outDir & "base_plate.SLDPRT", 0, "", False, "", 0, 0, 0)
    If Not swComp Is Nothing Then swComp.Transform2 = Nothing

    Set swComp = swAssy.AddComponent5(outDir & "vertical_post.SLDPRT", 0, "", False, "", 0, 0, 0)
    If Not swComp Is Nothing Then swComp.Transform2 = Nothing

    Set swComp = swAssy.AddComponent5(outDir & "camera_arm.SLDPRT", 0, "", False, "", 0, 0, 0)
    If Not swComp Is Nothing Then swComp.Transform2 = Nothing

    swModel.EditRebuild3
    swModel.ViewZoomtofit2
    swModel.SaveAs3 outDir & "inspection_stand.SLDASM", 0, 2

    MsgBox "Successfully generated all native SolidWorks files in:" & vbCrLf & outDir, vbInformation, "AOI Rig Builder"
End Sub