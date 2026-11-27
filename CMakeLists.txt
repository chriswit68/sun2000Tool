cmake_minimum_required(VERSION 3.10)
project(sun2000Tool)

# C++17 wird u. a. fuer inline constexpr, verschachtelte Namespaces,
# std::optional, std::filesystem und Template Argument Deduction verwendet.
set(CMAKE_CXX_STANDARD 17)
set(CMAKE_CXX_STANDARD_REQUIRED ON)
set(CMAKE_CXX_EXTENSIONS OFF)

find_path(LIBMODBUS_INCLUDE_DIR modbus/modbus.h
	PATHS /opt/homebrew/include /usr/local/include)
find_library(LIBMODBUS_LIBRARY modbus
	PATHS /opt/homebrew/lib /usr/local/lib)
if(NOT LIBMODBUS_INCLUDE_DIR OR NOT LIBMODBUS_LIBRARY)
	message(FATAL_ERROR "libmodbus wurde nicht gefunden. Installiere libmodbus und setze bei Bedarf LIBMODBUS_INCLUDE_DIR und LIBMODBUS_LIBRARY.")
endif()

find_package(PostgreSQL REQUIRED)

add_library(modbus_scanner src/network_scanner.cpp)
target_include_directories(modbus_scanner PUBLIC
	${CMAKE_CURRENT_SOURCE_DIR}/src
	${LIBMODBUS_INCLUDE_DIR})
target_link_libraries(modbus_scanner PUBLIC ${LIBMODBUS_LIBRARY})
target_compile_options(modbus_scanner PRIVATE -Wall -Wextra)

add_executable(${PROJECT_NAME}
	src/main.cpp
	src/modbus_client.cpp
	src/output.cpp
	src/sun2000_poller.cpp
	src/timescale_writer.cpp)
target_include_directories(${PROJECT_NAME} PRIVATE ${PostgreSQL_INCLUDE_DIRS})
target_link_libraries(${PROJECT_NAME} PRIVATE
	modbus_scanner ${PostgreSQL_LIBRARIES})
target_compile_options(${PROJECT_NAME} PRIVATE -Wall -Wextra)

include(CTest)
if(BUILD_TESTING)
	add_executable(sun2000Tool-Tests tests/tests.cpp)
	target_link_libraries(sun2000Tool-Tests PRIVATE modbus_scanner)
	target_compile_options(sun2000Tool-Tests PRIVATE -Wall -Wextra)
	add_test(NAME sun2000Tool-Tests COMMAND sun2000Tool-Tests)

	add_executable(sun2000Tool-Output-Tests
		tests/output_tests.cpp
		src/output.cpp)
	target_include_directories(sun2000Tool-Output-Tests PRIVATE
		${CMAKE_CURRENT_SOURCE_DIR}/src)
	target_compile_options(sun2000Tool-Output-Tests PRIVATE -Wall -Wextra)
	add_test(NAME sun2000Tool-Output-Tests COMMAND sun2000Tool-Output-Tests)

	add_executable(sun2000Tool-Register-Tests tests/register_decoder_tests.cpp)
	target_include_directories(sun2000Tool-Register-Tests PRIVATE
		${CMAKE_CURRENT_SOURCE_DIR}/src)
	target_compile_options(sun2000Tool-Register-Tests PRIVATE -Wall -Wextra)
	add_test(NAME sun2000Tool-Register-Tests COMMAND sun2000Tool-Register-Tests)

	add_executable(sun2000Tool-Derivation-Tests
		tests/telemetry_derivation_tests.cpp)
	target_include_directories(sun2000Tool-Derivation-Tests PRIVATE
		${CMAKE_CURRENT_SOURCE_DIR}/src)
	target_compile_options(sun2000Tool-Derivation-Tests PRIVATE -Wall -Wextra)
	add_test(NAME sun2000Tool-Derivation-Tests
		COMMAND sun2000Tool-Derivation-Tests)

	add_executable(sun2000Tool-Timescale-Tests
		tests/timescale_tests.cpp
		src/timescale_writer.cpp)
	target_include_directories(sun2000Tool-Timescale-Tests PRIVATE
		${CMAKE_CURRENT_SOURCE_DIR}/src)
	target_include_directories(sun2000Tool-Timescale-Tests PRIVATE
		${PostgreSQL_INCLUDE_DIRS})
	target_link_libraries(sun2000Tool-Timescale-Tests PRIVATE
		${PostgreSQL_LIBRARIES})
	target_compile_options(sun2000Tool-Timescale-Tests PRIVATE -Wall -Wextra)
	add_test(NAME sun2000Tool-Timescale-Tests COMMAND sun2000Tool-Timescale-Tests)
endif()
