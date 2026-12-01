// RUN: tile-opt %s -split-input-file -verify-diagnostics

// expected-error @+1 {{rows can't be zero}}
func.func private @zero_rows(!tile.tile<0x4xf32>)

// -----

// expected-error @+1 {{cols can't be zero}}
func.func private @zero_cols(!tile.tile<4x0xf32>)

// -----

// expected-error @+1 {{rows must be positive}}
func.func private @negative_rows(!tile.tile<-1x4xf32>)

// -----

// expected-error @+1 {{cols must be positive}}
func.func private @negative_cols(!tile.tile<4x-3xf32>)

// -----

// Dimensions are 64-bit: one past the int64_t maximum is rejected.
// expected-error @+1 {{integer value too large}}
func.func private @rows_too_large(!tile.tile<9223372036854775808x4xf32>)

// -----

// expected-error @+1 {{integer value too large}}
func.func private @cols_too_large(!tile.tile<4x9223372036854775808xf32>)

// -----

// Dimensions are static.
// expected-error @+1 {{expected integer value}}
func.func private @dynamic_rows(!tile.tile<?x4xf32>)

// -----

// expected-error @+1 {{expected integer value}}
func.func private @dynamic_cols(!tile.tile<4x?xf32>)

// -----

// Exactly two dimensions.
// expected-error @+1 {{expected non-function type}}
func.func private @three_dims(!tile.tile<2x4x8xf32>)

// -----

// expected-error @+1 {{failed to verify 'elementType': integer or floating-point}}
func.func private @index_element(!tile.tile<4x8xindex>)

// -----

// expected-error @+1 {{failed to verify 'elementType': integer or floating-point}}
func.func private @vector_element(!tile.tile<4x8xvector<4xf32>>)
