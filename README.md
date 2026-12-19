# SkyCast

SkyCast is a Flutter weather app with a GetX-based dashboard, city search, GPS weather, hourly and five-day forecasts, favorites, temperature chart, and light/dark appearance.

## Supabase and OpenWeatherMap setup

The Flutter app calls the `get-weather` Supabase Edge Function. Only the function calls OpenWeatherMap; the OpenWeatherMap API key is never sent to or bundled with the Flutter app.

1. Create a Supabase project and install the Supabase CLI. From the project root, authenticate and link the project:

   ```powershell
   supabase login
   supabase link --project-ref YOUR_PROJECT_REF
   ```

2. Save your OpenWeatherMap key as an Edge Function secret and deploy the function:

   ```powershell
   supabase secrets set OPENWEATHER_API_KEY=YOUR_OPENWEATHER_KEY
   supabase functions deploy get-weather
   ```

   The function reads this value with `Deno.env.get('OPENWEATHER_API_KEY')`. Do not put this secret in Flutter, a Dart define, `.env` shipped with the app, or source control.

3. In `lib/main.dart`, replace `PASTE_SUPABASE_URL_HERE` and `PASTE_SUPABASE_ANON_KEY_HERE` with the project URL and its client anon/publishable key from the Supabase API settings. The anon key is public client configuration and is not the OpenWeatherMap secret. Supabase is initialized once from `main.dart`; no build-time defines are needed.

   ```powershell
   flutter pub get
   flutter run
   ```

   Never use the project's `service_role` or secret key in the mobile app. The Edge Function is configured to require a valid Supabase JWT. The Supabase Flutter SDK supplies the client JWT when invoking it.

The function supports `current` (city or coordinates), `forecast` (coordinates), `geocode` (city suggestions), and `reverse-geocode` (coordinates). Requests are validated and limited to these OpenWeatherMap endpoints. Errors are returned as JSON with appropriate status codes.

JWT verification prevents unauthenticated requests, but a mobile app's anon key is public and is not user identity. Before a public production launch, add Supabase Auth and per-user/per-IP rate limiting to prevent callers from consuming your OpenWeatherMap quota.

For local Edge Function development, create `supabase/.env` locally with `OPENWEATHER_API_KEY=...` (this file should not be committed), then use:

```powershell
supabase start
supabase functions serve get-weather --env-file supabase/.env
```

On the Supabase dashboard, function secrets are managed under **Project Settings → Edge Functions → Secrets**. Secrets set via CLI are available to deployed Edge Functions without redeploying for every secret update.

For Android, location permission is requested when the current-location action is selected. If permission is denied or GPS is unavailable, city search remains available.

## Structure

`lib/main.dart` contains the editable Supabase client credentials and performs the one-time initialization. `lib/data/providers/weather_api_provider.dart` invokes the Edge Function, with `lib/services/weather_service.dart` and existing GetX controllers/screens consuming its live weather, forecast, and geocoding responses. The server-side gateway and deployment configuration are in `supabase/functions/get-weather` and `supabase/config.toml`.
