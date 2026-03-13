const { body, param, validationResult } = require('express-validator');

const validate = (req, res, next) => {
  const errors = validationResult(req);
  if (!errors.isEmpty()) {
    return res.status(422).json({
      success: false,
      message: 'Validation failed',
      errors: errors.array().map((e) => ({ field: e.path, message: e.msg })),
    });
  }
  next();
};

const rules = {
  submitInquiry: [
    body('fullName').trim().notEmpty().withMessage('Full name is required').isLength({ max: 100 }),
    body('email').trim().isEmail().withMessage('Valid email is required').normalizeEmail(),
    body('phone').optional().trim(),
    body('message').trim().notEmpty().withMessage('Message is required').isLength({ max: 2000 }),
  ],

  submitOrder: [
    body('customerName').trim().notEmpty().withMessage('Name is required').isLength({ max: 100 }),
    body('email').trim().isEmail().withMessage('Valid email is required').normalizeEmail(),
    body('phone').optional().trim(),
    body('size').optional().isIn(['XS', 'S', 'M', 'L', 'XL', 'XXL', 'Custom']),
  ],

  updateStatus: [
    param('id').isMongoId().withMessage('Invalid order ID'),
    body('status')
      .notEmpty()
      .isIn(['Pending', 'Approved', 'In Progress', 'Completed', 'Rejected'])
      .withMessage('Invalid status value'),
    body('adminResponse').optional().trim().isLength({ max: 1000 }),
  ],

  adminLogin: [
    body('username').trim().notEmpty().withMessage('Username is required'),
    body('password').notEmpty().withMessage('Password is required'),
  ],

  createDesign: [
    body('title').trim().notEmpty().withMessage('Title is required').isLength({ max: 200 }),
    body('category')
      .notEmpty()
      .isIn(['collection', 'new_arrival', 'gallery'])
      .withMessage('Category must be: collection, new_arrival, or gallery'),
    body('price').optional().isFloat({ min: 0 }).withMessage('Invalid price'),
  ],
};

module.exports = { validate, rules };
