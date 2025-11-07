#!/bin/bash

# Скрипт управления Docker контейнером для CLion

set -e

CONTAINER_NAME="clion-cpp-dev"
PROJECT_DIR="project"

# Цвета для вывода
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

function print_info() {
    echo -e "${GREEN}[INFO]${NC} $1"
}

function print_warn() {
    echo -e "${YELLOW}[WARN]${NC} $1"
}

function print_error() {
    echo -e "${RED}[ERROR]${NC} $1"
}

function show_help() {
    cat << EOF
Использование: ./dev.sh [КОМАНДА]

Команды:
    start       Запустить контейнер
    stop        Остановить контейнер
    restart     Перезапустить контейнер
    build       Пересобрать образ и запустить
    logs        Показать логи контейнера
    shell       Открыть bash в контейнере
    status      Проверить статус контейнера
    clean       Удалить контейнер и volumes
    test        Создать тестовый проект
    help        Показать эту справку

Примеры:
    ./dev.sh start          # Запустить контейнер для разработки
    ./dev.sh shell          # Подключиться к контейнеру
    ./dev.sh test           # Создать тестовый C++ проект
EOF
}

function check_docker() {
    if ! command -v docker &> /dev/null; then
        print_error "Docker не установлен!"
        exit 1
    fi
    
    if ! command -v docker-compose &> /dev/null; then
        print_error "Docker Compose не установлен!"
        exit 1
    fi
}

function start_container() {
    print_info "Запуск контейнера..."
    
    # Создаем директорию проекта если не существует
    mkdir -p "$PROJECT_DIR"
    
    docker-compose up -d
    
    print_info "Контейнер запущен!"
    print_info "SSH доступ: localhost:2222"
    print_info "Пользователь: developer"
    print_info "Пароль: developer"
}

function stop_container() {
    print_info "Остановка контейнера..."
    docker-compose stop
    print_info "Контейнер остановлен!"
}

function restart_container() {
    print_info "Перезапуск контейнера..."
    docker-compose restart
    print_info "Контейнер перезапущен!"
}

function build_container() {
    print_info "Пересборка образа..."
    docker-compose down
    docker-compose up -d --build
    print_info "Образ пересобран и запущен!"
}

function show_logs() {
    print_info "Логи контейнера (Ctrl+C для выхода):"
    docker-compose logs -f
}

function open_shell() {
    print_info "Подключение к контейнеру..."
    docker exec -it "$CONTAINER_NAME" bash
}

function check_status() {
    print_info "Статус контейнера:"
    docker-compose ps
    
    if docker ps | grep -q "$CONTAINER_NAME"; then
        print_info "✓ Контейнер запущен и работает"
        
        # Проверяем SSH
        if nc -z localhost 2222 2>/dev/null; then
            print_info "✓ SSH сервер доступен на порту 2222"
        else
            print_warn "✗ SSH сервер недоступен"
        fi
    else
        print_warn "Контейнер не запущен"
    fi
}

function clean_container() {
    print_warn "Это удалит контейнер, образ и все volumes!"
    read -p "Вы уверены? (y/N): " -n 1 -r
    echo
    
    if [[ $REPLY =~ ^[Yy]$ ]]; then
        print_info "Очистка..."
        docker-compose down -v
        docker rmi clion-dev_clion-dev 2>/dev/null || true
        print_info "Очистка завершена!"
    else
        print_info "Отменено"
    fi
}

function create_test_project() {
    print_info "Создание тестового проекта..."
    
    mkdir -p "$PROJECT_DIR/src"
    
    # Создаем main.cpp
    cat > "$PROJECT_DIR/src/main.cpp" << 'EOF'
#include <iostream>
#include <vector>
#include <string>

void greet(const std::string& name) {
    std::cout << "Hello, " << name << "!" << std::endl;
}

int factorial(int n) {
    if (n <= 1) return 1;
    return n * factorial(n - 1);
}

int main() {
    std::cout << "=== CLion Docker Test Project ===" << std::endl;
    
    // Тест 1: Простой вывод
    greet("CLion Developer");
    
    // Тест 2: Работа с vector
    std::vector<int> numbers = {1, 2, 3, 4, 5};
    std::cout << "\nNumbers: ";
    for (const auto& num : numbers) {
        std::cout << num << " ";
    }
    std::cout << std::endl;
    
    // Тест 3: Рекурсия (для проверки отладчика)
    std::cout << "\nFactorial of 5: " << factorial(5) << std::endl;
    
    std::cout << "\n✓ All tests passed!" << std::endl;
    
    return 0;
}
EOF

    # Создаем CMakeLists.txt
    cat > "$PROJECT_DIR/CMakeLists.txt" << 'EOF'
cmake_minimum_required(VERSION 3.20)
project(CLionDockerTest VERSION 1.0)

set(CMAKE_CXX_STANDARD 17)
set(CMAKE_CXX_STANDARD_REQUIRED ON)
set(CMAKE_CXX_EXTENSIONS OFF)

# Флаги компиляции
set(CMAKE_CXX_FLAGS_DEBUG "-g -O0 -Wall -Wextra -pedantic")
set(CMAKE_CXX_FLAGS_RELEASE "-O3 -DNDEBUG")

# Исполняемый файл
add_executable(myapp src/main.cpp)

# Опционально: включить Address Sanitizer для Debug
if(CMAKE_BUILD_TYPE MATCHES Debug)
    target_compile_options(myapp PRIVATE -fsanitize=address)
    target_link_options(myapp PRIVATE -fsanitize=address)
endif()

# Сообщение о конфигурации
message(STATUS "Build type: ${CMAKE_BUILD_TYPE}")
message(STATUS "C++ compiler: ${CMAKE_CXX_COMPILER}")
message(STATUS "C++ standard: ${CMAKE_CXX_STANDARD}")
EOF

    # Создаем .gitignore
    cat > "$PROJECT_DIR/.gitignore" << 'EOF'
# CMake
cmake-build-*/
build/
CMakeFiles/
CMakeCache.txt
cmake_install.cmake
Makefile

# Compiled files
*.o
*.so
*.a
myapp

# IDE
.idea/
.vscode/
EOF

    print_info "✓ Тестовый проект создан в директории '$PROJECT_DIR'"
    print_info "✓ Откройте эту директорию в CLion для начала работы"
    print_info ""
    print_info "Следующие шаги:"
    print_info "1. Запустите контейнер: ./dev.sh start"
    print_info "2. Настройте Remote Host в CLion (см. README.md)"
    print_info "3. Откройте проект и наслаждайтесь разработкой!"
}

# Основная логика
check_docker

case "${1:-help}" in
    start)
        start_container
        ;;
    stop)
        stop_container
        ;;
    restart)
        restart_container
        ;;
    build)
        build_container
        ;;
    logs)
        show_logs
        ;;
    shell)
        open_shell
        ;;
    status)
        check_status
        ;;
    clean)
        clean_container
        ;;
    test)
        create_test_project
        ;;
    help|--help|-h)
        show_help
        ;;
    *)
        print_error "Неизвестная команда: $1"
        echo ""
        show_help
        exit 1
        ;;
esac
