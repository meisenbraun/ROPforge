cmake_minimum_required(VERSION 3.15)

# C is enabled so CMAKE_C_COMPILER (the gcc driver) is available to assemble
# and link the test fixture (test.s) below.
project(ropforge LANGUAGES CXX C)

if(NOT CMAKE_BUILD_TYPE)
  set(CMAKE_BUILD_TYPE Release)
endif()

add_compile_options(-Wall -Wextra)

# Zydis (the disassembler) is provided by Conan. Configure with the Conan
# toolchain so find_package() locates it:
#   conan install . --output-folder=build --build=missing
#   cmake -B build -DCMAKE_TOOLCHAIN_FILE=build/conan_toolchain.cmake
find_package(zydis REQUIRED)

# The gadget finder.
add_executable(ropforge main.cpp)
target_compile_features(ropforge PRIVATE cxx_std_20)
target_link_libraries(ropforge PRIVATE Zydis::Zydis)

# The test input binary, assembled from test.s. Built freestanding, static,
# and non-PIE so its gadget addresses are fixed and hand-checkable against
# objdump (no relocation math). This uses a custom command rather than
# add_executable() because those exact link settings are not CMake's default
# executable flow.
set(TEST_TARGET "${CMAKE_BINARY_DIR}/test_target")
add_custom_command(
  OUTPUT "${TEST_TARGET}"
  COMMAND "${CMAKE_C_COMPILER}" -nostdlib -static -no-pie
          "${CMAKE_CURRENT_SOURCE_DIR}/test.s" -o "${TEST_TARGET}"
  DEPENDS "${CMAKE_CURRENT_SOURCE_DIR}/test.s"
  COMMENT "Assembling test_target (freestanding, static, non-PIE)"
  VERBATIM)
add_custom_target(testbin DEPENDS "${TEST_TARGET}")
