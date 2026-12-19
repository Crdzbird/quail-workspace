# SPDX-License-Identifier: Apache-2.0
# Development and CI only: unit, conformance, differential and round-trip
# tests and fuzzers for the quail C++ core. App builds use hook/build.dart.
cmake_minimum_required(VERSION 3.25)
project(quail_native_test LANGUAGES C CXX)

set(CMAKE_CXX_STANDARD 20)
set(CMAKE_CXX_STANDARD_REQUIRED ON)
set(CMAKE_CXX_EXTENSIONS OFF)

option(QUAIL_SANITIZE "Build with ASan and UBSan" OFF)
option(QUAIL_FUZZ "Build libFuzzer targets (clang only)" OFF)
option(QUAIL_COVERAGE "Build with source-based coverage (clang only)" OFF)

set(QUAIL_ROOT ${CMAKE_CURRENT_SOURCE_DIR}/..)

if(QUAIL_SANITIZE)
  add_compile_options(-fsanitize=address,undefined -fno-omit-frame-pointer
                      -fno-sanitize-recover=all)
  add_link_options(-fsanitize=address,undefined)
endif()
if(QUAIL_FUZZ)
  add_compile_options(-fsanitize=fuzzer-no-link,address,undefined)
  add_link_options(-fsanitize=address,undefined)
endif()
if(QUAIL_COVERAGE)
  add_compile_options(-fprofile-instr-generate -fcoverage-mapping)
  add_link_options(-fprofile-instr-generate)
endif()

include(FetchContent)
FetchContent_Declare(googletest
  URL https://github.com/google/googletest/archive/refs/tags/v1.18.0.tar.gz
  URL_HASH SHA256=6e3191c1455468b3fc35a417fb565c1c5071aee1b7e7f85e30cf48a98d37d8b5)
FetchContent_Declare(nayuki
  URL https://github.com/nayuki/QR-Code-generator/archive/refs/tags/v1.8.0.tar.gz
  URL_HASH SHA256=2ec0a4d33d6f521c942eeaf473d42d5fe139abcfa57d2beffe10c5cf7d34ae60)
set(INSTALL_GTEST OFF CACHE BOOL "" FORCE)
set(gtest_force_shared_crt ON CACHE BOOL "" FORCE)
FetchContent_MakeAvailable(googletest nayuki)

