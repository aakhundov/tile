// RUN: tile-opt %s -canonicalize | FileCheck %s

!A = !tile.tile<4x8xf32>
!B = !tile.tile<8x2xf32>
!C = !tile.tile<4x2xf32>
!Ai = !tile.tile<4x8xi32>
!Bi = !tile.tile<8x2xi32>
!Ci = !tile.tile<4x2xi32>

// The add moves into the accumulator, with the matmul's result on the left.
// CHECK-LABEL: func.func @result_on_left(
// CHECK-SAME: %[[A:[^:]*]]: !tile.tile<4x8xf32>, %[[B:[^:]*]]: !tile.tile<8x2xf32>, %[[C:[^:]*]]: !tile.tile<4x2xf32>)
// CHECK-NEXT: %[[R:.*]] = tile.matmul %[[A]], %[[B]], %[[C]] :
// CHECK-NEXT: return %[[R]] :
func.func @result_on_left(%a: !A, %b: !B, %c: !C) -> !C {
  %z = tile.constant 0.0 : f32 -> !C
  %x = tile.matmul %a, %b, %z : (!A, !B) -> !C
  %y = tile.add %x, %c : !C
  return %y : !C
}

// The matmul's result on the right; accumulator -0.0.
// CHECK-LABEL: func.func @result_on_right(
// CHECK-SAME: %[[A:[^:]*]]: !tile.tile<4x8xf32>, %[[B:[^:]*]]: !tile.tile<8x2xf32>, %[[C:[^:]*]]: !tile.tile<4x2xf32>)
// CHECK-NEXT: %[[R:.*]] = tile.matmul %[[A]], %[[B]], %[[C]] :
// CHECK-NEXT: return %[[R]] :
func.func @result_on_right(%a: !A, %b: !B, %c: !C) -> !C {
  %z = tile.constant -0.0 : f32 -> !C
  %x = tile.matmul %a, %b, %z : (!A, !B) -> !C
  %y = tile.add %c, %x : !C
  return %y : !C
}

// Integer tiles, accumulator 0.
// CHECK-LABEL: func.func @integer(
// CHECK-SAME: %[[A:[^:]*]]: !tile.tile<4x8xi32>, %[[B:[^:]*]]: !tile.tile<8x2xi32>, %[[C:[^:]*]]: !tile.tile<4x2xi32>)
// CHECK-NEXT: %[[R:.*]] = tile.matmul %[[A]], %[[B]], %[[C]] :
// CHECK-NEXT: return %[[R]] :
func.func @integer(%a: !Ai, %b: !Bi, %c: !Ci) -> !Ci {
  %z = tile.constant 0 : i32 -> !Ci
  %x = tile.matmul %a, %b, %z : (!Ai, !Bi) -> !Ci
  %y = tile.add %x, %c : !Ci
  return %y : !Ci
}

// A zero accumulator made by a tile.splat of an arith.constant.
// CHECK-LABEL: func.func @splat_zero(
// CHECK-SAME: %[[A:[^:]*]]: !tile.tile<4x8xf32>, %[[B:[^:]*]]: !tile.tile<8x2xf32>, %[[C:[^:]*]]: !tile.tile<4x2xf32>)
// CHECK-NEXT: %[[R:.*]] = tile.matmul %[[A]], %[[B]], %[[C]] :
// CHECK-NEXT: return %[[R]] :
func.func @splat_zero(%a: !A, %b: !B, %c: !C) -> !C {
  %s = arith.constant 0.0 : f32
  %z = tile.splat %s : !C
  %x = tile.matmul %a, %b, %z : (!A, !B) -> !C
  %y = tile.add %x, %c : !C
  return %y : !C
}

// c is defined after the matmul; the result is still valid IR.
// CHECK-LABEL: func.func @c_after_matmul(
// CHECK-SAME: %[[A:[^:]*]]: !tile.tile<4x8xf32>, %[[B:[^:]*]]: !tile.tile<8x2xf32>, %[[M:[^:]*]]: memref<4x2xf32>, %[[I:[^:]*]]: index)
// CHECK-NEXT: %[[C:.*]] = tile.load %[[M]]
// CHECK-NEXT: %[[R:.*]] = tile.matmul %[[A]], %[[B]], %[[C]] :
// CHECK-NEXT: return %[[R]] :
func.func @c_after_matmul(%a: !A, %b: !B, %m: memref<4x2xf32>, %i: index) -> !C {
  %z = tile.constant 0.0 : f32 -> !C
  %x = tile.matmul %a, %b, %z : (!A, !B) -> !C
  %c = tile.load %m[%i, %i] : (memref<4x2xf32>) -> !C
  %y = tile.add %x, %c : !C
  return %y : !C
}

// c is defined before a; the result is still valid IR.
// CHECK-LABEL: func.func @c_before_a(
// CHECK-SAME: %[[MA:[^:]*]]: memref<4x8xf32>, %[[MC:[^:]*]]: memref<4x2xf32>, %[[B:[^:]*]]: !tile.tile<8x2xf32>, %[[I:[^:]*]]: index)
// CHECK-NEXT: %[[C:.*]] = tile.load %[[MC]]
// CHECK-NEXT: %[[A:.*]] = tile.load %[[MA]]
// CHECK-NEXT: %[[R:.*]] = tile.matmul %[[A]], %[[B]], %[[C]] :
// CHECK-NEXT: return %[[R]] :
func.func @c_before_a(%ma: memref<4x8xf32>, %mc: memref<4x2xf32>, %b: !B, %i: index) -> !C {
  %c = tile.load %mc[%i, %i] : (memref<4x2xf32>) -> !C
  %a = tile.load %ma[%i, %i] : (memref<4x8xf32>) -> !A
  %z = tile.constant 0.0 : f32 -> !C
  %x = tile.matmul %a, %b, %z : (!A, !B) -> !C
  %y = tile.add %x, %c : !C
  return %y : !C
}

