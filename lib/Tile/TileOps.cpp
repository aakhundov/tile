#include "Tile/TileOps.h"

#include "Tile/TileDialect.h"
#include "mlir/Dialect/CommonFolders.h"
#include "mlir/IR/Builders.h"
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

::mlir::OpFoldResult SplatOp::fold(FoldAdaptor adaptor) {
  if (adaptor.getScalar() && isa<IntegerAttr, FloatAttr>(adaptor.getScalar()))
    return adaptor.getScalar();
  return nullptr;
}

::mlir::OpFoldResult AddOp::fold(FoldAdaptor adaptor) {
  if (!adaptor.getRhs())
    return nullptr;

  if (!adaptor.getLhs()) {
    if (auto rhs = dyn_cast<IntegerAttr>(adaptor.getRhs()))
      return rhs.getValue().isZero() ? getLhs() : nullptr;

    if (auto rhs = dyn_cast<FloatAttr>(adaptor.getRhs()))
      return rhs.getValue().isNegZero() ? getLhs() : nullptr;

    return nullptr;
  }

  if (isa<IntegerAttr>(adaptor.getLhs()) && isa<IntegerAttr>(adaptor.getRhs()))
    return constFoldBinaryOp<IntegerAttr, IntegerAttr, APInt, APInt, void>(
        adaptor.getOperands(), [](APInt a, APInt b) { return a + b; });

  if (isa<FloatAttr>(adaptor.getLhs()) && isa<FloatAttr>(adaptor.getRhs()))
    return constFoldBinaryOp<FloatAttr, FloatAttr, APFloat, APFloat, void>(
        adaptor.getOperands(), [](APFloat a, APFloat b) { return a + b; });

  return nullptr;
}

::mlir::OpFoldResult MulOp::fold(FoldAdaptor adaptor) {
  if (!adaptor.getRhs())
    return nullptr;

  if (!adaptor.getLhs()) {
    if (auto rhs = dyn_cast<IntegerAttr>(adaptor.getRhs())) {
      if (rhs.getValue().isOne())
        return getLhs();
      if (rhs.getValue().isZero())
        return rhs;

      return nullptr;
    }

    if (auto rhs = dyn_cast<FloatAttr>(adaptor.getRhs()))
      return rhs.getValue().isOne() ? getLhs() : nullptr;

    return nullptr;
  }

  if (isa<IntegerAttr>(adaptor.getLhs()) && isa<IntegerAttr>(adaptor.getRhs()))
    return constFoldBinaryOp<IntegerAttr, IntegerAttr, APInt, APInt, void>(
        adaptor.getOperands(), [](APInt a, APInt b) { return a * b; });

  if (isa<FloatAttr>(adaptor.getLhs()) && isa<FloatAttr>(adaptor.getRhs()))
    return constFoldBinaryOp<FloatAttr, FloatAttr, APFloat, APFloat, void>(
        adaptor.getOperands(), [](APFloat a, APFloat b) { return a * b; });

  return nullptr;
}

::llvm::LogicalResult ConstantOp::verify() {
  if (cast<TypedAttr>(getValueAttr()).getType() !=
      getOutput().getType().getElementType()) {
    return emitOpError("value type and output's element type must match");
  }

  return success();
}

::mlir::OpFoldResult ConstantOp::fold(FoldAdaptor adaptor) {
  return getValue();
}

void TileDialect::registerOperations() {
  addOperations<
#define GET_OP_LIST
#include "Tile/TileOps.cpp.inc"
      >();
}

::mlir::Operation *TileDialect::materializeConstant(::mlir::OpBuilder &builder,
                                                    ::mlir::Attribute value,
                                                    ::mlir::Type type,
                                                    ::mlir::Location loc) {
  return ConstantOp::create(builder, loc, type, value);
}
