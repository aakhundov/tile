set(LIBS
  MLIRLspServerLib
  MLIRRegisterAllDialects
  MLIRRegisterAllExtensions
  MLIRTile
  )
add_llvm_executable(tile-lsp-server tile-lsp-server.cpp)

llvm_update_compile_flags(tile-lsp-server)
target_link_libraries(tile-lsp-server PRIVATE ${LIBS})

mlir_check_all_link_libraries(tile-lsp-server)
