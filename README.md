# IamOK

Telegram Mini App — a digital dead man's switch. The user designates trusted contacts; if they do not confirm their "I am OK" status within the set time, the system sends pre-written messages to those contacts.

## Structure

- `backend/` — Node.js (Fastify), REST API, scheduler, Telegram Bot API
- `frontend/` — React + Vite + TypeScript (Telegram Web App)

## Running

### Backend

```bash
cd backend
cp .env.example .env   # fill in BOT_TOKEN, DATABASE_URL, JWT_SECRET
npm install
npm run dev
```

### Database

PostgreSQL. Create the database and apply the schema:

```bash
psql -U user -d iamok -f backend/src/db/schema.sql
```

## Pushing to GitHub

1. Open **[Create IamOK repo](https://github.com/new?name=IamOK)** — name is pre-filled. Click **Create repository** (do not add README or .gitignore).
2. Then run (replace `YOUR_USERNAME` with your GitHub username):

```bash
cd "c:\Ivan Vinnikov\I am Ok"
git remote add origin https://github.com/YOUR_USERNAME/IamOK.git
git push -u origin main
```

## License

Proprietary.
