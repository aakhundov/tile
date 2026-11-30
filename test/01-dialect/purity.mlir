// RUN: tile-opt %s -cse | FileCheck %s --check-prefixes=CSE,MEM
// RUN: tile-opt %s -canonicalize | FileCheck %s --check-prefixes=CANON,MEM

// -cse merges two identical splat, add, mul and matmul ops into one each.
// CSE-LABEL: func.func @duplicates(
// CSE-NEXT: %[[S:.*]] = tile.splat
// CSE-NEXT: %[[ADD:.*]] = tile.add
// CSE-NEXT: %[[MUL:.*]] = tile.mul
// CSE-NEXT: %[[MM:.*]] = tile.matmul
// CSE-NEXT: return %[[S]], %[[S]], %[[ADD]], %[[ADD]], %[[MUL]], %[[MUL]], %[[MM]], %[[MM]] :
func.func @duplicates(%s: f32, %a: !tile.tile<4x8xf32>, %b: !tile.tile<4x8xf32>, %x: !tile.tile<8x4xf32>, %z: !tile.tile<4x4xf32>)
    -> (!tile.tile<4x8xf32>, !tile.tile<4x8xf32>, !tile.tile<4x8xf32>, !tile.tile<4x8xf32>,
        !tile.tile<4x8xf32>, !tile.tile<4x8xf32>, !tile.tile<4x4xf32>, !tile.tile<4x4xf32>) {
  %0 = tile.splat %s : !tile.tile<4x8xf32>
  %1 = tile.splat %s : !tile.tile<4x8xf32>
  %2 = tile.add %a, %b : !tile.tile<4x8xf32>
  %3 = tile.add %a, %b : !tile.tile<4x8xf32>
  %4 = tile.mul %a, %b : !tile.tile<4x8xf32>
  %5 = tile.mul %a, %b : !tile.tile<4x8xf32>
  %6 = tile.matmul %a, %x, %z : (!tile.tile<4x8xf32>, !tile.tile<8x4xf32>) -> !tile.tile<4x4xf32>
  %7 = tile.matmul %a, %x, %z : (!tile.tile<4x8xf32>, !tile.tile<8x4xf32>) -> !tile.tile<4x4xf32>
  return %0, %1, %2, %3, %4, %5, %6, %7
      : !tile.tile<4x8xf32>, !tile.tile<4x8xf32>, !tile.tile<4x8xf32>, !tile.tile<4x8xf32>,
        !tile.tile<4x8xf32>, !tile.tile<4x8xf32>, !tile.tile<4x4xf32>, !tile.tile<4x4xf32>
}

// -canonicalize removes splat, add, mul and matmul ops whose results are unused.
// CANON-LABEL: func.func @unused(
// CANON-NEXT: return
func.func @unused(%s: f32, %a: !tile.tile<4x8xf32>, %b: !tile.tile<4x8xf32>, %x: !tile.tile<8x4xf32>, %z: !tile.tile<4x4xf32>) {
  %0 = tile.splat %s : !tile.tile<4x8xf32>
  %1 = tile.add %a, %b : !tile.tile<4x8xf32>
  %2 = tile.mul %a, %b : !tile.tile<4x8xf32>
  %3 = tile.matmul %a, %x, %z : (!tile.tile<4x8xf32>, !tile.tile<8x4xf32>) -> !tile.tile<4x4xf32>
  return
}

// Both passes leave tile.load and tile.store in place, including identical
// and unused loads and repeated stores.
// MEM-LABEL: func.func @memory(
// MEM-NEXT: tile.load
// MEM-NEXT: tile.load
// MEM-NEXT: tile.load
// MEM-NEXT: tile.store
// MEM-NEXT: tile.store
// MEM-NEXT: return
func.func @memory(%m: memref<16x16xf32>, %i: index) {
  %0 = tile.load %m[%i, %i] : (memref<16x16xf32>) -> !tile.tile<4x8xf32>
  %1 = tile.load %m[%i, %i] : (memref<16x16xf32>) -> !tile.tile<4x8xf32>
  %2 = tile.load %m[%i, %i] : (memref<16x16xf32>) -> !tile.tile<4x8xf32>
  tile.store %0, %m[%i, %i] : (!tile.tile<4x8xf32>, memref<16x16xf32>)
  tile.store %0, %m[%i, %i] : (!tile.tile<4x8xf32>, memref<16x16xf32>)
  return
}
