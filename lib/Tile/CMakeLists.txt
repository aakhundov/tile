add_mlir_dialect_library(MLIRTile
  TileDialect.cpp
  TileTypes.cpp
  TileOps.cpp

  ADDITIONAL_HEADER_DIRS
  ${PROJECT_SOURCE_DIR}/include/Tile

  DEPENDS
  MLIRTileOpsIncGen

  LINK_LIBS PUBLIC
  MLIRIR
  MLIRSideEffectInterfaces
  MLIRArithDialect
  MLIRMemRefDialect
  MLIRFuncDialect
  )
