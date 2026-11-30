#ifndef TILE_TYPES
#define TILE_TYPES

include "mlir/IR/AttrTypeBase.td"
include "mlir/IR/CommonTypeConstraints.td"
include "Tile/TileDialect.td"

class Tile_Type<string name, string typeMnemonic> : TypeDef<Tile_Dialect, name> {
  let mnemonic = typeMnemonic;
}

def Tile: Tile_Type<"Tile", "tile"> {
  let summary = "Two-dimensional block of numbers";
  let description = [{
    A type for a two-dimensional block of numbers with a fixed shape.
  }];

  let parameters = (ins 
    "int":$rows, 
    "int":$cols, 
    AnyTypeOf<[AnyInteger, AnyFloat]>:$elemType
  );

  let hasCustomAssemblyFormat = 1;
  let genVerifyDecl = 1;
}

#endif // TILE_TYPES
