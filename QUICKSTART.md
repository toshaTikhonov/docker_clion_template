# 🚀 Быстрый старт - CLion + Docker

## Что внутри?

✅ **Dockerfile** - полная среда разработки C/C++
✅ **docker-compose.yml** - готовая конфигурация
✅ **dev.sh** - скрипт автоматизации
✅ **README.md** - подробная документация

## Начало работы за 3 шага

### 1️⃣ Создайте тестовый проект
```bash
./dev.sh test
```

### 2️⃣ Запустите контейнер
```bash
./dev.sh start
```

### 3️⃣ Настройте CLion

**Settings → Build, Execution, Deployment → Toolchains**
- Добавьте Remote Host
- Host: `localhost`
- Port: `2222`
- User: `developer`
- Password: `developer`

**Готово!** 🎉

## Полезные команды

```bash
./dev.sh help      # Все команды
./dev.sh shell     # Войти в контейнер
./dev.sh status    # Проверить статус
./dev.sh logs      # Посмотреть логи
```

## Что установлено?

- 🔧 GCC, Clang, CMake
- 🐛 GDB, Valgrind
- 📚 Boost, OpenSSL
- 🛠️ Git, Vim, Htop

**Подробности в README.md**
