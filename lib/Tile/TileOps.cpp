#include "Tile/TileOps.h"

#include "Tile/TileDialect.h"
#include "mlir/IR/Builders.h"
#include "mlir/IR/OpImplementation.h"
#include "mlir/IR/TypeUtilities.h"

using namespace mlir;
using namespace mlir::tile;

#define GET_OP_CLASSES
#include "Tile/TileOps.cpp.inc"

::llvm::LogicalResult MatmulOp::verify() {
  int lhsRows = getLhs().getType().getRows();
  int lhsCols = getLhs().getType().getCols();
  int rhsRows = getRhs().getType().getRows();
  int rhsCols = getRhs().getType().getCols();
  int outRows = getOutput().getType().getRows();
  int outCols = getOutput().getType().getCols();

  if (lhsRows != outRows) {
    return emitOpError("lhs.rows != out.rows");
  }
  if (rhsCols != outCols) {
    return emitOpError("rhs.cols != out.cols");
  }
  if (lhsCols != rhsRows) {
    return emitOpError("lhs.cols != rhs.rows");
  }

  return success();
}

void TileDialect::registerOperations() {
  addOperations<
#define GET_OP_LIST
#include "Tile/TileOps.cpp.inc"
      >();
}
