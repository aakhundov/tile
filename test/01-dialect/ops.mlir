// RUN: tile-opt %s | FileCheck %s
// RUN: tile-opt %s | tile-opt | FileCheck %s
// RUN: tile-opt %s --mlir-print-op-generic | tile-opt | FileCheck %s

// tile.load and tile.store with static and dynamic memref dimensions.
// CHECK-LABEL: func.func @load_store(
// CHECK-SAME: %[[SRC:[^:]*]]: memref<128x?xbf16>, %[[DST:[^:]*]]: memref<?x256xbf16>)
// CHECK: %[[C0:.*]] = arith.constant 0 : index
// CHECK: %[[C16:.*]] = arith.constant 16 : index
// CHECK: %[[T:.*]] = tile.load %[[SRC]][%[[C0]], %[[C16]]] : (memref<128x?xbf16>) -> <16x32xbf16>
// CHECK: tile.store %[[T]], %[[DST]][%[[C16]], %[[C0]]] : (<16x32xbf16>, memref<?x256xbf16>)
func.func @load_store(%src: memref<128x?xbf16>, %dst: memref<?x256xbf16>) {
  %c0 = arith.constant 0 : index
  %c16 = arith.constant 16 : index
  %t = tile.load %src[%c0, %c16] : (memref<128x?xbf16>) -> !tile.tile<16x32xbf16>
  tile.store %t, %dst[%c16, %c0] : (!tile.tile<16x32xbf16>, memref<?x256xbf16>)
  return
}

// Integer tiles through memory; strided memref.
// CHECK-LABEL: func.func @load_store_i8(
// CHECK-SAME: %[[M:[^:]*]]: memref<16x32xi8, strided<[64, 1]>>, %[[I:[^:]*]]: index)
// CHECK: %[[T:.*]] = tile.load %[[M]][%[[I]], %[[I]]] : (memref<16x32xi8, strided<[64, 1]>>) -> <4x8xi8>
// CHECK: tile.store %[[T]], %[[M]][%[[I]], %[[I]]] : (<4x8xi8>, memref<16x32xi8, strided<[64, 1]>>)
func.func @load_store_i8(%m: memref<16x32xi8, strided<[64, 1]>>, %i: index) {
  %t = tile.load %m[%i, %i] : (memref<16x32xi8, strided<[64, 1]>>) -> !tile.tile<4x8xi8>
  tile.store %t, %m[%i, %i] : (!tile.tile<4x8xi8>, memref<16x32xi8, strided<[64, 1]>>)
  return
}

// tile.splat, tile.add, tile.mul and tile.matmul.
// CHECK-LABEL: func.func @compute(
// CHECK-SAME: %[[A:[^:]*]]: bf16, %[[B:[^:]*]]: bf16) -> !tile.tile<16x64xbf16>
// CHECK: %[[S0:.*]] = tile.splat %[[A]] : <16x32xbf16>
// CHECK: %[[S1:.*]] = tile.splat %[[B]] : <32x64xbf16>
// CHECK: %[[ADD:.*]] = tile.add %[[S0]], %[[S0]] : <16x32xbf16>
// CHECK: %[[MUL:.*]] = tile.mul %[[S1]], %[[S1]] : <32x64xbf16>
// CHECK: %[[ZERO:.*]] = arith.constant 0.000000e+00 : bf16
// CHECK: %[[ACC:.*]] = tile.splat %[[ZERO]] : <16x64xbf16>
// CHECK: %[[MM:.*]] = tile.matmul %[[ADD]], %[[MUL]], %[[ACC]] : (<16x32xbf16>, <32x64xbf16>) -> <16x64xbf16>
// CHECK: return %[[MM]] : !tile.tile<16x64xbf16>
func.func @compute(%a: bf16, %b: bf16) -> !tile.tile<16x64xbf16> {
  %0 = tile.splat %a : !tile.tile<16x32xbf16>
  %1 = tile.splat %b : !tile.tile<32x64xbf16>
  %2 = tile.add %0, %0 : !tile.tile<16x32xbf16>
  %3 = tile.mul %1, %1 : !tile.tile<32x64xbf16>
  %zero = arith.constant 0.0 : bf16
  %4 = tile.splat %zero : !tile.tile<16x64xbf16>
  %5 = tile.matmul %2, %3, %4 : (!tile.tile<16x32xbf16>, !tile.tile<32x64xbf16>) -> !tile.tile<16x64xbf16>
  return %5 : !tile.tile<16x64xbf16>
}

// Integer element type for every compute op.
// CHECK-LABEL: func.func @compute_i32(
// CHECK: tile.splat %{{.*}} : <4x4xi32>
// CHECK: tile.add %{{.*}}, %{{.*}} : <4x4xi32>
// CHECK: tile.mul %{{.*}}, %{{.*}} : <4x4xi32>
// CHECK: tile.matmul %{{.*}}, %{{.*}}, %{{.*}} : (<4x4xi32>, <4x4xi32>) -> <4x4xi32>
func.func @compute_i32(%s: i32) -> !tile.tile<4x4xi32> {
  %0 = tile.splat %s : !tile.tile<4x4xi32>
  %1 = tile.add %0, %0 : !tile.tile<4x4xi32>
  %2 = tile.mul %1, %0 : !tile.tile<4x4xi32>
  %3 = tile.matmul %1, %2, %0 : (!tile.tile<4x4xi32>, !tile.tile<4x4xi32>) -> !tile.tile<4x4xi32>
  return %3 : !tile.tile<4x4xi32>
}

// tile ops mixed with the upstream func, arith and memref dialects.
// CHECK-LABEL: func.func @mixed(
// CHECK: %[[M:.*]] = memref.alloc() : memref<16x16xf32>
// CHECK: %[[C0:.*]] = arith.constant 0 : index
// CHECK: %[[T:.*]] = tile.splat %{{.*}} : <4x4xf32>
// CHECK: tile.store %[[T]], %[[M]][%[[C0]], %[[C0]]] : (<4x4xf32>, memref<16x16xf32>)
// CHECK: %[[L:.*]] = tile.load %[[M]][%[[C0]], %[[C0]]] : (memref<16x16xf32>) -> <4x4xf32>
// CHECK: memref.dealloc %[[M]] : memref<16x16xf32>
// CHECK: return %[[L]] : !tile.tile<4x4xf32>
func.func @mixed(%s: f32) -> !tile.tile<4x4xf32> {
  %m = memref.alloc() : memref<16x16xf32>
  %c0 = arith.constant 0 : index
  %t = tile.splat %s : !tile.tile<4x4xf32>
  tile.store %t, %m[%c0, %c0] : (!tile.tile<4x4xf32>, memref<16x16xf32>)
  %l = tile.load %m[%c0, %c0] : (memref<16x16xf32>) -> !tile.tile<4x4xf32>
  memref.dealloc %m : memref<16x16xf32>
  return %l : !tile.tile<4x4xf32>
}
