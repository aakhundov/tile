#ifndef TILE_TILEOPS_H
#define TILE_TILEOPS_H

#include "mlir/Bytecode/BytecodeOpInterface.h"
#include "mlir/IR/BuiltinTypes.h"
#include "mlir/IR/Dialect.h"
#include "mlir/IR/OpDefinition.h"
#include "mlir/Interfaces/InferTypeOpInterface.h"
#include "mlir/Interfaces/SideEffectInterfaces.h"

#include "Tile/TileTypes.h"

#define GET_OP_CLASSES
#include "Tile/TileOps.h.inc"

#endif // TILE_TILEOPS_H
