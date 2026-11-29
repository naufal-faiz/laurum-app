import assert from 'node:assert/strict';
import { createHash, randomUUID } from 'node:crypto';

const api = process.argv.includes('--laurum-cloud')
  ? 'https://iczxtytiomlrpngitdlf.supabase.co'
  : 'http://127.0.0.1:55321';
const key = process.env.LAURUM_STAGING_PUBLIC_KEY;
const admin = process.env.LAURUM_STAGING_SERVICE_KEY;
if (!key || !admin) throw new Error('Missing local staging credentials');
const image = Buffer.from([0xff, 0xd8, 0xff, 0xd9]);
const digest = (body) => createHash('sha256').update(body).digest('hex');
const ids = [];

function request(path, { apiKey = key, jwt = apiKey, method = 'GET', body, type } = {}) {
  return fetch(`${api}${path}`, {
    method,
    headers: { apikey: apiKey, Authorization: `Bearer ${jwt}`, ...(type && { 'Content-Type': type }) },
    body,
    signal: AbortSignal.timeout(12000),
  });
}

async function fixture() {
  const email = `storage-${randomUUID()}@example.test`;
  const password = `Test9!${randomUUID()}`;
  const create = await request('/auth/v1/admin/users', {
    apiKey: admin,
    method: 'POST',
    type: 'application/json',
    body: JSON.stringify({ email, password, email_confirm: true }),
  });
  assert.equal(create.status, 200, 'Fixture created');
  const { id } = await create.json();
  ids.push(id);
  // Provision a fixture session through the trusted local Auth admin API.
  // The real CAPTCHA flow is exercised separately on the candidate APK.
  const link = await request('/auth/v1/admin/generate_link', {
    apiKey: admin,
    method: 'POST',
    type: 'application/json',
    body: JSON.stringify({ type: 'magiclink', email }),
  });
  assert.equal(link.status, 200, 'Fixture link generated');
  const { hashed_token: tokenHash } = await link.json();
  assert.ok(tokenHash, 'Fixture link has a token hash');
  const login = await request('/auth/v1/verify', {
    method: 'POST',
    type: 'application/json',
    body: JSON.stringify({ type: 'magiclink', token_hash: tokenHash }),
  });
  assert.equal(login.status, 200, 'Fixture signed in');
  return { id, jwt: (await login.json()).access_token };
}

let owner;
let object;
try {
  owner = await fixture();
  const other = await fixture();
  const bucket = '/storage/v1/object/expense-photos';
  const name = `${owner.id}/restore-${randomUUID()}.jpg`;
  object = `${bucket}/${name}`;
  const upload = (body) => request(object, {
    jwt: owner.jwt, method: 'POST', type: 'image/jpeg', body,
  });
  // Use a fresh URL to check the origin state after delete and re-upload.
  const download = (jwt) => request(`${object}?fixture=${randomUUID()}`, { jwt });
  assert.equal((await upload(image)).status, 200, 'Owner uploads fixture');
  assert.equal((await upload(image)).ok, false, 'Existing object is not overwritten');
  assert.equal((await download(other.jwt)).ok, false, 'Other business cannot read original');
  const response = await download(owner.jwt);
  assert.equal(response.status, 200, 'Owner exports the separate object backup');
  const backup = Buffer.from(await response.arrayBuffer());
  assert.equal(digest(backup), digest(image));
  assert.equal((await request(object, { jwt: owner.jwt, method: 'DELETE' })).status, 200);
  assert.equal((await download(owner.jwt)).ok, false, 'Deleted source no longer available');
  assert.equal((await upload(backup)).status, 200, 'Object restored from exported bytes');
  const restored = await download(owner.jwt);
  assert.equal(restored.status, 200);
  assert.equal(digest(Buffer.from(await restored.arrayBuffer())), digest(image));
  assert.equal((await download(other.jwt)).ok, false, 'Other business cannot read restored data');
  assert.equal((await download()).ok, false, 'Anon cannot read restored data');
  const sharedUrl = `${object}?fixture=${randomUUID()}`;
  assert.equal((await request(sharedUrl, { jwt: owner.jwt })).status, 200);
  assert.equal((await request(sharedUrl, { jwt: other.jwt })).ok, false,
    'Other business cannot use the exact URL just fetched by the owner');
  assert.equal((await request(sharedUrl)).ok, false,
    'Anon cannot use the exact URL just fetched by the owner');
  console.log('PASS Storage backup, byte-for-byte restore and tenant isolation');
} finally {
  if (object) await request(object, { jwt: owner.jwt, method: 'DELETE' });
  for (const id of ids) {
    await request(`/auth/v1/admin/users/${id}`, { apiKey: admin, method: 'DELETE' });
  }
}
