#include "Tile/TileDialect.h"
#include "Tile/TileOps.h"
#include "Tile/TileTypes.h"

using namespace mlir;
using namespace mlir::tile;

#include "Tile/TileOpsDialect.cpp.inc"

void TileDialect::initialize() {
  registerTypes();
  registerOperations();
}
