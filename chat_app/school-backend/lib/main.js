const express = require('express');
const cors = require('cors');
const path = require('path');
const socketService = require('./services/socket_service');
const userRoutes = require('./routes/user_routes');
const chatRoutes = require('./routes/chat_routes');
const announcementRoutes = require('./routes/announcement_routes');
const config = require('./config/config');

const app = express();

app.use(cors());
app.use(express.json());

// Mount routes
app.use('/', userRoutes);
app.use('/', chatRoutes);
app.use('/', announcementRoutes);

const server = app.listen(config.port, config.host, () => {
  console.log(`Server running on ${config.host}:${config.port}`);
});

const io = socketService(server);
if (io) {
  console.log('Socket.io initialized successfully');
} else {
  console.error('Failed to initialize Socket.io');
}