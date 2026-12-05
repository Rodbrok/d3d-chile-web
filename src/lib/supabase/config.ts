type SupabaseConfig = {
  url: string;
  publishableKey: string;
};

export function getSupabaseConfig(): SupabaseConfig | null {
  const url = process.env.NEXT_PUBLIC_SUPABASE_URL?.trim();
  const publishableKey = process.env.NEXT_PUBLIC_SUPABASE_PUBLISHABLE_KEY?.trim();

  if (!url || !publishableKey || !/^sb_publishable_[A-Za-z0-9_-]+$/.test(publishableKey)) {
    return null;
  }

  try {
    const projectUrl = new URL(url);
    if (
      projectUrl.protocol !== "https:" ||
      url.replace(/\/$/, "") !== projectUrl.origin
    ) {
      return null;
    }

    return { url: projectUrl.origin, publishableKey };
  } catch {
    return null;
  }
}
