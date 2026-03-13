const express     = require('express');
const router      = express.Router();
const CustomOrder = require('../models/CustomOrder');
const { protect }                      = require('../middleware/auth');
const { validate, rules }              = require('../middleware/validate');
const { uploadReference, deleteFile }  = require('../config/storage');
const { sendOrderSubmittedEmail, sendOrderStatusEmail } = require('../config/email');

// PUBLIC: POST /api/custom-orders
router.post('/', uploadReference.single('referenceImage'), rules.submitOrder, validate, async (req, res, next) => {
  try {
    const {
      designId, customerName, email, phone,
      selectedColor, size, fabricType, sleeveStyle, neckDesign, customNotes,
      bust, waist, hips, length, shoulder, sleeve,
    } = req.body;

    const parseNum = (val) => (val && val.toString().trim() !== '') ? Number(val) : null;

    const order = await CustomOrder.create({
      designId: (designId && designId.trim() !== '') ? designId : null,
      customerName, email, phone,
      selectedColor, size, fabricType, sleeveStyle, neckDesign, customNotes,
      measurements: {
        bust: parseNum(bust), waist: parseNum(waist), hips: parseNum(hips),
        length: parseNum(length), shoulder: parseNum(shoulder), sleeve: parseNum(sleeve),
      },
      referenceImageURL: req.file ? `/uploads/references/${req.file.filename}` : null,
    });

    sendOrderSubmittedEmail(email, { customerName, orderId: order._id.toString() });

    res.status(201).json({
      success: true,
      message: 'Order submitted successfully. A confirmation email has been sent.',
      data: { _id: order._id, status: order.status },
    });
  } catch (err) { next(err); }
});

// PUBLIC: GET /api/custom-orders/track
router.get('/track', async (req, res, next) => {
  try {
    const { email, orderId } = req.query;
    if (!email && !orderId)
      return res.status(400).json({ success: false, message: 'Provide email or orderId.' });

    let orders;
    if (orderId) {
      const o = await CustomOrder.findById(orderId)
        .populate('designId', 'title imageURL').select('-__v').lean();
      orders = o ? [o] : [];
    } else {
      orders = await CustomOrder.find({ email: email.toLowerCase() })
        .populate('designId', 'title imageURL').sort({ createdAt: -1 }).select('-__v').lean();
    }

    res.json({ success: true, count: orders.length, data: orders });
  } catch (err) { next(err); }
});

// ADMIN: GET /api/custom-orders
router.get('/', protect, async (req, res, next) => {
  try {
    const filter = req.query.status ? { status: req.query.status } : {};
    const page   = parseInt(req.query.page)  || 1;
    const limit  = parseInt(req.query.limit) || 20;
    const [orders, total] = await Promise.all([
      CustomOrder.find(filter)
        .populate('designId', 'title imageURL')
        .sort({ createdAt: -1 }).skip((page-1)*limit).limit(limit).lean(),
      CustomOrder.countDocuments(filter),
    ]);
    res.json({ success: true, count: orders.length, total, page, pages: Math.ceil(total/limit), data: orders });
  } catch (err) { next(err); }
});

// ADMIN: GET /api/custom-orders/:id
router.get('/:id', protect, async (req, res, next) => {
  try {
    const order = await CustomOrder.findById(req.params.id).populate('designId', 'title imageURL');
    if (!order) return res.status(404).json({ success: false, message: 'Order not found' });
    res.json({ success: true, data: order });
  } catch (err) { next(err); }
});

// ADMIN: PATCH /api/custom-orders/:id/status
router.patch('/:id/status', protect, rules.updateStatus, validate, async (req, res, next) => {
  try {
    const { status, adminResponse } = req.body;
    const order = await CustomOrder.findByIdAndUpdate(
      req.params.id,
      { status, adminResponse: adminResponse || '', lastUpdated: Date.now() },
      { new: true }
    ).populate('designId', 'title');

    if (!order) return res.status(404).json({ success: false, message: 'Order not found' });

    sendOrderStatusEmail(order.email, {
      customerName: order.customerName,
      orderId: order._id.toString(),
      status, adminResponse,
      designTitle: order.designId?.title,
    });

    res.json({ success: true, message: `Order status updated to ${status}`, data: order });
  } catch (err) { next(err); }
});

module.exports = router;
