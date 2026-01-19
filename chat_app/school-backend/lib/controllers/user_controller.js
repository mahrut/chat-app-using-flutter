const fs = require('fs');
const path = require('path');
const apiService = require('../services/api_service');

class UserController {
  static getUsers(req, res) {
    res.json(apiService.getUsers());
  }

  static signin(req, res) {
    const { email, password } = req.body;
    const users = apiService.getUsers();
    const user = users.find(u => u.email === email && u.password === password);
    if (user) {
      res.json({ success: true, role: user.role });
    } else {
      res.status(401).json({ success: false, message: 'Invalid credentials' });
    }
  }

  static signup(req, res) {
    const { email, password, role } = req.body;
    const users = apiService.getUsers();
    if (users.find(u => u.email === email)) {
      return res.status(400).json({ success: false, message: 'Email already exists' });
    }
    const newUser = { email, password, role };
    users.push(newUser);
    fs.writeFileSync(path.join(__dirname, '..', '..', 'data', 'user.json'), JSON.stringify(users, null, 2));
    res.json({ success: true, role });
  }
}

module.exports = UserController;