import dotenv from 'dotenv';
dotenv.config();

export const env = {
  port: process.env.PORT,
  front_endPort: process.env.FRONTEND_PORT,
  mongoUri: process.env.MONGO_URI,
  jwtSecret: process.env.JWT_ACCESS_SECRET,
  jwtRefreshSecret: process.env.JWT_REFRESH_SECRET,
  front_endUrl: process.env.FRONTEND_URL,
  mailHost: process.env.MAIL_HOST,
  mailPort: process.env.MAIL_PORT,
  mailUser: process.env.MAIL_USER,
  mailPass: process.env.MAIL_PASS,
  mailFrom: process.env.MAIL_FROM,
  mail_user: process.env.SENDING_GRID_MAIL_USER,
  sending_grid_api_key: process.env.SENDING_GRID_API,
};
