// RUN: tile-opt %s | FileCheck %s

// CHECK-LABEL: func.func @add
// CHECK: arith.addi
func.func @add(%a: i32, %b: i32) -> i32 {
  %0 = arith.addi %a, %b : i32
  return %0 : i32
}

