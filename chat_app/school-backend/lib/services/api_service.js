// const fs = require('fs');
// const path = require('path');

// const dataDir = path.join(__dirname, '..', 'data');

// const getData = (file) => {
//   const filePath = path.join(dataDir, `${file}.json`);
//   const rawData = fs.readFileSync(filePath);
//   return JSON.parse(rawData);
// };

// module.exports = {
//   getUsers: () => getData('user'),
//   getChats: () => getData('chat'),
//   getAnnouncements: () => getData('announcements'),
//   getNotifications: () => getData('notification'),
// };



// const fs = require('fs');
// const path = require('path');

// const dataDir = path.join(__dirname, '..', 'data');

// module.exports = {
//   getUsers: () => JSON.parse(fs.readFileSync(path.join(dataDir, 'user.json'))),
//   getChats: () => JSON.parse(fs.readFileSync(path.join(dataDir, 'chat.json'))),
//   getAnnouncements: () => JSON.parse(fs.readFileSync(path.join(dataDir, 'announcements.json'))),
//   getNotifications: () => JSON.parse(fs.readFileSync(path.join(dataDir, 'notification.json')))
// };



const fs = require('fs');
const path = require('path');

const dataDir = path.join(__dirname, '..', '..', 'data');

const apiService = {
  getUsers: () => JSON.parse(fs.readFileSync(path.join(dataDir, 'user.json'))),
  getChats: () => JSON.parse(fs.readFileSync(path.join(dataDir, 'chat.json'))),
  getAnnouncements: () => JSON.parse(fs.readFileSync(path.join(dataDir, 'announcements.json'))),
  getNotifications: () => JSON.parse(fs.readFileSync(path.join(dataDir, 'notification.json'))),
};

module.exports = apiService;