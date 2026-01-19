const fs = require('fs');
const path = require('path');
const apiService = require('../services/api_service');
const socketService = require('../services/socket_service');

class ChatController {
  static getChats(req, res) {
    try {
      const chats = apiService.getChats();
      console.log('Fetched chats:', chats); // Debug log
      res.json(chats);
    } catch (error) {
      console.error('Error fetching chats:', error);
      res.status(500).json({ success: false, message: 'Failed to fetch chats' });
    }
  }

  static sendMessage(req, res) {
    console.log('Received /send-message request:', req.body); // Debug log
    const { sender, receiver, content } = req.body;

    // Validate input
    if (!sender || !receiver || !content) {
      console.log('Invalid input:', { sender, receiver, content }); // Debug log
      return res.status(400).json({ success: false, message: 'Missing required fields' });
    }

    const chats = apiService.getChats();
    const users = apiService.getUsers();
    const senderUser = users.find(u => u.email === sender);

    if (!senderUser) {
      console.log('Sender not found:', sender); // Debug log
      return res.status(400).json({ success: false, message: 'Sender not found' });
    }

    // Treat 'receiver' as a role and find all users with that role
    const recipients = users.filter(u => u.role === receiver && u.email !== sender);
    if (recipients.length === 0) {
      console.log('No recipients found for role:', receiver); // Debug log
      return res.status(400).json({ success: false, message: 'No users found for the selected role' });
    }

    const newMessage = {
      name: senderUser.role === 'Admin' ? `Admin ${senderUser.email.split('@')[0]}` : `${senderUser.role} ${senderUser.email.split('@')[0]}`,
      message: content,
      time: 'just now',
      unread: 1,
      isActive: true,
      role: receiver,
      sender,
      receiver: null
    };

    try {
      recipients.forEach(recipient => {
        const messageCopy = { ...newMessage, receiver: recipient.email };
        chats.push(messageCopy);
        socketService.broadcastToUser(recipient.email, 'newMessage', { event: 'newMessage', data: messageCopy });
        console.log('Broadcasted newMessage to', recipient.email); // Debug log

        const notifications = apiService.getNotifications();
        notifications.push({
          id: Date.now() + Math.random(),
          userId: recipient.email,
          type: 'Message',
          title: `New Message from ${senderUser.role} ${senderUser.email.split('@')[0]}`,
          timestamp: new Date().toISOString(),
          isRead: false
        });
        fs.writeFileSync(path.join(__dirname, '..', '..', 'data', 'notification.json'), JSON.stringify(notifications, null, 2));
        socketService.broadcastToUser(recipient.email, 'newNotification', { event: 'newNotification', data: notifications });
        console.log('Broadcasted newNotification to', recipient.email); // Debug log
      });
      fs.writeFileSync(path.join(__dirname, '..', '..', 'data', 'chat.json'), JSON.stringify(chats, null, 2));
      console.log('Message saved to chat.json:', newMessage); // Debug log

      // Return the message as if sent to the first recipient (for the sender's UI)
      const responseMessage = { ...newMessage, receiver: recipients[0].email };
      res.json({ success: true, message: responseMessage });
    } catch (error) {
      console.error('Error in sendMessage:', error);
      res.status(500).json({ success: false, message: 'Failed to send message' });
    }
  }
}

module.exports = ChatController;

// const fs = require('fs');
// const path = require('path');
// const apiService = require('../services/api_service');
// const socketService = require('../services/socket_service');

// class ChatController {
//   static getChats(req, res) {
//     try {
//       const chats = apiService.getChats();
//       console.log('Fetched chats:', chats); // Debug log
//       res.json(chats);
//     } catch (error) {
//       console.error('Error fetching chats:', error);
//       res.status(500).json({ success: false, message: 'Failed to fetch chats' });
//     }
//   }

//   static sendMessage(req, res) {
//     console.log('Received /send-message request:', req.body); // Debug log
//     const { sender, receiver, content } = req.body;

//     // Validate input
//     if (!sender || !receiver || !content) {
//       console.log('Invalid input:', { sender, receiver, content }); // Debug log
//       return res.status(400).json({ success: false, message: 'Missing required fields' });
//     }

//     const chats = apiService.getChats();
//     const users = apiService.getUsers();
//     const senderUser = users.find(u => u.email === sender);
//     const receiverUser = users.find(u => u.email === receiver);

//     if (!senderUser || !receiverUser) {
//       console.log('Sender or receiver not found:', { sender, receiver }); // Debug log
//       return res.status(400).json({ success: false, message: 'Sender or receiver not found' });
//     }

//     const newMessage = {
//       name: senderUser.role === 'Admin' ? `Admin ${senderUser.email.split('@')[0]}` : `${senderUser.role} ${senderUser.email.split('@')[0]}`,
//       message: content,
//       time: 'just now',
//       unread: 1,
//       isActive: true,
//       role: receiverUser.role,
//       sender,
//       receiver: receiverUser.email
//     };

//     try {
//       chats.push(newMessage);
//       fs.writeFileSync(path.join(__dirname, '..', '..', 'data', 'chat.json'), JSON.stringify(chats, null, 2));
//       console.log('Message saved to chat.json:', newMessage); // Debug log

//       // Broadcast the new message to the receiver
//       socketService.broadcastToUser(receiver, 'newMessage', { event: 'newMessage', data: newMessage });
//       console.log('Broadcasted newMessage to', receiver); // Debug log

//       // Add notification for the receiver
//       const notifications = apiService.getNotifications();
//       notifications.push({
//         id: Date.now() + Math.random(),
//         userId: receiver,
//         type: 'Message',
//         title: `New Message from ${senderUser.role} ${senderUser.email.split('@')[0]}`,
//         timestamp: new Date().toISOString(),
//         isRead: false
//       });
//       fs.writeFileSync(path.join(__dirname, '..', '..', 'data', 'notification.json'), JSON.stringify(notifications, null, 2));
//       socketService.broadcastToUser(receiver, 'newNotification', { event: 'newNotification', data: notifications });
//       console.log('Broadcasted newNotification to', receiver); // Debug log

//       res.json({ success: true, message: newMessage });
//     } catch (error) {
//       console.error('Error in sendMessage:', error);
//       res.status(500).json({ success: false, message: 'Failed to send message' });
//     }
//   }
// }

// module.exports = ChatController;