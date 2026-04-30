#!/usr/bin/env bash
set -e

INPUT="README.md"
OUTPUT="index.html"
TITLE="AIUSE.md - AI Usage Disclosure Spec"
SHORT_TITLE="AIUSE.md"
DESCRIPTION="A simple standard for disclosing how AI is used in a project."
AUTHOR="Tal Kol"
REPO="https://github.com/aiusemd/spec"
WEBSITE="https://aiuse.md"

MD_CSS_SOURCE="node_modules/github-markdown-css/github-markdown.css"
MD_CSS_OUTPUT="github-markdown.css"

HL_CSS_SOURCE="node_modules/highlight.js/styles/github.css"
HL_CSS_OUTPUT="github-code.css"

if [ ! -f "$INPUT" ]; then
  echo "❌ $INPUT not found"
  exit 1
fi

if [ ! -f "$MD_CSS_SOURCE" ] || [ ! -f "$HL_CSS_SOURCE" ]; then
  echo "❌ Dependencies missing. Run npm install first."
  exit 1
fi

# Copy CSS locally (GitHub Pages compatible)
cp "$MD_CSS_SOURCE" "$MD_CSS_OUTPUT"
cp "$HL_CSS_SOURCE" "$HL_CSS_OUTPUT"

INPUT="$INPUT" OUTPUT="$OUTPUT" TITLE="$TITLE" SHORT_TITLE="$SHORT_TITLE" DESCRIPTION="$DESCRIPTION" AUTHOR="$AUTHOR" REPO="$REPO" WEBSITE="$WEBSITE" node <<'NODE'
const fs = require('fs');
const { Marked, Renderer } = require('marked');
const { markedHighlight } = require('marked-highlight');
const hljs = require('highlight.js');
const input = process.env.INPUT;
const output = process.env.OUTPUT;
const title = process.env.TITLE;
const shortTitle = process.env.SHORT_TITLE;
const description = process.env.DESCRIPTION;
const author = process.env.AUTHOR;
const repo = process.env.REPO;
const website = process.env.WEBSITE;

// GitHub-like slug
function slugify(text) {
  return text
    .toLowerCase()
    .trim()
    .replace(/[^\w\s-]/g, '')
    .replace(/\s+/g, '-')
    .replace(/-+/g, '-');
}

// Custom heading renderer (anchors)
const renderer = new Renderer();
renderer.heading = (text, level) => {
  const id = slugify(String(text));
  return `
<h${level} id="${id}">
  <a class="anchor" href="#${id}" aria-hidden="true">#</a>
  ${text}
</h${level}>`;
};

// Marked with syntax highlighting
const marked = new Marked(
  markedHighlight({
    emptyLangClass: 'hljs',
    langPrefix: 'hljs language-',
    highlight(code, lang) {
      const aliases = { js: 'javascript', md: 'markdown' };
      const normalized = aliases[lang] || lang;
      const language = hljs.getLanguage(normalized) ? normalized : 'plaintext';
      return hljs.highlight(code, { language }).value;
    }
  })
);

marked.use({ renderer });

// Read + convert markdown
const md = fs.readFileSync(input, 'utf8');
const htmlContent = marked.parse(md);

// HTML template
const template = `<!DOCTYPE html>
<html>
<head>
  <meta charset="utf-8">
  <meta name="viewport" content="width=device-width, initial-scale=1">
  <meta name="description" content="${description}">
  <meta name="author" content="${author}">
  <meta property="og:title" content="${title}">
  <meta property="og:description" content="${description}">
  <meta property="og:type" content="website">
  <meta property="og:url" content="${website}">
  <title>${title}</title>

  <link rel="icon" type="image/png" href="/favicon-96x96.png" sizes="96x96" />
  <link rel="icon" type="image/svg+xml" href="/favicon.svg" />
  <link rel="shortcut icon" href="/favicon.ico" />
  <link rel="apple-touch-icon" sizes="180x180" href="/apple-touch-icon.png" />
  <meta name="apple-mobile-web-app-title" content="${shortTitle}" />
  <link rel="manifest" href="/site.webmanifest" />

  <link rel="stylesheet" href="github-markdown.css">
  <link rel="stylesheet" href="github-code.css">

  <style>
    :root {
      --github-header-bg: #f6f8fa; /* #0d1117 */
      --github-border: #d0d7de;
      --github-text: #24292f;
    }

    * {
      box-sizing: border-box;
    }

    body {
      margin: 0;
      color: var(--github-text);
      font-family: -apple-system, BlinkMacSystemFont, "Segoe UI", "Noto Sans", Helvetica, Arial, sans-serif, "Apple Color Emoji", "Segoe UI Emoji";
    }

    .github-header {
      height: 64px;
      padding: 16px 24px;
      display: flex;
      align-items: center;
      gap: 16px;
      background: var(--github-header-bg);
      border-bottom: 1px solid var(--github-border);
    }

    .github-header-logo {
      width: 32px;
      height: 32px;
      display: block;
    }

    .github-header-logo-link {
      display: block;
      line-height: 0;
      text-decoration: none;
    }

    .github-header-title {
      font-size: 20px;
      line-height: 24px;
      font-weight: 600;
      color: var(--github-text);
    }

    .page {
      max-width: 980px;
      margin: 0 auto;
      padding: 45px;
      line-height: 1.6;
    }

    @media (max-width: 767px) {
      .github-header {
        height: 56px;
        padding: 12px 16px;
      }

      .github-header-title {
        font-size: 18px;
      }

      .page {
        padding: 16px;
      }
    }

    pre {
      overflow-x: auto;
      padding: 12px;
    }

    table {
      display: block;
      overflow-x: auto;
      white-space: nowrap;
    }

    .anchor {
      float: left;
      padding-right: 8px;
      margin-left: -20px;
      opacity: 0;
      text-decoration: none;
    }

    h1:hover .anchor,
    h2:hover .anchor,
    h3:hover .anchor,
    h4:hover .anchor,
    h5:hover .anchor,
    h6:hover .anchor {
      opacity: 1;
    }
  </style>
</head>
<body>
  <header class="github-header">
    <a class="github-header-logo-link" href="${repo}" aria-label="Repository">
      <img class="github-header-logo" src="github-mark.svg" alt="GitHub">
    </a>
    <div class="github-header-title">${title}</div>
  </header>

  <main class="page">
    <article class="markdown-body">
      ${htmlContent}
    </article>
  </main>
</body>
</html>
`;

fs.writeFileSync(output, template);
NODE

echo "✅ Built $OUTPUT with GitHub-style rendering + syntax highlighting"