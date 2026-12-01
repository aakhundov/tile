#include "Tile/TileOps.h"

#include "Tile/TileDialect.h"
#include "mlir/Dialect/CommonFolders.h"
#include "mlir/IR/Builders.h"
#include "mlir/IR/PatternMatch.h"
#include "mlir/IR/TypeUtilities.h"

using namespace mlir;
using namespace mlir::tile;

#define GET_OP_CLASSES
#include "Tile/TileOps.cpp.inc"

LogicalResult LoadOp::verify() {
  if (getSrc().getType().getElementType() !=
      getDst().getType().getElementType()) {
    return emitOpError("src and dst element types must match");
  }

  return success();
}

LogicalResult StoreOp::verify() {
  if (getSrc().getType().getElementType() !=
      getDst().getType().getElementType()) {
    return emitOpError("src and dst element types must match");
  }

  return success();
}

LogicalResult MatmulOp::verify() {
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

struct ZeroAccumulatorAdd : public OpRewritePattern<MatmulOp> {
  ZeroAccumulatorAdd(MLIRContext *context, PatternBenefit benefit = 1)
      : OpRewritePattern<MatmulOp>(context, benefit) {
  }

  LogicalResult matchAndRewrite(MatmulOp op,
                                PatternRewriter &rewriter) const override {
    // match
    if (op.getOutput().getNumUses() != 1)
      return failure();

    auto user_add = dyn_cast<AddOp>(*op.getOutput().getUsers().begin());
    if (!user_add || user_add->getBlock() != op->getBlock())
      return failure();

    auto const_acc = op.getAcc().getDefiningOp<ConstantOp>();
    if (!const_acc)
      return failure();

    auto val = const_acc.getValueAttr();
    if (!((isa<IntegerAttr>(val) &&
           cast<IntegerAttr>(val).getValue().isZero()) ||
          (isa<FloatAttr>(val) && cast<FloatAttr>(val).getValue().isZero())))
      return failure();

    // rewrite
    auto new_acc = op.getOutput() == user_add.getRhs() ? user_add.getLhs()
                                                       : user_add.getRhs();

    rewriter.setInsertionPointAfter(user_add);
    auto new_matmul = MatmulOp::create(rewriter, op->getLoc(),
                                       {op.getLhs(), op.getRhs(), new_acc});

    rewriter.replaceAllOpUsesWith(user_add, new_matmul);
    return success();
  }
};

void MatmulOp::getCanonicalizationPatterns(RewritePatternSet &results,
                                           MLIRContext *context) {
  results.add<ZeroAccumulatorAdd>(context);
}

OpFoldResult SplatOp::fold(FoldAdaptor adaptor) {
  if (adaptor.getScalar() && isa<IntegerAttr, FloatAttr>(adaptor.getScalar()))
    return adaptor.getScalar();
  return nullptr;
}

OpFoldResult AddOp::fold(FoldAdaptor adaptor) {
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

OpFoldResult MulOp::fold(FoldAdaptor adaptor) {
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

LogicalResult ConstantOp::verify() {
  if (cast<TypedAttr>(getValueAttr()).getType() !=
      getOutput().getType().getElementType()) {
    return emitOpError("value type and output's element type must match");
  }

  return success();
}

OpFoldResult ConstantOp::fold(FoldAdaptor adaptor) {
  return getValue();
}

void TileDialect::registerOperations() {
  addOperations<
#define GET_OP_LIST
#include "Tile/TileOps.cpp.inc"
      >();
}

Operation *TileDialect::materializeConstant(OpBuilder &builder, Attribute value,
                                            Type type, Location loc) {
  return ConstantOp::create(builder, loc, type, value);
}
