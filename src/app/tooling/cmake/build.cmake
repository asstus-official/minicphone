cmake_minimum_required(VERSION 3.21)

get_filename_component(app_dir "${CMAKE_CURRENT_LIST_DIR}/../.." REALPATH)
string(TOLOWER "${APP_PLATFORM}" platform)
if(platform STREQUAL "ubuntu")
  set(platform "linux")
endif()

if(platform MATCHES "^(android|ios)$")
  set(group "mobile")
elseif(platform MATCHES "^(windows|macos|linux)$")
  set(group "desktop")
else()
  message(FATAL_ERROR "Set APP_PLATFORM to android, ios, windows, macos, linux, or ubuntu.")
endif()

if(NOT DEFINED APP_BUILD_MODE)
  set(APP_BUILD_MODE "debug")
endif()
if(NOT APP_BUILD_MODE MATCHES "^(debug|release)$")
  message(FATAL_ERROR "APP_BUILD_MODE must be debug or release.")
endif()

if(APP_TEST_ANDROID AND NOT platform STREQUAL "android")
  message(FATAL_ERROR "APP_TEST_ANDROID is for Android. Use APP_TEST for other targets.")
endif()
if((APP_TEST OR APP_TEST_ANDROID) AND (APP_PREPARE_ONLY OR NOT APP_BUILD_MODE STREQUAL "debug"))
  message(FATAL_ERROR "Testing requires a debug run.")
endif()
if(APP_TEST AND platform STREQUAL "android")
  set(APP_TEST_ANDROID ON)
elseif(APP_TEST AND platform STREQUAL "ios" AND NOT APP_TEST_DEVICE)
  message(FATAL_ERROR "Set APP_TEST_DEVICE to an iOS device ID from flutter devices.")
endif()

if(NOT APP_PREPARE_ONLY)
  if((platform STREQUAL "ios" OR platform STREQUAL "macos") AND NOT CMAKE_HOST_APPLE)
    message(FATAL_ERROR "${platform} requires a macOS host with Xcode.")
  elseif(platform STREQUAL "windows" AND NOT CMAKE_HOST_WIN32)
    message(FATAL_ERROR "Windows requires a Windows host with Visual Studio C++ tools.")
  elseif(platform STREQUAL "linux" AND NOT CMAKE_HOST_SYSTEM_NAME STREQUAL "Linux")
    message(FATAL_ERROR "Ubuntu requires a Linux host, such as Ubuntu in WSL.")
  endif()
endif()

set(runner "${app_dir}/${group}/${platform}")
if(NOT IS_DIRECTORY "${runner}")
  message(FATAL_ERROR "Missing source runner: ${runner}")
endif()

set(build_dir "${app_dir}/build")
string(TOLOWER "${CMAKE_HOST_SYSTEM_NAME}" host)
if(CMAKE_HOST_APPLE)
  set(host "macos")
endif()
set(workspaces "${build_dir}/workspaces/hosts/${host}")
if(NOT DEFINED APP_WORKSPACES_DIR AND NOT "$ENV{APP_WORKSPACES_DIR}" STREQUAL "")
  set(APP_WORKSPACES_DIR "$ENV{APP_WORKSPACES_DIR}")
endif()
if(DEFINED APP_WORKSPACES_DIR)
  if(NOT IS_ABSOLUTE "${APP_WORKSPACES_DIR}")
    message(FATAL_ERROR "APP_WORKSPACES_DIR must be an absolute workspace path.")
  endif()
  cmake_path(NORMAL_PATH APP_WORKSPACES_DIR OUTPUT_VARIABLE workspaces)
endif()
set(workspace "${workspaces}/${platform}")

# Only refresh source copies inside the selected staging directory.
function(require_path_under root path)
  cmake_path(IS_PREFIX root "${path}" NORMALIZE inside_root)
  if(NOT inside_root)
    message(FATAL_ERROR "Path is outside its build directory: ${path}")
  endif()
  set(existing "${path}")
  while(NOT EXISTS "${existing}" AND NOT IS_SYMLINK "${existing}")
    cmake_path(GET existing PARENT_PATH existing)
  endwhile()
  if(IS_SYMLINK "${existing}")
    message(FATAL_ERROR "Build workspace path is a symlink: ${existing}")
  endif()
  file(REAL_PATH "${existing}" resolved)
  if(NOT resolved STREQUAL existing)
    message(FATAL_ERROR "Build workspace path resolves elsewhere: ${path}")
  endif()
endfunction()

require_path_under("${app_dir}" "${build_dir}")
require_path_under("${workspaces}" "${workspaces}")
require_path_under("${workspaces}" "${workspace}")
file(MAKE_DIRECTORY "${workspaces}")
file(LOCK "${workspaces}/.build.lock" GUARD PROCESS TIMEOUT 0 RESULT_VARIABLE lock_result)
if(NOT lock_result STREQUAL "0")
  message(FATAL_ERROR "An app build is already using this workspace: ${lock_result}")
endif()

