const express = require('express');
const http = require('http');
const { Server } = require("socket.io");

const app = express();
const server = http.createServer(app);
// Разрешаем подключения с любого IP (чтобы друзья зашли)
const io = new Server(server, { cors: { origin: "*" } });

let rooms = {};

io.on('connection', (socket) => {
    console.log('Игрок подключился:', socket.id);

    // Создание комнаты
    socket.on('create_room', () => {
        // Генерируем 4-значный код
        const code = Math.floor(1000 + Math.random() * 9000).toString();
        rooms[code] = { host: socket.id, players: [socket.id] };
        socket.join(code);
        socket.emit('room_created', { code: code });
        console.log('Создана комната:', code);
    });

    // Вход в комнату
    socket.on('join_room', (data) => {
        const code = data.code;
        if (rooms[code]) {
            // Проверка на лимит в 4 человека
            if (rooms[code].players.length >= 4) {
                socket.emit('room_joined', { success: false, msg: 'Комната заполнена' });
                return;
            }
            rooms[code].players.push(socket.id);
            socket.join(code);
            socket.emit('room_joined', { success: true, code: code });
            // Оповещаем всех, что зашел новый игрок
            io.to(code).emit('player_joined', { id: socket.id });
            console.log('Игрок', socket.id, 'зашел в комнату', code);
        } else {
            socket.emit('room_joined', { success: false, msg: 'Комната не найдена' });
        }
    });

    // Передача движения
    socket.on('move', (data) => {
        if (data.room) {
            socket.to(data.room).emit('player_moved', { 
                id: socket.id, 
                x: data.x, 
                y: data.y, 
                z: data.z 
            });
        }
    });

    // Отключение
    socket.on('disconnect', () => {
        for (let code in rooms) {
            if (rooms[code].players.includes(socket.id)) {
                io.to(code).emit('player_left', { id: socket.id });
                rooms[code].players = rooms[code].players.filter(id => id !== socket.id);
                if (rooms[code].players.length === 0) {
                    delete rooms[code];
                }
            }
        }
    });
});

server.listen(3000, () => console.log('Сервер запущен на 3000'));
