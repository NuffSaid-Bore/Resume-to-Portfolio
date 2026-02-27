import nodemailer from 'nodemailer';
import { env } from './env.js';

let transporter;

// Gmail transporter (PRIMARY)
const gmailTransporter = nodemailer.createTransport({
  service: 'gmail',
  auth: {
    user: env.mailUser,
    pass: env.mailPass,
  },
});

// SendGrid transporter (FALLBACK)
const sendGridTransporter = nodemailer.createTransport({
  host: "smtp.sendgrid.net",
  port: 587,
  secure: false,
  auth: {
    user: env.mail_user,
    pass: env.sending_grid_api_key,
  },
});

// Verify Gmail
const verifyGmail = async () => {
  try {
    await gmailTransporter.verify();
    console.log("✅ Gmail SMTP server is ready to send emails");
    return true;
  } catch (error) {
    console.error("❌ Gmail SMTP verification failed:", error.message);
    return false;
  }
};

// Verify SendGrid
const verifySendGrid = async () => {
  try {
    await sendGridTransporter.verify();
    console.log("✅ SendGrid SMTP server is ready to send emails");
    return true;
  } catch (error) {
    console.error("❌ SendGrid SMTP verification failed:", error.message);
    return false;
  }
};

// Initialize transporter (Gmail first)
(async () => {
  if (await verifyGmail()) {
    transporter = gmailTransporter;
    console.log("🌍 Using Gmail as primary mail service");
  } else if (await verifySendGrid()) {
    transporter = sendGridTransporter;
    console.log("🌍 Falling back to SendGrid");
  } else {
    console.error("❌ No SMTP servers available. Exiting...");
    process.exit(1);
  }
})();

export { transporter };