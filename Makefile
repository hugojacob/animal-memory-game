OPENSCAD ?= /Applications/OpenSCAD-2021.01.app/Contents/MacOS/OpenSCAD
PYTHON ?= python3

CARDS_SCAD := scad/animal_memory_game.scad
NOTO_SCAD := scad/noto_animal_glyphs.scad
CASE_SCAD := scad/animal_memory_case.scad
BUILD_3MF := scripts/build_3mf.py

EMOJI_STYLE ?= mixed
SHOW_BORDER ?= true
CARD_COUNT ?= 30
DETENT_DEPTH ?= 0.55

CARDS_BLACK_STL := stl/animal_memory_plate_15_black.stl
CARDS_WHITE_STL := stl/animal_memory_plate_15_white.stl
CASE_BASE_STL := stl/animal_memory_case_base.stl
CASE_LID_STL := stl/animal_memory_case_lid.stl
PROJECT_3MF := animal_memory_game_P1S.3mf

PREVIEW_CARDS := images/preview_cards_3d.png
PREVIEW_CASE := images/preview_case_assembled.png
PREVIEW_SECTION := images/preview_case_section.png

CAMERA_CARDS ?= 0,0,420,0,0,0
CAMERA_CASE ?= 0,-180,140,0,0,28
IMG_SIZE ?= 1600,1200
COLOR_SCHEME ?= Tomorrow

.PHONY: all cards case 3mf previews clean help

all: cards case 3mf

cards: $(CARDS_BLACK_STL) $(CARDS_WHITE_STL)

case: $(CASE_BASE_STL) $(CASE_LID_STL)

3mf: $(PROJECT_3MF)

previews: $(PREVIEW_CARDS) $(PREVIEW_CASE) $(PREVIEW_SECTION)

$(CARDS_BLACK_STL): $(CARDS_SCAD) $(NOTO_SCAD)
	@mkdir -p stl
	$(OPENSCAD) -o $@ -D 'view_mode="export_black"' -D 'selection="plate_15"' -D 'emoji_style="$(EMOJI_STYLE)"' -D 'show_border=$(SHOW_BORDER)' $<

$(CARDS_WHITE_STL): $(CARDS_SCAD) $(NOTO_SCAD)
	@mkdir -p stl
	$(OPENSCAD) -o $@ -D 'view_mode="export_white"' -D 'selection="plate_15"' -D 'emoji_style="$(EMOJI_STYLE)"' -D 'show_border=$(SHOW_BORDER)' $<

$(CASE_BASE_STL): $(CASE_SCAD)
	@mkdir -p stl
	$(OPENSCAD) -o $@ -D 'view_mode="base_only"' -D 'card_count=$(CARD_COUNT)' -D 'detent_depth=$(DETENT_DEPTH)' $<

$(CASE_LID_STL): $(CASE_SCAD)
	@mkdir -p stl
	$(OPENSCAD) -o $@ -D 'view_mode="lid_only"' -D 'card_count=$(CARD_COUNT)' -D 'detent_depth=$(DETENT_DEPTH)' $<

$(PROJECT_3MF): $(CARDS_BLACK_STL) $(CARDS_WHITE_STL) $(CASE_BASE_STL) $(CASE_LID_STL) $(BUILD_3MF)
	$(PYTHON) $(BUILD_3MF) $(CARDS_BLACK_STL) $(CARDS_WHITE_STL) $(CASE_BASE_STL) $(CASE_LID_STL) $@

$(PREVIEW_CARDS): $(CARDS_SCAD) $(NOTO_SCAD)
	@mkdir -p images
	$(OPENSCAD) -o $@ --imgsize=$(IMG_SIZE) --camera=$(CAMERA_CARDS) --colorscheme=$(COLOR_SCHEME) -D 'view_mode="preview_face_up"' -D 'selection="plate_15"' -D 'emoji_style="$(EMOJI_STYLE)"' -D 'show_border=$(SHOW_BORDER)' $<

$(PREVIEW_CASE): $(CASE_SCAD)
	@mkdir -p images
	$(OPENSCAD) -o $@ --imgsize=$(IMG_SIZE) --camera=$(CAMERA_CASE) --colorscheme=$(COLOR_SCHEME) -D 'view_mode="assembled"' -D 'card_count=$(CARD_COUNT)' -D 'detent_depth=$(DETENT_DEPTH)' $<

$(PREVIEW_SECTION): $(CASE_SCAD)
	@mkdir -p images
	$(OPENSCAD) -o $@ --imgsize=$(IMG_SIZE) --camera=$(CAMERA_CASE) --colorscheme=$(COLOR_SCHEME) -D 'view_mode="section"' -D 'card_count=$(CARD_COUNT)' -D 'detent_depth=$(DETENT_DEPTH)' $<

clean:
	rm -f $(CARDS_BLACK_STL) $(CARDS_WHITE_STL) $(CASE_BASE_STL) $(CASE_LID_STL) $(PROJECT_3MF) $(PREVIEW_CARDS) $(PREVIEW_CASE) $(PREVIEW_SECTION)

help:
	@echo "Targets:"
	@echo "  make all       - Generate card STLs, case STLs, and $(PROJECT_3MF) (default)"
	@echo "  make cards     - Generate $(CARDS_BLACK_STL) and $(CARDS_WHITE_STL)"
	@echo "  make case      - Generate $(CASE_BASE_STL) and $(CASE_LID_STL)"
	@echo "  make 3mf       - Package STLs into $(PROJECT_3MF) for Bambu Studio"
	@echo "  make previews  - Render 3D preview PNGs in images/"
	@echo "  make clean     - Remove generated STL, 3MF, and 3D preview PNG files"
	@echo ""
	@echo "Variables:"
	@echo "  EMOJI_STYLE    - mixed, custom, or noto (default: $(EMOJI_STYLE))"
	@echo "  SHOW_BORDER    - true or false (default: $(SHOW_BORDER))"
	@echo "  CARD_COUNT     - Number of cards for case sizing (default: $(CARD_COUNT))"
	@echo "  DETENT_DEPTH   - Case snap detent depth in mm (default: $(DETENT_DEPTH))"
	@echo "  OPENSCAD       - Path to OpenSCAD binary (default: $(OPENSCAD))"
	@echo "  PYTHON         - Path to Python 3 binary (default: $(PYTHON))"
