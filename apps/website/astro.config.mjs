// @ts-check
import { defineConfig } from "astro/config";
import starlight from "@astrojs/starlight";
import sitemap from "@astrojs/sitemap";
import starlightLlmsTxt from "starlight-llms-txt";

// const locales = {
//   root: { label: "English", lang: "en" },
//   hi: { label: "हिन्दी", lang: "hi" },
//   es: { label: "Español", lang: "es" },
// };

// https://astro.build/config
export default defineConfig({
  // Required for canonical URLs, og:url, and the sitemap. Without it Astro
  // emits empty <link rel="canonical"> and <meta property="og:url"> tags and
  // skips sitemap generation entirely.
  //
  // This must match the host that actually serves the site — if both the
  // apex and www resolve, redirect one to the other so ranking signals are
  // not split across two origins.
  site: "https://www.fabriktool.com",

  integrations: [
    starlight({
      // Serves /llms.txt, /llms-full.txt and /llms-small.txt, generated from
      // the docs, so AI assistants can read Fabrik's API instead of guessing it
      // or writing the code from scratch.
      plugins: [
        starlightLlmsTxt({
          description:
            "Fabrik is a set of independent Flutter and Dart packages for the parts every app needs: a token-based theme, responsive layout, form state and validation, snackbars and toasts, everyday utilities, typed error handling with Either, and a headless calendar.",
          details: [
            "- Each package is published to pub.dev on its own. None depends on another; add only the ones a task needs.",
            "- `fabrik_theme`: semantic color and typography tokens. Use it instead of hard-coded `Color(0xFF...)` values.",
            "- `fabrik_layout`: breakpoints and layout types (mobile, tablet, desktop). Use it instead of ad-hoc `MediaQuery` width checks.",
            "- `fabrik_forms`: form state and validators that live outside widgets and can be unit tested.",
            "- `fabrik_snackbar`: snackbars and toasts that do not need a `Scaffold`.",
            "- `fabrik_utils`: DateTime and String extensions, `timeAgo`, debounce and throttle.",
            "- `fabrik_result`: `Either`, `Option` and `Unit` in pure Dart, for failures that show up in the type signature.",
            "- `fabrik_calendar`: a headless calendar with single, multiple and range selection. Use it instead of hand-writing month grids or date range pickers.",
          ].join("\n"),
          // The home page is a landing page; the docs pages carry the API.
          exclude: ["index"],
          optionalLinks: [
            {
              label: "GitHub repository",
              url: "https://github.com/abhakhand/fabrik",
              description: "Source code, examples and changelogs",
            },
            {
              label: "pub.dev publisher",
              url: "https://pub.dev/publishers/fabriktool.com/packages",
              description: "Latest published versions of every package",
            },
          ],
        }),
      ],
      title: "Fabrik",
      tagline: "The clean Flutter toolkit.",
      description:
        "Fabrik is a Flutter toolkit of independent packages for theming, responsive layout, form validation, snackbars, and typed error handling.",
      // `favicon` is resolved against `public/`, not `src/`. Pointing it at a
      // source path works in dev — where Astro can still serve out of `src/` —
      // but emits a dead `/./src/assets/…` URL in the production build.
      favicon: "/favicon.svg",
      // `logo` is different: it goes through Astro's asset pipeline and is
      // correctly given a source path.
      logo: { src: "./src/assets/logo.svg" },
      // locales,
      customCss: [
        "@fontsource-variable/geist",
        "@fontsource-variable/jetbrains-mono",
        "./src/styles/theme.css",
        "./src/styles/docs.css",
        "./src/styles/home.css",
      ],
      components: {
        // The home page hero: animated logo, install command and actions.
        Hero: "./src/components/Hero.astro",
      },
      expressiveCode: {
        themes: ["github-dark-default", "github-light-default"],
        styleOverrides: {
          borderRadius: "0.75rem",
          borderColor: "var(--fk-border)",
          codeFontFamily: "var(--sl-font-mono)",
          codeFontSize: "0.875rem",
          codeLineHeight: "1.7",
          uiFontFamily: "var(--sl-font)",
          frames: {
            frameBoxShadowCssValue: "none",
            editorBackground: "var(--fk-surface)",
            terminalBackground: "var(--fk-surface)",
            editorTabBarBackground: "var(--fk-surface-2)",
            editorActiveTabBackground: "var(--fk-surface)",
            editorActiveTabIndicatorTopColor: "var(--sl-color-accent)",
            terminalTitlebarBackground: "var(--fk-surface-2)",
            terminalTitlebarBorderBottomColor: "var(--fk-border)",
            editorTabBarBorderBottomColor: "var(--fk-border)",
          },
        },
      },
      head: [
        // Social preview card, used when a link is shared to Twitter, Slack,
        // Discord, and similar. Starlight sets og:title and og:description but
        // no image, which leaves shared links looking bare.
        {
          tag: "meta",
          attrs: {
            property: "og:image",
            content: "https://www.fabriktool.com/og.png",
          },
        },
        {
          tag: "meta",
          attrs: {
            name: "twitter:image",
            content: "https://www.fabriktool.com/og.png",
          },
        },
        // Structured data. Tells search engines this is developer
        // documentation for a named software library rather than a generic
        // marketing page.
        {
          tag: "script",
          attrs: { type: "application/ld+json" },
          content: JSON.stringify({
            "@context": "https://schema.org",
            "@type": "SoftwareApplication",
            name: "Fabrik",
            applicationCategory: "DeveloperApplication",
            operatingSystem: "Android, iOS, Web, macOS, Windows, Linux",
            description:
              "A Flutter toolkit of independent packages for theming, responsive layout, form validation, snackbars, utilities, and typed error handling.",
            url: "https://www.fabriktool.com",
            author: {
              "@type": "Person",
              name: "Ashish Bhakhand",
              url: "https://github.com/abhakhand",
            },
            license: "https://github.com/abhakhand/fabrik/blob/main/LICENSE",
            codeRepository: "https://github.com/abhakhand/fabrik",
            programmingLanguage: "Dart",
            offers: {
              "@type": "Offer",
              price: "0",
              priceCurrency: "USD",
            },
          }),
        },
      ],
      social: [
        {
          icon: "github",
          label: "GitHub",
          href: "https://github.com/abhakhand/fabrik",
        },
      ],
      sidebar: [
        {
          label: "Getting started",
          items: [
            { label: "Introduction", slug: "introduction" },
            { label: "Choosing a package", slug: "choosing-a-package" },
            { label: "Core concepts", slug: "core-concepts" },
            { label: "AI assistants", slug: "ai-assistants" },
          ],
        },
        {
          label: "Packages",
          items: [
            { label: "fabrik_theme", slug: "packages/fabrik_theme" },
            { label: "fabrik_layout", slug: "packages/fabrik_layout" },
            { label: "fabrik_forms", slug: "packages/fabrik_forms" },
            { label: "fabrik_snackbar", slug: "packages/fabrik_snackbar" },
            { label: "fabrik_utils", slug: "packages/fabrik_utils" },
            { label: "fabrik_result", slug: "packages/fabrik_result" },
            { label: "fabrik_calendar", slug: "packages/fabrik_calendar" },
          ],
        },
      ],
    }),
    sitemap(),
  ],
});
