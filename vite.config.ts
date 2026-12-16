import { defineConfig, type Plugin } from 'vite';
import react from '@vitejs/plugin-react';

/**
 * Adds link-preview tags (WhatsApp, Facebook, LinkedIn…) when the site's public address is known.
 * On Vercel this is filled in automatically from VERCEL_PROJECT_PRODUCTION_URL; elsewhere set VITE_SITE_URL.
 */
function socialPreview(): Plugin {
  return {
    name: 'social-preview',
    transformIndexHtml() {
      const raw = process.env.VITE_SITE_URL || process.env.VERCEL_PROJECT_PRODUCTION_URL || '';
      if (!raw) return [];
      const site = (raw.startsWith('http') ? raw : `https://${raw}`).replace(/\/$/, '');
      const meta = (property: string, content: string) => ({ tag: 'meta', attrs: { property, content }, injectTo: 'head' as const });
      return [
        meta('og:type', 'website'),
        meta('og:url', site + '/'),
        meta('og:title', 'LifeSMART Toastmasters – Meeting Agenda'),
        meta('og:description', 'Meeting agendas, roles and posters for LifeSMART Toastmasters.'),
        meta('og:image', site + '/og-image.jpg'),
        { tag: 'meta', attrs: { name: 'twitter:card', content: 'summary_large_image' }, injectTo: 'head' },
      ];
    },
  };
}

export default defineConfig({
  plugins: [react(), socialPreview()],
});
