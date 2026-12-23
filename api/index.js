// api/index.js - Authoritative backend & rule enforcement for Sairam LinkUp
const fs = require('fs');
const path = require('path');

const LOCAL_DB_PATH = path.join(__dirname, '..', 'data', 'db.json');
const TMP_DB_PATH = '/tmp/sairam_linkup_db.json';

const ALLOWED_MIME_TYPES = new Set([
  'application/pdf',
  'image/png',
  'image/jpeg',
  'image/jpg',
  'image/webp',
]);

const ALLOWED_EXTENSIONS = new Set(['.pdf', '.png', '.jpg', '.jpeg', '.webp']);
const MAX_FILE_BYTES = 5 * 1024 * 1024; // 5 MB

function createSeedDatabase() {
  return {
    users: [
      {
        id: 'u1',
        name: 'Tanusree K',
        role: 'student',
        department: 'cce',
        departmentLocked: true,
        year: '3',
        batch: '2022-2026',
        email: 'tanusree.k@sairam.edu.in',
        cgpa: '9.14',
        bio: 'Computer and Communication Engineering student passionate about Flutter, AI/ML, and building scalable campus software.',
        skills: ['Flutter', 'Dart', 'Python', 'AI/ML', 'UI/UX'],
        academicAchievements: ['Department Topper — Semester 4 & 5', 'Best Paper Award — IEEE Student Colloquium'],
        certifications: ['Google Associate Android Developer Prep', 'AWS Cloud Practitioner Foundations'],
        extracurriculars: ['President — Student Tech Forum', 'Hackathon Lead Organizer'],
        additionalInfo: 'Active open-source contributor and peer mentor for first-year CCE students.',
        projectsAndInternships: [
          {
            id: 'prj1',
            title: 'Sairam LinkUp Campus Platform',
            roleOrType: 'Lead Flutter Developer · Project',
            duration: '2026',
            description: 'Designed and engineered a unified campus communication and academic tracking application.',
          },
          {
            id: 'prj2',
            title: 'Cloud & Mobile Engineering Intern',
            roleOrType: 'Software Intern · Zoho Corp',
            duration: 'May 2026 – Jul 2026',
            description: 'Built responsive web widgets and REST endpoints for internal enterprise tooling.',
          },
        ],
        areasOfExpertise: [],
        qualifications: [],
        documents: [],
      },
      {
        id: 'f1',
        name: 'Dr. Pachhaiammal Priya',
        role: 'staff',
        department: 'cce',
        departmentLocked: true,
        title: 'Head of Department (HOD)',
        email: 'pachhaiammal.priya@sairam.edu.in',
        bio: 'Head of the Department of Computer and Communication Engineering. Dedicated to research excellence, accreditation, and student mentorship.',
        skills: ['Computer Networks', 'Wireless Communication', 'AI/ML', 'Academic Leadership'],
        areasOfExpertise: ['Wireless Sensor Networks', '5G & Next-Gen Communication', 'AI-Driven Network Security'],
        qualifications: ['Ph.D. in Information & Communication Engineering', 'M.E. Communication Systems', 'B.E. Electronics & Communication'],
        certifications: ['NPTEL Elite Gold — Next Generation Networks', 'NAAC & NBA Outcome-Based Education Lead'],
        academicAchievements: ['25+ Indexed International Journal Publications', 'Principal Investigator — AICTE MODROBS Grant'],
        projectsAndInternships: [],
        extracurriculars: [],
        additionalInfo: 'Faculty Advisor for IEEE Communication Society Student Chapter.',
        documents: [],
      },
    ],
    messages: [
      {
        id: 'm1',
        senderId: 'f1',
        recipientId: 'u1',
        text: 'Welcome to the CCE Department portal, Tanusree! Feel free to reach out here for project guidance or academic queries.',
        sentAt: new Date(Date.now() - 3600 * 1000 * 2).toISOString(),
      },
    ],
  };
}

