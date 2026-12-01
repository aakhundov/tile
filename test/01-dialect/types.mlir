// RUN: tile-opt %s | FileCheck %s
// RUN: tile-opt %s | tile-opt | FileCheck %s

// Rows, then columns, then the element type, separated by `x`.
// CHECK-LABEL: func.func private @shapes(
// CHECK-SAME: !tile.tile<16x32xf32>, !tile.tile<1x1xf32>, !tile.tile<10x4xf32>, !tile.tile<4x10xf32>)
func.func private @shapes(!tile.tile<16x32xf32>, !tile.tile<1x1xf32>, !tile.tile<10x4xf32>, !tile.tile<4x10xf32>)

// Dimensions are 64-bit: values past 32 bits, up to the int64_t maximum, are kept.
// CHECK-LABEL: func.func private @large_dims(
// CHECK-SAME: !tile.tile<4294967297x4xf32>, !tile.tile<4x4294967297xf32>, !tile.tile<9223372036854775807x1xf32>)
func.func private @large_dims(!tile.tile<4294967297x4xf32>, !tile.tile<4x4294967297xf32>, !tile.tile<9223372036854775807x1xf32>)

// Any built-in integer type.
// CHECK-LABEL: func.func private @integer_elements(
// CHECK-SAME: !tile.tile<4x8xi1>, !tile.tile<4x8xi8>, !tile.tile<4x8xi32>, !tile.tile<4x8xi64>, !tile.tile<4x8xsi8>, !tile.tile<4x8xui16>)
func.func private @integer_elements(!tile.tile<4x8xi1>, !tile.tile<4x8xi8>, !tile.tile<4x8xi32>, !tile.tile<4x8xi64>, !tile.tile<4x8xsi8>, !tile.tile<4x8xui16>)

// Any built-in floating-point type.
// CHECK-LABEL: func.func private @float_elements(
// CHECK-SAME: !tile.tile<4x8xf16>, !tile.tile<4x8xbf16>, !tile.tile<4x8xf32>, !tile.tile<4x8xf64>, !tile.tile<4x8xf8E4M3FN>)
func.func private @float_elements(!tile.tile<4x8xf16>, !tile.tile<4x8xbf16>, !tile.tile<4x8xf32>, !tile.tile<4x8xf64>, !tile.tile<4x8xf8E4M3FN>)

// Tiles with different parameters are different types.
// CHECK-LABEL: func.func @distinct_types(
// CHECK-SAME: %{{.*}}: !tile.tile<4x8xf32>, %{{.*}}: !tile.tile<8x4xf32>, %{{.*}}: !tile.tile<4x8xf16>)
func.func @distinct_types(%a: !tile.tile<4x8xf32>, %b: !tile.tile<8x4xf32>, %c: !tile.tile<4x8xf16>) {
  return
}
