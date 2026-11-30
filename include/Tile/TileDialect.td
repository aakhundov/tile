#ifndef TILE_DIALECT
#define TILE_DIALECT

include "mlir/IR/OpBase.td"

def Tile_Dialect : Dialect {
  let name = "tile";
  let summary = "A small tile language.";
  let cppNamespace = "::mlir::tile";
}

#endif // TILE_DIALECT
