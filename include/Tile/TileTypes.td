#ifndef TILE_TYPES
#define TILE_TYPES

include "mlir/IR/AttrTypeBase.td"
include "mlir/IR/BuiltinTypeInterfaces.td"
include "mlir/IR/CommonTypeConstraints.td"

include "Tile/TileDialect.td"

class Tile_Type<string name, string typeMnemonic, list<Trait> traits = []>
    : TypeDef<Tile_Dialect, name, traits> {
  let mnemonic = typeMnemonic;
}

def Tile_ElemType : AnyTypeOf<[AnyInteger, AnyFloat]>;

def Tile
    : Tile_Type<"Tile",
                "tile", [DeclareTypeInterfaceMethods<ShapedTypeInterface>]> {
  let summary = "Two-dimensional block of numbers";
  let description = [{
    A type for a two-dimensional block of numbers with a fixed shape.
  }];

  let parameters = (ins "int64_t":$rows, "int64_t":$cols,
      Tile_ElemType:$elemType);

  let hasCustomAssemblyFormat = 1;
  let genVerifyDecl = 1;
}

#endif // TILE_TYPES
