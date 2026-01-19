const fs = require('fs');
const path = require('path');
const apiService = require('../services/api_service');
const socketService = require('../services/socket_service');

class AnnouncementController {
  static getAnnouncements(req, res) {
    try {
      const announcements = apiService.getAnnouncements();
      console.log('Fetched announcements:', announcements); // Debug log
      res.json(announcements);
    } catch (error) {
      console.error('Error fetching announcements:', error);
      res.status(500).json({ success: false, message: 'Failed to fetch announcements' });
    }
  }

  static getNotifications(req, res) {
    try {
      const notifications = apiService.getNotifications();
      console.log('Fetched notifications:', notifications); // Debug log
      res.json(notifications);
    } catch (error) {
      console.error('Error fetching notifications:', error);
      res.status(500).json({ success: false, message: 'Failed to fetch notifications' });
    }
  }

  static createAnnouncement(req, res) {
    console.log('Received /create-announcement request:', req.body); // Debug log
    const { title, content, postedBy } = req.body;
    const announcements = apiService.getAnnouncements();
    const newAnnouncement = { id: Date.now(), title, content, postedBy, timestamp: new Date().toISOString() };
    announcements.push(newAnnouncement);
    try {
      fs.writeFileSync(path.join(__dirname, '..', '..', 'data', 'announcements.json'), JSON.stringify(announcements, null, 2));
      console.log('Announcements saved:', announcements); // Debug log

      // Broadcast to all clients
      socketService.broadcast('newAnnouncement', newAnnouncement);
      console.log('Broadcasted newAnnouncement:', newAnnouncement); // Debug log

      // Add notifications for all users
      const users = apiService.getUsers();
      const notifications = apiService.getNotifications();
      users.forEach(user => {
        notifications.push({
          id: Date.now() + Math.random(),
          userId: user.email,
          type: 'Announcement',
          title: `New Announcement: ${title}`,
          timestamp: new Date().toISOString(),
          isRead: false
        });
      });
      fs.writeFileSync(path.join(__dirname, '..', '..', 'data', 'notification.json'), JSON.stringify(notifications, null, 2));
      socketService.broadcast('newNotification', notifications);
      console.log('Broadcasted newNotification:', notifications); // Debug log

      res.json({ success: true, announcement: newAnnouncement });
    } catch (error) {
      console.error('Error in createAnnouncement:', error);
      res.status(500).json({ success: false, message: 'Failed to create announcement' });
    }
  }
}

module.exports = AnnouncementController;