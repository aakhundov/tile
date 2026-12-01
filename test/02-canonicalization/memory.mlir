// RUN: tile-opt %s -canonicalize | FileCheck %s --check-prefixes=CANON,BOTH
// RUN: tile-opt %s -cse | FileCheck %s --check-prefixes=CSE,BOTH

// -canonicalize removes a tile.load whose result is unused.
// CANON-LABEL: func.func @unused_load(
// CANON-NEXT: return
func.func @unused_load(%m: memref<16x16xf32>, %i: index) {
  %0 = tile.load %m[%i, %i] : (memref<16x16xf32>) -> !tile.tile<4x4xf32>
  return
}

// -cse merges two identical loads with no store between them.
// CSE-LABEL: func.func @identical_loads(
// CSE-NEXT: %[[L:.*]] = tile.load
// CSE-NEXT: return %[[L]], %[[L]] :
func.func @identical_loads(%m: memref<16x16xf32>, %i: index) -> (!tile.tile<4x4xf32>, !tile.tile<4x4xf32>) {
  %0 = tile.load %m[%i, %i] : (memref<16x16xf32>) -> !tile.tile<4x4xf32>
  %1 = tile.load %m[%i, %i] : (memref<16x16xf32>) -> !tile.tile<4x4xf32>
  return %0, %1 : !tile.tile<4x4xf32>, !tile.tile<4x4xf32>
}

// A store to the same memref between two identical loads keeps both loads.
// BOTH-LABEL: func.func @store_between(
// BOTH-NEXT: %[[L0:.*]] = tile.load
// BOTH-NEXT: tile.store
// BOTH-NEXT: %[[L1:.*]] = tile.load
// BOTH-NEXT: return %[[L0]], %[[L1]] :
func.func @store_between(%m: memref<16x16xf32>, %i: index, %t: !tile.tile<4x4xf32>)
    -> (!tile.tile<4x4xf32>, !tile.tile<4x4xf32>) {
  %0 = tile.load %m[%i, %i] : (memref<16x16xf32>) -> !tile.tile<4x4xf32>
  tile.store %t, %m[%i, %i] : (!tile.tile<4x4xf32>, memref<16x16xf32>)
  %1 = tile.load %m[%i, %i] : (memref<16x16xf32>) -> !tile.tile<4x4xf32>
  return %0, %1 : !tile.tile<4x4xf32>, !tile.tile<4x4xf32>
}

// Loads from different memrefs or at different offsets are not identical.
// BOTH-LABEL: func.func @different_loads(
// BOTH-COUNT-3: tile.load
// BOTH-NEXT: return
func.func @different_loads(%m: memref<16x16xf32>, %n: memref<16x16xf32>, %i: index, %j: index)
    -> (!tile.tile<4x4xf32>, !tile.tile<4x4xf32>, !tile.tile<4x4xf32>) {
  %0 = tile.load %m[%i, %i] : (memref<16x16xf32>) -> !tile.tile<4x4xf32>
  %1 = tile.load %n[%i, %i] : (memref<16x16xf32>) -> !tile.tile<4x4xf32>
  %2 = tile.load %m[%i, %j] : (memref<16x16xf32>) -> !tile.tile<4x4xf32>
  return %0, %1, %2 : !tile.tile<4x4xf32>, !tile.tile<4x4xf32>, !tile.tile<4x4xf32>
}

// Neither pass removes a tile.store, even a repeated one.
// BOTH-LABEL: func.func @stores(
// BOTH-NEXT: tile.store
// BOTH-NEXT: tile.store
// BOTH-NEXT: return
func.func @stores(%m: memref<16x16xf32>, %i: index, %t: !tile.tile<4x4xf32>) {
  tile.store %t, %m[%i, %i] : (!tile.tile<4x4xf32>, memref<16x16xf32>)
  tile.store %t, %m[%i, %i] : (!tile.tile<4x4xf32>, memref<16x16xf32>)
  return
}
