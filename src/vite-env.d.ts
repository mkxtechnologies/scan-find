/// <reference types="vite/client" />
/// <reference types="vite-plugin-pwa/client" />

interface ImportMetaEnv {
  readonly VITE_SUPABASE_URL?: string;
  readonly VITE_SUPABASE_ANON_KEY?: string;
  /** Storage bucket for document uploads (default: `documents`) */
  readonly VITE_SUPABASE_DOCUMENTS_BUCKET?: string;
}

interface ImportMeta {
  readonly env: ImportMetaEnv;
}
