import pdf from 'pdf-parse';

export async function parseResume(buffer) {
  const data = await pdf(buffer);
  const text = data.text;

  return {
    rawText: text,
    extracted: {
      name: extractName(text),
      email: extractEmail(text),
      phone: extractPhone(text),
      skills: extractSkills(text),
      experience: extractSection(text, 'experience'),
      education: extractSection(text, 'education'),
    },
  };
}

// ⚠️ Basic extraction (improves later)
function extractEmail(text) {
  const match = text.match(/[A-Z0-9._%+-]+@[A-Z0-9.-]+\.[A-Z]{2,}/i);
  return match?.[0] || null;
}

function extractPhone(text) {
  const match = text.match(/(\+?\d{1,3})?\s?\(?\d{2,3}\)?\s?\d{3}\s?\d{4}/);
  return match?.[0] || null;
}

function extractName(text) {
  return text.split('\n')[0]; // heuristic
}

function extractSkills(text) {
  const keywords = ['Flutter', 'JavaScript', 'Node', 'React', 'Java', 'Python'];
  return keywords.filter(k => text.includes(k));
}

function extractSection(text, section) {
  return text
    .toLowerCase()
    .includes(section)
    ? [section.toUpperCase()]
    : [];
}