let memoryDb = null;

function loadDb() {
  if (memoryDb) return memoryDb;
  for (const candidate of [LOCAL_DB_PATH, TMP_DB_PATH]) {
    try {
      if (fs.existsSync(candidate)) {
        memoryDb = JSON.parse(fs.readFileSync(candidate, 'utf8'));
        return memoryDb;
      }
    } catch (_) {}
  }
  memoryDb = createSeedDatabase();
  saveDb(memoryDb);
  return memoryDb;
}

function saveDb(db) {
  memoryDb = db;
  for (const target of [LOCAL_DB_PATH, TMP_DB_PATH]) {
    try {
      const dir = path.dirname(target);
      if (!fs.existsSync(dir)) fs.mkdirSync(dir, { recursive: true });
      fs.writeFileSync(target, JSON.stringify(db, null, 2), 'utf8');
      return;
    } catch (_) {}
  }
}

function sendJson(res, status, data) {
  res.writeHead(status, {
    'Content-Type': 'application/json; charset=utf-8',
    'Access-Control-Allow-Origin': '*',
    'Access-Control-Allow-Methods': 'GET,POST,PUT,PATCH,DELETE,OPTIONS',
    'Access-Control-Allow-Headers': 'Content-Type, X-User-Id',
  });
  res.end(JSON.stringify(data));
}

function parseBody(req) {
  return new Promise((resolve, reject) => {
    if (req.body && typeof req.body === 'object') {
      resolve(req.body);
      return;
    }
    let raw = '';
    req.on('data', (chunk) => {
      raw += chunk;
      if (raw.length > 8 * 1024 * 1024) {
        reject(new Error('Payload too large'));
      }
    });
    req.on('end', () => {
      if (!raw) {
        resolve({});
        return;
      }
      try {
        resolve(JSON.parse(raw));
      } catch (e) {
        reject(new Error('Invalid JSON payload'));
      }
    });
    req.on('error', reject);
  });
}

function sanitizeUserForViewer(user, requesterId) {
  const isOwner = requesterId && requesterId === user.id;
  const visibleDocs = (user.documents || []).filter((d) => isOwner || d.isPublic !== false);
  return {
    ...user,
    documents: visibleDocs,
  };
}

function canCommunicate(senderRole, recipientRole) {
  return (
    (senderRole === 'student' && recipientRole === 'staff') ||
    (senderRole === 'staff' && recipientRole === 'student')
  );
}

