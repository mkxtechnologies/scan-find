import { SUPER_ADMIN_EMAIL } from "@/lib/supabase";

export function isSuperAdminEmail(email: string | undefined): boolean {
  if (!email) return false;
  return email.toLowerCase() === SUPER_ADMIN_EMAIL.toLowerCase();
}
