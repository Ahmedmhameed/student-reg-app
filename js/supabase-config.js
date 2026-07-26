// ═══════════════════════════════════════
// REPLACE THESE WITH YOUR SUPABASE CREDENTIALS
// ═══════════════════════════════════════
const SUPABASE_URL = 'https://your-project-id.supabase.co';
const SUPABASE_ANON_KEY = 'your-anon-key';

const supabase = window.supabase.createClient(SUPABASE_URL, SUPABASE_ANON_KEY);

// ─── Helpers ───
async function getUser() {
  const { data: { user } } = await supabase.auth.getUser();
  return user;
}

async function getProfile() {
  const user = await getUser();
  if (!user) return null;
  const { data } = await supabase.from('profiles').select('*').eq('id', user.id).single();
  return data;
}

async function requireAuth() {
  const user = await getUser();
  if (!user) {
    window.location.href = 'index.html';
    return null;
  }
  const profile = await getProfile();
  if (!profile || !profile.active) {
    await supabase.auth.signOut();
    window.location.href = 'index.html';
    return null;
  }
  return profile;
}

async function logout() {
  await supabase.auth.signOut();
  window.location.href = 'index.html';
}
