cmake_minimum_required(VERSION 3.20)
include (FetchContent)

project(LuaGame)
set(VS_STARTUP_PROJECT ${PROJECT_NAME})

set (CMAKE_CXX_STANDARD 20)
add_subdirectory("src")

target_compile_definitions(${PROJECT_NAME} PUBLIC UNICODE _UNICODE)

FetchContent_Declare(
    lua
    URL https://github.com/marovira/lua/archive/refs/tags/5.4.4.tar.gz
)
FetchContent_MakeAvailable(lua)

# Linking sol2
FetchContent_Declare(
    sol2
    URL https://github.com/ThePhD/sol2/archive/refs/tags/v3.3.0.tar.gz
)
FetchContent_MakeAvailable(sol2)

 target_link_libraries(${PROJECT_NAME} PRIVATE lua::lua)
 target_link_libraries(${PROJECT_NAME} PRIVATE sol2)



