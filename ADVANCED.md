# Продвинутые настройки

## 🔧 Варианты конфигурации

### 1. Добавление дополнительных библиотек

Отредактируйте `Dockerfile` и добавьте нужные пакеты:

```dockerfile
RUN apt-get update && apt-get install -y \
    # Ваши библиотеки
    libcurl4-openssl-dev \
    libpq-dev \
    libsqlite3-dev \
    libjsoncpp-dev \
    && apt-get clean
```

### 2. Настройка с использованием SSH ключей (безопаснее)

Измените `Dockerfile`:

```dockerfile
# Вместо пароля используйте SSH ключи
RUN mkdir -p /home/developer/.ssh
COPY your_public_key.pub /home/developer/.ssh/authorized_keys
RUN chown -R developer:developer /home/developer/.ssh && \
    chmod 700 /home/developer/.ssh && \
    chmod 600 /home/developer/.ssh/authorized_keys
```

Обновите `docker-compose.yml`:

```yaml
services:
  clion-dev:
    volumes:
      - ~/.ssh/id_rsa.pub:/home/developer/.ssh/authorized_keys:ro
```

### 3. Монтирование дополнительных директорий

В `docker-compose.yml`:

```yaml
volumes:
  - ./project:/workspace
  - ./libs:/opt/libs:ro  # Библиотеки только для чтения
  - ./data:/data         # Данные для тестов
```

### 4. Использование ccache для ускорения компиляции

Добавьте в `Dockerfile`:

```dockerfile
RUN apt-get update && apt-get install -y ccache && \
    ln -s /usr/bin/ccache /usr/local/bin/gcc && \
    ln -s /usr/bin/ccache /usr/local/bin/g++ && \
    ln -s /usr/bin/ccache /usr/local/bin/cc && \
    ln -s /usr/bin/ccache /usr/local/bin/c++
```

### 5. Конфигурация для разных проектов

Создайте несколько docker-compose файлов:

```bash
# Project 1
docker-compose -f docker-compose.project1.yml up -d

# Project 2  
docker-compose -f docker-compose.project2.yml up -d
```

### 6. Настройка переменных окружения

В `docker-compose.yml`:

```yaml
environment:
  - CMAKE_BUILD_TYPE=Debug
  - CTEST_OUTPUT_ON_FAILURE=1
  - MY_PROJECT_VAR=value
```

### 7. Использование BuildKit для ускорения сборки

```bash
DOCKER_BUILDKIT=1 docker-compose build
```

Или в `.bashrc`:

```bash
export DOCKER_BUILDKIT=1
export COMPOSE_DOCKER_CLI_BUILD=1
```

### 8. Multi-stage build для production

```dockerfile
# Стадия сборки
FROM ubuntu:22.04 as builder
RUN apt-get update && apt-get install -y build-essential cmake
COPY . /src
WORKDIR /src
RUN cmake -B build -DCMAKE_BUILD_TYPE=Release && \
    cmake --build build

# Финальный образ
FROM ubuntu:22.04
RUN apt-get update && apt-get install -y libstdc++6
COPY --from=builder /src/build/myapp /usr/local/bin/
CMD ["myapp"]
```

## 🔍 Профилирование и анализ

### Использование Valgrind

В CLion настройте Run Configuration:
- **Valgrind Memcheck**
- **Valgrind Callgrind**

Или вручную в контейнере:

```bash
docker exec -it clion-cpp-dev bash
valgrind --leak-check=full ./myapp
```

### Address Sanitizer

В `CMakeLists.txt`:

```cmake
if(CMAKE_BUILD_TYPE MATCHES Debug)
    add_compile_options(-fsanitize=address -fno-omit-frame-pointer)
    add_link_options(-fsanitize=address)
endif()
```

### Thread Sanitizer

```cmake
add_compile_options(-fsanitize=thread)
add_link_options(-fsanitize=thread)
```

## 🐳 Docker Compose профили

Создайте разные профили для разных целей:

```yaml
services:
  clion-dev:
    profiles: ["dev"]
    # ... настройки для разработки
    
  clion-test:
    profiles: ["test"]
    # ... настройки для тестирования
    environment:
      - CMAKE_BUILD_TYPE=Debug
      - CTEST_OUTPUT_ON_FAILURE=1
```

Запуск:

```bash
docker-compose --profile dev up -d
docker-compose --profile test up -d
```

## 📊 Мониторинг ресурсов

Ограничение ресурсов в `docker-compose.yml`:

```yaml
services:
  clion-dev:
    deploy:
      resources:
        limits:
          cpus: '4'
          memory: 8G
        reservations:
          cpus: '2'
          memory: 4G
```

## 🔐 Безопасность

### Запуск без privileged режима

```yaml
services:
  clion-dev:
    # Вместо privileged: true используйте
    cap_add:
      - SYS_PTRACE
    security_opt:
      - seccomp:unconfined
```

### Ограничение сетевого доступа

```yaml
services:
  clion-dev:
    networks:
      - isolated_network

networks:
  isolated_network:
    driver: bridge
    internal: true  # Без доступа к интернету
```

## 🚀 CI/CD Integration

### GitHub Actions

```yaml
name: Build

on: [push, pull_request]

jobs:
  build:
    runs-on: ubuntu-latest
    
    steps:
    - uses: actions/checkout@v2
    
    - name: Build Docker image
      run: docker-compose build
      
    - name: Run tests
      run: |
        docker-compose up -d
        docker exec clion-cpp-dev cmake -B build -S /workspace
        docker exec clion-cpp-dev cmake --build build
        docker exec clion-cpp-dev ctest --test-dir build
```

### GitLab CI

```yaml
build:
  image: docker:latest
  services:
    - docker:dind
  script:
    - docker-compose build
    - docker-compose up -d
    - docker exec clion-cpp-dev cmake -B build
    - docker exec clion-cpp-dev cmake --build build
```

## 📦 Готовые рецепты

### Qt Application

```dockerfile
RUN apt-get update && apt-get install -y \
    qt6-base-dev \
    qt6-tools-dev \
    libqt6opengl6-dev
```

### OpenCV

```dockerfile
RUN apt-get update && apt-get install -y \
    libopencv-dev \
    python3-opencv
```

### Networking (Boost.Asio)

```dockerfile
RUN apt-get update && apt-get install -y \
    libboost-system-dev \
    libboost-thread-dev \
    libboost-program-options-dev
```
