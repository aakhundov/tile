set(LIBS
  MLIRReduceLib
  MLIRRegisterAllDialects
  MLIRRegisterAllPasses
  MLIRTile
  )
add_llvm_executable(tile-reduce tile-reduce.cpp)

llvm_update_compile_flags(tile-reduce)
target_link_libraries(tile-reduce PRIVATE ${LIBS})

mlir_check_all_link_libraries(tile-reduce)
