// RUN: tile-opt %s -split-input-file -verify-diagnostics

func.func @float_width_mismatch() {
  // expected-error @+1 {{value type and output's element type must match}}
  %0 = tile.constant 1.5 : f32 -> !tile.tile<2x2xf16>
  return
}

// -----

func.func @int_width_mismatch() {
  // expected-error @+1 {{value type and output's element type must match}}
  %0 = tile.constant 1 : i32 -> !tile.tile<2x2xi8>
  return
}

// -----

func.func @int_value_float_tile() {
  // expected-error @+1 {{value type and output's element type must match}}
  %0 = tile.constant 1 : i32 -> !tile.tile<2x2xf32>
  return
}

// -----

func.func @float_value_int_tile() {
  // expected-error @+1 {{value type and output's element type must match}}
  %0 = tile.constant 1.0 : f32 -> !tile.tile<2x2xi32>
  return
}

// -----

func.func @signed_value_signless_tile() {
  // expected-error @+1 {{value type and output's element type must match}}
  %0 = tile.constant 1 : si32 -> !tile.tile<2x2xi32>
  return
}

// -----

func.func @index_value() {
  // expected-error @+1 {{value type and output's element type must match}}
  %0 = tile.constant 1 : index -> !tile.tile<2x2xi64>
  return
}

// -----

func.func @string_value() {
  // expected-error @+1 {{attribute 'value' failed to satisfy constraint}}
  %0 = tile.constant "one" -> !tile.tile<2x2xi32>
  return
}
