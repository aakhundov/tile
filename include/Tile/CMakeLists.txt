add_mlir_dialect(TileOps tile)

# Attributes and enums of the tile dialect, defined in TileOps.td or in a file
# it includes.
set(LLVM_TARGET_DEFINITIONS TileOps.td)
mlir_tablegen(TileOpsAttrs.h.inc -gen-attrdef-decls -attrdefs-dialect=tile)
mlir_tablegen(TileOpsAttrs.cpp.inc -gen-attrdef-defs -attrdefs-dialect=tile)
mlir_tablegen(TileOpsEnums.h.inc -gen-enum-decls)
mlir_tablegen(TileOpsEnums.cpp.inc -gen-enum-defs)
add_public_tablegen_target(MLIRTileAttrsIncGen)

# Operation interfaces, defined in TileInterfaces.td itself: the generator
# skips interfaces defined in files that TileInterfaces.td includes.
set(LLVM_TARGET_DEFINITIONS TileInterfaces.td)
mlir_tablegen(TileInterfaces.h.inc -gen-op-interface-decls)
mlir_tablegen(TileInterfaces.cpp.inc -gen-op-interface-defs)
add_public_tablegen_target(MLIRTileInterfacesIncGen)

# Passes, defined in TilePasses.td under the group name Tile.
set(LLVM_TARGET_DEFINITIONS TilePasses.td)
mlir_tablegen(TilePasses.h.inc -gen-pass-decls -name Tile)
add_public_tablegen_target(MLIRTilePassesIncGen)
