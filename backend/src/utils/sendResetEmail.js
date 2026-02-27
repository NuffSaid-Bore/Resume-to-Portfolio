import { transporter } from '../config/mailer.js';
import { env } from '../config/env.js';
import path from 'path';
import { fileURLToPath } from 'url';



export const sendResetEmail = async (email, token) => {
  const resetLink = `${env.front_endUrl}/app/auth/password-reset/confirm?token=${token}`;
  const __filename = fileURLToPath(import.meta.url);
  const __dirname = path.dirname(__filename)
  try {
    const info = await transporter.sendMail({
      from: `"SeeView Support" <${env.mailFrom}>`,
      to: email,
      subject: 'Reset Your Password',
      html: `
  <html>
  <head>
    <style>
      body { margin: 0; }
      table { border-spacing: 0; }
      td { padding: 0; }
      img { border: 0; border-radius: 12px; }
      .wrapper { width: 100%; table-layout: fixed; background-color: #e1e5e8; padding-bottom: 60px; }
      .main { width: 100%; max-width: 600px; border-spacing: 0; font-family: 'Poppins', Arial, Helvetica, sans-serif; color: #44413d; }
    </style>
  </head>
  <body>
    <center class="wrapper">
      <table class="main" width="100%">
        <tr>
          <td style="text-align:center; padding:25px 0 20px;">
            <a href="#"><img src="cid:logo" alt="Logo" width="190" /></a>
          </td>
        </tr>
        <tr>
          <td style="background:#fff; border-radius:12px;">
            <table width="100%">
              <tr>
                <td style="text-align:center; padding:0 0 20px;">
                  <img src="cid:resetImage" alt="Reset" width="600" style="max-width:100%;" />
                </td>
              </tr>
              <tr>
                <td style="text-align:center;">
                  <h1 style="font-size:25px; margin:0;">Forgot Your Password</h1>
                  <h3 style="font-size:16px; margin:15px 0 0; font-weight:400;">That's okay, it happens!</h3>
                  <h4 style="font-size:15px; margin:15px 0 0; font-weight:200;">You requested to reset your password.</h4>
                  <p style="font-size:16px; line-height:28px; margin:15px 20px;">This link expires in 15 minutes.</p>
                  <p style="font-size:14px; line-height:28px; margin:15px 20px;">Click the button below to reset your password.</p>
                  <a href="${resetLink}" style="text-decoration:none; display: inline-block; padding: 17px 40px; border-radius: 15px; border: 0; background-color: #a370f0; letter-spacing: 1.5px; font-size: 15px; transition: all 0.3s ease; box-shadow: #7744de ; color: hsl(0, 0%, 100%); cursor: pointer; font-weight:bold;">
                     Reset Password
                  </a>
                  <p style="font-size:10px; line-height:28px; margin:15px 10px;">If you didn't make this request, please ignore this email.</p>
                </td>
              </tr>
            </table>
          </td>
        </tr>
      </table>
    </center>
  </body>
  </html>
  `,
      trackingSettings: { 
        clickTracking: { enable: false, enableText: false } 
      },
      attachments: [
        {
          filename: 'reset.jpg',
          path: path.join(__dirname, '../../../frontend/assets/images/reset.jpg'),
          cid: 'resetImage' // Ensure the CID matches the image reference in the HTML
        },
        {
          filename: 'w3newbie.png',
          path: path.join(__dirname, '../../../frontend/assets/images/w3newbie.png'),
          cid: 'logo' // Ensure the CID matches the logo reference in the HTML
        }
      ]
    });
    console.log("✅ Reset email sent:", info.messageId);
  } catch (error) {
    console.error("❌ Error sending reset email:", error);
  }

};
