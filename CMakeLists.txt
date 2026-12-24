cmake_minimum_required(VERSION 3.16)
project(FallenWidgets LANGUAGES CXX)

set(CMAKE_CXX_STANDARD 17)
set(CMAKE_CXX_STANDARD_REQUIRED ON)
set(CMAKE_AUTOMOC ON)
set(CMAKE_AUTORCC ON)
set(CMAKE_AUTOUIC ON)

find_package(Qt5 COMPONENTS Quick REQUIRED)

add_executable(fallenwidgets
    main.cpp
    qml.qrc
    qml/Main.qml
    qml/widgets/BaseWidget.qml
    qml/widgets/TaskWidget.qml
    qml/widgets/TaskStyle.qml
    qml/widgets/DateStyle.qml
)

target_link_libraries(fallenwidgets PRIVATE Qt5::Quick)
target_include_directories(fallenwidgets PRIVATE ${CMAKE_CURRENT_SOURCE_DIR})

install(TARGETS fallenwidgets DESTINATION bin)
