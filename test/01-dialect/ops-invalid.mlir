// RUN: tile-opt %s -split-input-file -verify-diagnostics

// tile.load

func.func @load_1d_memref(%m: memref<16xf32>, %i: index) {
  // expected-error @+1 {{operand #0 must be 2D memref of integer or floating-point values, but got 'memref<16xf32>'}}
  %0 = tile.load %m[%i, %i] : (memref<16xf32>) -> !tile.tile<4x8xf32>
  return
}

// -----

func.func @load_3d_memref(%m: memref<2x16x32xf32>, %i: index) {
  // expected-error @+1 {{operand #0 must be 2D memref of integer or floating-point values, but got 'memref<2x16x32xf32>'}}
  %0 = tile.load %m[%i, %i] : (memref<2x16x32xf32>) -> !tile.tile<4x8xf32>
  return
}

// -----

func.func @load_unranked_memref(%m: memref<*xf32>, %i: index) {
  // expected-error @+1 {{operand #0 must be 2D memref of integer or floating-point values, but got 'memref<*xf32>'}}
  %0 = "tile.load"(%m, %i, %i) : (memref<*xf32>, index, index) -> !tile.tile<4x8xf32>
  return
}

// -----

func.func @load_element_mismatch(%m: memref<16x32xf16>, %i: index) {
  // expected-error @+1 {{failed to verify that all of {src, dst} have same element type}}
  %0 = tile.load %m[%i, %i] : (memref<16x32xf16>) -> !tile.tile<4x8xf32>
  return
}

// -----

func.func @load_row_offset_not_index(%m: memref<16x32xf32>, %r: i32, %i: index) {
  // expected-error @+1 {{operand #1 must be index, but got 'i32'}}
  %0 = "tile.load"(%m, %r, %i) : (memref<16x32xf32>, i32, index) -> !tile.tile<4x8xf32>
  return
}

// -----

func.func @load_col_offset_not_index(%m: memref<16x32xf32>, %c: i32, %i: index) {
  // expected-error @+1 {{operand #2 must be index, but got 'i32'}}
  %0 = "tile.load"(%m, %i, %c) : (memref<16x32xf32>, index, i32) -> !tile.tile<4x8xf32>
  return
}

// -----

func.func @load_result_not_tile(%m: memref<16x32xf32>, %i: index) {
  // expected-error @+1 {{result #0 must be Two-dimensional block of numbers, but got 'f32'}}
  %0 = "tile.load"(%m, %i, %i) : (memref<16x32xf32>, index, index) -> f32
  return
}

// -----

// tile.store

func.func @store_1d_memref(%t: !tile.tile<4x8xf32>, %m: memref<16xf32>, %i: index) {
  // expected-error @+1 {{operand #1 must be 2D memref of integer or floating-point values, but got 'memref<16xf32>'}}
  tile.store %t, %m[%i, %i] : (!tile.tile<4x8xf32>, memref<16xf32>)
  return
}

// -----

func.func @store_3d_memref(%t: !tile.tile<4x8xf32>, %m: memref<2x16x32xf32>, %i: index) {
  // expected-error @+1 {{operand #1 must be 2D memref of integer or floating-point values, but got 'memref<2x16x32xf32>'}}
  tile.store %t, %m[%i, %i] : (!tile.tile<4x8xf32>, memref<2x16x32xf32>)
  return
}

// -----

func.func @store_element_mismatch(%t: !tile.tile<4x8xf16>, %m: memref<16x32xf32>, %i: index) {
  // expected-error @+1 {{failed to verify that all of {src, dst} have same element type}}
  tile.store %t, %m[%i, %i] : (!tile.tile<4x8xf16>, memref<16x32xf32>)
  return
}

// -----

func.func @store_col_offset_not_index(%t: !tile.tile<4x8xf32>, %m: memref<16x32xf32>, %c: i32, %i: index) {
  // expected-error @+1 {{operand #3 must be index, but got 'i32'}}
  "tile.store"(%t, %m, %i, %c) : (!tile.tile<4x8xf32>, memref<16x32xf32>, index, i32) -> ()
  return
}

// -----

// tile.splat

func.func @splat_scalar_mismatch(%s: i32) {
  // expected-error @+1 {{failed to verify that scalar's type is the output's element type}}
  %0 = "tile.splat"(%s) : (i32) -> !tile.tile<4x8xf32>
  return
}

// -----

func.func @splat_index_scalar(%s: index) {
  // expected-error @+1 {{operand #0 must be integer or floating-point, but got 'index'}}
  %0 = "tile.splat"(%s) : (index) -> !tile.tile<4x8xf32>
  return
}

// -----

// tile.add and tile.mul

