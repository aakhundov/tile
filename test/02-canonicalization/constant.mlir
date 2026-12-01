// RUN: tile-opt %s | FileCheck %s
// RUN: tile-opt %s | tile-opt | FileCheck %s
// RUN: tile-opt %s --mlir-print-op-generic | tile-opt | FileCheck %s

// tile.constant takes one integer or floating-point value; the result type
// gives the shape.
// CHECK-LABEL: func.func @constants(
// CHECK: tile.constant 1.500000e+00 : f32 -> <2x3xf32>
// CHECK: tile.constant -0.000000e+00 : f64 -> <4x4xf64>
// CHECK: tile.constant 2.500000e-01 : f16 -> <1x8xf16>
// CHECK: tile.constant -1 : i8 -> <4x4xi8>
// CHECK: tile.constant 7 : i64 -> <1x1xi64>
// CHECK: tile.constant true -> <2x2xi1>
func.func @constants() -> (!tile.tile<2x3xf32>, !tile.tile<4x4xf64>, !tile.tile<1x8xf16>,
                           !tile.tile<4x4xi8>, !tile.tile<1x1xi64>, !tile.tile<2x2xi1>) {
  %0 = tile.constant 1.5 : f32 -> !tile.tile<2x3xf32>
  %1 = tile.constant -0.0 : f64 -> !tile.tile<4x4xf64>
  %2 = tile.constant 0.25 : f16 -> !tile.tile<1x8xf16>
  %3 = tile.constant -1 : i8 -> !tile.tile<4x4xi8>
  %4 = tile.constant 7 : i64 -> !tile.tile<1x1xi64>
  %5 = tile.constant true -> !tile.tile<2x2xi1>
  return %0, %1, %2, %3, %4, %5 : !tile.tile<2x3xf32>, !tile.tile<4x4xf64>, !tile.tile<1x8xf16>,
                                  !tile.tile<4x4xi8>, !tile.tile<1x1xi64>, !tile.tile<2x2xi1>
}

// The same value with two shapes gives two distinct ops.
// CHECK-LABEL: func.func @shapes(
// CHECK: tile.constant 3 : i32 -> <2x2xi32>
// CHECK: tile.constant 3 : i32 -> <8x4xi32>
func.func @shapes() -> (!tile.tile<2x2xi32>, !tile.tile<8x4xi32>) {
  %0 = tile.constant 3 : i32 -> !tile.tile<2x2xi32>
  %1 = tile.constant 3 : i32 -> !tile.tile<8x4xi32>
  return %0, %1 : !tile.tile<2x2xi32>, !tile.tile<8x4xi32>
}
