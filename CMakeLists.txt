cmake_minimum_required(VERSION 3.22)

file(READ "${CMAKE_CURRENT_SOURCE_DIR}/qpm2.json" QPM_MANIFEST)
set(COMPILE_ID BeatTogether)
string(JSON MOD_VERSION GET "${QPM_MANIFEST}" version)
set(MOD_ID "BeatTogether")

if(NOT DEFINED CMAKE_TOOLCHAIN_FILE)
    if(NOT DEFINED CMAKE_ANDROID_NDK)
        if(EXISTS "${CMAKE_CURRENT_SOURCE_DIR}/ndkpath.txt")
            file(STRINGS "${CMAKE_CURRENT_SOURCE_DIR}/ndkpath.txt" CMAKE_ANDROID_NDK LIMIT_COUNT 1)
        elseif(DEFINED ENV{ANDROID_NDK_HOME})
            set(CMAKE_ANDROID_NDK "$ENV{ANDROID_NDK_HOME}")
        elseif(DEFINED ENV{ANDROID_NDK_LATEST_HOME})
            set(CMAKE_ANDROID_NDK "$ENV{ANDROID_NDK_LATEST_HOME}")
        else()
            message(FATAL_ERROR "Run qpm2 ndk resolve or set ANDROID_NDK_HOME before building")
        endif()
    endif()
    file(TO_CMAKE_PATH "${CMAKE_ANDROID_NDK}" CMAKE_ANDROID_NDK)
    set(CMAKE_TOOLCHAIN_FILE "${CMAKE_ANDROID_NDK}/build/cmake/android.toolchain.cmake")
endif()
set(ANDROID_PLATFORM 29)
set(ANDROID_ABI arm64-v8a)
set(ANDROID_STL c++_static)
set(ANDROID_USE_LEGACY_TOOLCHAIN_FILE OFF)

project(${COMPILE_ID})
include(cmake/qpm-toolchain.cmake)

set(CMAKE_CXX_STANDARD 23)
set(CMAKE_CXX_STANDARD_REQUIRED ON)
set(CMAKE_INTERPROCEDURAL_OPTIMIZATION TRUE)
set(CMAKE_EXPORT_COMPILE_COMMANDS TRUE)
file(GLOB_RECURSE sources CONFIGURE_DEPENDS "src/*.cpp" "src/*.c")
add_library(${COMPILE_ID} SHARED ${sources})
target_include_directories(${COMPILE_ID} PRIVATE . src include shared)
target_compile_options(${COMPILE_ID} PRIVATE -O3 -fvisibility=hidden
    "$<$<COMPILE_LANGUAGE:CXX>:-frtti;-fexceptions>")
target_compile_definitions(${COMPILE_ID} PRIVATE VERSION="${MOD_VERSION}" MOD_ID="${MOD_ID}")
target_compile_definitions(${COMPILE_ID} PRIVATE VERSION_LONG=0 CORDL_RUNTIME_FIELD_NULL_CHECKS)
if(DEFINED GRAPH_URL AND DEFINED STATUS_URL AND DEFINED SERVER_NAME)
    target_compile_definitions(BeatTogether PRIVATE GRAPH_URL="${GRAPH_URL}" STATUS_URL="${STATUS_URL}" SERVER_NAME="${SERVER_NAME}")
endif()
include(extern/includes/kaleb/cmake/assets.cmake)
# Kaleb 0.1.9 generates a QPM1 include path. QPM2 exposes public headers directly.
function(asset_file path declarations)
    string(JOIN ";\n" lines ${declarations})
    file(GENERATE OUTPUT "${path}" CONTENT "#pragma once\n#include <kaleb/kaleb.hpp>\n${lines};\n")
endfunction()
add_assets(${COMPILE_ID}-assets STATIC "${CMAKE_CURRENT_SOURCE_DIR}/assets" "${CMAKE_CURRENT_BINARY_DIR}/assets.hpp")
target_include_directories(${COMPILE_ID} BEFORE PRIVATE "${CMAKE_CURRENT_BINARY_DIR}")
target_link_libraries(${COMPILE_ID} PRIVATE ${COMPILE_ID}-assets)
target_link_libraries(${COMPILE_ID} PRIVATE -llog -lz)
qpm_apply_toolchain(${COMPILE_ID})
target_link_options(${COMPILE_ID} PRIVATE -Wl,--exclude-libs,ALL -Wl,--no-undefined)

add_custom_command(
    TARGET ${COMPILE_ID}
    POST_BUILD
    COMMAND ${CMAKE_COMMAND} -E make_directory "debug"
    COMMAND ${CMAKE_COMMAND} -E rename "lib${COMPILE_ID}.so" "debug/lib${COMPILE_ID}.so"
    COMMAND ${CMAKE_STRIP} -d --strip-all "debug/lib${COMPILE_ID}.so" -o "lib${COMPILE_ID}.so"
    COMMENT "Create stripped and debug libraries"
)
