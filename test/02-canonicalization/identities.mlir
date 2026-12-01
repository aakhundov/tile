// RUN: tile-opt %s -canonicalize | FileCheck %s

// Adding integer 0 or float -0.0, on either side, gives x.
// CHECK-LABEL: func.func @add_zero(
// CHECK-SAME: %[[I:[^:]*]]: !tile.tile<2x2xi32>, %[[F:[^:]*]]: !tile.tile<2x2xf32>, %[[H:[^:]*]]: !tile.tile<2x2xf16>)
// CHECK-NOT: tile.add
// CHECK: return %[[I]], %[[I]], %[[F]], %[[F]], %[[H]] :
func.func @add_zero(%i: !tile.tile<2x2xi32>, %f: !tile.tile<2x2xf32>, %h: !tile.tile<2x2xf16>)
    -> (!tile.tile<2x2xi32>, !tile.tile<2x2xi32>, !tile.tile<2x2xf32>, !tile.tile<2x2xf32>, !tile.tile<2x2xf16>) {
  %zi = tile.constant 0 : i32 -> !tile.tile<2x2xi32>
  %zf = tile.constant -0.0 : f32 -> !tile.tile<2x2xf32>
  %s = arith.constant -0.0 : f16
  %zh = tile.splat %s : !tile.tile<2x2xf16>
  %0 = tile.add %i, %zi : !tile.tile<2x2xi32>
  %1 = tile.add %zi, %i : !tile.tile<2x2xi32>
  %2 = tile.add %f, %zf : !tile.tile<2x2xf32>
  %3 = tile.add %zf, %f : !tile.tile<2x2xf32>
  %4 = tile.add %h, %zh : !tile.tile<2x2xf16>
  return %0, %1, %2, %3, %4
      : !tile.tile<2x2xi32>, !tile.tile<2x2xi32>, !tile.tile<2x2xf32>, !tile.tile<2x2xf32>, !tile.tile<2x2xf16>
}

// Multiplying by integer 1 or float 1.0, on either side, gives x.
// CHECK-LABEL: func.func @mul_one(
// CHECK-SAME: %[[I:[^:]*]]: !tile.tile<2x2xi8>, %[[F:[^:]*]]: !tile.tile<2x2xbf16>)
// CHECK-NOT: tile.mul
// CHECK: return %[[I]], %[[I]], %[[F]], %[[F]] :
func.func @mul_one(%i: !tile.tile<2x2xi8>, %f: !tile.tile<2x2xbf16>)
    -> (!tile.tile<2x2xi8>, !tile.tile<2x2xi8>, !tile.tile<2x2xbf16>, !tile.tile<2x2xbf16>) {
  %c1 = arith.constant 1 : i8
  %oi = tile.splat %c1 : !tile.tile<2x2xi8>
  %of = tile.constant 1.0 : bf16 -> !tile.tile<2x2xbf16>
  %0 = tile.mul %i, %oi : !tile.tile<2x2xi8>
  %1 = tile.mul %oi, %i : !tile.tile<2x2xi8>
  %2 = tile.mul %f, %of : !tile.tile<2x2xbf16>
  %3 = tile.mul %of, %f : !tile.tile<2x2xbf16>
  return %0, %1, %2, %3 : !tile.tile<2x2xi8>, !tile.tile<2x2xi8>, !tile.tile<2x2xbf16>, !tile.tile<2x2xbf16>
}

// Multiplying by integer 0, on either side, gives that constant tile.
// CHECK-LABEL: func.func @mul_int_zero(
// CHECK-NEXT: %[[Z:.*]] = tile.constant 0 : i32 -> <2x2xi32>
// CHECK-NEXT: return %[[Z]], %[[Z]] :
func.func @mul_int_zero(%i: !tile.tile<2x2xi32>) -> (!tile.tile<2x2xi32>, !tile.tile<2x2xi32>) {
  %z = tile.constant 0 : i32 -> !tile.tile<2x2xi32>
  %0 = tile.mul %i, %z : !tile.tile<2x2xi32>
  %1 = tile.mul %z, %i : !tile.tile<2x2xi32>
  return %0, %1 : !tile.tile<2x2xi32>, !tile.tile<2x2xi32>
}

// The same identities on i1: true is 1 and false is 0.
// CHECK-LABEL: func.func @i1(
// CHECK-SAME: %[[B:[^:]*]]: !tile.tile<2x2xi1>)
// CHECK-NEXT: %[[F:.*]] = tile.constant false -> <2x2xi1>
// CHECK-NEXT: return %[[B]], %[[B]], %[[F]] :
func.func @i1(%b: !tile.tile<2x2xi1>) -> (!tile.tile<2x2xi1>, !tile.tile<2x2xi1>, !tile.tile<2x2xi1>) {
  %t = tile.constant true -> !tile.tile<2x2xi1>
  %f = tile.constant false -> !tile.tile<2x2xi1>
  %0 = tile.mul %b, %t : !tile.tile<2x2xi1>
  %1 = tile.add %f, %b : !tile.tile<2x2xi1>
  %2 = tile.mul %f, %b : !tile.tile<2x2xi1>
  return %0, %1, %2 : !tile.tile<2x2xi1>, !tile.tile<2x2xi1>, !tile.tile<2x2xi1>
}

// x + +0.0 is not x when x holds -0.0, so the add stays on either side.
// CHECK-LABEL: func.func @add_positive_zero(
// CHECK-COUNT-2: tile.add
// CHECK: return
func.func @add_positive_zero(%f: !tile.tile<2x2xf32>) -> (!tile.tile<2x2xf32>, !tile.tile<2x2xf32>) {
  %z = tile.constant 0.0 : f32 -> !tile.tile<2x2xf32>
  %0 = tile.add %f, %z : !tile.tile<2x2xf32>
  %1 = tile.add %z, %f : !tile.tile<2x2xf32>
  return %0, %1 : !tile.tile<2x2xf32>, !tile.tile<2x2xf32>
}

// x * float zero is not that zero when x holds a negative number, an infinity
// or a NaN, so the mul stays for both signs of zero and either side.
// CHECK-LABEL: func.func @mul_float_zero(
// CHECK-COUNT-4: tile.mul
// CHECK: return
func.func @mul_float_zero(%f: !tile.tile<2x2xf32>)
    -> (!tile.tile<2x2xf32>, !tile.tile<2x2xf32>, !tile.tile<2x2xf32>, !tile.tile<2x2xf32>) {
  %pz = tile.constant 0.0 : f32 -> !tile.tile<2x2xf32>
  %nz = tile.constant -0.0 : f32 -> !tile.tile<2x2xf32>
  %0 = tile.mul %f, %pz : !tile.tile<2x2xf32>
  %1 = tile.mul %pz, %f : !tile.tile<2x2xf32>
  %2 = tile.mul %f, %nz : !tile.tile<2x2xf32>
  %3 = tile.mul %nz, %f : !tile.tile<2x2xf32>
  return %0, %1, %2, %3 : !tile.tile<2x2xf32>, !tile.tile<2x2xf32>, !tile.tile<2x2xf32>, !tile.tile<2x2xf32>
}
