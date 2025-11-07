# Настройка CLion с Docker для разработки C/C++

## 📋 Содержимое

- `Dockerfile` - образ для разработки с GCC, Clang, CMake, GDB
- `docker-compose.yml` - конфигурация для запуска контейнера
- `project/` - директория для ваших проектов (создается автоматически)

## 🚀 Быстрый старт

### 1. Создание структуры проекта

```bash
# Создайте директорию для проекта
mkdir -p project

# Соберите и запустите контейнер
docker-compose up -d --build
```

### 2. Проверка работы контейнера

```bash
# Проверьте, что контейнер запущен
docker-compose ps

# Подключитесь к контейнеру (опционально)
docker exec -it clion-cpp-dev bash
```

## ⚙️ Настройка CLion

### Шаг 1: Добавление Docker Toolchain

1. Откройте CLion
2. Перейдите в **File → Settings → Build, Execution, Deployment → Toolchains**
3. Нажмите **+** и выберите **Remote Host**
4. Настройте SSH подключение:
   - **Credentials**: 
     - Host: `localhost`
     - Port: `2222`
     - User name: `developer`
     - Password: `developer` (или измените в Dockerfile)
   - Нажмите **Test Connection** для проверки

### Шаг 2: Настройка CMake Profile

1. Перейдите в **File → Settings → Build, Execution, Deployment → CMake**
2. Создайте новый профиль (Debug, Release)
3. В поле **Toolchain** выберите созданный Docker toolchain
4. В **CMake options** можно добавить:
   ```
   -DCMAKE_BUILD_TYPE=Debug
   -DCMAKE_EXPORT_COMPILE_COMMANDS=ON
   ```

### Шаг 3: Настройка Deployment

1. Перейдите в **File → Settings → Build, Execution, Deployment → Deployment**
2. Нажмите **+** и выберите **SFTP**
3. Настройте подключение (используйте те же данные SSH)
4. В **Mappings** укажите:
   - Local path: путь к вашему локальному проекту
   - Deployment path: `/workspace`

### Шаг 4: Открытие проекта

1. Откройте ваш проект в CLion
2. CLion автоматически загрузит CMake конфигурацию
3. Код будет синхронизироваться с контейнером автоматически

## 🐛 Отладка

### Запуск отладчика

1. Установите breakpoint в коде (щелчок слева от номера строки)
2. Выберите конфигурацию Debug
3. Нажмите **Debug** (Shift+F9)

### Настройки GDB уже включены:
- Pretty printing
- Array indexes
- Auto-load safe path

## 📦 Установленные инструменты

- **Компиляторы**: GCC, G++, Clang
- **Сборка**: CMake, Make, Ninja
- **Отладка**: GDB, GDBServer, LLDB
- **Анализ**: Valgrind
- **Библиотеки**: OpenSSL, Boost
- **Утилиты**: Git, Vim, Nano, Htop

## 🔧 Дополнительные команды

```bash
# Остановка контейнера
docker-compose stop

# Запуск контейнера
docker-compose start

# Пересборка образа
docker-compose up -d --build

# Просмотр логов
docker-compose logs -f

# Подключение к контейнеру
docker exec -it clion-cpp-dev bash

# Удаление контейнера и образов
docker-compose down
docker-compose down -v  # с удалением volumes
```

## 📝 Создание тестового проекта

```bash
# Создайте структуру проекта
mkdir -p project/src
cd project

# Создайте main.cpp
cat > src/main.cpp << 'EOF'
#include <iostream>
#include <vector>

int main() {
    std::vector<int> numbers = {1, 2, 3, 4, 5};
    
    std::cout << "Hello from Docker + CLion!" << std::endl;
    
    for (const auto& num : numbers) {
        std::cout << num << " ";
    }
    std::cout << std::endl;
    
    return 0;
}
EOF

# Создайте CMakeLists.txt
cat > CMakeLists.txt << 'EOF'
cmake_minimum_required(VERSION 3.20)
project(MyProject)

set(CMAKE_CXX_STANDARD 17)
set(CMAKE_CXX_STANDARD_REQUIRED ON)

# Добавляем флаги для отладки
set(CMAKE_CXX_FLAGS_DEBUG "${CMAKE_CXX_FLAGS_DEBUG} -g -O0 -Wall -Wextra")

add_executable(myapp src/main.cpp)
EOF
```

## 🔐 Безопасность

**Важно**: Этот Dockerfile предназначен для разработки, не для production!

- Измените пароль пользователя в Dockerfile
- Для production используйте SSH ключи вместо паролей
- Рассмотрите использование `cap_add: SYS_PTRACE` вместо `privileged: true`

## 🆘 Troubleshooting

### CLion не может подключиться
- Проверьте, что контейнер запущен: `docker-compose ps`
- Проверьте, что порт 2222 не занят: `netstat -tuln | grep 2222`
- Проверьте логи: `docker-compose logs`

### Отладка не работает
- Убедитесь, что `privileged: true` включен
- Проверьте, что установлен gdbserver: `docker exec clion-cpp-dev which gdbserver`
- Попробуйте пересобрать с флагом `-g`: `cmake -DCMAKE_BUILD_TYPE=Debug`

### Медленная синхронизация файлов
- Используйте volume вместо bind mount для больших проектов
- Рассмотрите использование rsync для синхронизации

## 📚 Дополнительные ресурсы

- [JetBrains CLion Docker Documentation](https://www.jetbrains.com/help/clion/docker.html)
- [CMake Documentation](https://cmake.org/documentation/)
- [GDB Documentation](https://sourceware.org/gdb/documentation/)
