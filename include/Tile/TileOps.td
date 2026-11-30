#ifndef TILE_OPS
#define TILE_OPS

include "mlir/IR/OpBase.td"
include "mlir/IR/CommonTypeConstraints.td"

include "Tile/TileTypes.td"
include "Tile/TileTypes.td"

class Tile_Op<string mnemonic, list<Trait> traits = []>
    : Op<Tile_Dialect, mnemonic, traits>;

def Tile_LoadOp : Tile_Op<"load", [AllElementTypesMatch<["src", "dst"]>]> {
  let summary = "Load operation: from memref to tile";

  let arguments = (ins MemRefRankOf<[Tile_ElemType], [2]>:$src,
      Index:$row_offset, Index:$col_offset);
  let results = (outs Tile:$dst);

  let assemblyFormat = "$src `[` $row_offset `,` $col_offset `]` attr-dict "
                       "`:` `(` type($src) `)` `->` type($dst)";
}

def Tile_StoreOp : Tile_Op<"store", [AllElementTypesMatch<["src", "dst"]>]> {
  let summary = "Store operation: from tile to memref";

  let arguments = (ins Tile:$src, MemRefRankOf<[Tile_ElemType], [2]>:$dst,
      Index:$row_offset, Index:$col_offset);
  let results = (outs);

  let assemblyFormat =
      "$src `,` $dst `[` $row_offset `,` $col_offset `]` attr-dict "
      "`:` `(` type($src) `,` type($dst) `)`";
}

#endif // TILE_OPS
