// RUN: tile-opt %s -canonicalize | FileCheck %s

// A tile.splat of an arith.constant becomes a tile.constant.
// CHECK-LABEL: func.func @splat_of_constant(
// CHECK-NEXT: %[[F:.*]] = tile.constant 2.500000e+00 : f32 -> <2x2xf32>
// CHECK-NEXT: %[[I:.*]] = tile.constant -3 : i16 -> <4x8xi16>
// CHECK-NEXT: return %[[F]], %[[I]] :
func.func @splat_of_constant() -> (!tile.tile<2x2xf32>, !tile.tile<4x8xi16>) {
  %f = arith.constant 2.5 : f32
  %i = arith.constant -3 : i16
  %0 = tile.splat %f : !tile.tile<2x2xf32>
  %1 = tile.splat %i : !tile.tile<4x8xi16>
  return %0, %1 : !tile.tile<2x2xf32>, !tile.tile<4x8xi16>
}

// A tile.splat of a non-constant scalar stays.
// CHECK-LABEL: func.func @splat_of_argument(
// CHECK-NEXT: tile.splat
// CHECK-NEXT: return
func.func @splat_of_argument(%s: f32) -> !tile.tile<2x2xf32> {
  %0 = tile.splat %s : !tile.tile<2x2xf32>
  return %0 : !tile.tile<2x2xf32>
}

// A tile.splat of a ub.poison is not a constant tile and stays.
// CHECK-LABEL: func.func @splat_of_poison(
// CHECK-NEXT: ub.poison
// CHECK-NEXT: tile.splat
// CHECK-NEXT: return
func.func @splat_of_poison() -> !tile.tile<2x2xf32> {
  %p = ub.poison : f32
  %0 = tile.splat %p : !tile.tile<2x2xf32>
  return %0 : !tile.tile<2x2xf32>
}

// Integer add and mul wrap around modulo 2^N.
// CHECK-LABEL: func.func @int_wraparound(
// CHECK-NEXT: %[[ADD:.*]] = tile.constant -128 : i8 -> <2x2xi8>
// CHECK-NEXT: %[[MUL:.*]] = tile.constant 16 : i8 -> <2x2xi8>
// CHECK-NEXT: return %[[ADD]], %[[MUL]] :
func.func @int_wraparound() -> (!tile.tile<2x2xi8>, !tile.tile<2x2xi8>) {
  %c127 = tile.constant 127 : i8 -> !tile.tile<2x2xi8>
  %c1 = tile.constant 1 : i8 -> !tile.tile<2x2xi8>
  %c16 = tile.constant 16 : i8 -> !tile.tile<2x2xi8>
  %c17 = tile.constant 17 : i8 -> !tile.tile<2x2xi8>
  %0 = tile.add %c127, %c1 : !tile.tile<2x2xi8>
  %1 = tile.mul %c16, %c17 : !tile.tile<2x2xi8>
  return %0, %1 : !tile.tile<2x2xi8>, !tile.tile<2x2xi8>
}

// Float add and mul round to nearest with ties to even. 2^24 + 1 and
// 2^24 + 3 are both halfway between two f32 values; the even neighbours are
// 2^24 (0x4B800000) and 2^24 + 4 (0x4B800002).
// CHECK-LABEL: func.func @float_rounding(
// CHECK-DAG: %[[DOWN:.*]] = tile.constant 0x4B800000 : f32 -> <2x2xf32>
// CHECK-DAG: %[[UP:.*]] = tile.constant 0x4B800002 : f32 -> <2x2xf32>
// CHECK-DAG: %[[PROD:.*]] = tile.constant 1.500000e+00 : f16 -> <2x2xf16>
// CHECK: return %[[DOWN]], %[[UP]], %[[PROD]] :
func.func @float_rounding() -> (!tile.tile<2x2xf32>, !tile.tile<2x2xf32>, !tile.tile<2x2xf16>) {
  %big = tile.constant 16777216.0 : f32 -> !tile.tile<2x2xf32>
  %big2 = tile.constant 16777218.0 : f32 -> !tile.tile<2x2xf32>
  %one = tile.constant 1.0 : f32 -> !tile.tile<2x2xf32>
  %h3 = tile.constant 3.0 : f16 -> !tile.tile<2x2xf16>
  %hhalf = tile.constant 0.5 : f16 -> !tile.tile<2x2xf16>
  %0 = tile.add %big, %one : !tile.tile<2x2xf32>
  %1 = tile.add %big2, %one : !tile.tile<2x2xf32>
  %2 = tile.mul %h3, %hhalf : !tile.tile<2x2xf16>
  return %0, %1, %2 : !tile.tile<2x2xf32>, !tile.tile<2x2xf32>, !tile.tile<2x2xf16>
}

// Constant tiles made by splats fold through a chain: (3 + 4) * 3 = 21.
// CHECK-LABEL: func.func @chain(
// CHECK-NEXT: %[[R:.*]] = tile.constant 21 : i32 -> <2x2xi32>
// CHECK-NEXT: return %[[R]] :
func.func @chain() -> !tile.tile<2x2xi32> {
  %c3 = arith.constant 3 : i32
  %a = tile.splat %c3 : !tile.tile<2x2xi32>
  %b = tile.constant 4 : i32 -> !tile.tile<2x2xi32>
  %s = tile.add %a, %b : !tile.tile<2x2xi32>
  %m = tile.mul %s, %a : !tile.tile<2x2xi32>
  return %m : !tile.tile<2x2xi32>
}

// An add or mul with one non-constant operand and no identity stays.
// CHECK-LABEL: func.func @one_constant(
// CHECK-DAG: tile.constant 4 : i32 -> <2x2xi32>
// CHECK-DAG: tile.add
// CHECK-DAG: tile.mul
// CHECK: return
func.func @one_constant(%x: !tile.tile<2x2xi32>) -> (!tile.tile<2x2xi32>, !tile.tile<2x2xi32>) {
  %c = tile.constant 4 : i32 -> !tile.tile<2x2xi32>
  %0 = tile.add %x, %c : !tile.tile<2x2xi32>
  %1 = tile.mul %c, %x : !tile.tile<2x2xi32>
  return %0, %1 : !tile.tile<2x2xi32>, !tile.tile<2x2xi32>
}

// Unused constants are removed.
// CHECK-LABEL: func.func @unused_constant(
// CHECK-NEXT: return
func.func @unused_constant() {
  %0 = tile.constant 1.0 : f32 -> !tile.tile<2x2xf32>
  return
}
