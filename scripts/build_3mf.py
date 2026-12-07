#!/usr/bin/env python3
"""Package the 4 exported STL files into a 2-plate Bambu Studio .3mf project."""

import json
import os
import struct
import sys
import uuid
import zipfile
import xml.etree.ElementTree as ET


def read_binary_stl(path):
    """Read binary STL and return deduplicated (vertices, triangles) + bbox."""
    with open(path, "rb") as f:
        f.read(80)
        tri_count = struct.unpack("<I", f.read(4))[0]
        data = f.read(tri_count * 50)

    vert_map = {}
    vertices = []
    triangles = []

    def get_v(x, y, z):
        key = (round(x, 4), round(y, 4), round(z, 4))
        idx = vert_map.get(key)
        if idx is None:
            idx = len(vertices)
            vert_map[key] = idx
            vertices.append(key)
        return idx

    for i in range(tri_count):
        off = i * 50
        x1, y1, z1, x2, y2, z2, x3, y3, z3 = struct.unpack_from("<9f", data, off + 12)
        v1 = get_v(x1, y1, z1)
        v2 = get_v(x2, y2, z2)
        v3 = get_v(x3, y3, z3)
        if v1 != v2 and v2 != v3 and v3 != v1:
            triangles.append((v1, v2, v3))

    return vertices, triangles


def build_object_model_xml(meshes):
    """Build a 3D/Objects/*.model XML with globally unique object IDs."""
    parts = [
        '<?xml version="1.0" encoding="UTF-8"?>\n',
        '<model unit="millimeter" xml:lang="en-US"'
        ' xmlns="http://schemas.microsoft.com/3dmanufacturing/core/2015/02"'
        ' xmlns:p="http://schemas.microsoft.com/3dmanufacturing/production/2015/06">\n',
        ' <resources>\n',
    ]
    for obj_id, vertices, triangles in meshes:
        obj_uuid = str(uuid.uuid4())
        parts.append(f'  <object id="{obj_id}" p:UUID="{obj_uuid}" type="model">\n')
        parts.append('   <mesh>\n    <vertices>\n')
        parts.extend(
            f'     <vertex x="{x:.4f}" y="{y:.4f}" z="{z:.4f}"/>\n'
            for (x, y, z) in vertices
        )
        parts.append('    </vertices>\n    <triangles>\n')
        parts.extend(
            f'     <triangle v1="{a}" v2="{b}" v3="{c}"/>\n'
            for (a, b, c) in triangles
        )
        parts.append('    </triangles>\n   </mesh>\n  </object>\n')
    parts.append(' </resources>\n</model>\n')
    return "".join(parts)


