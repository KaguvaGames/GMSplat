cmake_minimum_required(VERSION 3.18)

# =============================================================================
# third_party: Zstandard 1.6.0, unmodified (VERSION.txt names the download and its checksum), BSD licence. For .spz files.
#  - An OBJECT library whose objects go straight into our library (EXT_MAIN_TARGET): static libraries (iOS) do not absorb the static
#    libraries they link. gmsplat_names.h gives its names a prefix, so another extension's copy can't clash.
# =============================================================================

enable_language(C)
add_library(ext_third_party INTERFACE)

set(SP_ROOT "${CMAKE_CURRENT_LIST_DIR}")
file(GLOB SP_ZSTD "${SP_ROOT}/zstd/common/*.c" "${SP_ROOT}/zstd/compress/*.c" "${SP_ROOT}/zstd/decompress/*.c")
add_library(tp_zstd OBJECT ${SP_ZSTD})
target_compile_definitions(tp_zstd PRIVATE ZSTD_DISABLE_ASM=1 XXH_NAMESPACE=gmsp_ZSTD_ $<$<NOT:$<CONFIG:Debug>>:NDEBUG>)
set_target_properties(tp_zstd PROPERTIES POSITION_INDEPENDENT_CODE ON C_VISIBILITY_PRESET hidden C_STANDARD 11)
target_include_directories(tp_zstd PRIVATE "${SP_ROOT}/zstd")
if(MSVC)
  target_compile_options(tp_zstd PRIVATE /W0 /O2 "/FI${SP_ROOT}/gmsplat_names.h")
else()
  target_compile_options(tp_zstd PRIVATE -w -O3 "-ffile-prefix-map=${CMAKE_SOURCE_DIR}=." -include "${SP_ROOT}/gmsplat_names.h")
endif()

if(NOT EXT_MAIN_TARGET)
  set(EXT_MAIN_TARGET "${PROJECT_NAME}")
endif()
target_sources(${EXT_MAIN_TARGET} PRIVATE $<TARGET_OBJECTS:tp_zstd>)
# SYSTEM: our strict build must not see warnings from the headers
target_include_directories(ext_third_party SYSTEM INTERFACE "${SP_ROOT}" "${SP_ROOT}/zstd")
if(UNIX AND NOT APPLE AND NOT ANDROID)
  target_link_libraries(ext_third_party INTERFACE m pthread dl)
endif()
