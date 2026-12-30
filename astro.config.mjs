// @ts-check
import { defineConfig } from 'astro/config';

import tailwindcss from '@tailwindcss/vite';
import vercel from '@astrojs/vercel';

export default defineConfig({
  output: 'server',
  adapter: vercel(),
  // Keep spaces between inline elements as they were before Astro 7.
  compressHTML: true,
  vite: {
    build: {
      // Oldest browsers Tailwind 4 supports. Keeps the prefixes Safari 16-17 needs.
      cssTarget: ['safari16.4', 'chrome111', 'firefox128'],
    },
    plugins: [tailwindcss()]
  },
});