def main():
    if len(sys.argv) != 6:
        print(
            "Usage: build_3mf.py <cards_black.stl> <cards_white.stl> "
            "<case_base.stl> <case_lid.stl> <output.3mf>",
            file=sys.stderr,
        )
        sys.exit(1)

    cards_black_stl, cards_white_stl, case_base_stl, case_lid_stl, out_3mf = sys.argv[1:6]

    cards_black_v, cards_black_t = read_binary_stl(cards_black_stl)
    cards_white_v, cards_white_t = read_binary_stl(cards_white_stl)
    case_base_v, case_base_t = read_binary_stl(case_base_stl)
    case_lid_v, case_lid_t = read_binary_stl(case_lid_stl)

    cards_model_xml = build_object_model_xml([
        (1, cards_black_v, cards_black_t),
        (2, cards_white_v, cards_white_t),
    ])
    case_base_model_xml = build_object_model_xml([(3, case_base_v, case_base_t)])
    case_lid_model_xml = build_object_model_xml([(4, case_lid_v, case_lid_t)])

    u_build = str(uuid.uuid4())
    u_obj10, u_obj20, u_obj30 = str(uuid.uuid4()), str(uuid.uuid4()), str(uuid.uuid4())
    u_c1, u_c2, u_c3, u_c4 = str(uuid.uuid4()), str(uuid.uuid4()), str(uuid.uuid4()), str(uuid.uuid4())
    u_i10, u_i20, u_i30 = str(uuid.uuid4()), str(uuid.uuid4()), str(uuid.uuid4())

    # Plate coordinates (Bambu Lab P1S 256 x 256 mm plates, spacing = 307.2 mm)
    p1_x, p1_y = 128.0, 128.0
    p2_cx, p2_cy = 435.2, 128.0
    base_x = p2_cx - 38.5
    lid_x = p2_cx + 38.5

    root_model_xml = f'''<?xml version="1.0" encoding="UTF-8"?>
<model unit="millimeter" xml:lang="en-US"
 xmlns="http://schemas.microsoft.com/3dmanufacturing/core/2015/02"
 xmlns:BambuStudio="http://schemas.bambulab.com/package/2021"
 xmlns:p="http://schemas.microsoft.com/3dmanufacturing/production/2015/06"
 requiredextensions="p">
 <metadata name="Application">BambuStudio-01.09.07.52</metadata>
 <metadata name="BambuStudio:3mfVersion">1</metadata>
 <metadata name="Title">Animal Emoji Memory Game &amp; Toddler Case (Bambu Lab P1S)</metadata>
 <resources>
  <object id="10" p:UUID="{u_obj10}" type="model">
   <components>
    <component p:path="/3D/Objects/cards.model" objectid="1" p:UUID="{u_c1}" transform="1 0 0 0 1 0 0 0 1 0 0 0"/>
    <component p:path="/3D/Objects/cards.model" objectid="2" p:UUID="{u_c2}" transform="1 0 0 0 1 0 0 0 1 0 0 0"/>
   </components>
  </object>
  <object id="20" p:UUID="{u_obj20}" type="model">
   <components>
    <component p:path="/3D/Objects/case_base.model" objectid="3" p:UUID="{u_c3}" transform="1 0 0 0 1 0 0 0 1 0 0 0"/>
   </components>
  </object>
  <object id="30" p:UUID="{u_obj30}" type="model">
   <components>
    <component p:path="/3D/Objects/case_lid.model" objectid="4" p:UUID="{u_c4}" transform="1 0 0 0 1 0 0 0 1 0 0 0"/>
   </components>
  </object>
 </resources>
 <build p:UUID="{u_build}">
  <item objectid="10" p:UUID="{u_i10}" transform="1 0 0 0 1 0 0 0 1 {p1_x:.4f} {p1_y:.4f} 0" printable="1"/>
  <item objectid="20" p:UUID="{u_i20}" transform="1 0 0 0 1 0 0 0 1 {base_x:.4f} {p2_cy:.4f} 0" printable="1"/>
  <item objectid="30" p:UUID="{u_i30}" transform="1 0 0 0 1 0 0 0 1 {lid_x:.4f} {p2_cy:.4f} 0" printable="1"/>
 </build>
</model>
'''

    content_types_xml = '''<?xml version="1.0" encoding="UTF-8"?>
<Types xmlns="http://schemas.openxmlformats.org/package/2006/content-types">
 <Default Extension="rels" ContentType="application/vnd.openxmlformats-package.relationships+xml"/>
 <Default Extension="model" ContentType="application/vnd.ms-package.3dmanufacturing-3dmodel+xml"/>
 <Default Extension="config" ContentType="text/plain"/>
 <Default Extension="json" ContentType="application/json"/>
</Types>
'''

    root_rels_xml = '''<?xml version="1.0" encoding="UTF-8"?>
<Relationships xmlns="http://schemas.openxmlformats.org/package/2006/relationships">
 <Relationship Target="/3D/3dmodel.model" Id="rel-1" Type="http://schemas.microsoft.com/3dmanufacturing/2013/01/3dmodel"/>
</Relationships>
'''

    model_rels_xml = '''<?xml version="1.0" encoding="UTF-8"?>
<Relationships xmlns="http://schemas.openxmlformats.org/package/2006/relationships">
 <Relationship Target="/3D/Objects/cards.model" Id="rel-1" Type="http://schemas.microsoft.com/3dmanufacturing/2013/01/3dmodel"/>
 <Relationship Target="/3D/Objects/case_base.model" Id="rel-2" Type="http://schemas.microsoft.com/3dmanufacturing/2013/01/3dmodel"/>
 <Relationship Target="/3D/Objects/case_lid.model" Id="rel-3" Type="http://schemas.microsoft.com/3dmanufacturing/2013/01/3dmodel"/>
</Relationships>
'''

    model_settings_xml = f'''<?xml version="1.0" encoding="UTF-8"?>
<config>
 <object id="10">
  <metadata key="name" value="Memory_Cards_15_Plate"/>
  <metadata key="extruder" value="1"/>
  <part id="1" subtype="normal_part">
   <metadata key="name" value="Cards_Black"/>
   <metadata key="extruder" value="1"/>
   <metadata key="matrix" value="1 0 0 0 0 1 0 0 0 0 1 0 0 0 0 1"/>
   <metadata key="source_file" value="{os.path.basename(cards_black_stl)}"/>
   <metadata key="source_object_id" value="0"/>
   <metadata key="source_volume_id" value="0"/>
  </part>
  <part id="2" subtype="normal_part">
   <metadata key="name" value="Cards_White_Emojis"/>
   <metadata key="extruder" value="2"/>
   <metadata key="matrix" value="1 0 0 0 0 1 0 0 0 0 1 0 0 0 0 1"/>
   <metadata key="source_file" value="{os.path.basename(cards_white_stl)}"/>
   <metadata key="source_object_id" value="0"/>
   <metadata key="source_volume_id" value="0"/>
  </part>
 </object>
 <object id="20">
  <metadata key="name" value="Toddler_Case_Base"/>
  <metadata key="extruder" value="1"/>
  <part id="3" subtype="normal_part">
   <metadata key="name" value="Case_Base"/>
   <metadata key="extruder" value="1"/>
   <metadata key="matrix" value="1 0 0 0 0 1 0 0 0 0 1 0 0 0 0 1"/>
   <metadata key="source_file" value="{os.path.basename(case_base_stl)}"/>
   <metadata key="source_object_id" value="0"/>
   <metadata key="source_volume_id" value="0"/>
  </part>
 </object>
 <object id="30">
  <metadata key="name" value="Toddler_Case_Lid"/>
  <metadata key="extruder" value="2"/>
  <part id="4" subtype="normal_part">
   <metadata key="name" value="Case_Lid"/>
   <metadata key="extruder" value="2"/>
   <metadata key="matrix" value="1 0 0 0 0 1 0 0 0 0 1 0 0 0 0 1"/>
   <metadata key="source_file" value="{os.path.basename(case_lid_stl)}"/>
   <metadata key="source_object_id" value="0"/>
   <metadata key="source_volume_id" value="0"/>
  </part>
 </object>
 <plate>
  <metadata key="plater_id" value="1"/>
  <metadata key="plater_name" value="Memory Cards - 15 Animals (Print 2x)"/>
  <metadata key="locked" value="false"/>
  <model_instance>
   <metadata key="object_id" value="10"/>
   <metadata key="instance_id" value="0"/>
   <metadata key="identify_id" value="101"/>
  </model_instance>
 </plate>
 <plate>
  <metadata key="plater_id" value="2"/>
  <metadata key="plater_name" value="Toddler Card Case (30 Cards)"/>
  <metadata key="locked" value="false"/>
  <model_instance>
   <metadata key="object_id" value="20"/>
   <metadata key="instance_id" value="0"/>
   <metadata key="identify_id" value="201"/>
  </model_instance>
  <model_instance>
   <metadata key="object_id" value="30"/>
   <metadata key="instance_id" value="0"/>
   <metadata key="identify_id" value="202"/>
  </model_instance>
 </plate>
 <assemble>
  <assemble_item object_id="10" instance_id="0" transform="1 0 0 0 1 0 0 0 1 0 0 0" offset="0 0 0"/>
  <assemble_item object_id="20" instance_id="0" transform="1 0 0 0 1 0 0 0 1 0 0 0" offset="0 0 0"/>
  <assemble_item object_id="30" instance_id="0" transform="1 0 0 0 1 0 0 0 1 0 0 0" offset="0 0 0"/>
 </assemble>
</config>
'''

    project_settings = {
        "printer_model": "Bambu Lab P1S",
        "printer_settings_id": "Bambu Lab P1S 0.4 nozzle",
        "printable_area": ["0x0", "256x0", "256x256", "0x256"],
        "printable_height": "256",
        "nozzle_diameter": ["0.4"],
        "filament_colour": ["#1A1A1A", "#FFFFFF"],
        "filament_type": ["PLA", "PLA"],
        "filament_settings_id": ["Bambu PLA Basic @BBL X1C", "Bambu PLA Basic @BBL X1C"],
        "layer_height": "0.2",
        "initial_layer_print_height": "0.2",
        "wall_generator": "arachne",
        "wall_loops": "3",
        "sparse_infill_density": "15%",
        "sparse_infill_pattern": "gyroid",
        "curr_bed_type": "Textured PEI Plate",
    }

    with zipfile.ZipFile(out_3mf, "w", compression=zipfile.ZIP_DEFLATED, compresslevel=6) as zf:
        zf.writestr("[Content_Types].xml", content_types_xml)
        zf.writestr("_rels/.rels", root_rels_xml)
        zf.writestr("3D/3dmodel.model", root_model_xml)
        zf.writestr("3D/_rels/3dmodel.model.rels", model_rels_xml)
        zf.writestr("3D/Objects/cards.model", cards_model_xml)
        zf.writestr("3D/Objects/case_base.model", case_base_model_xml)
        zf.writestr("3D/Objects/case_lid.model", case_lid_model_xml)
        zf.writestr("Metadata/model_settings.config", model_settings_xml)
        zf.writestr("Metadata/project_settings.config", json.dumps(project_settings, indent=2))

    with zipfile.ZipFile(out_3mf, "r") as zf:
        for name in zf.namelist():
            raw = zf.read(name)
            if name.endswith((".xml", ".rels", ".model")) or name == "Metadata/model_settings.config":
                ET.fromstring(raw)
            elif name == "Metadata/project_settings.config":
                json.loads(raw)

    print(f"Built {out_3mf} ({os.path.getsize(out_3mf) / 1024:.1f} KB)")


if __name__ == "__main__":
    main()
