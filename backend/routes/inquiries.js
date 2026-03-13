const express  = require('express');
const router   = express.Router();
const Inquiry  = require('../models/Inquiry');
const { protect }         = require('../middleware/auth');
const { validate, rules } = require('../middleware/validate');
const { sendInquiryEmail } = require('../config/email');

// PUBLIC: POST /api/inquiries
router.post('/', rules.submitInquiry, validate, async (req, res, next) => {
  try {
    const { fullName, email, phone, message, selectedDesignId } = req.body;
    const inquiry = await Inquiry.create({
      fullName, email, phone, message,
      selectedDesignId: selectedDesignId || null,
    });
    sendInquiryEmail(email, { fullName }); // non-blocking
    res.status(201).json({ success: true, message: 'Inquiry submitted successfully.', data: { id: inquiry._id } });
  } catch (err) { next(err); }
});

// ADMIN: GET /api/inquiries
router.get('/', protect, async (req, res, next) => {
  try {
    const page  = parseInt(req.query.page)  || 1;
    const limit = parseInt(req.query.limit) || 20;
    const [inquiries, total] = await Promise.all([
      Inquiry.find()
        .populate('selectedDesignId', 'title imageURL')
        .sort({ createdAt: -1 })
        .skip((page - 1) * limit)
        .limit(limit).lean(),
      Inquiry.countDocuments(),
    ]);
    res.json({ success: true, count: inquiries.length, total, page, data: inquiries });
  } catch (err) { next(err); }
});

// ADMIN: PATCH /api/inquiries/:id/read
router.patch('/:id/read', protect, async (req, res, next) => {
  try {
    const inquiry = await Inquiry.findByIdAndUpdate(req.params.id, { isRead: true }, { new: true });
    if (!inquiry) return res.status(404).json({ success: false, message: 'Inquiry not found' });
    res.json({ success: true, data: inquiry });
  } catch (err) { next(err); }
});

// ADMIN: DELETE /api/inquiries/:id
router.delete('/:id', protect, async (req, res, next) => {
  try {
    const inquiry = await Inquiry.findByIdAndDelete(req.params.id);
    if (!inquiry) return res.status(404).json({ success: false, message: 'Inquiry not found' });
    res.json({ success: true, message: 'Inquiry deleted' });
  } catch (err) { next(err); }
});

module.exports = router;
