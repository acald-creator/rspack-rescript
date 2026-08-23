# The Journal

A journal: browse titles and synopses, read a full entry, then sign in to write or revise at the author desk. Built with ReScript, Rspack, React 19, Relay, and Cosmonexus tokens, with Playfair Display for the editorial type.

Source: [github.com/acald-creator/the-journal](https://github.com/acald-creator/the-journal)

Live demo: [the-journal-antonettes-projects.vercel.app](https://the-journal-antonettes-projects.vercel.app)

![Home page](docs/screenshots/home.png)

## Stack

| Layer | Technology |
|-------|-----------|
| Language | ReScript 12.2 |
| UI | React 19.2 |
| Bundler | Rspack 1.7 |
| Styling | Emotion CSS-in-JS |
| Data | Relay (rescript-relay) + GraphQL |
| Auth | OAuth 2.0 PKCE |
| Testing | Vitest + React Testing Library |

## Pages

| Route | Description |
|-------|-------------|
| `/` | Journal front: latest entry and recent writing |
| `/about` | Masthead, how reading and writing are split |
| `/components` | Component library: actions, forms, feedback, editorial type, reading pane |
| `/posts` | Index of writing: title and synopsis |
| `/posts/:id` | Full journal entry, with older and newer links |
| `/journal` | Author desk: write and edit (protected) |
| `/login` | OAuth 2.0 PKCE sign-in |

![Components page](docs/screenshots/components.png)

## Getting started

### Prerequisites

- [Bun](https://bun.sh) installed locally

```bash
curl -fsSL https://bun.sh/install | bash
```

### Install and run

```bash
bun install
bun run dev
```

This starts three processes concurrently:

- **ReScript** watcher (compiles `.res` to `.bs.js`)
- **Rspack** dev server at `http://localhost:8080`
- **Mock GraphQL server** at `http://localhost:4000/graphql`

### Scripts

| Script | Description |
|--------|-------------|
| `bun run dev` | Start all dev services |
| `bun run dev:server` | Start mock GraphQL/OAuth server only |
| `bun run build` | Production build |
| `bun run res:build` | Compile ReScript |
| `bun run res:dev` | ReScript watch mode |
| `bun run res:clean` | Clean ReScript build |
| `bun run relay` | Run Relay compiler |
| `bun run test` | Run tests |
| `bun run test:watch` | Run tests in watch mode |
| `bun run lint` | Lint with Biome |
| `bun run format:write` | Format with Biome |
| `bun run commit` | Create conventional commit |

## Architecture

### ReScript compilation flow

1. `.res` files compile to `.bs.js` ES modules (in-source)
2. Rspack bundles the `.bs.js` files with React Fast Refresh
3. `.bs.js` files are gitignored build artifacts

### Project structure

```
  src/
    pages/            # Home, About, Posts, Post, Journal, Login, Components
  components/       # UI components (Button, Card, Input, Typography, ...)
  lib/              # Shared helpers (date formatting, synopses)
  styles/           # Design system (Theme, GlobalStyles, Layout)
  bindings/         # JS library bindings (Emotion, OAuthPkce)
  context/          # React contexts (AuthContext)
  relay/            # Relay environment
  __tests__/        # Vitest test suites
  __generated__/    # Relay compiler output
mock-server/        # GraphQL + OAuth mock server
```

### Design system

Tokens are centralized in `src/styles/Theme.res`. Components reference tokens via `Emotion.Utils.Color` rather than hardcoded values. Changing a color in Theme.res propagates everywhere.

### Authentication

OAuth 2.0 Authorization Code + PKCE flow (demo mock, auto-approves):

1. User clicks "Sign in with OAuth" on `/login`
2. Browser redirects to the mock `/oauth/authorize`
3. Mock auto-approves and redirects to `/callback?code=...&state=...`
4. `CallbackPage` validates state, exchanges the code, then calls `/oauth/userinfo`
5. User is authenticated and can access `/journal`

![Sign in page](docs/screenshots/posts.png)

### Data fetching

Posts are fetched via Relay using a `%relay` query that compiles at build time. The mock GraphQL server provides User and Post types with in-memory data, plus `createPost` and `updatePost` for the author desk.

```rescript
module PostsQuery = %relay(`
  query PostsPageQuery {
    posts {
      id
      title
      body
      author { name }
    }
  }
`)
```

## Component library

- **Button** &mdash; 5 variants, 5 sizes, loading state, icon support
- **Input** &mdash; 4 variants, 3 sizes, 4 validation states
- **Textarea** &mdash; long-form notes with the same variants and states as Input
- **Select** &mdash; native select with default, outlined, and flushed variants
- **Switch** &mdash; accessible toggle with optional label
- **Card** &mdash; 3 variants with Header/Body/Footer
- **Typography** &mdash; Display, Heading, Body, Caption, Overline
- **Alert** &mdash; info, success, warning, and error feedback
- **Tabs** &mdash; tablist and panels for grouping the kit
- **Skeleton** &mdash; loading placeholders (line, title, block, circle)
- **Avatar** &mdash; Initials fallback, 3 sizes
- **Badge** &mdash; 5 semantic variants
- **Blockquote** &mdash; Serif italic with attribution
- **Divider** &mdash; Horizontal rule with optional label
- **Link** &mdash; In-app and external links (inline, nav, subtle)
- **Stack** &mdash; Vertical or horizontal gap layout
- **FormField** &mdash; Label, hint, and error around a control
- **Prose** &mdash; Reading measure, title, paragraphs, optional drop cap
- **ArticleMeta** &mdash; Author, date, and optional place
- **IconButton** &mdash; Round toolbar control with a required label
- **Chip** &mdash; Tag or filter chip

## Code quality

- **Biome** for linting and formatting
- **Husky** pre-commit hooks (format + lint)
- **Commitizen** with commitlint for conventional commits
- **Vitest** with React Testing Library

## Deployment

The SPA and the demo GraphQL/OAuth mock both deploy on [Vercel](https://vercel.com). Production and preview builds call `/graphql` and `/oauth/*` on the current origin; Vercel rewrites those to a serverless function. Locally the app still uses `http://localhost:4000`.

The mock auto-approves PKCE login and returns Alice Chen. It is a demo identity provider, not a real one.

Optional env vars:

| Variable | Purpose |
|----------|---------|
| `API_BASE` | Mock origin. Empty in production (same origin). Defaults to `http://localhost:4000` in development. |
| `GRAPHQL_ENDPOINT` | Full GraphQL URL override |
| `OAUTH_CLIENT_ID` | Defaults to `the-journal` |
| `ALLOWED_ORIGINS` | Extra CORS / redirect origins, comma-separated |

## License

[MIT](LICENSE)
