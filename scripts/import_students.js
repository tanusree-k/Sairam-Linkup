#!/usr/bin/env node
/**
 * scripts/import_students.js
 * Trusted Admin Script to import authorized students from CSV into Supabase Auth + Postgres.
 *
 * SECURITY:
 *   - Run ONLY on a trusted admin machine or backend environment.
 *   - NEVER expose SUPABASE_SERVICE_ROLE_KEY or INITIAL_STUDENT_PASSWORD in frontend code.
 *   - No plaintext passwords are stored in Postgres; Supabase Auth hashes all passwords.
 *
 * USAGE:
 *   SUPABASE_URL=https://xxx.supabase.co \
 *   SUPABASE_SERVICE_ROLE_KEY=eyJ... \
 *   INITIAL_STUDENT_PASSWORD=YourTempPassword \
 *   node scripts/import_students.js supabase/seed/cce_final_year_students.csv
 */

const fs = require('fs');
const path = require('path');

const SUPABASE_URL = (process.env.SUPABASE_URL || '').replace(/\/+$/, '');
const SERVICE_KEY = process.env.SUPABASE_SERVICE_ROLE_KEY || '';
const INITIAL_PASSWORD = process.env.INITIAL_STUDENT_PASSWORD || '';
const CSV_PATH = process.argv[2] || path.join(__dirname, '..', 'supabase', 'seed', 'cce_final_year_students.csv');

if (!SUPABASE_URL || !SERVICE_KEY || !INITIAL_PASSWORD) {
  console.error('Missing required env vars: SUPABASE_URL, SUPABASE_SERVICE_ROLE_KEY, INITIAL_STUDENT_PASSWORD');
  process.exit(1);
}

if (!fs.existsSync(CSV_PATH)) {
  console.error(`CSV file not found: ${CSV_PATH}`);
  process.exit(1);
}

function parseCsv(content) {
  const lines = content.split(/\r?\n/).filter((l) => l.trim().length > 0);
  const headers = lines[0].split(',').map((h) => h.trim());
  return lines.slice(1).map((line) => {
    const values = line.split(',').map((v) => v.trim());
    const row = {};
    headers.forEach((h, i) => {
      row[h] = values[i] || '';
    });
    return row;
  });
}

async function supabaseRequest(endpoint, method, body) {
  const res = await fetch(`${SUPABASE_URL}${endpoint}`, {
    method,
    headers: {
      'Content-Type': 'application/json',
      apikey: SERVICE_KEY,
      Authorization: `Bearer ${SERVICE_KEY}`,
      Prefer: 'resolution=merge-duplicates,return=representation',
    },
    body: body ? JSON.stringify(body) : undefined,
  });
  const text = await res.text();
  let json = null;
  try {
    json = text ? JSON.parse(text) : null;
  } catch (_) {}
  if (!res.ok) {
    throw new Error(`${method} ${endpoint} failed (${res.status}): ${text}`);
  }
  return json;
}

async function run() {
  const rows = parseCsv(fs.readFileSync(CSV_PATH, 'utf8'));
  console.log(`Loaded ${rows.length} student rows from ${CSV_PATH}`);

  let provisioned = 0;
  let skippedNoEmail = 0;

  for (const row of rows) {
    const email = (row.institutional_email || '').trim().toLowerCase();
    const yearNum = Number(row.academic_year || 4);

    // Upsert roster metadata first (even if email is pending)
    await supabaseRequest('/rest/v1/authorized_students?on_conflict=student_id', 'POST', {
      s_no: row.s_no ? Number(row.s_no) : null,
      student_id: row.student_id,
      registration_number: row.registration_number,
      full_name: row.full_name,
      institutional_email: email || null,
      department_id: (row.department || 'cce').toLowerCase(),
      academic_year: yearNum,
      batch_id: row.batch || '2023-2027',
    });

    if (!email) {
      skippedNoEmail += 1;
      continue;
    }

    // Create Auth user with temporary password & force password change on first login
    let authUserId = null;
    try {
      const created = await supabaseRequest('/auth/v1/admin/users', 'POST', {
        email,
        password: INITIAL_PASSWORD,
        email_confirm: true,
        user_metadata: {
          full_name: row.full_name,
          role: 'student',
          department_id: (row.department || 'cce').toLowerCase(),
          academic_year: yearNum,
          student_id: row.student_id,
          registration_number: row.registration_number,
          must_change_password: true,
        },
      });
      authUserId = created.id;
    } catch (err) {
      console.warn(`Auth user for ${email} may already exist: ${err.message}`);
      continue;
    }

    // Create linked profile record
    await supabaseRequest('/rest/v1/profiles?on_conflict=id', 'POST', {
      id: authUserId,
      email,
      full_name: row.full_name,
      role: 'student',
      department_id: (row.department || 'cce').toLowerCase(),
      department_locked: true,
      academic_year: yearNum,
      batch_id: row.batch || '2023-2027',
      student_id: row.student_id,
      registration_number: row.registration_number,
      must_change_password: true,
    });

    // Mark roster row as provisioned
    await supabaseRequest(`/rest/v1/authorized_students?student_id=eq.${encodeURIComponent(row.student_id)}`, 'PATCH', {
      is_provisioned: true,
      auth_user_id: authUserId,
      updated_at: new Date().toISOString(),
    });

    provisioned += 1;
    console.log(`Provisioned ${row.student_id} — ${row.full_name} (${email})`);
  }

  console.log(`\nDone. Provisioned Auth accounts: ${provisioned}. Roster rows awaiting email: ${skippedNoEmail}.`);
}

run().catch((err) => {
  console.error(err);
  process.exit(1);
});
