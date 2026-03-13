const nodemailer = require('nodemailer');
const logger     = require('./logger');

let _transporter;
const getTransporter = () => {
  if (!_transporter) {
    _transporter = nodemailer.createTransport({
      host: process.env.EMAIL_HOST,
      port: parseInt(process.env.EMAIL_PORT || '587'),
      secure: process.env.EMAIL_PORT === '465',
      auth: { user: process.env.EMAIL_USER, pass: process.env.EMAIL_PASS },
      pool: true,
    });
  }
  return _transporter;
};

// ─── Base HTML wrapper ────────────────────────────────────────────────────────
const base = (content) => `<!DOCTYPE html><html><head><meta charset="UTF-8"/>
<style>
  *{margin:0;padding:0;box-sizing:border-box}
  body{font-family:Arial,sans-serif;background:#f5f5f5}
  .wrap{max-width:600px;margin:30px auto;background:#fff;border-radius:10px;overflow:hidden;box-shadow:0 2px 10px rgba(0,0,0,.1)}
  .head{background:#1A1A2E;padding:28px 36px;text-align:center}
  .head h1{color:#D4AF37;font-size:26px;letter-spacing:3px}
  .head p{color:rgba(255,255,255,.5);font-size:12px;margin-top:4px}
  .body{padding:32px 36px}
  .greeting{font-size:17px;font-weight:700;color:#1A1A2E;margin-bottom:14px}
  .text{font-size:14px;color:#555;line-height:1.7;margin-bottom:10px}
  .badge{display:inline-block;padding:5px 16px;border-radius:20px;font-weight:700;font-size:13px;margin:12px 0}
  .Pending{background:#FFF3E0;color:#E65100;border:1px solid #FF9800}
  .Approved{background:#E8F5E9;color:#1B5E20;border:1px solid #4CAF50}
  .Rejected{background:#FFEBEE;color:#B71C1C;border:1px solid #F44336}
  .InProgress{background:#E3F2FD;color:#0D47A1;border:1px solid #2196F3}
  .Completed{background:#F3E5F5;color:#4A148C;border:1px solid #9C27B0}
  .box{background:#f9f5ef;border-left:4px solid #D4AF37;border-radius:6px;padding:14px 18px;margin:16px 0}
  .box p{font-size:13px;color:#444;line-height:1.7}
  .foot{background:#eee;padding:16px 36px;text-align:center}
  .foot p{font-size:11px;color:#999}
</style></head><body>
<div class="wrap">
  <div class="head"><h1>FASHIONHUB</h1><p>Where Style Meets Craftsmanship</p></div>
  <div class="body">${content}</div>
  <div class="foot"><p>&copy; ${new Date().getFullYear()} FashionHub. All rights reserved.</p></div>
</div></body></html>`;

// ─── Templates ────────────────────────────────────────────────────────────────
const templates = {
  orderSubmitted: ({ customerName, orderId }) => ({
    subject: '✅ Order Received – FashionHub',
    html: base(`
      <p class="greeting">Hello, ${customerName}!</p>
      <p class="text">We have received your custom order request. Our team will review it shortly.</p>
      <div class="box">
        <p><strong>Order ID:</strong> ${orderId}</p>
        <p><strong>Status:</strong> <span class="badge Pending">Pending</span></p>
        <p>Track your order anytime using your email or the Order ID above.</p>
      </div>
      <p class="text">Expected review time: <strong>1–2 business days</strong>.</p>`),
  }),

  orderStatus: ({ customerName, orderId, status, adminResponse, designTitle }) => {
    const cls = status.replace(' ', '');
    const msgs = {
      Approved: 'Your order has been approved! We will begin crafting your piece shortly.',
      Rejected: 'Unfortunately your order could not be fulfilled at this time.',
      'In Progress': 'Your order is now in production. Our artisans are working on your piece.',
      Completed: 'Your order is complete and ready! Contact us to arrange delivery or pickup.',
    };
    return {
      subject: `Order Update: ${status} – FashionHub`,
      html: base(`
        <p class="greeting">Hello, ${customerName}!</p>
        <p class="text">Your order status has been updated:</p>
        <div style="text-align:center"><span class="badge ${cls}">${status}</span></div>
        <div class="box">
          <p><strong>Order ID:</strong> ${orderId}</p>
          ${designTitle ? `<p><strong>Design:</strong> ${designTitle}</p>` : ''}
        </div>
        <p class="text">${msgs[status] || 'Your order has been updated.'}</p>
        ${adminResponse ? `<div class="box"><p><strong>Message from our team:</strong><br/>${adminResponse}</p></div>` : ''}`),
    };
  },

  inquiryReceived: ({ fullName }) => ({
    subject: '📬 We received your inquiry – FashionHub',
    html: base(`
      <p class="greeting">Hello, ${fullName}!</p>
      <p class="text">Thank you for reaching out. We will get back to you within <strong>24 hours</strong>.</p>`),
  }),
};

// ─── Send helper ──────────────────────────────────────────────────────────────
const sendEmail = async ({ to, subject, html }) => {
  if (!process.env.EMAIL_USER || !process.env.EMAIL_PASS) {
    logger.warn('Email not configured – skipping send');
    return;
  }
  try {
    const info = await getTransporter().sendMail({
      from: process.env.EMAIL_FROM || process.env.EMAIL_USER,
      to, subject, html,
    });
    logger.info(`Email sent to ${to}: ${info.messageId}`);
  } catch (err) {
    logger.error(`Email send failed: ${err.message}`);
    // Never throw – email failure must not break the main request
  }
};

module.exports = {
  sendOrderSubmittedEmail: (to, data) => sendEmail({ to, ...templates.orderSubmitted(data) }),
  sendOrderStatusEmail:    (to, data) => sendEmail({ to, ...templates.orderStatus(data) }),
  sendInquiryEmail:        (to, data) => sendEmail({ to, ...templates.inquiryReceived(data) }),
};
