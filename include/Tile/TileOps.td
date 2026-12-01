#ifndef TILE_OPS
#define TILE_OPS

include "mlir/IR/OpBase.td"
include "mlir/IR/BuiltinAttributes.td"
include "mlir/IR/CommonTypeConstraints.td"
include "mlir/Interfaces/InferTypeOpInterface.td"
include "mlir/Interfaces/SideEffectInterfaces.td"

include "Tile/TileTypes.td"
include "Tile/TileTypes.td"

class Tile_Op<string mnemonic, list<Trait> traits = []>
    : Op<Tile_Dialect, mnemonic, traits>;

def Tile_LoadOp : Tile_Op<"load"> {
  let summary = "Load a tile from a memref";

  let arguments = (ins Arg<MemRefRankOf<[Tile_ElemType], [2]>,
                           "src memref", [MemRead]>:$src,
      Index:$row_offset, Index:$col_offset);
  let results = (outs Tile:$dst);

  let assemblyFormat = "$src `[` $row_offset `,` $col_offset `]` attr-dict "
                       "`:` `(` type($src) `)` `->` type($dst)";

  let hasVerifier = 1;
}

def Tile_StoreOp : Tile_Op<"store"> {
  let summary = "Store a tile into a memref";

  let arguments = (ins Tile:$src,
      Arg<MemRefRankOf<[Tile_ElemType], [2]>, "dst memref", [MemWrite]>:$dst,
      Index:$row_offset, Index:$col_offset);
  let results = (outs);

  let assemblyFormat =
      "$src `,` $dst `[` $row_offset `,` $col_offset `]` attr-dict "
      "`:` `(` type($src) `,` type($dst) `)`";

  let hasVerifier = 1;
}

def Tile_SplatOp
    : Tile_Op<"splat", [Pure,
                        TypesMatchWith<
                            "scalar's type is the output's element type",
                            "output", "scalar",
                            "dyn_cast<TileType>($_self).getElementType()">]> {
  let summary = "Broadcast a scalar into a tile";

  let arguments = (ins Tile_ElemType:$scalar);
  let results = (outs Tile:$output);

  let assemblyFormat = "$scalar attr-dict `:` type($output)";

  let hasFolder = 1;
}

def Tile_AddOp
    : Tile_Op<"add", [Pure, Commutative, SameOperandsAndResultType]> {
  let summary = "Add two tiles elementwise";

  let arguments = (ins Tile:$lhs, Tile:$rhs);
  let results = (outs Tile:$output);

  let assemblyFormat = "$lhs `,` $rhs attr-dict `:` type($output)";

  let hasFolder = 1;
}

def Tile_MulOp
    : Tile_Op<"mul", [Pure, Commutative, SameOperandsAndResultType]> {
  let summary = "Multiply two tiles elementwise";

  let arguments = (ins Tile:$lhs, Tile:$rhs);
  let results = (outs Tile:$output);

  let assemblyFormat = "$lhs `,` $rhs attr-dict `:` type($output)";

  let hasFolder = 1;
}

def Tile_MatmulOp
    : Tile_Op<"matmul", [Pure, AllTypesMatch<["output", "acc"]>]> {
  let summary = "Matrix multiply-accumulate (MMA) three tiles";

  let arguments = (ins Tile:$lhs, Tile:$rhs, Tile:$acc);
  let results = (outs Tile:$output);

  let assemblyFormat =
      "$lhs `,` $rhs `,` $acc attr-dict "
      "`:` `(` type($lhs) `,` type($rhs) `)` `->` type($output)";

  let hasVerifier = 1;
  let hasCanonicalizer = 1;
}

def Tile_ConstantOp : Tile_Op<"constant", [Pure, ConstantLike]> {
  let summary = "Constant tile with every element equal to a scalar";

  let arguments =
      (ins AnyAttrOf<[Builtin_IntegerAttr, Builtin_FloatAttr]>:$value);
  let results = (outs Tile:$output);

  let assemblyFormat = "$value attr-dict `->` type($output)";

  let hasVerifier = 1;
  let hasFolder = 1;
}

#endif // TILE_OPS
