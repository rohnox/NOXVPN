# Native part of the OpenVPN 3 engine: libovpnengine.so (arm64-v8a only).
#
#   ovpn_engine.cpp            our JNI glue (this repository, GPL-3.0)
#   client/ovpncli.cpp        OpenVPN 3 core ClientAPI (OpenVPN Inc., used under MPL-2.0)
#   openvpn/crypto/data_epoch.cpp  OpenVPN 3 core
#   asio (Boost licence), lz4 (BSD-2), OpenSSL 3.5 (Apache-2.0)  ->  built by tools/build-ovpn3-deps.ps1
#
# Everything third-party is read from NATIVE_DEPS (default D:/nexusvpn-toolchain/native); nothing is
# downloaded here. Built only when the OpenVPN engine is switched on (see build.gradle.kts).
cmake_minimum_required(VERSION 3.22)
project(ovpnengine LANGUAGES C CXX)

set(CMAKE_CXX_STANDARD 17)
set(CMAKE_CXX_STANDARD_REQUIRED ON)
set(CMAKE_CXX_EXTENSIONS OFF)
set(CMAKE_C_STANDARD 99)

if(NOT NATIVE_DEPS)
  if(DEFINED ENV{NATIVE_DEPS})
    set(NATIVE_DEPS "$ENV{NATIVE_DEPS}")
  else()
    set(NATIVE_DEPS "D:/nexusvpn-toolchain/native")
  endif()
endif()

set(OVPN3 "${NATIVE_DEPS}/openvpn3")
set(ASIO "${NATIVE_DEPS}/asio/asio/include")
set(LZ4 "${NATIVE_DEPS}/lz4/lib")
# arm64-v8a is the shipped ABI; x86_64 exists only so the engine can be run on the Android emulator (tests).
if(ANDROID_ABI STREQUAL "x86_64")
  set(SSL "${NATIVE_DEPS}/openssl-x86_64")
else()
  set(SSL "${NATIVE_DEPS}/openssl-arm64")
endif()

foreach(p "${OVPN3}/client/ovpncli.cpp" "${ASIO}/asio.hpp" "${LZ4}/lz4.c" "${SSL}/lib/libcrypto.a")
  if(NOT EXISTS "${p}")
    message(FATAL_ERROR "missing ${p} - run tools/build-ovpn3-deps.ps1 (or set NATIVE_DEPS)")
  endif()
endforeach()

add_library(ovpnengine SHARED
  ovpn_engine.cpp
  "${OVPN3}/client/ovpncli.cpp"
  "${OVPN3}/openvpn/crypto/data_epoch.cpp"
  "${LZ4}/lz4.c")

target_include_directories(ovpnengine PRIVATE
  "${ASIO}"            # first: OpenVPN 3 needs its patched asio
  "${OVPN3}"
  "${OVPN3}/client"
  "${LZ4}"
  "${SSL}/include")

target_compile_definitions(ovpnengine PRIVATE
  USE_OPENSSL
  USE_ASIO
  ASIO_STANDALONE
  ASIO_NO_DEPRECATED
  ASIO_HAS_STD_STRING_VIEW
  HAVE_LZ4
  OPENVPN_ALLOW_INSECURE_CERTPROFILE
  OPENVPN_CORE_API_VISIBILITY_HIDDEN
  NDEBUG)

target_compile_options(ovpnengine PRIVATE
  -Os -fvisibility=hidden -fvisibility-inlines-hidden -ffunction-sections -fdata-sections
  -Wall -Wno-sign-compare -Wno-unused-parameter -Wno-unused-local-typedefs -Wno-enum-enum-conversion)

target_link_options(ovpnengine PRIVATE
  -Wl,--gc-sections -Wl,--exclude-libs,ALL -Wl,--build-id=none -Wl,-z,max-page-size=16384 -Wl,-z,noexecstack
  "-Wl,--version-script=${CMAKE_CURRENT_SOURCE_DIR}/exports.map")

target_link_libraries(ovpnengine PRIVATE
  "${SSL}/lib/libssl.a"
  "${SSL}/lib/libcrypto.a"
  log)
