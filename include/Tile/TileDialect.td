#ifndef TILE_DIALECT
#define TILE_DIALECT

include "mlir/IR/OpBase.td"

def Tile_Dialect : Dialect {
  let name = "tile";
  let summary = "A small tile language.";
  let cppNamespace = "::mlir::tile";

  let extraClassDeclaration = [{
    void registerTypes();
    void registerOperations();
  }];

  let useDefaultTypePrinterParser = 1;
  let hasConstantMaterializer = 1;
}

#endif // TILE_DIALECT