if(DEFINED APP_WORKSPACES_DIR)
  set(owner_file "${workspace}/.app-source-root")
  require_path_under("${workspace}" "${owner_file}")
  if(EXISTS "${workspace}")
    if(NOT EXISTS "${owner_file}")
      message(FATAL_ERROR "Choose an unused workspace directory: ${workspace}")
    endif()
    file(READ "${owner_file}" owner)
    if(NOT owner STREQUAL app_dir)
      message(FATAL_ERROR "Workspace belongs to another app: ${workspace}")
    endif()
  else()
    file(MAKE_DIRECTORY "${workspace}")
    file(WRITE "${owner_file}" "${app_dir}")
  endif()
endif()

file(MAKE_DIRECTORY "${workspace}")

function(stage_tree source target)
  require_path_under("${workspace}" "${target}")
  if(IS_DIRECTORY "${target}")
    file(REMOVE_RECURSE "${target}")
  endif()
  if(IS_DIRECTORY "${source}")
    file(COPY "${source}/" DESTINATION "${target}" ${ARGN})
  endif()
endfunction()

foreach(input IN ITEMS lib 3rd test integration_test assets)
  stage_tree("${app_dir}/${input}" "${workspace}/${input}"
    PATTERN ".dart_tool" EXCLUDE
    PATTERN "*.log" EXCLUDE)
endforeach()

stage_tree("${runner}" "${workspace}/${platform}"
  PATTERN ".gradle" EXCLUDE
  PATTERN ".kotlin" EXCLUDE
  PATTERN ".cxx" EXCLUDE
  PATTERN "build" EXCLUDE
  PATTERN "local.properties" EXCLUDE
  PATTERN "gradlew*" EXCLUDE
  PATTERN "gradle-wrapper.jar" EXCLUDE
  PATTERN "key.properties" EXCLUDE
  PATTERN "*.keystore" EXCLUDE
  PATTERN "*.jks" EXCLUDE
  PATTERN "Pods" EXCLUDE
  PATTERN "DerivedData" EXCLUDE
  PATTERN "xcuserdata" EXCLUDE
  PATTERN "ephemeral" EXCLUDE
  PATTERN "Generated.xcconfig" EXCLUDE
  PATTERN "flutter_export_environment.sh" EXCLUDE
  PATTERN "GeneratedPluginRegistrant.*" EXCLUDE
  PATTERN "generated_plugin_registrant.*" EXCLUDE
  PATTERN "generated_plugins.cmake" EXCLUDE)

set(workspace_inputs pubspec.yaml analysis_options.yaml)
foreach(input IN ITEMS pubspec.lock .metadata)
  if(EXISTS "${app_dir}/${input}")
    list(APPEND workspace_inputs "${input}")
  endif()
endforeach()
foreach(input IN LISTS workspace_inputs)
  require_path_under("${workspace}" "${workspace}/${input}")
  configure_file("${app_dir}/${input}" "${workspace}/${input}" COPYONLY)
endforeach()
require_path_under("${workspace}" "${workspace}/tooling")
require_path_under("${workspace}" "${workspace}/tooling/build_platform.dart")
configure_file("${app_dir}/tooling/build_platform.dart"
  "${workspace}/tooling/build_platform.dart" COPYONLY)

message(STATUS "Prepared ${platform} Flutter workspace: ${workspace}")
if(APP_PREPARE_ONLY)
  return()
endif()

if(DEFINED APP_DART_EXECUTABLE)
  set(dart "${APP_DART_EXECUTABLE}")
else()
  find_program(dart NAMES dart dart.bat REQUIRED)
endif()

set(app_environment "APP_ARTIFACT_ROOT=${build_dir}")
set(build_options ${APP_FLUTTER_OPTIONS})
if(APP_TEST OR APP_TEST_ANDROID)
  set(log_dir "${app_dir}/logs/${platform}")
  require_path_under("${app_dir}" "${log_dir}")
  list(APPEND app_environment "APP_TEST_LOG_DIR=${log_dir}")
endif()
if(APP_TEST_ANDROID)
  list(PREPEND build_options "--test-emulator")
  if(DEFINED APP_ANDROID_EMULATOR)
    list(APPEND build_options "--emulator=${APP_ANDROID_EMULATOR}")
  endif()
  if(DEFINED APP_ANDROID_APK)
    cmake_path(ABSOLUTE_PATH APP_ANDROID_APK NORMALIZE OUTPUT_VARIABLE android_apk)
    if(NOT EXISTS "${android_apk}" OR IS_DIRECTORY "${android_apk}")
      message(FATAL_ERROR "Android APK not found: ${android_apk}")
    endif()
    list(APPEND build_options "--use-application-binary=${android_apk}")
  endif()
elseif(APP_TEST)
  set(test_device "${platform}")
  if(platform STREQUAL "ios")
    set(test_device "${APP_TEST_DEVICE}")
  endif()
  list(PREPEND build_options "--test" "--test-device=${test_device}")
endif()

execute_process(
  COMMAND "${CMAKE_COMMAND}" -E env ${app_environment}
    "${dart}" tooling/build_platform.dart "${platform}" "${APP_BUILD_MODE}" ${build_options}
  WORKING_DIRECTORY "${workspace}"
  COMMAND_ERROR_IS_FATAL ANY)
