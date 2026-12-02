cmake_minimum_required(VERSION 3.16)
project(jxqy_ohos)

set(NATIVEAPP_ROOT_PATH ${CMAKE_CURRENT_SOURCE_DIR})
set(PROJECT_ROOT ${NATIVEAPP_ROOT_PATH}/../../../..)
set(THIRDPARTY_DIR ${PROJECT_ROOT}/thirdparty)
set(GAME_DIR ${PROJECT_ROOT}/game)

# ---------------------------------------------------------------------------
# SDL3
# ---------------------------------------------------------------------------
set(SDL_DISABLE_INSTALL DOCS TRUE CACHE BOOL "" FORCE)
add_subdirectory(${THIRDPARTY_DIR}/SDL ${CMAKE_CURRENT_BINARY_DIR}/SDL-build EXCLUDE_FROM_ALL)

# ---------------------------------------------------------------------------
# SDL3 satellite libraries
# ---------------------------------------------------------------------------
set(SDLIMAGE_VENDORED ON CACHE BOOL "" FORCE)
set(SDLIMAGE_AVIF OFF CACHE BOOL "" FORCE)
set(SDLIMAGE_JXL OFF CACHE BOOL "" FORCE)
set(SDLIMAGE_TIF OFF CACHE BOOL "" FORCE)
set(SDLIMAGE_TESTS OFF CACHE BOOL "" FORCE)
set(SDLIMAGE_SAMPLES OFF CACHE BOOL "" FORCE)
add_subdirectory(${THIRDPARTY_DIR}/SDL_image ${CMAKE_CURRENT_BINARY_DIR}/SDL_image-build EXCLUDE_FROM_ALL)

set(SDLTTF_VENDORED ON CACHE BOOL "" FORCE)
set(SDLTTF_TESTS OFF CACHE BOOL "" FORCE)
set(SDLTTF_SAMPLES OFF CACHE BOOL "" FORCE)
add_subdirectory(${THIRDPARTY_DIR}/SDL_ttf ${CMAKE_CURRENT_BINARY_DIR}/SDL_ttf-build EXCLUDE_FROM_ALL)

set(SDLMIXER_VENDORED ON CACHE BOOL "" FORCE)
set(SDLMIXER_TESTS OFF CACHE BOOL "" FORCE)
set(SDLMIXER_SAMPLES OFF CACHE BOOL "" FORCE)
# 游戏引擎自行解码音频（miniaudio）后以原始 PCM 交给 mixer，
# mixer 自身不需要任何文件格式解码器（外部子模块均可省去）。
set(SDLMIXER_FLAC OFF CACHE BOOL "" FORCE)
set(SDLMIXER_GME OFF CACHE BOOL "" FORCE)
set(SDLMIXER_MOD OFF CACHE BOOL "" FORCE)
set(SDLMIXER_MP3 OFF CACHE BOOL "" FORCE)
set(SDLMIXER_MIDI OFF CACHE BOOL "" FORCE)
set(SDLMIXER_OPUS OFF CACHE BOOL "" FORCE)
set(SDLMIXER_VORBIS_STB OFF CACHE BOOL "" FORCE)
set(SDLMIXER_VORBIS_VORBISFILE OFF CACHE BOOL "" FORCE)
set(SDLMIXER_VORBIS_TREMOR OFF CACHE BOOL "" FORCE)
set(SDLMIXER_WAVPACK OFF CACHE BOOL "" FORCE)
add_subdirectory(${THIRDPARTY_DIR}/SDL_mixer ${CMAKE_CURRENT_BINARY_DIR}/SDL_mixer-build EXCLUDE_FROM_ALL)

# ---------------------------------------------------------------------------
# miniaudio (single-header, MP3/WAV/Vorbis/FLAC decode replacing FFmpeg)
# ---------------------------------------------------------------------------
add_library(miniaudio STATIC ${NATIVEAPP_ROOT_PATH}/miniaudio_impl.c)
target_include_directories(miniaudio PUBLIC ${THIRDPARTY_DIR})
target_link_libraries(miniaudio PUBLIC m)

