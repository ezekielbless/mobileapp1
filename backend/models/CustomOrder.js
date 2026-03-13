const mongoose = require('mongoose');

const customOrderSchema = new mongoose.Schema({
  designId:         { type: mongoose.Schema.Types.ObjectId, ref: 'Design', default: null },
  customerName:     { type: String, required: true, trim: true },
  email:            { type: String, required: true, lowercase: true, trim: true },
  phone:            { type: String, trim: true },
  selectedColor:    String,
  size:             { type: String, enum: ['XS','S','M','L','XL','XXL','Custom'] },
  fabricType:       String,
  measurements:     {
    bust: Number, waist: Number, hips: Number,
    length: Number, shoulder: Number, sleeve: Number,
  },
  sleeveStyle:      String,
  neckDesign:       String,
  customNotes:      String,
  referenceImageURL: String,   // stored as /uploads/references/filename.jpg
  status:           { type: String, enum: ['Pending','Approved','In Progress','Completed','Rejected'], default: 'Pending' },
  adminResponse:    { type: String, default: '' },
  lastUpdated:      { type: Date, default: Date.now },
}, { timestamps: true });

module.exports = mongoose.model('CustomOrder', customOrderSchema);
