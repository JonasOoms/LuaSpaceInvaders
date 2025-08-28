add_executable(LuaGame WIN32 "AbstractGame.cpp" "AbstractGame.h" "Game.cpp" "Game.h" "GameDefines.h" "GameEngine.cpp" "GameEngine.h" "GameWinMain.cpp" "GameWinMain.h"  "LuaBinding.h" "LuaBinding.cpp" "utils.h")
add_custom_target(CopyLuaAndResources ALL
    COMMAND ${CMAKE_COMMAND} -E copy_directory "${CMAKE_SOURCE_DIR}/lua" "${CMAKE_CURRENT_BINARY_DIR}/lua"
    COMMAND ${CMAKE_COMMAND} -E copy_directory "${CMAKE_SOURCE_DIR}/resources" "${CMAKE_CURRENT_BINARY_DIR}/resources"
)

add_dependencies(${PROJECT_NAME} CopyLuaAndResources)