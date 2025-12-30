# Supabase Setup Instructions

To fully connect your website to a Supabase backend, follow these steps:

## 1. Create a Supabase Project
1. Go to [database.new](https://database.new) and create a new project.
2. Wait for the database to start.

## 2. Run the SQL Setup Script
1. In your Supabase Dashboard, go to the **SQL Editor** (icon on the left sidebar).
2. Click **New Query**.
3. Copy the content of the `SUPABASE_SETUP.sql` file (located in the root of this project) and paste it into the editor.
4. Click **Run**.
   - This creates the `profiles` table.
   - Sets up Row Level Security (RLS).
   - Creates a trigger to automatically create a profile when a user signs up.

## 3. Install Dependencies
Open a terminal in the `client` folder and run:
```bash
cd client
npm install @supabase/supabase-js
```

## 4. Configure Environment Variables
1. In your Supabase Dashboard, go to **Settings > API**.
2. Copy the **Project URL** and **anon public key**.
3. Create a `.env` file in the `client` folder (copy from `.env.example`).
4. Paste your keys:
   ```
   VITE_SUPABASE_URL=your_project_url
   VITE_SUPABASE_ANON_KEY=your_anon_key
   ```

## 5. Verify the Setup
To view the table you just created:
1. In your Supabase Dashboard, look at the **Left Sidebar**.
2. Click the **Table Editor** icon (it looks like a small grid/spreadsheet).
3. In the list of tables, you should see `profiles`.
   - If you don't see it, ensure the schema dropdown at the top-left says `public`.

## 6. Restart Development Server
If your development server is running, restart it to load the new environment variables:
```bash
npm run dev
```

## Features Implemented
- **Authentication**: Users can sign up and log in using email/password.
- **Secure Data**: RLS ensures users can only edit their own theme settings.
- **Theme Persistence**: Theme changes are saved to the cloud and loaded on any device.
