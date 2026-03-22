# Fighter Jet Engine (OpenSCAD)

Files created:

- `jet_engine.scad` — stylized fighter-jet engine model (OpenSCAD).

- `high_detail.scad` — higher-detail variant (OpenSCAD).
- `convert_mesh_to_step.py` — FreeCAD script to convert mesh (STL/OBJ) to STEP.

How to render/export:

1. Install OpenSCAD: https://www.openscad.org/
2. Open `jet_engine.scad` in OpenSCAD.
3. Press F5 to preview, F6 to compile for export-quality.
4. Export:
   - From GUI: File → Export → Export as STL/OBJ.
   - From CLI: `openscad -o jet_engine.stl jet_engine.scad` (creates `jet_engine.stl`).

Higher-detail and conversion workflow

1. Render high-detail model and export STL (OpenSCAD):

```bash
# from repository root
openscad -o jet_engine/high_detail.stl jet_engine/high_detail.scad
```

2. (Optional) Export OBJ for Blender:

```bash
openscad -o jet_engine/high_detail.obj jet_engine/high_detail.scad
# If your OpenSCAD doesn't support OBJ export, export STL and Blender can import STL.
```

3. Convert STL to STEP for Creo using FreeCAD (Windows example):

```powershell
# Adjust path to FreeCADCmd.exe for your install
"C:\Program Files\FreeCAD 0.20\bin\FreeCADCmd.exe" c:\Users\mrsha\Desktop\killinit\portfolio-v1\jet_engine\convert_mesh_to_step.py c:\Users\mrsha\Desktop\killinit\portfolio-v1\jet_engine\high_detail.stl c:\Users\mrsha\Desktop\killinit\portfolio-v1\jet_engine\high_detail.step
```

4. In Creo, import the resulting `high_detail.step` file.

Notes and caveats
- Mesh->CAD conversion is heuristic: results depend on mesh quality. Use `F6` in OpenSCAD before exporting to get a clean mesh.
- If FreeCAD fails to build a solid, it will try to export a compound shape. You may need to use FreeCAD's GUI to repair or refine the shape (Mesh → Create shape from mesh → Create solid from shell).
- For production engineering models, a parametric CAD tool (Fusion360, SolidWorks) or hand-modeled native CAD geometry is recommended.

If you want, I can:
- export STL/OBJ for you here (I can run OpenSCAD if you want me to attempt rendering), or
- increase blade fidelity or split parts for assembly (front fan, compressor, combustor, nozzle).

Notes:
- This is a stylized, parametrized model (not an exact engineering CAD model).
- I can produce variations (higher-fidelity blades, split parts for assembly, or export an OBJ) if you want — tell me which format or detail level.
