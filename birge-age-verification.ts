import { createClient } from "https://esm.sh/@supabase/supabase-js@2.49.1";

const cors = {
  "Access-Control-Allow-Origin": "https://birge-private.onrender.com",
  "Access-Control-Allow-Headers": "authorization, apikey, content-type, x-client-info, x-payload-digest, x-payload-digest-alg",
  "Access-Control-Allow-Methods": "POST, OPTIONS",
  "Vary": "Origin",
};
const json = (body: unknown, status = 200) =>
  new Response(JSON.stringify(body), { status, headers: { ...cors, "Content-Type": "application/json" } });

function hex(bytes: Uint8Array) { return [...bytes].map((b) => b.toString(16).padStart(2, "0")).join(""); }
async function sign(secret: string, data: Uint8Array, hash = "SHA-256") {
  const key = await crypto.subtle.importKey("raw", new TextEncoder().encode(secret), { name: "HMAC", hash }, false, ["sign"]);
  return hex(new Uint8Array(await crypto.subtle.sign("HMAC", key, data)));
}

Deno.serve(async (req) => {
  if (req.method === "OPTIONS") return new Response("ok", { headers: cors });
  if (req.method !== "POST") return json({ error: "Method not allowed" }, 405);
  const url = Deno.env.get("SUPABASE_URL")!;
  const anon = Deno.env.get("SUPABASE_ANON_KEY")!;
  const service = Deno.env.get("SUPABASE_SERVICE_ROLE_KEY")!;
  const admin = createClient(url, service, { auth: { persistSession: false, autoRefreshToken: false } });

  // Sumsub webhook: verify the raw request body before trusting review results.
  if (req.headers.has("x-payload-digest")) {
    const secret = Deno.env.get("SUMSUB_WEBHOOK_SECRET");
    if (!secret) return json({ error: "Webhook secret is not configured" }, 503);
    const raw = new Uint8Array(await req.arrayBuffer());
    const alg = req.headers.get("x-payload-digest-alg") || "";
    const hash = alg === "HMAC_SHA512_HEX" ? "SHA-512" : alg === "HMAC_SHA256_HEX" ? "SHA-256" : null;
    if (!hash) return json({ error: "Unsupported webhook digest algorithm" }, 400);
    const expected = await sign(secret, raw, hash);
    const supplied = (req.headers.get("x-payload-digest") || "").toLowerCase();
    let diff = expected.length ^ supplied.length;
    for (let i = 0; i < Math.max(expected.length, supplied.length); i++) {
      diff |= (expected.charCodeAt(i) || 0) ^ (supplied.charCodeAt(i) || 0);
    }
    if (diff !== 0) return json({ error: "Invalid webhook signature" }, 401);
    const event = JSON.parse(new TextDecoder().decode(raw));
    const userId = String(event.externalUserId || "");
    if (!userId) return json({ received: true, ignored: true });
    const completed = event.type === "applicantReviewed" && event.reviewStatus === "completed";
    const status = completed && event.reviewResult?.reviewAnswer === "GREEN" ? "verified"
      : completed && event.reviewResult?.reviewAnswer === "RED" ? "rejected" : "pending";
    if (completed) {
      const now = new Date().toISOString();
      const { error } = await admin.from("birge_private_profiles").update({
        age_verification_status: status,
        age_verified_at: status === "verified" ? now : null,
        age_verification_provider: "sumsub",
        age_verification_reference: String(event.applicantId || ""),
      }).eq("user_id", userId);
      if (error) return json({ error: "Could not update verified-age status" }, 500);
      await admin.from("birge_private_age_checks").update({ status, updated_at: now })
        .eq("user_id", userId).eq("provider", "sumsub");
    }
    return json({ received: true });
  }

  // User-facing token creation: validate the Supabase session ourselves (verify_jwt is off for signed webhooks).
  const bearer = req.headers.get("authorization") || "";
  const jwt = bearer.replace(/^Bearer\s+/i, "");
  if (!jwt) return json({ error: "Authentication required" }, 401);
  const auth = createClient(url, anon, { auth: { persistSession: false, autoRefreshToken: false } });
  const { data: { user }, error: authError } = await auth.auth.getUser(jwt);
  if (authError || !user) return json({ error: "Invalid session" }, 401);

  const appToken = Deno.env.get("SUMSUB_APP_TOKEN");
  const secretKey = Deno.env.get("SUMSUB_SECRET_KEY");
  const levelName = Deno.env.get("SUMSUB_LEVEL_NAME");
  if (!appToken || !secretKey || !levelName) {
    return json({ error: "Configure SUMSUB_APP_TOKEN, SUMSUB_SECRET_KEY and SUMSUB_LEVEL_NAME in Supabase Edge Function secrets." }, 503);
  }
  const body = JSON.stringify({ userId: user.id, levelName, ttlInSecs: 600 });
  const path = "/resources/accessTokens/sdk";
  const ts = String(Math.floor(Date.now() / 1000));
  const signature = await sign(secretKey, new TextEncoder().encode(ts + "POST" + path + body));
  const response = await fetch("https://api.sumsub.com" + path, {
    method: "POST",
    headers: { "Content-Type": "application/json", "X-App-Token": appToken, "X-App-Access-Ts": ts, "X-App-Access-Sig": signature },
    body,
  });
  const result = await response.json();
  if (!response.ok || !result.token) return json({ error: "Sumsub could not issue an access token", detail: result.description || result.errorName || response.status }, 502);
  const now = new Date().toISOString();
  const { error: saveError } = await admin.from("birge_private_age_checks").upsert({
    user_id: user.id, provider: "sumsub", provider_reference: user.id, status: "pending", age_threshold: 18, updated_at: now,
  }, { onConflict: "provider,provider_reference" });
  if (saveError) return json({ error: "Could not save verification request" }, 500);
  await admin.from("birge_private_profiles").update({ age_verification_status: "pending", age_verification_provider: "sumsub" }).eq("user_id", user.id);
  return json({ token: result.token, provider: "sumsub" });
});