# ---------------------------------------------------------------------------
# JXQY game runtime -> libmain.so (SDL dlopen()s it and calls SDL_main)
# ---------------------------------------------------------------------------
file(GLOB_RECURSE JXQY_GAME_SOURCES
    ${GAME_DIR}/src/*.cpp
    ${GAME_DIR}/src/*.c
    ${GAME_DIR}/ThirdParty/minilzo/*.c
    ${GAME_DIR}/ThirdParty/lua/*.c
)
list(APPEND JXQY_GAME_SOURCES
    ${GAME_DIR}/ThirdParty/miniz/miniz.c
    ${GAME_DIR}/ThirdParty/miniz/miniz_zip.c
    ${GAME_DIR}/ThirdParty/miniz/miniz_tinfl.c
    ${GAME_DIR}/ThirdParty/miniz/miniz_tdef.c
    ${GAME_DIR}/updater/DesktopProgramUpdater.cpp
)

list(REMOVE_ITEM JXQY_GAME_SOURCES
    ${GAME_DIR}/ThirdParty/minilzo/testmini.c
    ${GAME_DIR}/ThirdParty/lua/onelua.c
    ${GAME_DIR}/ThirdParty/lua/lua.c
    ${GAME_DIR}/src/File/PakFile.cpp
    ${GAME_DIR}/src/Game/Data/NPC_old.cpp
    ${GAME_DIR}/src/Game/Data/Player_old.cpp
)

file(GLOB_RECURSE JXQY_TEST_SOURCES ${GAME_DIR}/src/tests/*)
list(REMOVE_ITEM JXQY_GAME_SOURCES ${JXQY_TEST_SOURCES})
file(GLOB_RECURSE JXQY_AUTOMATION_SOURCES ${GAME_DIR}/src/automation/*)
list(REMOVE_ITEM JXQY_GAME_SOURCES ${JXQY_AUTOMATION_SOURCES})
file(GLOB_RECURSE JXQY_LUA_TESTES ${GAME_DIR}/ThirdParty/lua/testes/*)
list(REMOVE_ITEM JXQY_GAME_SOURCES ${JXQY_LUA_TESTES})

add_library(main SHARED ${JXQY_GAME_SOURCES})

set_target_properties(main PROPERTIES
    CXX_STANDARD 17
    CXX_STANDARD_REQUIRED ON
    CXX_EXTENSIONS OFF
)

# HMS Native SDK 头文件（RemoteCommunicationKit/rcp.h，仅头文件依赖，
# 运行时通过 dlopen 使用系统 librcp_c.so，不引入链接依赖）。
set(HMS_NATIVE_SYSROOT
    "/data/service/hnp/hmos-clt.org/hmos-clt_1.0.0/sdk/default/hms/native/sysroot"
    CACHE PATH "HMS native sysroot")

target_include_directories(main PRIVATE
    ${GAME_DIR}/src
    ${GAME_DIR}/ThirdParty/minilzo
    ${GAME_DIR}/ThirdParty/lua
    ${GAME_DIR}/ThirdParty/miniz
    ${GAME_DIR}/cmake
    ${THIRDPARTY_DIR}
    ${HMS_NATIVE_SYSROOT}/usr/include
)

target_compile_definitions(main PRIVATE
    JXQY_OHOS
    JXQY_AUDIO_MINIAUDIO
    LUA_USE_LINUX
)

target_compile_options(main PRIVATE -Wno-multichar -Wall)

target_link_libraries(main PRIVATE
    SDL3::SDL3
    SDL3_image::SDL3_image
    SDL3_ttf::SDL3_ttf
    SDL3_mixer::SDL3_mixer
    miniaudio
    libability_runtime.so
)
