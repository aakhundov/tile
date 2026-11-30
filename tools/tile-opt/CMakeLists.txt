set(LIBS
  MLIROptLib
  MLIRRegisterAllDialects
  MLIRRegisterAllExtensions
  MLIRRegisterAllPasses
  MLIRTile
  MLIRToLLVMIRTranslationRegistration
  )
add_llvm_executable(tile-opt tile-opt.cpp)

llvm_update_compile_flags(tile-opt)
target_link_libraries(tile-opt PRIVATE ${LIBS})

mlir_check_all_link_libraries(tile-opt)
