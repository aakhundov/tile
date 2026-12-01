#include "Tile/TileOps.h"

#include "Tile/TileDialect.h"
#include "mlir/IR/Builders.h"
#include "mlir/IR/OpImplementation.h"
#include "mlir/IR/TypeUtilities.h"

using namespace mlir;
using namespace mlir::tile;

#define GET_OP_CLASSES
#include "Tile/TileOps.cpp.inc"

::llvm::LogicalResult LoadOp::verify() {
  if (getSrc().getType().getElementType() !=
      getDst().getType().getElementType()) {
    return emitOpError("src and dst element types must match");
  }

  return success();
}

::llvm::LogicalResult StoreOp::verify() {
  if (getSrc().getType().getElementType() !=
      getDst().getType().getElementType()) {
    return emitOpError("src and dst element types must match");
  }

  return success();
}

::llvm::LogicalResult MatmulOp::verify() {
  int64_t lhsRows = getLhs().getType().getRows();
  int64_t lhsCols = getLhs().getType().getCols();
  int64_t rhsRows = getRhs().getType().getRows();
  int64_t rhsCols = getRhs().getType().getCols();
  int64_t outRows = getOutput().getType().getRows();
  int64_t outCols = getOutput().getType().getCols();

  if (lhsRows != outRows) {
    return emitOpError("lhs.rows != out.rows");
  }
  if (rhsCols != outCols) {
    return emitOpError("rhs.cols != out.cols");
  }
  if (lhsCols != rhsRows) {
    return emitOpError("lhs.cols != rhs.rows");
  }

  Type elemType = getOutput().getType().getElementType();
  if (getLhs().getType().getElementType() != elemType ||
      getRhs().getType().getElementType() != elemType ||
      getAcc().getType().getElementType() != elemType) {
    return emitOpError("all element types must match");
  }

  return success();
}

::llvm::LogicalResult ConstantOp::verify() {
  if (cast<TypedAttr>(getValueAttr()).getType() !=
      getOutput().getType().getElementType()) {
    return emitOpError("value type and output's element type must match");
  }

  return success();
}

void TileDialect::registerOperations() {
  addOperations<
#define GET_OP_LIST
#include "Tile/TileOps.cpp.inc"
      >();
}
