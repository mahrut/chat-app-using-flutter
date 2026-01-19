// const WebSocket = require('ws');

// const socketService = (server) => {
//   const wss = new WebSocket.Server({ server });

//   wss.on('connection', (ws) => {
//     console.log('New client connected');

//     ws.on('message', (message) => {
//       console.log('Received:', message);
//       wss.clients.forEach((client) => {
//         if (client.readyState === WebSocket.OPEN) {
//           client.send(message);
//         }
//       });
//     });

//     ws.on('close', () => {
//       console.log('Client disconnected');
//     });
//   });

//   return wss;
// };

// module.exports = socketService;




// let io;

// module.exports = (server) => {
//   const socketIo = require('socket.io')(server, {
//     cors: { origin: '*' }
//   });
//   io = socketIo;

//   io.on('connection', (socket) => {
//     console.log('New client connected:', socket.id);

//     socket.on('join', (userId) => {
//       socket.join(userId);
//       console.log(`${userId} joined`);
//     });

//     socket.on('disconnect', () => {
//       console.log('Client disconnected:', socket.id);
//     });
//   });
// };

// module.exports.broadcast = (event, data) => {
//   if (io) io.emit(event, data);
// };

// module.exports.broadcastToUser = (userId, event, data) => {
//   if (io) io.to(userId).emit(event, data);
// };




let io;

module.exports = (server) => {
  const socketIo = require('socket.io')(server, {
    cors: { origin: '*' }
  });
  io = socketIo;

  io.on('connection', (socket) => {
    console.log('New client connected:', socket.id);

    socket.on('join', (userId) => {
      socket.join(userId);
      console.log(`${userId} joined room ${userId}`);
    });

    socket.on('disconnect', () => {
      console.log('Client disconnected:', socket.id);
    });
  });

  return io; // Ensure io is returned for debugging
};

module.exports.broadcast = (event, data) => {
  if (io) {
    io.emit(event, data);
    console.log(`Broadcasted ${event}:`, data); // Debug log
  } else {
    console.error('Socket.io not initialized');
  }
};

module.exports.broadcastToUser = (userId, event, data) => {
  if (io) {
    io.to(userId).emit(event, { event, ...data }); // Include event in payload
    console.log(`Broadcasted ${event} to ${userId}:`, data); // Debug log
  } else {
    console.error('Socket.io not initialized');
  }
};