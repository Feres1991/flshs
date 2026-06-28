cmake_minimum_required(VERSION 3.13)
project(runner LANGUAGES CXX)

# Define the application target. To change its name, change BINARY_NAME in the
# top-level CMakeLists.txt, not the value here, or `flutter run` will no longer
# work.
add_executable(${BINARY_NAME}
  "main.cc"
  "my_application.cc"
  "${FLUTTER_MANAGED_DIR}/generated_plugin_registrant.cc"
)

# Apply the standard build settings.
apply_standard_settings(${BINARY_NAME})

# Add preprocessor definitions for the application ID.
add_definitions(-DAPPLICATION_ID="${APPLICATION_ID}")

# 🧩 Link necessary system libraries.
# GTK is already included, but flutter_secure_storage also needs GLib, GObject, Gio, and Libsecret.
find_package(PkgConfig REQUIRED)
pkg_check_modules(GTK REQUIRED IMPORTED_TARGET gtk+-3.0)
pkg_check_modules(GLIB REQUIRED IMPORTED_TARGET glib-2.0 gobject-2.0 gio-2.0)
pkg_check_modules(SECRET REQUIRED IMPORTED_TARGET libsecret-1)

target_link_libraries(${BINARY_NAME}
  PRIVATE
    flutter
    PkgConfig::GTK
    PkgConfig::GLIB
    PkgConfig::SECRET
)

# Ensure includes are set properly
target_include_directories(${BINARY_NAME} PRIVATE "${CMAKE_SOURCE_DIR}")
