
/**
 * QUAVEMUSIC - SUPABASE CONFIGURATION
 * Supabase JavaScript Client v2
 */

const QUAVEMUSIC_SUPABASE_URL =
  "https://kabazpgafdzkqlmizzne.supabase.co";

const QUAVEMUSIC_SUPABASE_KEY =
  "sb_publishable_NC1eI0A0xlWVkqeKQFcRdw_pHwC1gf9";

// Initialize Supabase
const { createClient } = window.supabase;

window.quaveSupabase = createClient(
  QUAVEMUSIC_SUPABASE_URL,
  QUAVEMUSIC_SUPABASE_KEY
);

console.log("QuaveMusic Supabase connection initialized.");