func.func @add_shape_mismatch(%a: !tile.tile<4x8xf32>, %b: !tile.tile<8x4xf32>) {
  // expected-error @+1 {{requires the same type for all operands and results}}
  %0 = "tile.add"(%a, %b) : (!tile.tile<4x8xf32>, !tile.tile<8x4xf32>) -> !tile.tile<4x8xf32>
  return
}

// -----

func.func @add_result_mismatch(%a: !tile.tile<4x8xf32>) {
  // expected-error @+1 {{requires the same type for all operands and results}}
  %0 = "tile.add"(%a, %a) : (!tile.tile<4x8xf32>, !tile.tile<4x8xf32>) -> !tile.tile<4x8xf16>
  return
}

// -----

func.func @mul_element_mismatch(%a: !tile.tile<4x8xf32>, %b: !tile.tile<4x8xf16>) {
  // expected-error @+1 {{requires the same type for all operands and results}}
  %0 = "tile.mul"(%a, %b) : (!tile.tile<4x8xf32>, !tile.tile<4x8xf16>) -> !tile.tile<4x8xf32>
  return
}

// -----

func.func @mul_result_mismatch(%a: !tile.tile<4x8xf32>) {
  // expected-error @+1 {{requires the same type for all operands and results}}
  %0 = "tile.mul"(%a, %a) : (!tile.tile<4x8xf32>, !tile.tile<4x8xf32>) -> !tile.tile<8x4xf32>
  return
}

// -----

// tile.matmul

func.func @matmul_inner_dim_mismatch(%a: !tile.tile<4x8xf32>, %b: !tile.tile<4x16xf32>, %c: !tile.tile<4x16xf32>) {
  // expected-error @+1 {{lhs.cols != rhs.rows}}
  %0 = tile.matmul %a, %b, %c : (!tile.tile<4x8xf32>, !tile.tile<4x16xf32>) -> !tile.tile<4x16xf32>
  return
}

// -----

// The dimensions are compared in full: 4294967297 and 1 agree in their low 32 bits.
func.func @matmul_inner_dim_mismatch_above_32_bits(%a: !tile.tile<2x4294967297xf32>, %b: !tile.tile<1x2xf32>, %c: !tile.tile<2x2xf32>) {
  // expected-error @+1 {{lhs.cols != rhs.rows}}
  %0 = tile.matmul %a, %b, %c : (!tile.tile<2x4294967297xf32>, !tile.tile<1x2xf32>) -> !tile.tile<2x2xf32>
  return
}

// -----

func.func @matmul_acc_rows(%a: !tile.tile<4x8xf32>, %b: !tile.tile<8x16xf32>, %c: !tile.tile<16x16xf32>) {
  // expected-error @+1 {{lhs.rows != out.rows}}
  %0 = tile.matmul %a, %b, %c : (!tile.tile<4x8xf32>, !tile.tile<8x16xf32>) -> !tile.tile<16x16xf32>
  return
}

// -----

func.func @matmul_acc_cols(%a: !tile.tile<4x8xf32>, %b: !tile.tile<8x16xf32>, %c: !tile.tile<4x4xf32>) {
  // expected-error @+1 {{rhs.cols != out.cols}}
  %0 = tile.matmul %a, %b, %c : (!tile.tile<4x8xf32>, !tile.tile<8x16xf32>) -> !tile.tile<4x4xf32>
  return
}

// -----

func.func @matmul_acc_shape_result_ok(%a: !tile.tile<4x8xf32>, %b: !tile.tile<8x16xf32>, %c: !tile.tile<4x4xf32>) {
  // expected-error @+1 {{failed to verify that all of {output, acc} have same type}}
  %0 = "tile.matmul"(%a, %b, %c) : (!tile.tile<4x8xf32>, !tile.tile<8x16xf32>, !tile.tile<4x4xf32>) -> !tile.tile<4x16xf32>
  return
}

// -----

func.func @matmul_result_differs_from_acc(%a: !tile.tile<4x8xf32>, %b: !tile.tile<8x16xf32>, %c: !tile.tile<4x16xf32>) {
  // expected-error @+1 {{failed to verify that all of {output, acc} have same type}}
  %0 = "tile.matmul"(%a, %b, %c) : (!tile.tile<4x8xf32>, !tile.tile<8x16xf32>, !tile.tile<4x16xf32>) -> !tile.tile<4x16xf16>
  return
}

// -----

func.func @matmul_element_mismatch(%a: !tile.tile<4x8xf16>, %b: !tile.tile<8x16xf32>, %c: !tile.tile<4x16xf32>) {
  // expected-error @+1 {{failed to verify that all of {lhs, rhs, acc, output} have same element type}}
  %0 = "tile.matmul"(%a, %b, %c) : (!tile.tile<4x8xf16>, !tile.tile<8x16xf32>, !tile.tile<4x16xf32>) -> !tile.tile<4x16xf32>
  return
}