// Matmul and add in the same loop body, c from outside the loop.
// CHECK-LABEL: func.func @same_loop_body(
// CHECK-SAME: %[[MA:[^:]*]]: memref<4x8xf32>, %[[C:[^:]*]]: !tile.tile<4x2xf32>, %[[B:[^:]*]]: !tile.tile<8x2xf32>,
// CHECK: scf.for
// CHECK-NEXT: %[[A:.*]] = tile.load %[[MA]]
// CHECK-NEXT: %[[R:.*]] = tile.matmul %[[A]], %[[B]], %[[C]] :
// CHECK-NEXT: scf.yield %[[R]] :
func.func @same_loop_body(%ma: memref<4x8xf32>, %c: !C, %b: !B, %lb: index, %ub: index, %st: index) -> !C {
  %r = scf.for %i = %lb to %ub step %st iter_args(%acc = %c) -> (!C) {
    %a = tile.load %ma[%i, %i] : (memref<4x8xf32>) -> !A
    %z = tile.constant 0.0 : f32 -> !C
    %x = tile.matmul %a, %b, %z : (!A, !B) -> !C
    %y = tile.add %x, %c : !C
    scf.yield %y : !C
  }
  return %r : !C
}

// The matmul's result has another user: both ops stay.
// CHECK-LABEL: func.func @two_users(
// CHECK: %[[X:.*]] = tile.matmul
// CHECK-NEXT: %[[Y:.*]] = tile.add %[[X]],
// CHECK-NEXT: return %[[Y]], %[[X]] :
func.func @two_users(%a: !A, %b: !B, %c: !C) -> (!C, !C) {
  %z = tile.constant 0.0 : f32 -> !C
  %x = tile.matmul %a, %b, %z : (!A, !B) -> !C
  %y = tile.add %x, %c : !C
  return %y, %x : !C, !C
}

// A nonzero constant accumulator: both ops stay.
// CHECK-LABEL: func.func @nonzero_accumulator(
// CHECK: %[[X:.*]] = tile.matmul
// CHECK-NEXT: tile.add %[[X]],
func.func @nonzero_accumulator(%a: !A, %b: !B, %c: !C) -> !C {
  %z = tile.constant 1.0 : f32 -> !C
  %x = tile.matmul %a, %b, %z : (!A, !B) -> !C
  %y = tile.add %x, %c : !C
  return %y : !C
}

// A non-constant accumulator: both ops stay.
// CHECK-LABEL: func.func @argument_accumulator(
// CHECK-NEXT: %[[X:.*]] = tile.matmul
// CHECK-NEXT: tile.add %[[X]],
func.func @argument_accumulator(%a: !A, %b: !B, %c: !C, %d: !C) -> !C {
  %x = tile.matmul %a, %b, %d : (!A, !B) -> !C
  %y = tile.add %x, %c : !C
  return %y : !C
}

// The matmul's user is a tile.mul: both ops stay.
// CHECK-LABEL: func.func @mul_user(
// CHECK: %[[X:.*]] = tile.matmul
// CHECK-NEXT: tile.mul %[[X]],
func.func @mul_user(%a: !A, %b: !B, %c: !C) -> !C {
  %z = tile.constant 0.0 : f32 -> !C
  %x = tile.matmul %a, %b, %z : (!A, !B) -> !C
  %y = tile.mul %x, %c : !C
  return %y : !C
}

// The add is inside a loop and the matmul outside it: different blocks, both
// ops stay.
// CHECK-LABEL: func.func @add_in_loop(
// CHECK: %[[X:.*]] = tile.matmul
// CHECK-NEXT: scf.for
// CHECK-NEXT: tile.add %[[X]],
func.func @add_in_loop(%a: !A, %c: !C, %b: !B, %lb: index, %ub: index, %st: index) -> !C {
  %z = tile.constant 0.0 : f32 -> !C
  %x = tile.matmul %a, %b, %z : (!A, !B) -> !C
  %r = scf.for %i = %lb to %ub step %st iter_args(%acc = %c) -> (!C) {
    %y = tile.add %x, %acc : !C
    scf.yield %y : !C
  }
  return %r : !C
}

// The add is in another block of the same region: both ops stay.
// CHECK-LABEL: func.func @add_in_other_block(
// CHECK: %[[X:.*]] = tile.matmul
// CHECK-NEXT: cf.cond_br
// CHECK: ^bb1:
// CHECK-NEXT: tile.add %[[X]],
func.func @add_in_other_block(%a: !A, %b: !B, %c: !C, %p: i1) -> !C {
  %z = tile.constant 0.0 : f32 -> !C
  %x = tile.matmul %a, %b, %z : (!A, !B) -> !C
  cf.cond_br %p, ^bb1, ^bb2
^bb1:
  %y = tile.add %x, %c : !C
  return %y : !C
^bb2:
  return %c : !C
}
