#include "Tile/TileTypes.h"

#include "Tile/TileDialect.h"
#include "mlir/IR/Builders.h"
#include "mlir/IR/DialectImplementation.h"
#include "llvm/ADT/TypeSwitch.h"

using namespace mlir;
using namespace mlir::tile;

#define GET_TYPEDEF_CLASSES
#include "Tile/TileOpsTypes.cpp.inc"

::mlir::Type TileType::parse(::mlir::AsmParser &parser) {
  if (parser.parseLess())
    return nullptr;

  int rows, cols;
  if (parser.parseInteger(rows))
    return nullptr;
  if (parser.parseXInDimensionList())
    return nullptr;
  if (parser.parseInteger(cols))
    return nullptr;
  if (parser.parseXInDimensionList())
    return nullptr;

  Type type;
  if (parser.parseType(type))
    return nullptr;

  if (parser.parseGreater())
    return nullptr;

  return TileType::getChecked(
      [&]() { return parser.emitError(parser.getNameLoc()); },
      parser.getContext(), rows, cols, type);
}

void TileType::print(::mlir::AsmPrinter &printer) const {
  printer << "<";
  printer << getRows();
  printer << "x";
  printer << getCols();
  printer << "x";
  printer << getElemType();
  printer << ">";
}

::llvm::LogicalResult
TileType::verify(::llvm::function_ref<::mlir::InFlightDiagnostic()> emitError,
                 int rows, int cols, ::mlir::Type elemType) {
  if (rows <= 0)
    return emitError() << "rows must be positive";
  if (cols <= 0)
    return emitError() << "cols must be positive";
  return success();
}

::mlir::ShapedType
TileType::cloneWith(::std::optional<::llvm::ArrayRef<int64_t>> shape,
                    ::mlir::Type elementType) const {
  assert(shape.has_value());
  assert(shape->size() == 2);

  return TileType::get(getContext(), (*shape)[0], (*shape)[1], elementType);
}

::mlir::Type TileType::getElementType() const {
  return getElemType();
}

bool TileType::hasRank() const {
  return true;
}

::llvm::ArrayRef<int64_t> TileType::getShape() const {
  return DenseI64ArrayAttr::get(getContext(), {getRows(), getCols()});
}

void TileDialect::registerTypes() {
  addTypes<
#define GET_TYPEDEF_LIST
#include "Tile/TileOpsTypes.cpp.inc"
      >();
}
