import Resume from '../models/Resume.js';
import { parseResume } from '../services/resume.parser.js';

export const uploadResume = async (req, res) => {
  const { buffer, originalname } = req.file;

  const parsed = await parseResume(buffer);

  const resume = await Resume.create({
    userId: req.user.id,
    originalFileName: originalname,
    parsedText: parsed.rawText,
    extractedData: parsed.extracted,
  });

  res.status(201).json({
    message: 'Resume uploaded successfully',
    resumeId: resume._id,
    extractedData: parsed.extracted,
  });
};
