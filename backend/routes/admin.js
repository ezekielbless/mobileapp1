const express = require('express');
const router  = express.Router();
const jwt     = require('jsonwebtoken');
const Admin   = require('../models/Admin');
const { protect, JWT_SECRET } = require('../middleware/auth');
const { validate, rules }     = require('../middleware/validate');
const logger  = require('../config/logger');

const signToken = (id) =>
  jwt.sign({ id }, JWT_SECRET, { expiresIn: process.env.JWT_EXPIRES_IN || '7d' });

// POST /api/admin/login
router.post('/login', rules.adminLogin, validate, async (req, res, next) => {
  try {
    const { username, password } = req.body;
    const admin = await Admin.findOne({ username }).select('+password');
    const valid = admin ? await admin.comparePassword(password) : false;

    if (!admin || !valid) {
      logger.warn(`Failed login: "${username}" from ${req.ip}`);
      return res.status(401).json({ success: false, message: 'Invalid username or password.' });
    }

    const token = signToken(admin._id);
    logger.info(`Admin login: ${admin.username} from ${req.ip}`);

    res.json({
      success: true,
      token,
      expiresIn: process.env.JWT_EXPIRES_IN || '7d',
      admin: { id: admin._id, username: admin.username, email: admin.email },
    });
  } catch (err) { next(err); }
});

// GET /api/admin/me
router.get('/me', protect, (req, res) => {
  res.json({ success: true, admin: req.admin });
});

// POST /api/admin/change-password
router.post('/change-password', protect, async (req, res, next) => {
  try {
    const { currentPassword, newPassword } = req.body;
    if (!currentPassword || !newPassword)
      return res.status(400).json({ success: false, message: 'Both passwords are required.' });
    if (newPassword.length < 8)
      return res.status(400).json({ success: false, message: 'New password must be at least 8 characters.' });

    const admin = await Admin.findById(req.admin._id).select('+password');
    if (!(await admin.comparePassword(currentPassword)))
      return res.status(401).json({ success: false, message: 'Current password is incorrect.' });

    admin.password = newPassword;
    await admin.save();
    logger.info(`Admin ${admin.username} changed password`);
    res.json({ success: true, message: 'Password changed successfully.' });
  } catch (err) { next(err); }
});

// POST /api/admin/seed  (development only — creates first admin account)
router.post('/seed', async (req, res, next) => {
  if (process.env.NODE_ENV === 'production')
    return res.status(403).json({ success: false, message: 'Not available in production.' });
  try {
    const exists = await Admin.findOne({ username: 'admin' });
    if (exists) return res.status(400).json({ success: false, message: 'Admin already exists.' });
    const admin = await Admin.create({ username: 'admin', password: 'FashionHub@2024', email: 'admin@fashionhub.com' });
    res.status(201).json({
      success: true,
      message: 'Admin created! Please change the password after first login.',
      credentials: { username: 'admin', password: 'FashionHub@2024' },
    });
  } catch (err) { next(err); }
});

module.exports = router;
