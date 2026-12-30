cmake_minimum_required(VERSION 3.22.1)
project(localmind_llama LANGUAGES C CXX)

set(CMAKE_CXX_STANDARD 17)
set(CMAKE_CXX_STANDARD_REQUIRED ON)
set(CMAKE_POSITION_INDEPENDENT_CODE ON)

# Project root relative to android/app/src/main/cpp/
set(LOCALMIND_ROOT "${CMAKE_CURRENT_SOURCE_DIR}/../../../../..")
set(LLAMA_CPP_DIR "${LOCALMIND_ROOT}/native/llama.cpp")

if(NOT EXISTS "${LLAMA_CPP_DIR}/CMakeLists.txt")
    message(FATAL_ERROR "llama.cpp not found at ${LLAMA_CPP_DIR}. Run git clone per README.md.")
endif()

# Minimal static llama.cpp + libmtmd (multimodal vision) build for Android CPU
set(BUILD_SHARED_LIBS OFF CACHE BOOL "" FORCE)
set(LLAMA_BUILD_TESTS OFF CACHE BOOL "" FORCE)
set(LLAMA_BUILD_EXAMPLES OFF CACHE BOOL "" FORCE)
set(LLAMA_BUILD_TOOLS OFF CACHE BOOL "" FORCE)
set(LLAMA_BUILD_SERVER OFF CACHE BOOL "" FORCE)
set(LLAMA_CURL OFF CACHE BOOL "" FORCE)
set(LLAMA_SUBPROCESS OFF CACHE BOOL "" FORCE)
set(MTMD_VIDEO OFF CACHE BOOL "" FORCE)
set(GGML_OPENMP OFF CACHE BOOL "" FORCE)
set(GGML_LLAMAFILE OFF CACHE BOOL "" FORCE)
set(GGML_NATIVE OFF CACHE BOOL "" FORCE)

add_subdirectory("${LLAMA_CPP_DIR}" "${CMAKE_BINARY_DIR}/llama_cpp" EXCLUDE_FROM_ALL)
add_subdirectory("${LLAMA_CPP_DIR}/tools/mtmd" "${CMAKE_BINARY_DIR}/mtmd" EXCLUDE_FROM_ALL)

add_library(localmind_llama SHARED
    "${LOCALMIND_ROOT}/native/localmind_llama.cpp"
)

target_include_directories(localmind_llama PRIVATE
    "${LOCALMIND_ROOT}/native"
    "${LLAMA_CPP_DIR}/include"
    "${LLAMA_CPP_DIR}/ggml/include"
    "${LLAMA_CPP_DIR}/tools/mtmd"
)

target_link_libraries(localmind_llama
    mtmd
    llama
    log
    android
)

# Android 15+ 16 KB memory page alignment requirement
target_link_options(localmind_llama PRIVATE
    "-Wl,-z,max-page-size=16384"
)