file(GLOB QUAIL_CORE_SOURCES CONFIGURE_DEPENDS
  ${QUAIL_ROOT}/src/encoder/*.cpp ${QUAIL_ROOT}/src/roles/*.cpp
  ${QUAIL_ROOT}/src/geometry/*.cpp ${QUAIL_ROOT}/src/raster/*.cpp
  ${QUAIL_ROOT}/src/export/*.cpp ${QUAIL_ROOT}/src/solver/*.cpp
  ${QUAIL_ROOT}/src/analyzer/*.cpp)
add_library(quail_core STATIC ${QUAIL_CORE_SOURCES})
target_include_directories(quail_core PUBLIC ${QUAIL_ROOT}/src)
target_compile_options(quail_core PRIVATE
  $<$<CXX_COMPILER_ID:Clang,AppleClang,GNU>:-Wall -Wextra -Wconversion -Werror>)

add_library(nayuki_oracle STATIC ${nayuki_SOURCE_DIR}/cpp/qrcodegen.cpp)
target_include_directories(nayuki_oracle PUBLIC ${nayuki_SOURCE_DIR}/cpp)

set(ZX ${QUAIL_ROOT}/third_party/zxing-cpp)
file(READ ${ZX}/quail_sources.json ZX_MANIFEST)
set(ZX_SOURCES)
foreach(group common formats.qrcode)
  string(REPLACE "." ";" ZX_PATH ${group})
  string(JSON ZX_COUNT LENGTH ${ZX_MANIFEST} ${ZX_PATH})
  math(EXPR ZX_LAST "${ZX_COUNT} - 1")
  foreach(i RANGE ${ZX_LAST})
    string(JSON ZX_FILE GET ${ZX_MANIFEST} ${ZX_PATH} ${i})
    list(APPEND ZX_SOURCES ${ZX}/src/${ZX_FILE})
  endforeach()
endforeach()
add_library(zxing_reader STATIC ${ZX_SOURCES})
target_include_directories(zxing_reader SYSTEM PUBLIC ${ZX}/quail ${ZX}/src)
target_compile_definitions(zxing_reader PUBLIC ZXING_INTERNAL)
if(MSVC)
  target_compile_options(zxing_reader PRIVATE /w)
else()
  target_compile_options(zxing_reader PRIVATE -w)
endif()

file(GLOB QUAIL_READER_SOURCES CONFIGURE_DEPENDS ${QUAIL_ROOT}/src/reader/*.cpp)
add_library(quail_reader STATIC ${QUAIL_READER_SOURCES})
target_include_directories(quail_reader PUBLIC ${QUAIL_ROOT}/src)
target_link_libraries(quail_reader PUBLIC quail_core zxing_reader)
target_compile_options(quail_reader PRIVATE
  $<$<CXX_COMPILER_ID:Clang,AppleClang,GNU>:-Wall -Wextra -Wconversion -Werror>)

file(GLOB QUAIL_C_API_SOURCES CONFIGURE_DEPENDS ${QUAIL_ROOT}/src/c_api/*.cpp)
add_library(quail_c_api STATIC ${QUAIL_C_API_SOURCES})
target_include_directories(quail_c_api PUBLIC ${QUAIL_ROOT}/src/c_api)
target_compile_definitions(quail_c_api PRIVATE QUAIL_WITH_READER=1)
target_link_libraries(quail_c_api PUBLIC quail_core quail_reader zxing_reader)

file(GLOB QUAIL_TESTS CONFIGURE_DEPENDS tests/*.cpp support/*.cpp)
add_executable(quail_tests ${QUAIL_TESTS})
target_include_directories(quail_tests PRIVATE support)
target_compile_definitions(quail_tests PRIVATE
  QUAIL_GOLDEN_DIR="${QUAIL_ROOT}/test/goldens")
target_link_libraries(quail_tests PRIVATE quail_c_api quail_core nayuki_oracle
  zxing_reader GTest::gtest_main)

enable_testing()
include(GoogleTest)
gtest_discover_tests(quail_tests DISCOVERY_TIMEOUT 60)

add_library(zueci_no_cjk STATIC ${QUAIL_ROOT}/src/zueci/zueci_quail.c)
target_include_directories(zueci_no_cjk PUBLIC ${ZX}/src/libzueci)
target_compile_definitions(zueci_no_cjk PRIVATE QUAIL_ZUECI_NO_CJK)
add_executable(zueci_quail_tests zueci/zueci_quail_test.cpp)
target_link_libraries(zueci_quail_tests PRIVATE zueci_no_cjk GTest::gtest_main)
gtest_discover_tests(zueci_quail_tests DISCOVERY_TIMEOUT 60)

add_executable(export_samples tools/export_samples.cpp support/style_catalog.cpp)
target_include_directories(export_samples PRIVATE support)
target_link_libraries(export_samples PRIVATE quail_core)

add_executable(logo_margin_study tools/logo_margin_study.cpp
  support/logo_render.cpp support/test_support.cpp)
target_include_directories(logo_margin_study PRIVATE support)
target_link_libraries(logo_margin_study PRIVATE quail_core zxing_reader)

add_executable(reader_eval tools/reader_eval.cpp support/corpus.cpp
  support/degrade.cpp support/logo_render.cpp support/read_support.cpp
  support/style_catalog.cpp support/test_support.cpp
  support/outlines.cpp support/silhouette_catalog.cpp)
target_include_directories(reader_eval PRIVATE support)
target_link_libraries(reader_eval PRIVATE quail_c_api quail_core zxing_reader)

add_executable(outline_eval tools/outline_eval.cpp support/corpus.cpp
  support/degrade.cpp support/logo_render.cpp support/read_support.cpp
  support/style_catalog.cpp support/test_support.cpp
  support/outlines.cpp support/silhouette_catalog.cpp)
target_include_directories(outline_eval PRIVATE support)
target_link_libraries(outline_eval PRIVATE quail_c_api quail_core zxing_reader)

add_executable(analyzer_eval tools/analyzer_eval.cpp
  support/analyzer_suite.cpp support/corpus.cpp support/degrade.cpp
  support/logo_render.cpp support/read_support.cpp support/outlines.cpp
  support/style_catalog.cpp support/silhouette_catalog.cpp
  support/test_support.cpp)
target_include_directories(analyzer_eval PRIVATE support)
target_link_libraries(analyzer_eval PRIVATE quail_c_api quail_core zxing_reader)

add_executable(seamless_eval tools/seamless_eval.cpp
  support/analyzer_suite.cpp support/corpus.cpp support/degrade.cpp
  support/logo_render.cpp support/read_support.cpp support/outlines.cpp
  support/style_catalog.cpp support/silhouette_catalog.cpp
  support/test_support.cpp)
target_include_directories(seamless_eval PRIVATE support)
target_link_libraries(seamless_eval PRIVATE quail_c_api quail_core zxing_reader)

add_executable(linked_eval tools/linked_eval.cpp
  support/analyzer_suite.cpp support/corpus.cpp support/degrade.cpp
  support/logo_render.cpp support/read_support.cpp support/outlines.cpp
  support/style_catalog.cpp support/silhouette_catalog.cpp
  support/test_support.cpp)
target_include_directories(linked_eval PRIVATE support)
target_link_libraries(linked_eval PRIVATE quail_c_api quail_core zxing_reader)

add_executable(rings_eval tools/rings_eval.cpp
  support/analyzer_suite.cpp support/corpus.cpp support/degrade.cpp
  support/logo_render.cpp support/read_support.cpp support/outlines.cpp
  support/style_catalog.cpp support/silhouette_catalog.cpp
  support/test_support.cpp)
target_include_directories(rings_eval PRIVATE support)
target_link_libraries(rings_eval PRIVATE quail_c_api quail_core zxing_reader)

add_executable(patterns_eval tools/patterns_eval.cpp
  support/analyzer_suite.cpp support/corpus.cpp support/degrade.cpp
  support/logo_render.cpp support/read_support.cpp support/outlines.cpp
  support/style_catalog.cpp support/silhouette_catalog.cpp
  support/test_support.cpp)
target_include_directories(patterns_eval PRIVATE support)
target_link_libraries(patterns_eval PRIVATE quail_c_api quail_core zxing_reader)

add_executable(eyes_eval tools/eyes_eval.cpp
  support/analyzer_suite.cpp support/corpus.cpp support/degrade.cpp
  support/logo_render.cpp support/read_support.cpp support/outlines.cpp
  support/style_catalog.cpp support/silhouette_catalog.cpp
  support/test_support.cpp)
target_include_directories(eyes_eval PRIVATE support)
target_link_libraries(eyes_eval PRIVATE quail_c_api quail_core zxing_reader)

add_executable(corpus_dump tools/corpus_dump.cpp support/corpus.cpp
  support/degrade.cpp support/logo_render.cpp support/read_support.cpp
  support/style_catalog.cpp support/test_support.cpp
  support/outlines.cpp support/silhouette_catalog.cpp)
target_include_directories(corpus_dump PRIVATE support)
target_link_libraries(corpus_dump PRIVATE quail_c_api quail_core zxing_reader)

add_executable(layout_dump tools/layout_dump.cpp)
target_include_directories(layout_dump PRIVATE ${QUAIL_ROOT}/src)

add_executable(encode_bench bench/encode_bench.cpp)
target_link_libraries(encode_bench PRIVATE quail_core)

add_executable(core_bench bench/core_bench.cpp)
target_include_directories(core_bench PRIVATE ${QUAIL_ROOT}/src)
target_link_libraries(core_bench PRIVATE quail_c_api)

add_executable(core_digest tools/core_digest.cpp support/style_catalog.cpp
  support/silhouette_catalog.cpp support/outlines.cpp)
target_include_directories(core_digest PRIVATE support ${QUAIL_ROOT}/src)
target_link_libraries(core_digest PRIVATE quail_c_api quail_core)

if(QUAIL_FUZZ)
  file(GLOB QUAIL_FUZZERS CONFIGURE_DEPENDS fuzz/*_fuzzer.cpp)
  foreach(source ${QUAIL_FUZZERS})
    get_filename_component(name ${source} NAME_WE)
    add_executable(${name} ${source})
    target_compile_options(${name} PRIVATE -fsanitize=fuzzer)
    target_link_options(${name} PRIVATE -fsanitize=fuzzer)
    target_link_libraries(${name} PRIVATE quail_c_api quail_core)
  endforeach()
endif()
