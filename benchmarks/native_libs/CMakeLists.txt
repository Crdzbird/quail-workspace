# SPDX-License-Identifier: Apache-2.0
# Compares quail's C++ core with other C and C++ QR libraries. Development
# only: nothing here is shipped.
cmake_minimum_required(VERSION 3.25)
project(quail_native_libs LANGUAGES C CXX)

set(CMAKE_CXX_STANDARD 20)
set(CMAKE_CXX_STANDARD_REQUIRED ON)
if(NOT CMAKE_BUILD_TYPE)
  set(CMAKE_BUILD_TYPE Release)
endif()

add_subdirectory(${CMAKE_CURRENT_SOURCE_DIR}/../../quail/native_test
  ${CMAKE_BINARY_DIR}/quail EXCLUDE_FROM_ALL)

include(FetchContent)
FetchContent_Declare(libqrencode
  URL https://github.com/fukuchi/libqrencode/archive/refs/tags/v4.1.1.tar.gz
  URL_HASH SHA256=5385bc1b8c2f20f3b91d258bf8ccc8cf62023935df2d2676b5b67049f31a049c
  SOURCE_SUBDIR none)
FetchContent_Declare(quirc
  URL https://github.com/dlbeer/quirc/archive/92ebeb5430247769c13c7836e6855fd75b75c850.tar.gz
  URL_HASH SHA256=8a4e32f6bcc16486529080e1fcb77ebebb4c66d55da61829bd976f8f3521822b
  SOURCE_SUBDIR none)
FetchContent_MakeAvailable(libqrencode quirc)

file(GLOB QRENCODE_SOURCES ${libqrencode_SOURCE_DIR}/*.c)
list(FILTER QRENCODE_SOURCES EXCLUDE REGEX "qrenc\\.c$")
add_library(qrencode STATIC ${QRENCODE_SOURCES})
target_include_directories(qrencode PUBLIC ${libqrencode_SOURCE_DIR})
target_compile_definitions(qrencode PRIVATE STATIC_IN_RELEASE=static
  MAJOR_VERSION=4 MINOR_VERSION=1 MICRO_VERSION=1 VERSION="4.1.1")
target_compile_options(qrencode PRIVATE -w)

file(GLOB QUIRC_SOURCES ${quirc_SOURCE_DIR}/lib/*.c)
add_library(quirc_reader STATIC ${QUIRC_SOURCES})
target_include_directories(quirc_reader PUBLIC ${quirc_SOURCE_DIR}/lib)
target_compile_options(quirc_reader PRIVATE -w)

add_executable(compare_encoders compare_encoders.cpp)
target_link_libraries(compare_encoders PRIVATE quail_core nayuki_oracle
  qrencode)

add_executable(compare_readers compare_readers.cpp)
target_include_directories(compare_readers PRIVATE
  ${CMAKE_CURRENT_SOURCE_DIR}/../../quail/src)
target_link_libraries(compare_readers PRIVATE quail_c_api quirc_reader)
