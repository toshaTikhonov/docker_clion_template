# Dockerfile для разработки C/C++ с поддержкой отладки в CLion
FROM ubuntu:22.04

# Избегаем интерактивных запросов при установке пакетов
ENV DEBIAN_FRONTEND=noninteractive

# Устанавливаем базовые инструменты и зависимости
RUN apt-get update && apt-get install -y \
    # Компиляторы
    build-essential \
    gcc \
    g++ \
    clang \
    # Система сборки
    cmake \
    make \
    ninja-build \
    # Отладчики
    gdb \
    gdbserver \
    lldb \
    # Инструменты анализа
    valgrind \
    # SSH для удаленной разработки
    openssh-server \
    rsync \
    # Утилиты
    git \
    wget \
    curl \
    vim \
    nano \
    htop \
    # Библиотеки для разработки
    libssl-dev \
    libboost-all-dev \
    && apt-get clean \
    && rm -rf /var/lib/apt/lists/*

# Настройка SSH для подключения CLion
RUN mkdir /var/run/sshd && \
    # Разрешаем вход по паролю (для разработки)
    sed -i 's/#PermitRootLogin prohibit-password/PermitRootLogin yes/' /etc/ssh/sshd_config && \
    sed -i 's/#PasswordAuthentication yes/PasswordAuthentication yes/' /etc/ssh/sshd_config && \
    # Отключаем использование PAM
    sed -i 's@session\s*required\s*pam_loginuid.so@session optional pam_loginuid.so@g' /etc/pam.d/sshd

# Создаем пользователя для разработки
ARG USERNAME=developer
ARG USER_UID=1000
ARG USER_GID=$USER_UID

RUN groupadd --gid $USER_GID $USERNAME && \
    useradd --uid $USER_UID --gid $USER_GID -m -s /bin/bash $USERNAME && \
    # Устанавливаем пароль для пользователя (измените на свой!)
    echo "$USERNAME:developer" | chpasswd && \
    # Даем sudo права
    apt-get update && apt-get install -y sudo && \
    echo "$USERNAME ALL=(ALL) NOPASSWD:ALL" >> /etc/sudoers && \
    apt-get clean && rm -rf /var/lib/apt/lists/*

# Создаем директории для проекта
RUN mkdir -p /workspace && \
    chown -R $USERNAME:$USERNAME /workspace

# Настройка GDB для работы в Docker
RUN echo "set auto-load safe-path /" >> /etc/gdb/gdbinit

# Переключаемся на пользователя разработчика
USER $USERNAME
WORKDIR /workspace

# Настройка GDB для пользователя
RUN echo "set auto-load safe-path /" >> ~/.gdbinit && \
    echo "set print pretty on" >> ~/.gdbinit && \
    echo "set print array on" >> ~/.gdbinit && \
    echo "set print array-indexes on" >> ~/.gdbinit

# Возвращаемся к root для запуска SSH
USER root

# Открываем порт SSH
EXPOSE 22

# Запускаем SSH сервер
CMD ["/usr/sbin/sshd", "-D"]
