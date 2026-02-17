# Money Stats

Rails 8 application for bank analytics with pluggable bank integrations. Current provider: Monobank (Ukraine) via [`mono-stats`](https://github.com/ssnake/mono-stats).

## Features

- Google SSO onboarding (Devise + OmniAuth)
- Onboarding redirect to `Settings` to connect bank token
- Background synchronization with Sidekiq
- Dashboard for last month stats
- Reports for custom time periods
- Adapter-based bank integration layer for future banks
- Dockerized app with PostgreSQL + Redis + Sidekiq

## Tech Stack

- Ruby 3.3.6
- Rails 8
- PostgreSQL
- Sidekiq + Redis
- TailwindCSS + Chartkick + Chart.js

## Setup (Local)

1. Copy env vars:

```bash
cp .env.example .env
```

2. Install dependencies:

```bash
bundle install
npm install
```

3. Create and migrate DB:

```bash
bin/rails db:prepare
```

4. Run app + assets + worker:

```bash
bin/dev
```

## Setup (Docker)

```bash
cp .env.example .env
docker compose up --build
```

Web app: `http://localhost:3000`

Redis is exposed on `localhost:6380` to avoid conflicts with a local Redis on `6379`.

## Google OAuth Setup

Use these steps to get `GOOGLE_CLIENT_ID` and `GOOGLE_CLIENT_SECRET`.

1. Open [Google Cloud Console](https://console.cloud.google.com/) and create a project (or select an existing one).
2. Go to `APIs & Services` -> `OAuth consent screen`.
3. Choose `External` user type (for personal/testing apps), fill app name/email, and save.
4. Add test users in the consent screen if Google asks for it.
5. Go to `APIs & Services` -> `Credentials`.
6. Click `Create Credentials` -> `OAuth client ID`.
7. Choose application type `Web application`.
8. Add these values:
   - Authorized JavaScript origin:
     - `http://localhost:3000`
   - Authorized redirect URI:
     - `http://localhost:3000/users/auth/google_oauth2/callback`
9. Create the client and copy:
   - `Client ID` -> `GOOGLE_CLIENT_ID`
   - `Client secret` -> `GOOGLE_CLIENT_SECRET`
10. Put them into your local `.env`:

```env
GOOGLE_CLIENT_ID=your_client_id_here
GOOGLE_CLIENT_SECRET=your_client_secret_here
```

11. Restart app processes (`bin/dev` or Sidekiq/web processes) after changing `.env`.

Production note:
- Add your production domain to Authorized JavaScript origins and the production callback URL:
  - `https://your-domain.com/users/auth/google_oauth2/callback`

## App Flow

1. User opens landing page (`/`)
2. User signs in with Google
3. New user is redirected to `/settings`
4. User enters Monobank API token
5. Background sync starts via Sidekiq
6. User can view `/dashboard` and `/reports`

## Architecture for Bank Providers

Bank provider logic is behind adapter classes:

- `app/services/bank_adapters/base_client.rb`
- `app/services/bank_adapters/monobank_client.rb`

Sync orchestration:

- `app/services/bank_integrations/sync_service.rb`
- `app/jobs/sync_bank_transactions_job.rb`

To add another bank, implement a new adapter and extend the provider switch in `SyncService`.
