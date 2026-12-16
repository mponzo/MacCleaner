// https://nuxt.com/docs/api/configuration/nuxt-config
const baseURL = process.env.NUXT_APP_BASE_URL || '/'
const siteUrl = 'https://mponzo.github.io/MacCleaner'
const title = 'MacCleaner — open-source Mac cleaner, zero telemetry'
const description =
  'Free open-source Mac cleaner for macOS 14+. Smart Care, deep uninstall, Space Explorer, Schedule, System Monitor, Developer Cleanup (Simulator, Docker, AI), 10 languages. Fully local, zero telemetry, MIT.'

export default defineNuxtConfig({
  compatibilityDate: '2025-01-01',
  ssr: true,
  devtools: { enabled: false },
  css: ['~/assets/css/main.css'],
  app: {
    baseURL,
    head: {
      htmlAttrs: { lang: 'en' },
      title,
      titleTemplate: '%s',
      meta: [
        { charset: 'utf-8' },
        { name: 'viewport', content: 'width=device-width, initial-scale=1' },
        {
          'http-equiv': 'Content-Security-Policy',
          content: [
            "default-src 'self'",
            // Nuxt static export emits an inline importmap + JSON-LD; hashes change per build.
            "script-src 'self' 'unsafe-inline'",
            "style-src 'self' 'unsafe-inline'",
            "font-src 'self'",
            "img-src 'self' data:",
            "connect-src 'self'",
            "base-uri 'self'",
            "form-action 'self'",
            "frame-ancestors 'none'",
            "object-src 'none'",
            'upgrade-insecure-requests',
          ].join('; '),
        },
        { name: 'description', content: description },
        {
          name: 'keywords',
          content:
            'Mac cleaner, macOS cleaner, Smart Care, uninstall Mac apps, free disk space, open source, zero telemetry, Homebrew cask, Time Machine snapshots, developer cleanup',
        },
        { name: 'author', content: 'MacCleaner contributors' },
        { name: 'robots', content: 'index, follow, max-image-preview:large' },
        { name: 'theme-color', content: '#0A1A33' },
        { name: 'application-name', content: 'MacCleaner' },
        { name: 'apple-mobile-web-app-title', content: 'MacCleaner' },
        { property: 'og:site_name', content: 'MacCleaner' },
        { property: 'og:title', content: title },
        { property: 'og:description', content: description },
        { property: 'og:type', content: 'website' },
        { property: 'og:url', content: `${siteUrl}/` },
        { property: 'og:locale', content: 'en_US' },
        { property: 'og:image', content: `${siteUrl}/og-card.png` },
        { property: 'og:image:type', content: 'image/png' },
        { property: 'og:image:width', content: '1200' },
        { property: 'og:image:height', content: '630' },
        { property: 'og:image:alt', content: 'MacCleaner — open-source Mac cleaner, zero telemetry' },
        { name: 'twitter:card', content: 'summary_large_image' },
        { name: 'twitter:title', content: title },
        { name: 'twitter:description', content: description },
        { name: 'twitter:image', content: `${siteUrl}/og-card.png` },
      ],
      link: [
        { rel: 'canonical', href: `${siteUrl}/` },
        { rel: 'icon', type: 'image/png', sizes: '32x32', href: `${baseURL}icon-32.png` },
        { rel: 'icon', type: 'image/png', sizes: '512x512', href: `${baseURL}icon.png` },
        { rel: 'apple-touch-icon', sizes: '180x180', href: `${baseURL}apple-touch-icon.png` },
        { rel: 'preload', as: 'image', href: `${baseURL}banner.svg`, fetchpriority: 'high' },
      ],
    },
  },
  nitro: {
    preset: 'static',
  },
})
