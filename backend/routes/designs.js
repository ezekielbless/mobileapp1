const express = require('express');
const router  = express.Router();
const Design  = require('../models/Design');
const { protect }                  = require('../middleware/auth');
const { validate, rules }          = require('../middleware/validate');
const { uploadDesign, deleteFile } = require('../config/storage');

// PUBLIC: GET /api/designs
router.get('/', async (req, res, next) => {
  try {
    const filter = req.query.category ? { category: req.query.category } : {};
    const designs = await Design.find(filter).sort({ createdAt: -1 }).lean();
    res.json({ success: true, count: designs.length, data: designs });
  } catch (err) { next(err); }
});

// PUBLIC: GET /api/designs/:id
router.get('/:id', async (req, res, next) => {
  try {
    const design = await Design.findById(req.params.id).lean();
    if (!design) return res.status(404).json({ success: false, message: 'Design not found' });
    res.json({ success: true, data: design });
  } catch (err) { next(err); }
});

// ADMIN: POST /api/designs
router.post('/', protect, uploadDesign.single('image'), rules.createDesign, validate, async (req, res, next) => {
  try {
    if (!req.file) return res.status(400).json({ success: false, message: 'Image file is required' });
    const { title, description, category, isCustomizable, tags, price } = req.body;
    const design = await Design.create({
      title, description, category,
      imageURL: `/uploads/designs/${req.file.filename}`,
      isCustomizable: isCustomizable !== 'false',
      tags: tags ? tags.split(',').map((t) => t.trim()).filter(Boolean) : [],
      price: price ? parseFloat(price) : undefined,
    });
    res.status(201).json({ success: true, data: design });
  } catch (err) { next(err); }
});

// ADMIN: PUT /api/designs/:id
router.put('/:id', protect, uploadDesign.single('image'), async (req, res, next) => {
  try {
    const design = await Design.findById(req.params.id);
    if (!design) return res.status(404).json({ success: false, message: 'Design not found' });

    const updates = { ...req.body };
    if (req.file) {
      deleteFile(design.imageURL);
      updates.imageURL = `/uploads/designs/${req.file.filename}`;
    }
    if (updates.tags) updates.tags = updates.tags.split(',').map((t) => t.trim()).filter(Boolean);
    if (updates.price) updates.price = parseFloat(updates.price);

    const updated = await Design.findByIdAndUpdate(req.params.id, updates, { new: true, runValidators: true });
    res.json({ success: true, data: updated });
  } catch (err) { next(err); }
});

// ADMIN: DELETE /api/designs/:id
router.delete('/:id', protect, async (req, res, next) => {
  try {
    const design = await Design.findByIdAndDelete(req.params.id);
    if (!design) return res.status(404).json({ success: false, message: 'Design not found' });
    deleteFile(design.imageURL);
    res.json({ success: true, message: 'Design deleted successfully' });
  } catch (err) { next(err); }
});

module.exports = router;
