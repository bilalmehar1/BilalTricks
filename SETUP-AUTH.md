# Bilal Tricks login + admin setup

The original homepage content and design are retained. The additions are `login.html`, `admin.html`, the shared auth styles/scripts, and the Supabase SQL setup.

## 1. Create a Supabase project
1. Create a project at https://supabase.com.
2. In Project Settings > API, copy the Project URL and the publishable/anon key.
3. Put them in `supabase-config.js`:
   - `YOUR_SUPABASE_PROJECT_URL`
   - `YOUR_SUPABASE_ANON_KEY`
4. Never put a `service_role` key in this website or any browser code.

## 2. Create the database tables and security rules
1. Open Supabase > SQL Editor.
2. Run all of `supabase-setup.sql`.
3. In Authentication > URL Configuration, add your deployed website URL to the allowed redirect/site URLs.

## 3. Create your admin account
1. Open your website's `login.html` and create an account using your own email.
2. In Supabase SQL Editor, run the admin insert at the bottom of `supabase-setup.sql`, replacing `YOUR-ADMIN-EMAIL` with the same email address.
3. Open `admin.html` while logged in with that email. Only the user ID inserted into `admin_users` can see the login records.

## 4. Pages
- `index.html` — original homepage, with a Login link added.
- `login.html` — matching-theme login and signup page.
- `admin.html` — protected admin dashboard showing successful login email, time, and user ID.

## Notes
- This records successful password sign-ins after authentication. New signups are not counted as successful logins until they actually sign in (unless Supabase auto-confirms and creates a session; that first signup session is not separately logged in this starter version).
- Passwords are handled by Supabase Auth and are never displayed to the admin or stored in `login_events`.
- Login events are inserted by the signed-in user, and database row-level security restricts each insert to that user's own authenticated ID/email. Only the admin can read the full log.
- The admin page is not protected by hiding a URL; access is enforced by Supabase row-level security.
- Deploy over HTTPS (for example, on Vercel). ES modules and Supabase Auth do not work reliably when opening the HTML files directly with `file://`.
