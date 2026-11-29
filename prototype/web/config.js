// Supabase connection for the Daba prototype.
// The publishable key is meant to be public: it identifies the project but grants nothing on its own.
// Security comes from schema.sql: RLS on every table with no policies, and only the listed functions callable.
// NEVER put the secret / service_role key, database password, invite code or any phone number in this file.
window.DABA_CONFIG = {
  url: "https://xbatdsrcvqoutxnllxvf.supabase.co",
  anonKey: "sb_publishable_CBDjEjlCZKnc3F-wnvsduw_1auhJZH5",
  // Optional: free CARTO basemap key (public, restrict it to your GitHub Pages domain). Empty = OpenStreetMap tiles.
  cartoKey: ""
};
