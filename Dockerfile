# Используем легкий образ Node.js
FROM node:18-alpine

# Создаем рабочую директорию
WORKDIR /app

# Копируем файлы package.json
COPY package.json ./

# Устанавливаем зависимости
RUN npm install

# Копируем остальные файлы (server.js)
COPY . .

# Открываем порт
EXPOSE 3000

# Запускаем сервер
CMD ["node", "server.js"]
