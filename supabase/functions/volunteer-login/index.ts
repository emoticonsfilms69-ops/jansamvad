import { createClient } from 'npm:@supabase/supabase-js@2';

const corsHeaders = {
  'Access-Control-Allow-Origin': '*',
  'Access-Control-Allow-Headers':
    'authorization, x-client-info, apikey, content-type',
  'Access-Control-Allow-Methods': 'POST, OPTIONS',
};

const json = (body: Record<string, unknown>, status: number) =>
  new Response(JSON.stringify(body), {
    status,
    headers: { ...corsHeaders, 'Content-Type': 'application/json' },
  });

Deno.serve(async (request) => {
  if (request.method === 'OPTIONS') {
    return new Response('ok', { headers: corsHeaders });
  }
  if (request.method !== 'POST') {
    return json({ error: 'Method not allowed' }, 405);
  }

  const url = Deno.env.get('SUPABASE_URL');
  const anonKey = Deno.env.get('SUPABASE_ANON_KEY');
  const serviceRoleKey = Deno.env.get('SUPABASE_SERVICE_ROLE_KEY');
  if (!url || !anonKey || !serviceRoleKey) {
    console.error('Supabase function secrets are not configured.');
    return json({ error: 'Login service is not configured.' }, 500);
  }

  let body: { volunteer_id?: unknown; pin?: unknown };
  try {
    body = await request.json();
  } catch {
    return json({ error: 'Invalid request.' }, 400);
  }

  const volunteerId =
    typeof body.volunteer_id === 'string' ? body.volunteer_id.trim().toUpperCase() : '';
  const pin = typeof body.pin === 'string' ? body.pin : '';
  if (!/^E2027-\d{4}$/.test(volunteerId) || !/^\d{6}$/.test(pin)) {
    return json({ error: 'Volunteer ID or PIN is incorrect.' }, 401);
  }

  const admin = createClient(url, serviceRoleKey, {
    auth: { autoRefreshToken: false, persistSession: false },
  });
  const { data: profile, error: profileError } = await admin
    .from('volunteer_profiles')
    .select('auth_user_id')
    .eq('volunteer_id', volunteerId)
    .eq('is_active', true)
    .maybeSingle();

  if (profileError) {
    console.error('Volunteer lookup failed.');
    return json({ error: 'Login service is unavailable.' }, 500);
  }
  if (!profile) {
    return json({ error: 'Volunteer ID or PIN is incorrect.' }, 401);
  }

  const { data: userResult, error: userError } =
    await admin.auth.admin.getUserById(profile.auth_user_id);
  const email = userResult?.user?.email;
  if (userError || !email) {
    console.error('Volunteer auth identity lookup failed.');
    return json({ error: 'Login service is unavailable.' }, 500);
  }

  const authClient = createClient(url, anonKey, {
    auth: { autoRefreshToken: false, persistSession: false },
  });
  const { data: sessionData, error: signInError } =
    await authClient.auth.signInWithPassword({ email, password: pin });
  if (signInError || !sessionData.session) {
    return json({ error: 'Volunteer ID or PIN is incorrect.' }, 401);
  }

  return json(
    {
      access_token: sessionData.session.access_token,
      refresh_token: sessionData.session.refresh_token,
    },
    200,
  );
});
