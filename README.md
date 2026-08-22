# 🍥 OTAKUDESK — Android App (Flutter)

A native Android app for [OTAKUDESK](https://github.com/Usamajutt-123/otakudesk),
the anime & manga platform. The app talks to the **same Supabase/PostgreSQL
database** as the website through a **public JSON API** (`/api/v1/*`) served by
the website backend.

> **No separate database. No separate admin.** You manage the app's content
> (featured anime, homepage sections, theme, announcement, ads) from the
> existing website Admin Panel — the app simply reads it from the backend.

---

## How it works

```
OTAKUDESK Admin Panel (website)
        │  reads/writes
        ▼
 Supabase / PostgreSQL  ───►  Website (Next.js)  ───►  /api/v1/* (JSON API)
                                                            │
                                                            ▼
                                                     Flutter Android app
```

The app fetches **everything** from the backend — it never hardcodes catalog
data, section order, or settings.

## Features

- **Home** — hero carousel + admin-controlled sections (order, on/off, counts)
- **Browse** — anime & manga catalogs with quick filters (trending, top rated,
  ongoing, upcoming, movies, Hindi/English dub, …)
- **Search** — instant search across anime + manga
- **Genres** & **Studios** — browse and filter
- **Anime detail** — synopsis, info, episodes, characters, staff, relations,
  recommendations, "where to watch", trailer, dub badges
- **Manga detail** — synopsis, chapters/volumes, authors, characters, relations
- **Favorites**, **History**, **Continue watching** — stored locally on-device,
  no account required
- **Settings** — theme (auto/dark/light), backend URL override
- **About**
- Loading / error / empty states + pull-to-refresh + infinite scroll everywhere
- Dark & light theme (default follows the admin-configured site theme)

> Blog and News are intentionally **excluded** from the mobile app (they remain
> on the website only).

---

## Requirements

- Flutter SDK (stable, 3.24+ recommended)
- Android SDK / Android Studio (for building the APK)

## Build

Because this repo is authored without a pinned Flutter SDK, first regenerate
the Android platform scaffolding + Gradle wrapper for **your** Flutter version
(this also creates the binary `gradle-wrapper.jar`, which is git-ignored):

```bash
cd otakudesk-app
flutter create . --platforms=android --org com.otakudesk
flutter pub get
```

Then run or build:

```bash
# run on a connected device/emulator
flutter run

# release APK
flutter build apk --release
```

The release APK is written to `build/app/outputs/flutter-apk/app-release.apk`.

> **Note:** `build.gradle` uses a debug signing config for release builds so a
> local `flutter build apk --release` succeeds out of the box. Replace it with
> a real keystore before publishing to the Play Store.

---

## Pointing the app at your backend

By default the app calls `https://otakudesk.com/api/v1`. To point it elsewhere:

- **For a quick test** — open **Settings → API base URL**, enter your backend
  origin (e.g. `https://your-project.vercel.app` or, for a local emulator,
  `http://10.0.2.2:3000`), save, and restart the app.
- **Permanently** — change `AppConfig.defaultApiBaseUrl` in `lib/config.dart`
  and rebuild.

---

## Backend (website) API

The app requires the `/api/v1/*` endpoints in the `otakudesk` website repo:

| Endpoint | Returns |
|---|---|
| `GET /api/v1/app` | app/site settings, theme, announcement, monetization/ads |
| `GET /api/v1/home` | hero slides + admin-ordered sections |
| `GET /api/v1/anime` | paginated anime list (filters/sort/search) |
| `GET /api/v1/anime/:slug` | anime detail (+ episodes, characters, staff, relations, recommendations, watch sources) |
| `GET /api/v1/manga` | paginated manga list |
| `GET /api/v1/manga/:slug` | manga detail |
| `GET /api/v1/genres` / `GET /api/v1/studios` | taxonomy lists |
| `GET /api/v1/search?q=` | instant search (anime + manga) |
| `GET /api/v1/seasonal` | current season + synced seasons |

Those routes are **not part of this repo** — they live in the website repo
(`otakudesk`) under `app/api/v1/` + `lib/api-v1*.js`. See the accompanying
`otakudesk-mobile-api.patch` (or apply the same files manually) to add them.

---

## Project structure

```
lib/
  main.dart                     # app entry + theming
  config.dart                   # default backend URL + storage keys
  models/                       # API models (anime, manga, home, config, …)
  services/
    api_client.dart             # dio wrapper + error mapping
    api_repository.dart         # typed API calls
    local_store.dart            # shared_preferences (favorites/history/theme)
  providers/
    providers.dart              # config/home/detail/taxonomy/search providers
    library_providers.dart      # favorites/history/theme state
    paged_controller.dart       # reusable paginated-list controller
  theme/app_theme.dart          # dark/light themes
  screens/                      # all app screens
  widgets/                      # reusable UI (cards, hero, grids, states)
```

## License

Same as the OTAKUDESK platform. Metadata courtesy of AniList & MyAnimeList
(Jikan), used under their public APIs.