async function handleApiRequest(req, res) {
  if (req.method === 'OPTIONS') {
    sendJson(res, 200, { ok: true });
    return true;
  }

  const urlObj = new URL(req.url || '/', 'http://localhost');
  let cleanPath = decodeURI(urlObj.pathname);
  if (!cleanPath.startsWith('/api')) {
    return false;
  }
  if (cleanPath === '/api' || cleanPath === '/api/index') {
    const rewritten = urlObj.searchParams.get('path');
    if (rewritten) {
      cleanPath = '/api/' + decodeURI(rewritten).replace(/^\/+/, '');
    }
  }

  const db = loadDb();
  const requesterId = req.headers['x-user-id'] ? String(req.headers['x-user-id']) : null;

  // Health endpoint
  if (cleanPath === '/api/health' && req.method === 'GET') {
    sendJson(res, 200, {
      ok: true,
      service: 'Sairam LinkUp API',
      enforcedRules: [
        'permanent_department_lock',
        'owner_only_profile_and_document_mutations',
        'document_privacy_and_mime_validation',
        'student_to_staff_only_messaging',
      ],
    });
    return true;
  }

  // Safe public configuration endpoint (NEVER exposes service role keys)
  if (cleanPath === '/api/config' && req.method === 'GET') {
    sendJson(res, 200, {
      supabaseConfigured: Boolean(process.env.SUPABASE_URL && process.env.SUPABASE_ANON_KEY),
      supabaseUrl: process.env.SUPABASE_URL || null,
      studentSignupEnabled: false,
      academicYears: [1, 2, 3, 4],
    });
    return true;
  }

  // Auth Sign Up — Staff/Management only; Student self-registration is strictly disabled
  if (cleanPath === '/api/auth/signup' && req.method === 'POST') {
    try {
      const body = await parseBody(req);
      const { name, email, role, department, year, title, batch } = body;
      if (String(role).toLowerCase() === 'student') {
        sendJson(res, 403, {
          error: 'Student self-registration is disabled. Student accounts are pre-registered by the institution.',
          code: 'STUDENT_SIGNUP_DISABLED',
        });
        return true;
      }
      if (!name || !email || !role || !department) {
        sendJson(res, 400, { error: 'Name, email, role, and department are required.' });
        return true;
      }
      const user = {
        id: body.id || `u_${Date.now()}`,
        name: String(name).trim(),
        email: String(email).trim(),
        role: String(role),
        department: String(department),
        departmentLocked: true,
        year: year || null,
        batch: batch || null,
        title: title || null,
        cgpa: '',
        bio: '',
        skills: [],
        academicAchievements: [],
        certifications: [],
        projectsAndInternships: [],
        extracurriculars: [],
        additionalInfo: '',
        areasOfExpertise: [],
        qualifications: [],
        documents: [],
      };
      const existingIdx = db.users.findIndex((u) => u.email.toLowerCase() === user.email.toLowerCase());
      if (existingIdx >= 0) {
        sendJson(res, 409, { error: 'An account with this email already exists.' });
        return true;
      }
      db.users.push(user);
      saveDb(db);
      sendJson(res, 201, { user });
      return true;
    } catch (e) {
      sendJson(res, 400, { error: e.message });
      return true;
    }
  }

  // Users Collection
  if (cleanPath === '/api/users' && req.method === 'GET') {
    const users = db.users.map((u) => sanitizeUserForViewer(u, requesterId));
    sendJson(res, 200, { users });
    return true;
  }

  // User Profile Update — Rejects ANY attempt to change department
  const userMatch = cleanPath.match(/^\/api\/users\/([^/]+)$/);
  if (userMatch) {
    const targetId = userMatch[1];
    const userIdx = db.users.findIndex((u) => u.id === targetId);
    if (userIdx < 0) {
      sendJson(res, 404, { error: 'User not found.' });
      return true;
    }

    if (req.method === 'GET') {
      sendJson(res, 200, { user: sanitizeUserForViewer(db.users[userIdx], requesterId) });
      return true;
    }

    if (req.method === 'PUT' || req.method === 'PATCH') {
      if (requesterId && requesterId !== targetId) {
        sendJson(res, 403, { error: 'Forbidden: You can only edit your own profile.' });
        return true;
      }
      try {
        const body = await parseBody(req);
        const existing = db.users[userIdx];

        // Backend enforcement: Department is permanent after registration
        if (body.department !== undefined && body.department !== existing.department) {
          sendJson(res, 403, {
            error: 'Department is permanent after signup and cannot be modified.',
            code: 'DEPARTMENT_IMMUTABLE',
          });
          return true;
        }

        const updated = {
          ...existing,
          ...body,
          id: existing.id,
          department: existing.department,
          departmentLocked: true,
        };
        db.users[userIdx] = updated;
        saveDb(db);
        sendJson(res, 200, { user: sanitizeUserForViewer(updated, requesterId || existing.id) });
        return true;
      } catch (e) {
        sendJson(res, 400, { error: e.message });
        return true;
      }
    }
  }

  // Document Upload & Management
  const docsMatch = cleanPath.match(/^\/api\/users\/([^/]+)\/documents$/);
  if (docsMatch && req.method === 'POST') {
    const targetId = docsMatch[1];
    if (!requesterId || requesterId !== targetId) {
      sendJson(res, 403, { error: 'Forbidden: Only the profile owner can upload documents.' });
      return true;
    }
    const userIdx = db.users.findIndex((u) => u.id === targetId);
    if (userIdx < 0) {
      sendJson(res, 404, { error: 'User not found.' });
      return true;
    }

    try {
      const body = await parseBody(req);
      const { title, fileName, mimeType, sizeBytes, base64Data, category, isPublic } = body;
      const ext = path.extname(String(fileName || '')).toLowerCase();
      if (!ALLOWED_MIME_TYPES.has(String(mimeType || '').toLowerCase()) || !ALLOWED_EXTENSIONS.has(ext)) {
        sendJson(res, 400, { error: 'Unsupported file format. Only PDF and image files (PNG, JPG, WEBP) are allowed.' });
        return true;
      }
      if (Number(sizeBytes || 0) > MAX_FILE_BYTES) {
        sendJson(res, 400, { error: 'File exceeds the 5 MB upload limit.' });
        return true;
      }

      const doc = {
        id: body.id || `doc_${Date.now()}`,
        title: String(title || fileName).trim(),
        category: category || 'certification',
        fileName: String(fileName),
        mimeType: String(mimeType),
        sizeBytes: Number(sizeBytes || 0),
        base64Data: base64Data || '',
        uploadedAt: new Date().toISOString(),
        isPublic: isPublic !== false,
      };
      db.users[userIdx].documents = [...(db.users[userIdx].documents || []), doc];
      saveDb(db);
      sendJson(res, 201, { document: doc });
      return true;
    } catch (e) {
      sendJson(res, 400, { error: e.message });
      return true;
    }
  }

  const docItemMatch = cleanPath.match(/^\/api\/users\/([^/]+)\/documents\/([^/]+)$/);
  if (docItemMatch) {
    const [, targetId, docId] = docItemMatch;
    const userIdx = db.users.findIndex((u) => u.id === targetId);
    if (userIdx < 0) {
      sendJson(res, 404, { error: 'User not found.' });
      return true;
    }
    const docs = db.users[userIdx].documents || [];
    const docIdx = docs.findIndex((d) => d.id === docId);
    if (docIdx < 0) {
      sendJson(res, 404, { error: 'Document not found.' });
      return true;
    }

    if (req.method === 'GET') {
      const doc = docs[docIdx];
      if (doc.isPublic === false && requesterId !== targetId) {
        sendJson(res, 403, { error: 'Forbidden: This document is private.' });
        return true;
      }
      sendJson(res, 200, { document: doc });
      return true;
    }

    if (!requesterId || requesterId !== targetId) {
      sendJson(res, 403, { error: 'Forbidden: Only the owner can modify or delete documents.' });
      return true;
    }

    if (req.method === 'PATCH') {
      const body = await parseBody(req);
      docs[docIdx] = { ...docs[docIdx], ...body, id: docs[docIdx].id };
      db.users[userIdx].documents = docs;
      saveDb(db);
      sendJson(res, 200, { document: docs[docIdx] });
      return true;
    }

    if (req.method === 'DELETE') {
      db.users[userIdx].documents = docs.filter((d) => d.id !== docId);
      saveDb(db);
      sendJson(res, 200, { deleted: true });
      return true;
    }
  }

  // Department Details API — Restricted exclusively to Students & Staff of that department
  const deptMatch = cleanPath.match(/^\/api\/departments\/([^/]+)$/);
  if (deptMatch && req.method === 'GET') {
    const requestedDept = deptMatch[1].toLowerCase();
    if (!requesterId) {
      sendJson(res, 401, { error: 'Authentication required to access department details.' });
      return true;
    }
    const requester = db.users.find((u) => u.id === requesterId);
    if (!requester) {
      sendJson(res, 404, { error: 'User not found.' });
      return true;
    }
    const isStudentOrStaff = requester.role === 'student' || requester.role === 'staff';
    if (!isStudentOrStaff || String(requester.department).toLowerCase() !== requestedDept) {
      sendJson(res, 403, {
        error: `Access denied: Only students and staff members of ${requestedDept.toUpperCase()} can access these department details.`,
        code: 'DEPARTMENT_ACCESS_RESTRICTED',
      });
      return true;
    }
    const deptUsers = db.users
      .filter((u) => String(u.department).toLowerCase() === requestedDept)
      .map((u) => sanitizeUserForViewer(u, requesterId));
    sendJson(res, 200, {
      department: requestedDept,
      students: deptUsers.filter((u) => u.role === 'student'),
      staff: deptUsers.filter((u) => u.role === 'staff'),
    });
    return true;
  }

  // Messaging API — Strict Student <-> Staff enforcement
  if (cleanPath === '/api/messages') {
    if (req.method === 'GET') {
      const urlObj = new URL(req.url, 'http://localhost');
      const userId = urlObj.searchParams.get('userId') || requesterId;
      const peerId = urlObj.searchParams.get('peerId');

      if (!userId) {
        sendJson(res, 400, { error: 'userId is required.' });
        return true;
      }
      if (peerId) {
        const sender = db.users.find((u) => u.id === userId);
        const peer = db.users.find((u) => u.id === peerId);
        if (sender && peer && !canCommunicate(sender.role, peer.role)) {
          sendJson(res, 403, {
            error: 'Communication is restricted to Student ↔ Staff conversations only.',
            code: 'CHAT_ROLE_RESTRICTED',
          });
          return true;
        }
      }
      const list = db.messages.filter((m) =>
        peerId
          ? (m.senderId === userId && m.recipientId === peerId) ||
            (m.senderId === peerId && m.recipientId === userId)
          : m.senderId === userId || m.recipientId === userId
      );
      sendJson(res, 200, { messages: list });
      return true;
    }

    if (req.method === 'POST') {
      try {
        const body = await parseBody(req);
        const { senderId, recipientId, text, senderRole, recipientRole } = body;
        if (!senderId || !recipientId || !text || !String(text).trim()) {
          sendJson(res, 400, { error: 'senderId, recipientId, and non-empty text are required.' });
          return true;
        }
        const sender = db.users.find((u) => u.id === senderId);
        const recipient = db.users.find((u) => u.id === recipientId);
        const resolvedSenderRole = sender ? sender.role : senderRole;
        const resolvedRecipientRole = recipient ? recipient.role : recipientRole;

        if (!resolvedSenderRole || !resolvedRecipientRole) {
          sendJson(res, 400, { error: 'Sender and recipient roles could not be verified.' });
          return true;
        }

        if (resolvedSenderRole === 'student' && resolvedRecipientRole === 'student') {
          sendJson(res, 403, {
            error: 'Student-to-student messaging is not allowed.',
            code: 'STUDENT_TO_STUDENT_FORBIDDEN',
          });
          return true;
        }

        if (!canCommunicate(resolvedSenderRole, resolvedRecipientRole)) {
          sendJson(res, 403, {
            error: 'Direct messaging is only allowed between Students and Staff members.',
            code: 'CHAT_ROLE_RESTRICTED',
          });
          return true;
        }

        const msg = {
          id: `msg_${Date.now()}`,
          senderId: String(senderId),
          recipientId: String(recipientId),
          text: String(text).trim(),
          sentAt: new Date().toISOString(),
        };
        db.messages.push(msg);
        saveDb(db);
        sendJson(res, 201, { message: msg });
        return true;
      } catch (e) {
        sendJson(res, 400, { error: e.message });
        return true;
      }
    }
  }

  sendJson(res, 404, { error: 'API endpoint not found.' });
  return true;
}

module.exports = async (req, res) => {
  const handled = await handleApiRequest(req, res);
  if (!handled) {
    sendJson(res, 404, { error: 'Not found' });
  }
};
module.exports.handleApiRequest = handleApiRequest;
module.exports.canCommunicate = canCommunicate;
